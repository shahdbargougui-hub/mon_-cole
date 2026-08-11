const asyncHandler = require('express-async-handler');
const path         = require('path');

const User          = require('../models/User');
const Eleve         = require('../models/Eleve');
const Classe        = require('../models/Classe');
const Note          = require('../models/Note');
const Bulletin      = require('../models/Bulletin');
const Absence       = require('../models/Absence');
const Cours         = require('../models/Cours');
const Message       = require('../models/Message');
const Alerte        = require('../models/Alerte');
const Localisation  = require('../models/Localisation');
const Notification  = require('../models/Notification');
const Calendrier    = require('../models/Calendrier');

const { analyserMessage, getMessageAvertissement, genererDescriptionAlerte } = require('../utils/antiFraud');
const { verifierGeofencing, getPerimetreEcole, estDansPlageHoraire }         = require('../utils/geofencing');
const sendEmail = require('../utils/sendEmail');
const { getAIResponseForUser } = require('../utils/aiService');

// ─── Helper notifications ────────────────────────────────────────────────────
const envoyerNotification = async (io, { destinataireId, titre, message, type, donnees = {} }) => {
  const notif = await Notification.create({ destinataire: destinataireId, titre, message, type, donnees });
  if (io) {
    io.to(`user:${destinataireId}`).emit('nouvelleNotification', {
      _id: notif._id, titre, message, type, createdAt: notif.createdAt,
    });
  }
  return notif;
};

// ════════════════════════════════════════════════════════════════════════════════
// PROFIL & ENFANTS
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/parent/enfants
 * Retourne la liste des enfants liés à ce parent.
 */
const getEnfants = asyncHandler(async (req, res) => {
  const parentId = req.utilisateur._id;

  const enfants = await Eleve.find({ parents: parentId, actif: true })
    .populate('classe', 'nom niveau cycle anneeScol emploiDuTemps matieres')
    .sort({ nom: 1 });

  res.json({ enfants });
});

/**
 * GET /api/parent/enfants/:eleveId/switch
 * Confirme le switch vers un autre espace élève (multi-enfants).
 */
const switchEnfant = asyncHandler(async (req, res) => {
  const { eleveId } = req.params;
  const parentId    = req.utilisateur._id;

  const eleve = await Eleve.findOne({ _id: eleveId, parents: parentId })
    .populate('classe', 'nom niveau');

  if (!eleve) {
    res.status(403);
    throw new Error("Cet élève n'est pas associé à votre compte");
  }

  res.json({ eleve, message: `Vous consultez maintenant l'espace de ${eleve.prenom}` });
});

// ════════════════════════════════════════════════════════════════════════════════
// EMPLOI DU TEMPS (lecture seule)
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/parent/enfants/:eleveId/emploi-du-temps
 * Emploi du temps de la classe de l'enfant (lecture seule).
 */
const getEmploiDuTemps = asyncHandler(async (req, res) => {
  const parentId = req.utilisateur._id;
  const { eleveId } = req.params;

  const eleve = await Eleve.findOne({ _id: eleveId, parents: parentId })
    .populate({
      path: 'classe',
      select: 'nom niveau emploiDuTemps matieres',
      populate: { path: 'emploiDuTemps.professeur', select: 'nom prenom' },
    });

  if (!eleve) {
    res.status(403);
    throw new Error('Accès non autorisé');
  }

  const ordreJours = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'];
  const emploiDuTemps = [...(eleve.classe?.emploiDuTemps || [])].sort((a, b) => {
    const di = ordreJours.indexOf(a.jour) - ordreJours.indexOf(b.jour);
    return di !== 0 ? di : (a.heureDebut || '').localeCompare(b.heureDebut || '');
  });

  res.json({ classe: eleve.classe, emploiDuTemps });
});

// ════════════════════════════════════════════════════════════════════════════════
// SUIVI SCOLAIRE
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/parent/enfants/:eleveId/notes
 * Notes de l'enfant (lecture seule).
 * Les notes ne sont visibles que lorsque TOUS les professeurs ont saisi leurs notes
 * pour le trimestre demandé. Sinon on retourne enAttente:true.
 */
