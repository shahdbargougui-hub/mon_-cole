const asyncHandler = require('express-async-handler');
const User         = require('../models/User');
const Eleve        = require('../models/Eleve');
const Classe       = require('../models/Classe');
const Note         = require('../models/Note');
const Absence      = require('../models/Absence');
const Bulletin     = require('../models/Bulletin');
const Alerte       = require('../models/Alerte');
const Message      = require('../models/Message');
const Notification = require('../models/Notification');
const Reunion      = require('../models/Reunion');
const sendEmail    = require('../utils/sendEmail');

// ── Helper notification ─────────────────────────────────────────────────────
const notifier = async (io, { destinataireId, titre, message, type }) => {
  const n = await Notification.create({ destinataire: destinataireId, titre, message, type });
  if (io) io.to(`user:${destinataireId}`).emit('nouvelleNotification', {
    _id: n._id, titre, message, type, createdAt: n.createdAt,
  });
};

// ════════════════════════════════════════════════════════════════════════════
// TABLEAU DE BORD — STATISTIQUES
// ════════════════════════════════════════════════════════════════════════════

const getStats = asyncHandler(async (req, res) => {
  const today = new Date(); today.setHours(0,0,0,0);
  const tomorrow = new Date(today); tomorrow.setDate(today.getDate()+1);

  const [
    effectifTotal, professeursActifs, parentsInscrits,
    absencesJour, inscriptionsEnAttente, alertesActives,
    niveauxRaw, users,
  ] = await Promise.all([
    Eleve.countDocuments({ actif: true }),
    User.countDocuments({ role: 'professeur' }),
    User.countDocuments({ role: 'parent' }),
    Absence.countDocuments({ date: { $gte: today, $lt: tomorrow } }),
    User.countDocuments({ role: 'parent', emailVerifie: true, compteValideAdmin: false }),
    Alerte.countDocuments({ traitee: false }),
    Classe.aggregate([{ $group: { _id: '$niveau', effectif: { $sum: '$effectif' } } }]),
    User.aggregate([{ $group: { _id: '$role', count: { $sum: 1 } } }]),
  ]);

  const ORDRE = ['1AP','2AP','3AP','4AP','5AP','6AP'];
  const LABELS = { '1AP':'1ère','2AP':'2ème','3AP':'3ème','4AP':'4ème','5AP':'5ème','6AP':'6ème' };
  const niveaux = ORDRE.map(niv => ({
    niveau: LABELS[niv] || niv,
    effectif: niveauxRaw.find(n => n._id === niv)?.effectif || 0,
  }));

  const repartitionRoles = users.map(u => ({ name: u._id, value: u.count }));

  res.json({
    effectifTotal, professeursActifs, parentsInscrits,
    absencesJour, inscriptionsEnAttente, alertesActives,
    niveaux, repartitionRoles,
  });
});

// ════════════════════════════════════════════════════════════════════════════
// GESTION DES ÉLÈVES
// ════════════════════════════════════════════════════════════════════════════

const getEleves = asyncHandler(async (req, res) => {
  const { search = '', niveau = '', page = 1, limit = 30, classeId } = req.query;
  const filtre = {};
  if (search) filtre.$or = [
    { nom:    { $regex: search, $options: 'i' } },
    { prenom: { $regex: search, $options: 'i' } },
  ];
  if (classeId) filtre.classe = classeId;

  // Niveau via la classe
  let classeIds;
  if (niveau) {
    const classes = await Classe.find({ niveau }).select('_id');
    classeIds = classes.map(c => c._id);
    filtre.classe = { $in: classeIds };
  }

  const total  = await Eleve.countDocuments(filtre);
  const eleves = await Eleve.find(filtre)
    .populate('classe', 'nom niveau')
    .populate('parents', 'nom prenom email telephone prenomPere prenomMere telephonePere telephoneMere')
    .sort({ nom: 1, prenom: 1 })
    .skip((+page-1) * +limit)
    .limit(+limit);

  res.json({ eleves, total, page: +page, pages: Math.ceil(total / +limit) });
});

const getEleve = asyncHandler(async (req, res) => {
  const eleve = await Eleve.findById(req.params.id)
    .populate('classe', 'nom niveau matieres')
    .populate('parents', 'nom prenom email telephone nomPere prenomPere telephonePere nomMere prenomMere telephoneMere');
  if (!eleve) { res.status(404); throw new Error('Élève introuvable'); }
  res.json({ eleve });
});

