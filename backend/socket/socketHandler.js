const jwt          = require('jsonwebtoken');
const User         = require('../models/User');
const Message      = require('../models/Message');
const Alerte       = require('../models/Alerte');
const Notification = require('../models/Notification');

const { analyserMessage, getMessageAvertissement, genererDescriptionAlerte } = require('../utils/antiFraud');
const { verifierGeofencing, getPerimetreEcole, estDansPlageHoraire }         = require('../utils/geofencing');
const { getAIResponseForUser } = require('../utils/aiService');

/**
 * Initialise tous les événements Socket.io.
 * Appelé depuis server.js avec l'instance io créée sur le serveur HTTP.
 */
const socketHandler = (io) => {
  // ── Middleware d'authentification ──────────────────────────────────────────
  io.use(async (socket, next) => {
    try {
      const token = socket.handshake.auth?.token;
      if (!token) return next(new Error('Token manquant'));

      const decoded     = jwt.verify(token, process.env.JWT_SECRET);
      const utilisateur = await User.findById(decoded.id).select('-motDePasse');
      if (!utilisateur) return next(new Error('Utilisateur introuvable'));

      socket.utilisateur = utilisateur;
      next();
    } catch {
      next(new Error('Authentification socket échouée'));
    }
  });

  io.on('connection', (socket) => {
    const { _id, role, nom, prenom } = socket.utilisateur;
    console.log(`🔌 Connecté : ${prenom} ${nom} (${role}) — socket ${socket.id}`);

    // Rooms personnelle + par rôle
    socket.join(`user:${_id}`);
    socket.join(`role:${role}`);

    // ── Messagerie parent ↔ professeur (avec anti-fraude) ───────────────────
    socket.on('envoyerMessage', async ({ destinataireId, eleveId, contenu }) => {
      try {
        if (!destinataireId || !contenu) return;

        const destinataire = await User.findById(destinataireId).select('nom prenom role');
        if (!destinataire) return;

        const isAiAssistant = destinataireId.toString() === '660000000000000000000001';

        if (isAiAssistant) {
          // Sauvegarder le message de l'utilisateur
          const msg = await Message.create({
            expediteur:       _id,
            destinataire:     destinataireId,
            eleve:            eleveId || null,
            contenu,
            signale:          false,
          });

          // Confirmer l'envoi immédiatement
          socket.emit('messageLivre', { messageId: msg._id, date: msg.createdAt });

          // Charger l'historique récent
          const previousMessages = await Message.find({
            $or: [
              { expediteur: _id, destinataire: destinataireId },
              { expediteur: destinataireId, destinataire: _id }
            ]
          }).sort({ createdAt: -1 }).limit(6);

          const history = previousMessages.reverse().map(m => ({
            role: m.expediteur.toString() === _id.toString() ? 'user' : 'assistant',
            content: m.contenu
          }));

          // Appeler l'IA Cloudflare
          const aiResponse = await getAIResponseForUser(socket.utilisateur, contenu, history);

          // Sauvegarder la réponse de l'IA
          const aiMsg = await Message.create({
            expediteur:       destinataireId,
            destinataire:     _id,
            eleve:            eleveId || null,
            contenu:          aiResponse,
            signale:          false,
          });

          // Envoyer au client en temps réel
          socket.emit('nouveauMessage', {
            _id:           aiMsg._id,
            expediteurId:  destinataireId,
            expediteurNom: `Assistant AI`,
            contenu:       aiResponse,
            eleveId,
            date:          aiMsg.createdAt,
          });

          return;
        }

        // Analyse anti-fraude
        const analyse = analyserMessage(contenu);
        let messageAvert = null;

        const msg = await Message.create({
          expediteur:       _id,
          destinataire:     destinataireId,
          eleve:            eleveId || null,
          contenu,
          signale:          analyse.suspect,
          motsClesDetectes: analyse.motsClesDetectes,
        });

        if (analyse.suspect) {
          messageAvert = getMessageAvertissement();
          msg.raisonSignalement    = 'Détection automatique anti-fraude';
          msg.messageAvertissement = messageAvert;
          await msg.save();

          const description = genererDescriptionAlerte({
            expediteurNom:    `${prenom} ${nom}`,
            destinataireNom:  `${destinataire.prenom} ${destinataire.nom}`,
            contenu,
            motsClesDetectes: analyse.motsClesDetectes,
          });

          const alerte = await Alerte.create({
            emetteur:      _id,
            type:          'fraude_suspectee',
            titre:         'Suspicion de corruption dans la messagerie',
            description,
            priorite:      'critique',
            destinataires: ['admin'],
            preuve:        contenu,
          });

          // Alerte immédiate aux admins
          io.to('role:admin').emit('suspicionFraude', {
            alerteId:    alerte._id,
            description: description.substring(0, 300),
            date:        new Date(),
          });

          console.warn(`⚠️ FRAUDE SUSPECTÉE — Message de ${prenom} ${nom} vers ${destinataire.prenom} ${destinataire.nom}`);
        }

        // Livraison du message au destinataire
        io.to(`user:${destinataireId}`).emit('nouveauMessage', {
          _id:           msg._id,
          expediteurId:  _id,
          expediteurNom: `${prenom} ${nom}`,
          contenu,
          eleveId,
          date:          msg.createdAt,
          messageAvertissement: messageAvert,
        });

        // Confirmation à l'expéditeur
        socket.emit('messageLivre', { messageId: msg._id, date: msg.createdAt });

        // Notification DB
        await Notification.create({
          destinataire: destinataireId,
          titre:        `💬 Nouveau message de ${prenom} ${nom}`,
          message:      contenu.substring(0, 100),
          type:         'nouveau_message',
          donnees:      { messageId: msg._id },
        });

      } catch (err) {
        socket.emit('erreur', { message: err.message });
        console.error('Socket envoyerMessage error:', err);
      }
    });

    // ── Mise à jour GPS élève (Live Map) ──────────────────────────────────────
    socket.on('mettreAJourGPS', async ({ eleveId, latitude, longitude, precision }) => {
      try {
        if (!eleveId || !latitude || !longitude) return;

        const perimetre = getPerimetreEcole();
        const { estDedans, distanceMetres } = verifierGeofencing(latitude, longitude, perimetre);

        // Diffuser la position aux parents de l'élève connectés
        io.to(`suivi:${eleveId}`).emit('positionEleve', {
          eleveId,
          latitude,
          longitude,
          precision,
          estDansPerimetre: estDedans,
          distanceMetres,
          horodatage: new Date(),
        });

      } catch (err) {
        console.error('Socket GPS error:', err);
      }
    });

    // ── Rejoindre la room de suivi GPS d'un élève (parent uniquement) ─────────
    socket.on('suivreEleve', ({ eleveId }) => {
      if (role !== 'parent' && role !== 'admin') return;
      socket.join(`suivi:${eleveId}`);
      console.log(`📍 ${prenom} ${nom} suit maintenant l'élève ${eleveId}`);
    });

    socket.on('arreterSuivi', ({ eleveId }) => {
      socket.leave(`suivi:${eleveId}`);
    });

    // ── Alerte urgence (professeur → admins/direction) ────────────────────────
    socket.on('alerteUrgence', async ({ eleveId, classeId, type, titre, description, priorite }) => {
      if (role !== 'professeur' && role !== 'admin') return;

      try {
        const alerte = await Alerte.create({
          emetteur:      _id,
          eleve:         eleveId || null,
          classe:        classeId || null,
          type:          type || 'urgence_classe',
          titre,
          description,
          priorite:      priorite || 'haute',
          destinataires: type === 'eleve_malade' ? ['admin', 'direction', 'infirmerie'] : ['admin', 'direction'],
        });

        io.to('role:admin').emit('alerteUrgence', {
          alerteId:    alerte._id,
          type,
          titre,
          description,
          priorite:    alerte.priorite,
          emetteur:    `${prenom} ${nom}`,
          date:        alerte.createdAt,
        });

        socket.emit('alerteEnvoyee', { alerteId: alerte._id });
        console.log(`🚨 Alerte urgence (${type}) de ${prenom} ${nom}`);
      } catch (err) {
        socket.emit('erreur', { message: err.message });
      }
    });

    // ── Diffusion admin → rôle ────────────────────────────────────────────────
    socket.on('envoyerNotification', ({ roleCible, titre, message: msg }) => {
      if (role !== 'admin') return;
      io.to(`role:${roleCible}`).emit('nouvelleNotification', {
        titre,
        message: msg,
        date: new Date(),
        type: 'systeme',
      });
    });

    // ── Marquer message lu (temps réel) ──────────────────────────────────────
    socket.on('messageVu', async ({ messageId }) => {
      try {
        await Message.findByIdAndUpdate(messageId, { lu: true, dateLecture: Date.now() });
        // Informer l'expéditeur que son message a été lu
        const msg = await Message.findById(messageId).select('expediteur');
        if (msg) {
          io.to(`user:${msg.expediteur}`).emit('messageLu', { messageId, date: new Date() });
        }
      } catch (err) {
        console.error('Socket messageVu error:', err);
      }
    });

    socket.on('disconnect', () => {
      console.log(`❌ Déconnecté : ${prenom} ${nom} — socket ${socket.id}`);
    });
  });
};

module.exports = socketHandler;