const getNotes = asyncHandler(async (req, res) => {
  const parentId = req.utilisateur._id;
  const { eleveId } = req.params;
  const { trimestre, matiere } = req.query;

  const eleve = await Eleve.findOne({ _id: eleveId, parents: parentId })
    .populate('classe', 'nom matieres');
  if (!eleve) {
    res.status(403);
    throw new Error('Accès non autorisé');
  }

  // ── Vérification : toutes les matières de la classe ont-elles été entièrement saisies ? ──
  if (trimestre && eleve.classe) {
    const matieresDeLaClasse = (eleve.classe.matieres || []).map(m => m.nom);
    const elevesDeLaClasse = await Eleve.find({ classe: eleve.classe._id, actif: true }).select('_id');
    const eleveIds = elevesDeLaClasse.map(e => e._id);
    const totalEleves = eleveIds.length || 1;

    // Pour chaque matière, vérifier que l'ensemble des élèves de la classe possèdent une note
    const matieresNonSaisies = [];
    for (const nomMatiere of matieresDeLaClasse) {
      const count = await Note.countDocuments({
        eleve:     { $in: eleveIds },
        matiere:   nomMatiere,
        trimestre: Number(trimestre),
      });
      if (count < totalEleves) matieresNonSaisies.push(nomMatiere);
    }

    const totalMatieres = matieresDeLaClasse.length || 1;
    const matieresSaisies = totalMatieres - matieresNonSaisies.length;
    const pourcentageSaisie = Math.round((matieresSaisies / totalMatieres) * 100);

    if (matieresNonSaisies.length > 0) {
      // Pas encore 100% des notes saisies pour tous les élèves — verrouillage
      return res.json({
        notes:              [],
        isLocked:           true,
        enAttente:          true,
        pourcentageSaisie,
        matieresManquantes: matieresNonSaisies,
        totalMatieres,
        matieresSaisies,
      });
    }
  }

  const filtre = { eleve: eleveId };
  if (trimestre) filtre.trimestre = Number(trimestre);
  if (matiere)   filtre.matiere   = matiere;

  const notes = await Note.find(filtre)
    .populate('professeur', 'nom prenom')
    .sort({ dateEvaluation: -1 });

  res.json({ notes, isLocked: false, enAttente: false, pourcentageSaisie: 100 });
});

/**
 * GET /api/parent/enfants/:eleveId/absences
 * Absences de l'enfant (lecture seule).
 */
const getAbsences = asyncHandler(async (req, res) => {
  const parentId = req.utilisateur._id;
  const { eleveId } = req.params;

  const eleve = await Eleve.findOne({ _id: eleveId, parents: parentId });
  if (!eleve) {
    res.status(403);
    throw new Error('Accès non autorisé');
  }

  const absences = await Absence.find({ eleve: eleveId })
    .populate('professeur', 'nom prenom')
    .populate('classe', 'nom')
    .sort({ date: -1 });

  res.json({ absences });
});

/**
 * GET /api/parent/enfants/:eleveId/bulletins
 * Bulletins trimestriels de l'enfant (lecture seule).
 */