const creerEleve = asyncHandler(async (req, res) => {
  const { nom, prenom, dateNaissance, sexe, classeId, anneeScol, parentIds } = req.body;
  if (!nom || !prenom || !classeId) { res.status(400); throw new Error('nom, prenom et classeId sont obligatoires'); }

  const classe = await Classe.findById(classeId);
  if (!classe) { res.status(404); throw new Error('Classe introuvable'); }

  const eleve = await Eleve.create({
    nom, prenom, dateNaissance, sexe,
    classe: classeId,
    niveauLibelle: classe.niveau,
    anneeScol: anneeScol || '2025-2026',
    parents: parentIds || [],
  });

  // Incrémenter effectif
  await Classe.findByIdAndUpdate(classeId, { $inc: { effectif: 1 } });

  await eleve.populate('classe', 'nom niveau');
  res.status(201).json({ message: 'Élève créé', eleve });
});

const modifierEleve = asyncHandler(async (req, res) => {
  const eleve = await Eleve.findById(req.params.id);
  if (!eleve) { res.status(404); throw new Error('Élève introuvable'); }

  const champs = ['nom','prenom','dateNaissance','sexe','niveauLibelle','anneeScol','noteMedicale'];
  champs.forEach(c => { if (req.body[c] !== undefined) eleve[c] = req.body[c]; });

  // Changement de classe
  if (req.body.classeId && req.body.classeId !== eleve.classe?.toString()) {
    await Classe.findByIdAndUpdate(eleve.classe, { $inc: { effectif: -1 } });
    await Classe.findByIdAndUpdate(req.body.classeId, { $inc: { effectif: 1 } });
    eleve.classe = req.body.classeId;
  }
  if (req.body.parentIds) eleve.parents = req.body.parentIds;

  await eleve.save();
  await eleve.populate('classe', 'nom niveau');
  res.json({ message: 'Élève mis à jour', eleve });
});

const supprimerEleve = asyncHandler(async (req, res) => {
  const eleve = await Eleve.findById(req.params.id);
  if (!eleve) { res.status(404); throw new Error('Élève introuvable'); }
  eleve.actif = false;
  await eleve.save();
  await Classe.findByIdAndUpdate(eleve.classe, { $inc: { effectif: -1 } });
  res.json({ message: 'Élève archivé' });
});

const getDossierEleve = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const [eleve, notes, absences, bulletins] = await Promise.all([
    Eleve.findById(id).populate('classe','nom niveau').populate('parents','nom prenom telephone email'),
    Note.find({ eleve: id }).populate('professeur','nom prenom').sort({ dateEvaluation: -1 }).limit(50),
    Absence.find({ eleve: id }).sort({ date: -1 }).limit(30),
    Bulletin.find({ eleve: id, publie: true }).sort({ trimestre: 1 }),
  ]);
  if (!eleve) { res.status(404); throw new Error('Élève introuvable'); }
  res.json({ eleve, notes, absences, bulletins });
});

// ════════════════════════════════════════════════════════════════════════════
// GESTION DES CLASSES
// ════════════════════════════════════════════════════════════════════════════

const getClasses = asyncHandler(async (req, res) => {
  const { niveau, anneeScol } = req.query;
  const filtre = { actif: true };
  if (niveau)    filtre.niveau   = niveau;
  if (anneeScol) filtre.anneeScol = anneeScol;

  const classes = await Classe.find(filtre)
    .populate('matieres.professeur', 'nom prenom matiere')
    .sort({ niveau: 1, nom: 1 });

  // Ajouter effectif réel
  const enriched = await Promise.all(classes.map(async c => {
    const effectifReel = await Eleve.countDocuments({ classe: c._id, actif: true });
    return { ...c.toObject(), effectifReel };
  }));

  res.json({ classes: enriched });
});

const getClasse = asyncHandler(async (req, res) => {
  const classe = await Classe.findById(req.params.id)
    .populate('matieres.professeur', 'nom prenom matiere');
  if (!classe) { res.status(404); throw new Error('Classe introuvable'); }
  const eleves = await Eleve.find({ classe: classe._id, actif: true })
    .select('nom prenom dateNaissance sexe').sort({ nom: 1 });
  res.json({ classe, eleves });
});

const creerClasse = asyncHandler(async (req, res) => {
  const { nom, niveau, anneeScol, capaciteMax, matieres } = req.body;
  if (!nom || !niveau) { res.status(400); throw new Error('nom et niveau sont obligatoires'); }
  const classe = await Classe.create({ nom, niveau, anneeScol, capaciteMax, matieres: matieres || [] });
  res.status(201).json({ message: 'Classe créée', classe });
});

const modifierClasse = asyncHandler(async (req, res) => {
  const classe = await Classe.findById(req.params.id);
  if (!classe) { res.status(404); throw new Error('Classe introuvable'); }
  const champs = ['nom','niveau','anneeScol','capaciteMax','matieres'];
  champs.forEach(c => { if (req.body[c] !== undefined) classe[c] = req.body[c]; });
  await classe.save();
  res.json({ message: 'Classe mise à jour', classe });
});