const getBulletins = asyncHandler(async (req, res) => {
  const parentId = req.utilisateur._id;
  const { eleveId } = req.params;
  const { trimestre, anneeScol } = req.query;

  const eleve = await Eleve.findOne({ _id: eleveId, parents: parentId });
  if (!eleve) {
    res.status(403);
    throw new Error('Accès non autorisé');
  }

  const filtre = { eleve: eleveId, publie: true };
  if (trimestre) filtre.trimestre = Number(trimestre);
  if (anneeScol) filtre.anneeScol = anneeScol;

  const bulletins = await Bulletin.find(filtre)
    .populate('classe', 'nom niveau')
    .sort({ trimestre: 1 });

  // Calculate annual average if we have bulletins for T1, T2, T3
  let moyenneAnnuelle = null;
  const bulletinsDeLAnnee = bulletins.filter(b => b.anneeScol === (anneeScol || '2024-2025'));
  const t1 = bulletinsDeLAnnee.find(b => b.trimestre === 1)?.moyenneGenerale;
  const t2 = bulletinsDeLAnnee.find(b => b.trimestre === 2)?.moyenneGenerale;
  const t3 = bulletinsDeLAnnee.find(b => b.trimestre === 3)?.moyenneGenerale;

  if (t1 != null && t2 != null && t3 != null) {
    moyenneAnnuelle = parseFloat(((t1 + t2 + t3) / 3).toFixed(2));
  }

  res.json({ bulletins, moyenneAnnuelle });
});

/**
 * GET /api/parent/enfants/:eleveId/bulletins/:bulletinId/pdf
 * Téléchargement du PDF du bulletin.
 */
const telechargerBulletinPDF = asyncHandler(async (req, res) => {
  const parentId   = req.utilisateur._id;
  const { eleveId, bulletinId } = req.params;

  const eleve = await Eleve.findOne({ _id: eleveId, parents: parentId });
  if (!eleve) {
    res.status(403);
    throw new Error('Accès non autorisé');
  }

  const bulletin = await Bulletin.findOne({ _id: bulletinId, eleve: eleveId, publie: true });
  if (!bulletin || !bulletin.cheminPDF) {
    res.status(404);
    throw new Error('Bulletin PDF introuvable');
  }

  const cheminAbsolu = path.join(__dirname, '..', bulletin.cheminPDF);
  res.download(cheminAbsolu, `Bulletin_T${bulletin.trimestre}_${bulletin.anneeScol}.pdf`);
});

// ════════════════════════════════════════════════════════════════════════════════
// COURS / RESSOURCES PÉDAGOGIQUES
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/parent/enfants/:eleveId/cours
 * Ressources pédagogiques disponibles pour la classe de l'enfant.
 */
const getCours = asyncHandler(async (req, res) => {
  const parentId = req.utilisateur._id;
  const { eleveId } = req.params;
  const { matiere, type, trimestre } = req.query;

  const eleve = await Eleve.findOne({ _id: eleveId, parents: parentId });
  if (!eleve) {
    res.status(403);
    throw new Error('Accès non autorisé');
  }

  const filtre = { classe: eleve.classe, publie: true };
  if (matiere)   filtre.matiere   = matiere;
  if (type)      filtre.type      = type;
  if (trimestre) filtre.trimestre = Number(trimestre);

  const cours = await Cours.find(filtre)
    .populate('professeur', 'nom prenom')
    .sort({ createdAt: -1 });

  res.json({ cours });
});

/**
 * GET /api/parent/enfants/:eleveId/cours/:coursId/telecharger
 * Téléchargement d'un fichier de cours (incrémente le compteur).
 */
const telechargerCours = asyncHandler(async (req, res) => {
  const parentId = req.utilisateur._id;
  const { eleveId, coursId } = req.params;

  const eleve = await Eleve.findOne({ _id: eleveId, parents: parentId });
  if (!eleve) {
    res.status(403);
    throw new Error('Accès non autorisé');
  }

  const cours = await Cours.findOne({ _id: coursId, classe: eleve.classe, publie: true });
  if (!cours || !cours.fichier?.nomStocke) {
    res.status(404);
    throw new Error('Fichier introuvable');
  }

  // Incrémenter compteur
  await Cours.findByIdAndUpdate(coursId, { $inc: { nombreTelechargements: 1 } });

  const cheminAbsolu = path.join(__dirname, '..', 'uploads', 'cours', cours.fichier.nomStocke);
  res.download(cheminAbsolu, cours.fichier.nom || cours.titre);
});

// ════════════════════════════════════════════════════════════════════════════════
// LOCALISATION GPS
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/parent/enfants/:eleveId/localisation
 * Position actuelle + historique de l'enfant.
 */