const supprimerClasse = asyncHandler(async (req, res) => {
  const classe = await Classe.findById(req.params.id);
  if (!classe) { res.status(404); throw new Error('Classe introuvable'); }
  const nbEleves = await Eleve.countDocuments({ classe: classe._id, actif: true });
  if (nbEleves > 0) { res.status(400); throw new Error(`Impossible : ${nbEleves} élève(s) sont encore dans cette classe`); }
  classe.actif = false;
  await classe.save();
  res.json({ message: 'Classe archivée' });
});

const setEmploiDuTemps = asyncHandler(async (req, res) => {
  const { creneaux } = req.body; // array of { jour, heureDebut, heureFin, matiere, professeurId, salle }
  const classe = await Classe.findById(req.params.id);
  if (!classe) { res.status(404); throw new Error('Classe introuvable'); }
  classe.emploiDuTemps = creneaux.map(c => ({
    jour: c.jour, heureDebut: c.heureDebut, heureFin: c.heureFin,
    matiere: c.matiere, professeur: c.professeurId, salle: c.salle,
  }));
  await classe.save();

  // Notifier les professeurs concernés par le nouvel emploi du temps
  const io = req.app.get('io');
  const profIds = [...new Set(creneaux.map(c => c.professeurId).filter(Boolean))];
  for (const profId of profIds) {
    await notifier(io, {
      destinataireId: profId,
      titre: '📅 Modification de votre Emploi du Temps',
      message: `L'administration a mis à jour l'emploi du temps de la classe ${classe.nom}.`,
      type: 'systeme',
    });
  }

  res.json({ message: 'Emploi du temps mis à jour et professeurs notifiés', classe });
});

// ════════════════════════════════════════════════════════════════════════════
// GESTION DES PROFESSEURS
// ════════════════════════════════════════════════════════════════════════════

const getProfesseurs = asyncHandler(async (req, res) => {
  const { search = '' } = req.query;
  const filtre = { role: 'professeur' };
  if (search) filtre.$or = [
    { nom:    { $regex: search, $options: 'i' } },
    { prenom: { $regex: search, $options: 'i' } },
    { matiere:{ $regex: search, $options: 'i' } },
  ];
  const professeurs = await User.find(filtre).select('-motDePasse').sort({ nom: 1 });
  // Enrichir avec les classes
  const enriched = await Promise.all(professeurs.map(async p => {
    const classes = await Classe.find({ 'matieres.professeur': p._id, actif: true }).select('nom niveau');
    return { ...p.toObject(), classesAssignees: classes };
  }));
  res.json({ professeurs: enriched });
});

const getProfesseur = asyncHandler(async (req, res) => {
  const prof = await User.findOne({ _id: req.params.id, role: 'professeur' }).select('-motDePasse');
  if (!prof) { res.status(404); throw new Error('Professeur introuvable'); }
  const classes = await Classe.find({ 'matieres.professeur': prof._id }).select('nom niveau');
  const absences = await Absence.find({ professeur: prof._id }).sort({ date: -1 }).limit(20);
  res.json({ professeur: { ...prof.toObject(), classesAssignees: classes }, absences });
});

const modifierProfesseur = asyncHandler(async (req, res) => {
  const prof = await User.findOne({ _id: req.params.id, role: 'professeur' });
  if (!prof) { res.status(404); throw new Error('Professeur introuvable'); }
  ['nom','prenom','telephone','matiere','classes'].forEach(c => {
    if (req.body[c] !== undefined) prof[c] = req.body[c];
  });
  await prof.save();
  res.json({ message: 'Professeur mis à jour', professeur: prof.toSafeObject() });
});

// ════════════════════════════════════════════════════════════════════════════
// GESTION DES PARENTS / INSCRIPTIONS
// ════════════════════════════════════════════════════════════════════════════

const getParents = asyncHandler(async (req, res) => {
  const { search = '' } = req.query;
  const filtre = { role: 'parent' };
  if (search) filtre.$or = [
    { email:       { $regex: search, $options: 'i' } },
    { prenomPere:  { $regex: search, $options: 'i' } },
    { nomPere:     { $regex: search, $options: 'i' } },
    { prenomMere:  { $regex: search, $options: 'i' } },
  ];
  const parents = await User.find(filtre).select('-motDePasse').sort({ createdAt: -1 });
  res.json({ parents });
});

const getInscriptions = asyncHandler(async (req, res) => {
  const { statut = '' } = req.query;
  const filtre = { role: 'parent' };
  if (statut === 'en_attente') {
    filtre.emailVerifie = true;
    filtre.compteValideAdmin = false;
  }
  if (statut === 'valide') {
    filtre.compteValideAdmin = true;
  }
  const inscriptions = await User.find(filtre).select('-motDePasse').sort({ createdAt: -1 });
  res.json({ inscriptions });
});