const getLocalisation = asyncHandler(async (req, res) => {
  const parentId = req.utilisateur._id;
  const { eleveId } = req.params;

  const eleve = await Eleve.findOne({ _id: eleveId, parents: parentId });
  if (!eleve) {
    res.status(403);
    throw new Error('Accès non autorisé');
  }

  const loc = await Localisation.findOne({ eleve: eleveId });
  if (!loc) {
    return res.json({ message: 'Aucune donnée de localisation disponible', localisation: null });
  }

  // Historique des 24 dernières heures
  const il_y_a_24h = new Date(Date.now() - 86400000);
  const historiqueFiltre = (loc.historique || []).filter(
    (h) => new Date(h.horodatage) >= il_y_a_24h
  );

  res.json({
    localisation: {
      positionActuelle:  loc.positionActuelle,
      estDansPerimetre:  loc.estDansPerimetre,
      derniereEntree:    loc.derniereEntree,
      derniereSortie:    loc.derniereSortie,
      perimetreEcole:    loc.perimetreEcole,
      historique:        historiqueFiltre,
      suiviActif:        loc.suiviActif,
    },
  });
});

/**
 * POST /api/parent/enfants/:eleveId/localisation
 * Mise à jour de la position GPS de l'élève (envoyée depuis le device élève/bus).
 */
const mettreAJourLocalisation = asyncHandler(async (req, res) => {
  const { eleveId } = req.params;
  const { latitude, longitude, precision, source } = req.body;

  if (!latitude || !longitude) {
    res.status(400);
    throw new Error('latitude et longitude sont obligatoires');
  }

  // Vérifier autorisation (parent ou l'élève lui-même via son device)
  const parentId = req.utilisateur._id;
  const eleve    = await Eleve.findOne({ _id: eleveId, parents: parentId });
  if (!eleve) {
    res.status(403);
    throw new Error('Accès non autorisé');
  }

  const perimetre = getPerimetreEcole();
  const { estDedans, distanceMetres } = verifierGeofencing(latitude, longitude, perimetre);

  // Récupérer ou créer l'entrée localisation
  let loc = await Localisation.findOne({ eleve: eleveId });
  if (!loc) {
    loc = new Localisation({ eleve: eleveId });
  }

  // Vérifier planification confidentialité
  const suiviActif = estDansPlageHoraire(loc.plagesHorairesActives);

  const positionNouvelle = { latitude, longitude, precision, horodatage: Date.now(), estDansPerimetre: estDedans };

  // Détection franchissement
  const etaitDedans = loc.estDansPerimetre;
  let typeFranchissement = null;

  if (!etaitDedans && estDedans) {
    typeFranchissement  = 'entree';
    loc.derniereEntree  = Date.now();
    loc.alertesFranchissement.push({ type: 'entree', horodatage: Date.now() });
  } else if (etaitDedans && !estDedans) {
    typeFranchissement  = 'sortie';
    loc.derniereSortie  = Date.now();
    loc.alertesFranchissement.push({ type: 'sortie', horodatage: Date.now() });
  }

  loc.positionActuelle = positionNouvelle;
  loc.estDansPerimetre = estDedans;
  loc.suiviActif       = suiviActif;
  loc.source           = source || 'telephone_eleve';

  // Garder les 288 derniers points (24h à 5 min d'intervalle)
  loc.historique.push(positionNouvelle);
  if (loc.historique.length > 288) loc.historique = loc.historique.slice(-288);

  await loc.save();

  // Notifier le parent si franchissement
  if (typeFranchissement) {
    const io = req.app.get('io');
    await envoyerNotification(io, {
      destinataireId: parentId,
      titre:          typeFranchissement === 'entree' ? '🏫 Arrivée à l\'école' : '🏠 Départ de l\'école',
      message:        `${eleve.prenom} ${typeFranchissement === 'entree' ? 'est arrivé(e)' : 'a quitté'} le périmètre de l'école à ${new Date().toLocaleTimeString('fr-FR')}`,
      type:           'franchissement_gps',
      donnees:        { eleveId: eleve._id },
    });
  }

  res.json({
    message:            'Position mise à jour',
    estDansPerimetre:   estDedans,
    distanceMetres,
    typeFranchissement,
  });
});

// ════════════════════════════════════════════════════════════════════════════════
// MESSAGERIE SÉCURISÉE
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/parent/messages
 * Conversations du parent.
 */
const getMessages = asyncHandler(async (req, res) => {
  const parentId = req.utilisateur._id;
  const { avecUserId, eleveId } = req.query;

  const filtre = {
    $or: [{ expediteur: parentId }, { destinataire: parentId }],
    supprimePar: { $ne: parentId },
  };
  if (avecUserId) {
    filtre.$or = [
      { expediteur: parentId, destinataire: avecUserId },
      { expediteur: avecUserId, destinataire: parentId },
    ];
  }
  if (eleveId) filtre.eleve = eleveId;

  const messages = await Message.find(filtre)
    .populate('expediteur',   'nom prenom role photoProfil')
    .populate('destinataire', 'nom prenom role photoProfil')
    .populate('eleve',        'nom prenom')
    .sort({ createdAt: 1 });

  // Marquer comme lus
  await Message.updateMany(
    { destinataire: parentId, lu: false, ...(avecUserId ? { expediteur: avecUserId } : {}) },
    { lu: true, dateLecture: Date.now() }
  );

  res.json({ messages });
});

/**
 * POST /api/parent/messages
 * Envoie un message à un professeur (avec analyse anti-fraude).
 */
const envoyerMessage = asyncHandler(async (req, res) => {
  const parentId = req.utilisateur._id;
  const { destinataireId, eleveId, contenu } = req.body;

  if (!destinataireId || !contenu) {
    res.status(400);
    throw new Error('destinataireId et contenu sont obligatoires');
  }

  const isAiAssistant = destinataireId.toString() === '660000000000000000000001';

  if (isAiAssistant) {
    const message = await Message.create({
      expediteur:   parentId,
      destinataire: destinataireId,
      eleve:        eleveId || null,
      contenu,
      signale:      false,
    });

    const previousMessages = await Message.find({
      $or: [
        { expediteur: parentId, destinataire: destinataireId },
        { expediteur: destinataireId, destinataire: parentId }
      ]
    }).sort({ createdAt: -1 }).limit(6);

    const history = previousMessages.reverse().map(m => ({
      role: m.expediteur.toString() === parentId.toString() ? 'user' : 'assistant',
      content: m.content || m.contenu
    }));

    const aiResponse = await getAIResponseForUser(req.utilisateur, contenu, history);

    await Message.create({
      expediteur:   destinataireId,
      destinataire: parentId,
      eleve:        eleveId || null,
      contenu:      aiResponse,
      signale:      false,
    });

    return res.status(201).json({ message: 'Message envoyé et réponse IA générée', data: message });
  }

  const destinataire = await User.findById(destinataireId);
  if (!destinataire || destinataire.role !== 'professeur') {
    res.status(403);
    throw new Error('Le destinataire doit être un professeur');
  }

  // ── Analyse anti-fraude ───────────────────────────────────────────────────
  const analyse = analyserMessage(contenu);
  let messageAvertissement = null;

  const message = await Message.create({
    expediteur:        parentId,
    destinataire:      destinataireId,
    eleve:             eleveId,
    contenu,
    signale:           analyse.suspect,
    motsClesDetectes:  analyse.motsClesDetectes,
  });

  if (analyse.suspect) {
    messageAvertissement = getMessageAvertissement();
    message.raisonSignalement    = 'Mots-clés suspects détectés automatiquement';
    message.messageAvertissement = messageAvertissement;
    await message.save();

    const description = genererDescriptionAlerte({
      expediteurNom:    `${req.utilisateur.prenom} ${req.utilisateur.nom}`,
      destinataireNom:  `${destinataire.prenom} ${destinataire.nom}`,
      contenu,
      motsClesDetectes: analyse.motsClesDetectes,
    });

    const alerte = await Alerte.create({
      emetteur:      parentId,
      type:          'fraude_suspectee',
      titre:         'Suspicion de corruption détectée',
      description,
      priorite:      'critique',
      destinataires: ['admin'],
      preuve:        contenu,
    });

    const io = req.app.get('io');
    if (io) {
      io.to('role:admin').emit('suspicionFraude', {
        alerteId: alerte._id,
        description: description.substring(0, 300),
      });
    }
  }

  // Notifier le professeur
  const io = req.app.get('io');
  if (io) {
    io.to(`user:${destinataireId}`).emit('nouveauMessage', {
      _id:           message._id,
      expediteurId:  parentId,
      expediteurNom: `${req.utilisateur.prenom} ${req.utilisateur.nom}`,
      contenu,
      date:          message.createdAt,
      messageAvertissement,
    });
  }

  await message.populate([
    { path: 'expediteur',   select: 'nom prenom role photoProfil' },
    { path: 'destinataire', select: 'nom prenom role photoProfil' },
    { path: 'eleve',        select: 'nom prenom' },
  ]);

  res.status(201).json({ message: 'Message envoyé', data: message, messageAvertissement });
});