/**
 * Valide l'inscription et le dossier d'un parent ou utilisateur par l'administration.
 * 
 * Rôle :
 *   Active le champ `compteValideAdmin` à true, débloquant l'accès au login de l'application pour le parent.
 *   Transmet une notification temps réel et un email officiel informant le parent que son dossier est accepté.
 * 
 * Paramètres :
 *   - req.params.id {string} : Identifiant unique de l'utilisateur à valider.
 * 
 * Retour :
 *   - JSON avec message de succès et données de l'utilisateur validé.
 * 
 * Cas d'erreur :
 *   - HTTP 404 : Utilisateur non trouvé.
 */
const validerInscription = asyncHandler(async (req, res) => {
  const user = await User.findById(req.params.id);
  if (!user) {
    res.status(404);
    throw new Error('Utilisateur introuvable');
  }

  user.compteValideAdmin = true;
  await user.save();

  // Notification temps réel via Socket.io
  const io = req.app.get('io');
  await notifier(io, {
    destinataireId: user._id,
    titre: '✅ Inscription et dossier validés',
    message: 'Votre dossier d\'inscription a été accepté par la direction. Vous pouvez maintenant vous connecter.',
    type: 'inscription_validee',
  });

  // Envoi de l'email de confirmation au parent
  try {
    const prenomParent = user.prenomPere || user.prenom || 'Parent';
    const nomParent = user.nomPere || user.nom || '';
    await sendEmail({
      to: user.email,
      sujet: '🎉 Inscription acceptée — Mon École',
      html: `
        <div style="font-family: Arial, sans-serif; max-width: 550px; margin: auto; padding: 28px; background: #f0f7ff; border-radius: 16px; border: 1px solid #d0e2fe;">
          <h2 style="color: #1E3A8A; text-align: center;">🏫 Mon École — Dossier Validé</h2>
          <p>Bonjour <strong>${prenomParent} ${nomParent}</strong>,</p>
          <p style="font-size: 15px; color: #2d3748; line-height: 1.6;">
            Nous avons le plaisir de vous informer que vos pièces justificatives et votre dossier d'inscription ont été <strong style="color: #15803d;">acceptés par l'administration</strong>.
          </p>
          <div style="background: #ffffff; padding: 20px; border-radius: 12px; text-align: center; border: 1px solid #e2e8f0; margin: 20px 0;">
            <p style="margin: 0; color: #475569; font-weight: bold;">Vous pouvez désormais vous connecter à votre compte sur l'application Mon École.</p>
          </div>
          <p style="color: #64748b; font-size: 13px; text-align: center;">Merci pour votre confiance,<br>L'équipe administrative Mon École</p>
        </div>
      `,
    });
  } catch (emailErr) {
    console.error('⚠️ Échec d\'envoi de l\'email de validation :', emailErr.message);
  }

  res.json({ message: 'Inscription validée avec succès. Email d\'acceptation envoyé au parent.', utilisateur: user.toSafeObject() });
});

/**
 * Rejette une demande d'inscription avec un motif explicite (ex: dossier incomplet/pièces insuffisantes).
 * 
 * Rôle :
 *   Avertit le parent par email du motif exact du rejet (pièces manquantes ou invalides)
 *   afin qu'il en soit informé, puis supprime le dossier en attente.
 * 
 * Paramètres :
 *   - req.params.id {string} : Identifiant de l'utilisateur dont le dossier est rejeté.
 *   - req.body.motif {string} : Motif obligatoire expliquant le rejet.
 * 
 * Retour :
 *   - JSON avec message de confirmation du rejet.
 * 
 * Cas d'erreur :
 *   - HTTP 404 : Utilisateur non trouvé.
 *   - HTTP 400 : Motif de rejet vide ou absent.
 */
const rejeterInscription = asyncHandler(async (req, res) => {
  const user = await User.findById(req.params.id);
  if (!user) {
    res.status(404);
    throw new Error('Utilisateur introuvable');
  }

  const { motif } = req.body;
  if (!motif || !motif.trim()) {
    res.status(400);
    throw new Error('Le motif de rejet est obligatoire');
  }

  // Notification temps réel Socket.io
  const io = req.app.get('io');
  await notifier(io, {
    destinataireId: user._id,
    titre: '❌ Inscription rejetée — Pièces insuffisantes',
    message: `Votre dossier a été rejeté. Motif : ${motif}`,
    type: 'inscription_rejetee',
  });

  // Envoi de l'email détaillant le motif au parent avant la suppression du compte
  try {
    const prenomParent = user.prenomPere || user.prenom || 'Parent';
    const nomParent = user.nomPere || user.nom || '';
    await sendEmail({
      to: user.email,
      sujet: '⚠️ Inscription non retenue — Dossier incomplet ou refusé',
      html: `
        <div style="font-family: Arial, sans-serif; max-width: 550px; margin: auto; padding: 28px; background: #fff5f5; border-radius: 16px; border: 1px solid #fed7d7;">
          <h2 style="color: #9b2c2c; text-align: center;">🏫 Mon École — Décision d'Inscription</h2>
          <p>Bonjour <strong>${prenomParent} ${nomParent}</strong>,</p>
          <p style="font-size: 15px; color: #2d3748; line-height: 1.6;">
            Après examen de vos documents d'inscription, nous vous informons que votre dossier n'a pas pu être validé par la direction.
          </p>
          <div style="background: #ffffff; padding: 20px; border-radius: 12px; border-left: 4px solid #e53e3e; margin: 20px 0;">
            <p style="margin: 0 0 8px 0; color: #742a2a; font-weight: bold;">Motif du rejet / Pièces insuffisantes :</p>
            <p style="margin: 0; color: #4a5568; font-style: italic;">"${motif.trim()}"</p>
          </div>
          <p style="color: #4a5568; font-size: 14px;">
            Si vous souhaitez régulariser la situation, vous pouvez vous réinscrire en fournissant les documents requis ou contacter le secrétariat de l'école.
          </p>
          <p style="color: #718096; font-size: 13px; text-align: center; margin-top: 24px;">Cordialement,<br>L'équipe administrative Mon École</p>
        </div>
      `,
    });
  } catch (emailErr) {
    console.error('⚠️ Échec d\'envoi de l\'email de rejet :', emailErr.message);
  }

  await user.deleteOne();
  res.json({ message: 'Inscription rejetée et email de notification transmis au parent.' });
});

// ════════════════════════════════════════════════════════════════════════════
// ABSENCES PROFESSEURS
// ════════════════════════════════════════════════════════════════════════════

const getAbsencesProfesseurs = asyncHandler(async (req, res) => {
  const { statut } = req.query;
  const filtre = {};
  // Récupérer uniquement les absences liées à des professeurs
  const profs = await User.find({ role: 'professeur' }).select('_id');
  filtre.professeur = { $in: profs.map(p => p._id) };
  if (statut) filtre.statut = statut;

  const absences = await Absence.find(filtre)
    .populate('professeur', 'nom prenom matiere')
    .populate('classe', 'nom niveau')
    .sort({ date: -1 });
  res.json({ absences });
});

const validerAbsenceProfesseur = asyncHandler(async (req, res) => {
  const absence = await Absence.findById(req.params.id);
  if (!absence) { res.status(404); throw new Error('Absence introuvable'); }
  const { decision, motif } = req.body; // 'validee' | 'refusee'
  absence.statut = decision === 'valider' ? 'justifiee' : 'non_justifiee';
  absence.motifJustification = motif || '';
  await absence.save();

  const io = req.app.get('io');
  await notifier(io, {
    destinataireId: absence.professeur,
    titre: decision === 'valider' ? '✅ Absence validée' : '❌ Absence refusée',
    message: motif || `Votre demande d'absence a été ${decision === 'valider' ? 'acceptée' : 'refusée'}.`,
    type: 'absence_professeur',
  });
  res.json({ message: 'Décision enregistrée', absence });
});

// ════════════════════════════════════════════════════════════════════════════
// ALERTES & URGENCES
// ════════════════════════════════════════════════════════════════════════════

const getAlertes = asyncHandler(async (req, res) => {
  const { traitee, type, priorite, limit = 50 } = req.query;
  const filtre = {};
  if (traitee !== undefined) filtre.traitee = traitee === 'true';
  if (type)     filtre.type     = type;
  if (priorite) filtre.priorite = priorite;

  const alertes = await Alerte.find(filtre)
    .populate('emetteur', 'nom prenom role')
    .populate('eleve',    'nom prenom')
    .populate('classe',   'nom niveau')
    .sort({ createdAt: -1 })
    .limit(+limit);

  res.json({ alertes });
});

const traiterAlerte = asyncHandler(async (req, res) => {
  const alerte = await Alerte.findById(req.params.id);
  if (!alerte) { res.status(404); throw new Error('Alerte introuvable'); }
  alerte.traitee              = true;
  alerte.traitePar            = req.utilisateur._id;
  alerte.dateTraitement       = Date.now();
  alerte.commentaireTraitement = req.body.commentaire || '';
  await alerte.save();
  res.json({ message: 'Alerte marquée comme traitée', alerte });
});