// ════════════════════════════════════════════════════════════════════════════════
// PROFIL PARENT
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/parent/profil
 * Récupère le profil complet du parent.
 */
const getProfil = asyncHandler(async (req, res) => {
  const user = await User.findById(req.utilisateur._id).select('-motDePasse');
  if (!user) {
    res.status(404);
    throw new Error('Utilisateur introuvable');
  }
  res.json({ profil: user });
});

/**
 * PUT /api/parent/profil
 * Mise à jour du profil parent (CRUD).
 */
const mettreAJourProfil = asyncHandler(async (req, res) => {
  const user = await User.findById(req.utilisateur._id);
  if (!user) {
    res.status(404);
    throw new Error('Utilisateur introuvable');
  }

  const champsAutorisés = [
    'nom', 'prenom', 'telephone', 'ville', 'adresseDomicile',
    'nomPere', 'prenomPere', 'telephonePere',
    'nomMere', 'prenomMere', 'telephoneMere',
  ];

  champsAutorisés.forEach((champ) => {
    if (req.body[champ] !== undefined) user[champ] = req.body[champ];
  });

  // Mise à jour photo de profil si uploadée
  if (req.file) {
    user.photoProfil = `/uploads/photos/${req.file.filename}`;
  }

  const userMisAJour = await user.save();
  res.json({ message: 'Profil mis à jour', profil: userMisAJour.toSafeObject() });
});