// ════════════════════════════════════════════════════════════════════════════
// ANNONCES
// ════════════════════════════════════════════════════════════════════════════

const getAnnonces = asyncHandler(async (req, res) => {
  // Using notifications as announcements broadcast to all users
  const annonces = await Notification.find({ type: 'annonce' })
    .sort({ createdAt: -1 })
    .limit(50);
  res.json({ annonces });
});

const creerAnnonce = asyncHandler(async (req, res) => {
  const { titre, message, cible } = req.body; // cible: 'tous' | 'parents' | 'professeurs'
  if (!titre || !message) { res.status(400); throw new Error('titre et message sont obligatoires'); }

  // Trouver les destinataires
  const roleFiltre = cible === 'parents'     ? { role: 'parent' }
                   : cible === 'professeurs' ? { role: 'professeur' }
                   : {};
  const utilisateurs = await User.find(roleFiltre).select('_id');
  const io = req.app.get('io');

  const annonces = await Promise.all(utilisateurs.map(u =>
    Notification.create({ destinataire: u._id, titre, message, type: 'annonce' })
  ));

  // Broadcast Socket.io
  const cibleRoom = cible === 'parents'     ? 'role:parent'
                  : cible === 'professeurs' ? 'role:professeur'
                  : null;
  if (io) {
    const payload = { titre, message, type: 'annonce', createdAt: new Date() };
    if (cibleRoom) io.to(cibleRoom).emit('nouvelleNotification', payload);
    else           io.emit('nouvelleNotification', payload);
  }

  res.status(201).json({ message: `Annonce envoyée à ${annonces.length} utilisateur(s)` });
});

const supprimerAnnonce = asyncHandler(async (req, res) => {
  await Notification.deleteMany({ _id: req.params.id });
  res.json({ message: 'Annonce supprimée' });
});

// ════════════════════════════════════════════════════════════════════════════
// MODÉRATION — MESSAGERIE ANTI-FRAUDE
// ════════════════════════════════════════════════════════════════════════════

const getMessages = asyncHandler(async (req, res) => {
  const { signale, search, limit = 50 } = req.query;
  const filtre = {};
  if (signale === 'true') filtre.signale = true;
  if (search) filtre.contenu = { $regex: search, $options: 'i' };

  const messages = await Message.find(filtre)
    .populate('expediteur',   'nom prenom role')
    .populate('destinataire', 'nom prenom role')
    .populate('eleve',        'nom prenom')
    .sort({ createdAt: -1 })
    .limit(+limit);
  res.json({ messages });
});

const banirUtilisateur = asyncHandler(async (req, res) => {
  const { duree, raison } = req.body; // duree: 'temporaire' | 'definitif'
  const user = await User.findById(req.params.id);
  if (!user) { res.status(404); throw new Error('Utilisateur introuvable'); }

  user.banni      = true;
  user.raisonBan  = raison || '';
  user.typeBan    = duree  || 'temporaire';
  user.dateBan    = Date.now();
  await user.save();

  const io = req.app.get('io');
  await notifier(io, {
    destinataireId: user._id,
    titre: '🚫 Compte suspendu',
    message: `Votre compte a été suspendu. Raison : ${raison || 'Comportement contraire aux règles'}`,
    type: 'suspension',
  });

  res.json({ message: `Utilisateur banni (${duree})`, utilisateur: user.toSafeObject() });
});

// ════════════════════════════════════════════════════════════════════════════
// UTILISATEURS
// ════════════════════════════════════════════════════════════════════════════

const getUtilisateurs = asyncHandler(async (req, res) => {
  const { role, search, page = 1, limit = 30 } = req.query;
  const filtre = {};
  if (role)   filtre.role = role;
  if (search) filtre.$or = [
    { nom:    { $regex: search, $options: 'i' } },
    { prenom: { $regex: search, $options: 'i' } },
    { email:  { $regex: search, $options: 'i' } },
  ];
  const total = await User.countDocuments(filtre);
  const users = await User.find(filtre).select('-motDePasse')
    .sort({ createdAt: -1 })
    .skip((+page-1) * +limit)
    .limit(+limit);
  res.json({ utilisateurs: users, total, page: +page, pages: Math.ceil(total / +limit) });
});

// ════════════════════════════════════════════════════════════════════════════
// CRÉATION DE PROFESSEUR ET SUPPRESSION D'UTILISATEUR
// ════════════════════════════════════════════════════════════════════════════