// ── getProfesseurs — Liste des professeurs enseignant à un enfant ────────────
const getProfesseurs = asyncHandler(async (req, res) => {
  const parentId = req.utilisateur._id;
  const { eleveId } = req.params;

  // Vérifier que l'élève appartient au parent
  const eleve = await Eleve.findOne({ _id: eleveId, parents: parentId })
    .populate({
      path: 'classe',
      select: 'nom niveau cycle anneeScol matieres emploiDuTemps',
      populate: [
        { path: 'matieres.professeur', select: 'nom prenom email matiere photoProfil telephone' },
        { path: 'emploiDuTemps.professeur', select: 'nom prenom email matiere photoProfil telephone' },
      ],
    });

  if (!eleve) {
    res.status(403);
    throw new Error('Accès non autorisé — cet élève n\'est pas associé à votre compte');
  }

  if (!eleve.classe) {
    return res.json({ professeurs: [] });
  }

  const classe = eleve.classe;
  const professeursMap = new Map();

  // Extraire les professeurs depuis les matières de la classe
  if (classe.matieres && classe.matieres.length > 0) {
    for (const mat of classe.matieres) {
      if (mat.professeur && mat.professeur._id) {
        const profId = mat.professeur._id.toString();
        if (!professeursMap.has(profId)) {
          professeursMap.set(profId, {
            _id: mat.professeur._id,
            nom: mat.professeur.nom,
            prenom: mat.professeur.prenom,
            email: mat.professeur.email,
            photoProfil: mat.professeur.photoProfil,
            telephone: mat.professeur.telephone,
            matiere: mat.nom,
            classe: { _id: classe._id, nom: classe.nom, niveau: classe.niveau, cycle: classe.cycle },
          });
        }
      }
    }
  }

  // Extraire les professeurs depuis l'emploi du temps
  if (classe.emploiDuTemps && classe.emploiDuTemps.length > 0) {
    for (const creneau of classe.emploiDuTemps) {
      if (creneau.professeur && creneau.professeur._id) {
        const profId = creneau.professeur._id.toString();
        if (!professeursMap.has(profId)) {
          professeursMap.set(profId, {
            _id: creneau.professeur._id,
            nom: creneau.professeur.nom,
            prenom: creneau.professeur.prenom,
            email: creneau.professeur.email,
            photoProfil: creneau.professeur.photoProfil,
            telephone: creneau.professeur.telephone,
            matiere: creneau.matiere || creneau.professeur.matiere,
            classe: { _id: classe._id, nom: classe.nom, niveau: classe.niveau, cycle: classe.cycle },
          });
        }
      }
    }
  }

  let professeurs = Array.from(professeursMap.values()).sort((a, b) =>
    (a.matiere || '').localeCompare(b.matiere || '')
  );

  if (professeurs.length === 0) {
    const tousProfesseurs = await User.find({ role: 'professeur', emailVerifie: true }).select('nom prenom email matiere photoProfil telephone');
    professeurs = tousProfesseurs.map(p => ({
      _id: p._id,
      nom: p.nom,
      prenom: p.prenom,
      email: p.email,
      photoProfil: p.photoProfil,
      telephone: p.telephone,
      matiere: p.matiere,
    }));
  }

  res.json({ professeurs });
});

/**
 * GET /api/parent/calendrier
 * Récupère le calendrier de l'école (vacances, événements, réunions).
 */
const getCalendrier = asyncHandler(async (req, res) => {
  const evenements = await Calendrier.find({ publie: true }).sort({ dateDebut: 1 });
  res.json({ calendrier: evenements });
});

/**
 * PUT /api/parent/enfants/:eleveId/geofencing
 * Permet au parent de configurer un périmètre de sécurité GPS personnalisé pour son enfant.
 */
const definirPerimetreGeofencing = asyncHandler(async (req, res) => {
  const parentId = req.utilisateur._id;
  const { eleveId } = req.params;
  const { latitude, longitude, rayonMetres } = req.body;

  if (!latitude || !longitude || !rayonMetres) {
    res.status(400);
    throw new Error('latitude, longitude et rayonMetres sont obligatoires');
  }

  const eleve = await Eleve.findOne({ _id: eleveId, parents: parentId });
  if (!eleve) {
    res.status(403);
    throw new Error('Élève introuvable ou non associé à votre compte');
  }

  let loc = await Localisation.findOne({ eleve: eleveId });
  if (!loc) {
    loc = new Localisation({ eleve: eleveId });
  }

  loc.perimetreEcole = {
    latitude: Number(latitude),
    longitude: Number(longitude),
    rayonMetres: Number(rayonMetres),
  };

  await loc.save();
  res.json({ message: 'Périmètre de sécurité GPS personnalisé enregistré', perimetre: loc.perimetreEcole });
});

module.exports = {
  getEnfants,
  switchEnfant,
  getEmploiDuTemps,
  getNotes,
  getAbsences,
  getBulletins,
  telechargerBulletinPDF,
  getCours,
  telechargerCours,
  getLocalisation,
  mettreAJourLocalisation,
  getMessages,
  envoyerMessage,
  getProfil,
  mettreAJourProfil,
  getProfesseurs,
  getCalendrier,
  definirPerimetreGeofencing,
};