const creerProfesseur = asyncHandler(async (req, res) => {
  const { nom, prenom, email, motDePasse, telephone, matiere, classes } = req.body;
  if (!nom || !prenom || !email || !motDePasse) {
    res.status(400); throw new Error('nom, prenom, email et motDePasse sont obligatoires');
  }
  const existe = await User.findOne({ email });
  if (existe) { res.status(400); throw new Error('Un compte avec cet email existe déjà'); }
  const prof = await User.create({
    nom, prenom, email, motDePasse,
    role: 'professeur',
    telephone: telephone || '',
    matiere: matiere || '',
    classes: classes || '',
    emailVerifie: true,
    compteValideAdmin: true,
  });
  res.status(201).json({ message: 'Professeur créé', professeur: prof.toSafeObject() });
});

const supprimerUtilisateur = asyncHandler(async (req, res) => {
  const user = await User.findById(req.params.id);
  if (!user) { res.status(404); throw new Error('Utilisateur introuvable'); }
  if (user.role === 'admin') { res.status(403); throw new Error('Impossible de supprimer un admin'); }
  await user.deleteOne();
  res.json({ message: 'Utilisateur supprimé' });
});

// ════════════════════════════════════════════════════════════════════════════
// EMPLOI DU TEMPS — ADMIN VIEW
// ════════════════════════════════════════════════════════════════════════════

const getEmploiDuTemps = asyncHandler(async (req, res) => {
  const classe = await Classe.findById(req.params.id)
    .populate('emploiDuTemps.professeur', 'nom prenom');
  if (!classe) { res.status(404); throw new Error('Classe introuvable'); }
  res.json({ emploiDuTemps: classe.emploiDuTemps || [], classe: { _id: classe._id, nom: classe.nom, niveau: classe.niveau } });
});

// ════════════════════════════════════════════════════════════════════════════
// NOUVELLES FONCTIONNALITÉS ADMIN
// ════════════════════════════════════════════════════════════════════════════

/**
 * POST /api/admin/eleves/import
 * Importation massive d'élèves à partir d'un tableau JSON/CSV.
 */
const importMassifEleves = asyncHandler(async (req, res) => {
  const { eleves } = req.body; // Array of { nom, prenom, dateNaissance, sexe, classeId, anneeScol, parentIds }

  if (!Array.isArray(eleves) || eleves.length === 0) {
    res.status(400);
    throw new Error('Un tableau "eleves" non vide est requis pour l\'importation');
  }

  const creees = [];
  const erreurs = [];

  for (const [index, e] of eleves.entries()) {
    try {
      if (!e.nom || !e.prenom || !e.classeId) {
        erreurs.push({ index, me: 'nom, prenom et classeId sont obligatoires' });
        continue;
      }

      const classe = await Classe.findById(e.classeId);
      if (!classe) {
        erreurs.push({ index, eleve: `${e.prenom} ${e.nom}`, me: 'Classe introuvable' });
        continue;
      }

      const nouveau = await Eleve.create({
        nom: e.nom,
        prenom: e.prenom,
        dateNaissance: e.dateNaissance,
        sexe: e.sexe,
        classe: e.classeId,
        niveauLibelle: classe.niveau,
        anneeScol: e.anneeScol || '2024-2025',
        parents: e.parentIds || [],
      });

      await Classe.findByIdAndUpdate(e.classeId, { $inc: { effectif: 1 } });
      creees.push(nouveau);
    } catch (err) {
      erreurs.push({ index, eleve: `${e.prenom} ${e.nom}`, me: err.message });
    }
  }

  res.status(201).json({
    message: `${creees.length} élève(s) importé(s) avec succès.`,
    succesCount: creees.length,
    erreursCount: erreurs.length,
    eleves: creees,
    erreurs,
  });
});

/**
 * DELETE /api/admin/professeurs/:id
 * Supprime un professeur et nettoie ses affectations dans les classes.
 */
const supprimerProfesseur = asyncHandler(async (req, res) => {
  const prof = await User.findOne({ _id: req.params.id, role: 'professeur' });
  if (!prof) {
    res.status(404);
    throw new Error('Professeur introuvable');
  }

  // Nettoyer l'attribution du professeur dans les matières des classes
  await Classe.updateMany(
    { 'matieres.professeur': prof._id },
    { $unset: { 'matieres.$.professeur': '' } }
  );

  // Nettoyer l'emploi du temps
  await Classe.updateMany(
    { 'emploiDuTemps.professeur': prof._id },
    { $pull: { emploiDuTemps: { professeur: prof._id } } }
  );

  await prof.deleteOne();
  res.json({ message: 'Professeur supprimé et désassigné des classes' });
});

/**
 * POST /api/admin/parents/:id/email
 * Envoie un email direct et personnalisé à un parent.
 */
const envoyerEmailParent = asyncHandler(async (req, res) => {
  const parent = await User.findOne({ _id: req.params.id, role: 'parent' });
  if (!parent) {
    res.status(404);
    throw new Error('Parent introuvable');
  }

  const { sujet, message } = req.body;
  if (!sujet || !message) {
    res.status(400);
    throw new Error('sujet et message sont obligatoires');
  }

  await sendEmail({
    to: parent.email,
    sujet: `🏫 Mon École — ${sujet}`,
    html: `
      <div style="font-family: Arial, sans-serif; padding: 24px; background: #f9fbfd; border-radius: 12px;">
        <h2 style="color: #1A3C5E;">🏫 Mon École — Message de la Direction</h2>
        <p>Bonjour <strong>${parent.prenomPere || parent.prenom || ''} ${parent.nomPere || parent.nom || ''}</strong>,</p>
        <div style="background: white; padding: 16px; border-radius: 8px; border: 1px solid #e8edf7;">
          <p style="font-size: 15px; color: #333; white-space: pre-wrap;">${message}</p>
        </div>
        <p style="color: #888; font-size: 12px; margin-top: 20px;">Ceci est un message direct transmis par l'administration.</p>
      </div>
    `,
  });

  res.json({ message: 'Email envoyé avec succès au parent.' });
});

/**
 * PUT /api/admin/alertes/:id/avertir
 * Émet un avertissement formel sur une alerte de fraude sans bannissement définitif.
 */
const avertirAlerteFraude = asyncHandler(async (req, res) => {
  const alerte = await Alerte.findById(req.params.id);
  if (!alerte) {
    res.status(404);
    throw new Error('Alerte introuvable');
  }

  const { messageAvertissement } = req.body;
  const io = req.app.get('io');

  await notifier(io, {
    destinataireId: alerte.emetteur,
    titre: '⚠️ Avertissement de Modération',
    message: messageAvertissement || 'Avertissement officiel de l\'administration concernant votre comportement ou vos échanges.',
    type: 'suspension',
  });

  alerte.traitee = true;
  alerte.traitePar = req.utilisateur._id;
  alerte.dateTraitement = Date.now();
  alerte.commentaireTraitement = `Avertissement formel envoyé : ${messageAvertissement || 'Aucun détail'}`;
  await alerte.save();

  res.json({ message: 'Avertissement formel envoyé', alerte });
});

// ── CRUD Réunions ────────────────────────────────────────────────────────────

const getReunions = asyncHandler(async (req, res) => {
  const reunions = await Reunion.find()
    .populate('classe', 'nom niveau')
    .populate('organisateur', 'nom prenom')
    .sort({ dateDebut: 1 });
  res.json({ reunions });
});

const creerReunion = asyncHandler(async (req, res) => {
  const { titre, description, dateDebut, dateFin, lieu, type, participantsCibles, classeId } = req.body;
  if (!titre || !dateDebut || !dateFin) {
    res.status(400);
    throw new Error('titre, dateDebut et dateFin sont obligatoires');
  }

  const reunion = await Reunion.create({
    titre, description, dateDebut, dateFin, lieu, type,
    participantsCibles: participantsCibles || ['tous'],
    classe: classeId || null,
    organisateur: req.utilisateur._id,
  });

  res.status(201).json({ message: 'Réunion créée', reunion });
});

const modifierReunion = asyncHandler(async (req, res) => {
  const reunion = await Reunion.findById(req.params.id);
  if (!reunion) { res.status(404); throw new Error('Réunion introuvable'); }
  const fields = ['titre','description','dateDebut','dateFin','lieu','type','participantsCibles','classeId'];
  fields.forEach(f => { if (req.body[f] !== undefined) reunion[f] = req.body[f]; });
  await reunion.save();
  res.json({ message: 'Réunion mise à jour', reunion });
});

const supprimerReunion = asyncHandler(async (req, res) => {
  const reunion = await Reunion.findById(req.params.id);
  if (!reunion) { res.status(404); throw new Error('Réunion introuvable'); }
  await reunion.deleteOne();
  res.json({ message: 'Réunion supprimée' });
});

module.exports = {
  getStats,
  getEleves, getEleve, creerEleve, modifierEleve, supprimerEleve, getDossierEleve, importMassifEleves,
  getClasses, getClasse, creerClasse, modifierClasse, supprimerClasse,
  setEmploiDuTemps, getEmploiDuTemps,
  getProfesseurs, getProfesseur, modifierProfesseur, supprimerProfesseur,
  getParents, getInscriptions, validerInscription, rejeterInscription, envoyerEmailParent,
  getAbsencesProfesseurs, validerAbsenceProfesseur,
  getAlertes, traiterAlerte, avertirAlerteFraude,
  getAnnonces, creerAnnonce, supprimerAnnonce,
  getMessages, banirUtilisateur,
  getUtilisateurs, creerProfesseur, supprimerUtilisateur,
  getReunions, creerReunion, modifierReunion, supprimerReunion,
};
