const asyncHandler = require('express-async-handler');
const path         = require('path');
const fs           = require('fs');

const User          = require('../models/User');
const Eleve         = require('../models/Eleve');
const Classe        = require('../models/Classe');
const Note          = require('../models/Note');
const Bulletin      = require('../models/Bulletin');
const Absence       = require('../models/Absence');
const Cours         = require('../models/Cours');
const Message       = require('../models/Message');
const Alerte        = require('../models/Alerte');
const Notification  = require('../models/Notification');
const AbsenceProfesseur = require('../models/AbsenceProfesseur');

const { genererBulletinPDF }        = require('../utils/generatePDF');
const { analyserMessage, getMessageAvertissement, genererDescriptionAlerte } = require('../utils/antiFraud');
const sendEmail                     = require('../utils/sendEmail');
const { generateProactiveSupportMessage } = require('../utils/aiService');

// ─── Helper : émettre une notification (DB + socket + email) ─────────────────
const envoyerNotification = async (io, { destinataireId, titre, message, type, donnees = {} }) => {
  const notif = await Notification.create({
    destinataire: destinataireId,
    titre,
    message,
    type,
    donnees,
  });

  // Push temps réel via Socket.io
  if (io) {
    io.to(`user:${destinataireId}`).emit('nouvelleNotification', {
      _id: notif._id,
      titre,
      message,
      type,
      createdAt: notif.createdAt,
    });
  }

  return notif;
};

// ════════════════════════════════════════════════════════════════════════════════
// EMPLOI DU TEMPS
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/professeur/emploi-du-temps
 * Récupère le planning hebdomadaire du professeur connecté.
 */
const getEmploiDuTemps = asyncHandler(async (req, res) => {
  const profId = req.utilisateur._id;

  // Toutes les classes où ce prof intervient
  const classes = await Classe.find({
    'matieres.professeur': profId,
    actif: true,
  }).select('nom niveau emploiDuTemps matieres');

  // On filtre l'emploi du temps pour n'afficher que ses créneaux
  const planning = [];
  classes.forEach((cl) => {
    const creneaux = (cl.emploiDuTemps || []).filter(
      (c) => c.professeur && c.professeur.toString() === profId.toString()
    );
    creneaux.forEach((c) => {
      planning.push({
        classeId:   cl._id,
        classeNom:  cl.nom,
        niveau:     cl.niveau,
        jour:       c.jour,
        heureDebut: c.heureDebut,
        heureFin:   c.heureFin,
        matiere:    c.matiere,
        salle:      c.salle,
      });
    });
  });

  // Tri par jour puis heure
  const ordreJours = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'];
  planning.sort((a, b) => {
    const di = ordreJours.indexOf(a.jour) - ordreJours.indexOf(b.jour);
    if (di !== 0) return di;
    return (a.heureDebut || '').localeCompare(b.heureDebut || '');
  });

  res.json({ planning });
});

// ════════════════════════════════════════════════════════════════════════════════
// GESTION DES COURS / RESSOURCES PÉDAGOGIQUES
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/professeur/cours
 * Liste les cours déposés par ce professeur (filtrables par classe/matière).
 */
const getCours = asyncHandler(async (req, res) => {
  const { classeId, matiere, type, trimestre } = req.query;
  const filtre = { professeur: req.utilisateur._id };

  if (classeId)  filtre.classe   = classeId;
  if (matiere)   filtre.matiere  = matiere;
  if (type)      filtre.type     = type;
  if (trimestre) filtre.trimestre = Number(trimestre);

  const cours = await Cours.find(filtre)
    .populate('classe', 'nom niveau')
    .sort({ createdAt: -1 });

  res.json({ cours });
});

/**
 * POST /api/professeur/cours
 * Dépose un nouveau fichier pédagogique (multer gère l'upload avant ce handler).
 */
const ajouterCours = asyncHandler(async (req, res) => {
  const { titre, description, classeId, matiere, type, trimestre, youtubeUrl, quiz } = req.body;

  if (!titre || !classeId || !matiere) {
    res.status(400);
    throw new Error('Titre, classeId et matière sont obligatoires');
  }

  // Vérifier que la classe existe
  const classe = await Classe.findById(classeId);
  if (!classe) {
    res.status(404);
    throw new Error("Classe introuvable");
  }

  const donneesFichier = req.file
    ? {
        nom:          req.file.originalname,
        nomStocke:    req.file.filename,
        chemin:       `/uploads/cours/${req.file.filename}`,
        taille:       req.file.size,
        typeMime:     req.file.mimetype,
        formatExport: path.extname(req.file.originalname).replace('.', '').toLowerCase(),
      }
    : undefined;

  // Parse quiz JSON string if sent via multipart/form-data
  let parsedQuiz = [];
  if (quiz) {
    try { parsedQuiz = typeof quiz === 'string' ? JSON.parse(quiz) : quiz; }
    catch (_) { parsedQuiz = []; }
  }

  const cours = await Cours.create({
    titre,
    description,
    professeur:  req.utilisateur._id,
    classe:      classeId,
    matiere,
    type:        type || 'cours',
    trimestre:   trimestre ? Number(trimestre) : undefined,
    fichier:     donneesFichier,
    youtubeUrl:  youtubeUrl || undefined,
    quiz:        parsedQuiz,
  });

  // Notifier les parents des élèves de cette classe
  const eleves = await Eleve.find({ classe: classeId }).populate('parents');
  const io = req.app.get('io');
  for (const eleve of eleves) {
    for (const parent of eleve.parents || []) {
      await envoyerNotification(io, {
        destinataireId: parent._id,
        titre:          `📚 Nouveau ${type || 'cours'} disponible`,
        message:        `${req.utilisateur.prenom} ${req.utilisateur.nom} a déposé : ${titre} (${matiere} — ${classe.nom})`,
        type:           'nouveau_cours',
        donnees:        { eleveId: eleve._id, coursId: cours._id },
      });
    }
  }

  res.status(201).json({ message: 'Cours ajouté avec succès', cours });
});

/**
 * PUT /api/professeur/cours/:id
 * Modifie un cours existant (titre, description, YouTube, quiz, fichier).
 */
const modifierCours = asyncHandler(async (req, res) => {
  const cours = await Cours.findOne({ _id: req.params.id, professeur: req.utilisateur._id });
  if (!cours) { res.status(404); throw new Error('Cours introuvable ou non autorisé'); }

  const { titre, description, matiere, type, trimestre, youtubeUrl, quiz, publie } = req.body;

  if (titre)       cours.titre       = titre;
  if (description !== undefined) cours.description = description;
  if (matiere)     cours.matiere     = matiere;
  if (type)        cours.type        = type;
  if (trimestre !== undefined) cours.trimestre = trimestre ? Number(trimestre) : undefined;
  if (youtubeUrl !== undefined) cours.youtubeUrl = youtubeUrl || undefined;
  if (publie !== undefined) cours.publie = publie === 'true' || publie === true;

  if (quiz !== undefined) {
    try { cours.quiz = typeof quiz === 'string' ? JSON.parse(quiz) : quiz; }
    catch (_) { cours.quiz = []; }
  }

  if (req.file) {
    // Supprimer l'ancien fichier
    if (cours.fichier?.nomStocke) {
      const oldPath = path.join(__dirname, '..', 'uploads', 'cours', cours.fichier.nomStocke);
      if (fs.existsSync(oldPath)) fs.unlinkSync(oldPath);
    }
    cours.fichier = {
      nom:          req.file.originalname,
      nomStocke:    req.file.filename,
      chemin:       `/uploads/cours/${req.file.filename}`,
      taille:       req.file.size,
      typeMime:     req.file.mimetype,
      formatExport: path.extname(req.file.originalname).replace('.', '').toLowerCase(),
    };
  }

  await cours.save();
  res.json({ message: 'Cours modifié avec succès', cours });
});

/**
 * DELETE /api/professeur/cours/:id
 * Supprime un cours (et son fichier physique si existant).
 */
const supprimerCours = asyncHandler(async (req, res) => {
  const cours = await Cours.findOne({ _id: req.params.id, professeur: req.utilisateur._id });

  if (!cours) {
    res.status(404);
    throw new Error('Cours introuvable ou non autorisé');
  }

  // Suppression du fichier physique
  if (cours.fichier?.nomStocke) {
    const cheminPhysique = path.join(__dirname, '..', 'uploads', 'cours', cours.fichier.nomStocke);
    if (fs.existsSync(cheminPhysique)) fs.unlinkSync(cheminPhysique);
  }

  await cours.deleteOne();
  res.json({ message: 'Cours supprimé avec succès' });
});

// ════════════════════════════════════════════════════════════════════════════════
// ÉLÈVES
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/professeur/eleves
 * Retourne la liste des élèves des classes du professeur.
 */
const getEleves = asyncHandler(async (req, res) => {
  const { classeId } = req.query;

  // Classes du professeur
  const filtreClasse = { 'matieres.professeur': req.utilisateur._id, actif: true };
  if (classeId) filtreClasse._id = classeId;
  const classes = await Classe.find(filtreClasse).select('_id nom niveau matieres');

  const classeIds = classes.map((c) => c._id);
  const eleves    = await Eleve.find({ classe: { $in: classeIds }, actif: true })
    .populate('classe', 'nom niveau')
    .sort({ nom: 1, prenom: 1 });

  res.json({ eleves });
});

// ════════════════════════════════════════════════════════════════════════════════
// MATIÈRES DU PROFESSEUR PAR CLASSE
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/professeur/mes-classes
 * Retourne les classes avec leurs matières assignées à ce professeur,
 * accompagnées des élèves et du bilan de saisie des notes par trimestre.
 */
const getMesClasses = asyncHandler(async (req, res) => {
  const { trimestre } = req.query;
  const profId = req.utilisateur._id;

  let classes = await Classe.find({
    'matieres.professeur': profId,
    actif: true,
  }).select('nom niveau matieres');

  // Fallback si le prof n'a pas encore d'assignation explicite dans matieres
  if (classes.length === 0) {
    classes = await Classe.find({ actif: true }).select('nom niveau matieres');
  }

  const result = [];

  for (const cl of classes) {
    // Matières enseignées par CE professeur dans cette classe
    const matieresDuProf = cl.matieres
      .filter(m => m.professeur && m.professeur.toString() === profId.toString())
      .map(m => m.nom);

    // Élèves de la classe
    const eleves = await Eleve.find({ classe: cl._id, actif: true })
      .select('nom prenom _id')
      .sort({ nom: 1, prenom: 1 });

    // Si trimestre fourni, compter les notes saisies par ce prof
    let nbNotesSaisies = 0;
    let nbNotesAttendues = 0;

    if (trimestre) {
      for (const mat of matieresDuProf) {
        nbNotesAttendues += eleves.length;
        const countNotes = await Note.countDocuments({
          classe:    cl._id,
          matiere:   mat,
          professeur: profId,
          trimestre: Number(trimestre),
        });
        nbNotesSaisies += Math.min(countNotes, eleves.length);
      }
    }

    result.push({
      classeId:       cl._id,
      classeNom:      cl.nom,
      niveau:         cl.niveau,
      matieres:       matieresDuProf,
      eleves,
      nbNotesSaisies,
      nbNotesAttendues,
      progression:    nbNotesAttendues > 0 ? nbNotesSaisies / nbNotesAttendues : 0,
    });
  }

  res.json({ classes: result });
});

// ════════════════════════════════════════════════════════════════════════════════
// CARNET DE NOTES
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/professeur/notes
 * Notes d'une classe/matière/trimestre données.
 */
const getNotes = asyncHandler(async (req, res) => {
  const { classeId, matiere, trimestre, eleveId } = req.query;
  const filtre = { professeur: req.utilisateur._id };

  if (classeId)  filtre.classe   = classeId;
  if (matiere)   filtre.matiere  = matiere;
  if (trimestre) filtre.trimestre = Number(trimestre);
  if (eleveId)   filtre.eleve    = eleveId;

  const notes = await Note.find(filtre)
    .populate('eleve', 'nom prenom')
    .populate('classe', 'nom')
    .sort({ dateEvaluation: -1 });

  res.json({ notes });
});

// Helper : Déclencher le chatbot conseiller proactif si nécessaire
const detecterEtDeclencherConseillerAI = async (io, note) => {
  try {
    const { valeur, noteMax, remarque, matiere, eleve: eleveId } = note;
    const estNoteFaible = valeur < 10;
    const aRemarqueComportement = remarque && (
      remarque.toLowerCase().includes('comportement') || 
      remarque.toLowerCase().includes('bavardage') || 
      remarque.toLowerCase().includes('absent') || 
      remarque.toLowerCase().includes('discipline') || 
      remarque.toLowerCase().includes('travail non fait') || 
      remarque.toLowerCase().includes('insubordination')
    );

    if (estNoteFaible || aRemarqueComportement) {
      const eleve = await Eleve.findById(eleveId).populate('parents');
      if (!eleve || !eleve.parents) return;

      for (const parent of eleve.parents) {
        const parentNomComplet = `${parent.prenomPere || parent.prenom || ''} ${parent.nomPere || parent.nom || ''}`;
        
        // Exécuter l'appel IA en arrière-plan
        (async () => {
          try {
            const aiMessage = await generateProactiveSupportMessage(
              parentNomComplet,
              eleve.prenom,
              matiere,
              valeur,
              noteMax || 20,
              remarque
            );

            const aiMsg = await Message.create({
              expediteur:   '660000000000000000000001', // AI Assistant ID
              destinataire: parent._id,
              eleve:        eleve._id,
              contenu:      aiMessage,
              signale:      false,
            });

            // Émission Socket temps réel
            if (io) {
              io.to(`user:${parent._id}`).emit('nouveauMessage', {
                _id:           aiMsg._id,
                expediteurId:  '660000000000000000000001',
                expediteurNom: `Assistant AI`,
                contenu:       aiMessage,
                eleveId:       eleve._id,
                date:          aiMsg.createdAt,
              });
            }

            // Notification
            await Notification.create({
              destinataire: parent._id,
              titre:        `🤖 Soutien Scolaire AI`,
              message:      `L'Assistant AI vous propose des conseils de soutien pour ${eleve.prenom}.`,
              type:         'soutien_scolaire_ai',
              donnees:      { messageId: aiMsg._id, eleveId: eleve._id },
            });
          } catch (err) {
            console.error('❌ Erreur lors de la génération de conseil proactif AI:', err);
          }
        })();
      }
    }
  } catch (err) {
    console.error('❌ Erreur globale conseiller AI:', err);
  }
};

/**
 * POST /api/professeur/notes
 * Ajoute une note (écrite, orale, participation...).
 */
const ajouterNote = asyncHandler(async (req, res) => {
  const { eleveId, classeId, matiere, trimestre, type, valeur, noteMax, coefficient, remarque, dateEvaluation, seance } = req.body;

  if (!eleveId || !classeId || !matiere || !trimestre || !type || valeur === undefined) {
    res.status(400);
    throw new Error('Champs obligatoires manquants');
  }
  if (valeur < 0 || valeur > (noteMax || 20)) {
    res.status(400);
    throw new Error(`La note doit être entre 0 et ${noteMax || 20}`);
  }

  // Règle 3 : vérifier que la matière est officiellement assignée à ce professeur dans cette classe
  const classeVerif = await Classe.findById(classeId).select('matieres');
  if (!classeVerif) {
    res.status(404);
    throw new Error('Classe introuvable');
  }
  const profIdStr = req.utilisateur._id.toString();
  const matiereAutorisee = (classeVerif.matieres || []).some(
    (m) => m.nom === matiere && m.professeur && m.professeur.toString() === profIdStr
  );
  if (!matiereAutorisee) {
    res.status(403);
    throw new Error(
      `Vous n\'\u00eates pas assigné à la matière « ${matiere} » dans cette classe. ` +
      'Seul un professeur officiellement affecté peut saisir des notes pour cette matière.'
    );
  }

  const note = await Note.create({
    eleve:          eleveId,
    professeur:     req.utilisateur._id,
    classe:         classeId,
    matiere,
    trimestre:      Number(trimestre),
    type,
    valeur:         Number(valeur),
    noteMax:        noteMax ? Number(noteMax) : 20,
    coefficient:    coefficient ? Number(coefficient) : 1,
    remarque,
    dateEvaluation: dateEvaluation || Date.now(),
    seance,
  });

  // Notifier les parents de l'élève
  const eleve = await Eleve.findById(eleveId).populate('parents');
  const io    = req.app.get('io');
  if (eleve) {
    for (const parent of eleve.parents || []) {
      await envoyerNotification(io, {
        destinataireId: parent._id,
        titre:          `📊 Nouvelle note — ${matiere}`,
        message:        `${eleve.prenom} a reçu ${valeur}/${noteMax || 20} en ${matiere} (${type}). ${remarque ? 'Remarque : ' + remarque : ''}`,
        type:           'nouvelle_note',
        donnees:        { eleveId: eleve._id, noteId: note._id },
      });
    }
    
    // Déclencher le chatbot proactif
    await detecterEtDeclencherConseillerAI(io, note);
  }

  await note.populate(['eleve', 'classe']);
  res.status(201).json({ message: 'Note ajoutée', note });
});

/**
 * PUT /api/professeur/notes/:id
 * Modifie une note existante.
 */
const modifierNote = asyncHandler(async (req, res) => {
  const note = await Note.findOne({ _id: req.params.id, professeur: req.utilisateur._id });
  if (!note) {
    res.status(404);
    throw new Error('Note introuvable ou non autorisée');
  }

  // Règle 2 : rejet serveur si la note est déjà validée / verrouillée
  if (note.valide) {
    res.status(409);
    throw new Error(
      'Cette note a été validée et verrouillée. Toute modification est interdite. ' +
      `Validée le ${note.dateValidation ? note.dateValidation.toLocaleDateString('fr-FR') : '—'}.`
    );
  }

  const { valeur, noteMax, coefficient, remarque, type, dateEvaluation } = req.body;

  if (valeur !== undefined) note.valeur = Number(valeur);
  if (noteMax !== undefined) note.noteMax = Number(noteMax);
  if (coefficient !== undefined) note.coefficient = Number(coefficient);
  if (remarque !== undefined) note.remarque = remarque;
  if (type !== undefined) note.type = type;
  if (dateEvaluation !== undefined) note.dateEvaluation = dateEvaluation;

  await note.save();
  const io = req.app.get('io');
  await detecterEtDeclencherConseillerAI(io, note);
  res.json({ message: 'Note mise à jour', note });
});

// ════════════════════════════════════════════════════════════════════════════════
// VALIDATION / VERROUILLAGE DES NOTES
// ════════════════════════════════════════════════════════════════════════════════

/**
 * POST /api/professeur/notes/valider
 * Verrouille définitivement un lot de notes saisies par ce professeur.
 *
 * Corps de requête — fournir l'un OU l'autre :
 *   a) noteIds   : string[]  — IDs de notes précises à verrouiller
 *   b) classeId + matiere + trimestre — verrouille toutes les notes du prof pour ce trio
 *
 * Idempotent : une note déjà validée est silencieusement ignorée (modifiedCount = 0).
 */
const validerNotes = asyncHandler(async (req, res) => {
  const profId = req.utilisateur._id;
  const { noteIds, classeId, matiere, trimestre } = req.body;

  if (!noteIds?.length && !(classeId && matiere && trimestre)) {
    res.status(400);
    throw new Error(
      'Fournissez soit noteIds (tableau d\'IDs), soit classeId + matiere + trimestre.'
    );
  }

  // Filtre ciblé : uniquement les notes non encore validées de CE professeur
  const filtre = { professeur: profId, valide: false };

  if (noteIds?.length) {
    filtre._id = { $in: noteIds };
  } else {
    filtre.classe    = classeId;
    filtre.matiere   = matiere;
    filtre.trimestre = Number(trimestre);
  }

  // Mise à jour atomique MongoDB — verrouillage en une seule opération
  const maintenant = new Date();
  const result = await Note.updateMany(filtre, {
    $set: {
      valide:         true,
      dateValidation: maintenant,
      valideePar:     profId,
    },
  });

  res.json({
    message:        `${result.modifiedCount} note(s) validée(s) et verrouillées avec succès.`,
    modifiedCount:  result.modifiedCount,
    dateValidation: maintenant,
  });
});

// ════════════════════════════════════════════════════════════════════════════════
// BULLETINS
// ════════════════════════════════════════════════════════════════════════════════

/**
 * POST /api/professeur/bulletins/generer
 * Calcule et génère les bulletins trimestriels d'une classe.
 */
const getDomaineMatiere = (matiere) => {
  const m = matiere.toLowerCase();
  
  // Langue Arabe
  if (m.includes('arabe') || m.includes('lecture') || m.includes('grammaire') || m.includes('production') || 
      m.includes('dictée') || m.includes('elocution') || m.includes('élocution') || m.includes('écriture') || 
      m.includes('conjugaison') || m.includes('orthographe') || m.includes('قراءة') || m.includes('قواعد') || 
      m.includes('إملاء') || m.includes('إنتاج') || m.includes('عربية')) {
    return 'Langue Arabe';
  }
  
  // Langues Étrangères
  if (m.includes('français') || m.includes('francais') || m.includes('anglais') || m.includes('english') || 
      m.includes('فرنسية') || m.includes('انجليزية') || m.includes('langue étrangère')) {
    return 'Langues Étrangères';
  }
  
  // Sciences et Technologies
  if (m.includes('math') || m.includes('éveil') || m.includes('eveil') || m.includes('science') || 
      m.includes('géographie') || m.includes('geographie') || m.includes('histoire') || 
      m.includes('رياضيات') || m.includes('إيقاظ') || m.includes('علوم') || m.includes('جغرافيا') || m.includes('تاريخ')) {
    return 'Sciences et Technologies';
  }
  
  // Social, Socialisation et Arts
  return 'Social, Socialisation et Arts';
};

const genererBulletin = asyncHandler(async (req, res) => {
  const { classeId, trimestre, anneeScol } = req.body;

  if (!classeId || !trimestre) {
    res.status(400);
    throw new Error('classeId et trimestre sont obligatoires');
  }

  const classe   = await Classe.findById(classeId);
  const eleves   = await Eleve.find({ classe: classeId, actif: true }).populate('parents');
  const annee    = anneeScol || '2024-2025';

  const bulletinsGeneres = [];

  for (const eleve of eleves) {
    const notes = await Note.find({ eleve: eleve._id, trimestre: Number(trimestre), anneeScol: annee });

    const matiereMap = {};
    notes.forEach((n) => {
      if (!matiereMap[n.matiere]) {
        matiereMap[n.matiere] = { examens: [], controles: [], coef: n.coefficient };
      }
      if (n.type === 'examen') {
        matiereMap[n.matiere].examens.push(n);
      } else {
        matiereMap[n.matiere].controles.push(n);
      }
    });

    const calculateAverage = (arr) => {
      if (!arr.length) return null;
      const sommePondee = arr.reduce((s, n) => s + (n.valeur / n.noteMax) * 20 * n.coefficient, 0);
      const sommeCoef   = arr.reduce((s, n) => s + n.coefficient, 0);
      return sommeCoef > 0 ? parseFloat((sommePondee / sommeCoef).toFixed(2)) : null;
    };

    const resultatsParMatiere = [];
    const domainMap = {
      'Langue Arabe': [],
      'Langues Étrangères': [],
      'Sciences et Technologies': [],
      'Social, Socialisation et Arts': []
    };

    for (const [matiere, data] of Object.entries(matiereMap)) {
      const allNotes = [...data.examens, ...data.controles];
      const moyControle = calculateAverage(data.controles);
      const moyExamen   = calculateAverage(data.examens);

      // Formule MT exacte : Σ (note × coefficient) / Σ coefficients sur l'ensemble des évaluations
      const moyFinale = calculateAverage(allNotes);

      const noteAvecRemarque = allNotes
        .filter((n) => n.remarque)
        .sort((a, b) => new Date(b.dateEvaluation) - new Date(a.dateEvaluation))[0];

      const prof = await User.findOne({ _id: req.utilisateur._id }).select('nom prenom');

      resultatsParMatiere.push({
        matiere,
        moyenneEcrite:      moyExamen,
        moyenneOrale:       moyControle,
        moyenneFinale:      moyFinale,
        coefficient:        data.coef || 1,
        remarqueProfesseur: noteAvecRemarque?.remarque || '',
        professeur:         `${prof?.prenom || ''} ${prof?.nom || ''}`,
      });

      if (moyFinale !== null) {
        const domain = getDomaineMatiere(matiere);
        domainMap[domain].push(moyFinale);
      }
    }

    const domainAverages = {};
    for (const [domain, list] of Object.entries(domainMap)) {
      if (list.length > 0) {
        const sum = list.reduce((a, b) => a + b, 0);
        domainAverages[domain] = sum / list.length;
      }
    }

    const level = classe.niveau || '3AP';
    const isLowerGrade = (level === '1AP' || level === '2AP');
    const domainCoefs = {
      'Langue Arabe': 3,
      'Langues Étrangères': isLowerGrade ? 0 : 3,
      'Sciences et Technologies': 3,
      'Social, Socialisation et Arts': isLowerGrade ? 1 : 2
    };

    let totalScore = 0;
    let sumCoefficients = 0;

    for (const [domain, avg] of Object.entries(domainAverages)) {
      const coef = domainCoefs[domain];
      if (coef > 0) {
        totalScore += avg * coef;
        sumCoefficients += coef;
      }
    }

    const moyenneGenerale = sumCoefficients > 0
      ? parseFloat((totalScore / sumCoefficients).toFixed(2))
      : null;

    // Évaluation adaptée pour 1ère et 2ème année primaire (descriptif, pas numérique)
    let appreciationDescriptive = null;
    if (isLowerGrade && moyenneGenerale !== null) {
      appreciationDescriptive = moyenneGenerale >= 14 ? 'Acquis' : moyenneGenerale >= 10 ? 'En cours d\'acquisition' : 'Non acquis';
    }

    const mentionGeneral = isLowerGrade ? (appreciationDescriptive || 'En évaluation') :
      moyenneGenerale >= 16 ? 'Très bien' :
      moyenneGenerale >= 14 ? 'Bien' :
      moyenneGenerale >= 12 ? 'Assez bien' :
      moyenneGenerale >= 10 ? 'Passable' : 'Insuffisant';

    // Calcul de la Moyenne Annuelle (MA) et Décision de passage si T1, T2, T3 disponibles
    let moyenneAnnuelle = null;
    let decisionConseilAuto = null;

    if (Number(trimestre) === 3) {
      const bulletinsAnterieurs = await Bulletin.find({ eleve: eleve._id, anneeScol: annee, trimestre: { $in: [1, 2] } });
      const t1 = bulletinsAnterieurs.find(b => b.trimestre === 1)?.moyenneGenerale;
      const t2 = bulletinsAnterieurs.find(b => b.trimestre === 2)?.moyenneGenerale;

      if (t1 != null && t2 != null && moyenneGenerale != null) {
        moyenneAnnuelle = parseFloat(((t1 + t2 + moyenneGenerale) / 3).toFixed(2));
        decisionConseilAuto = moyenneAnnuelle >= 10 ? 'Passage automatique (MA ≥ 10)' : 'Soumis au conseil des maîtres (MA < 10)';
      }
    }

    const absences = await Absence.find({ eleve: eleve._id });
    const nbAbsences    = absences.length;
    const nbJustifiees  = absences.filter((a) => a.statut === 'justifiee').length;

    // Création ou mise à jour du bulletin
    const bulletin = await Bulletin.findOneAndUpdate(
      { eleve: eleve._id, trimestre: Number(trimestre), anneeScol: annee },
      {
        eleve: eleve._id,
        classe: classeId,
        trimestre: Number(trimestre),
        anneeScol: annee,
        resultatsParMatiere,
        moyenneGenerale,
        moyenneAnnuelle,
        appreciationDescriptive,
        mentionGeneral,
        decisionConseil: decisionConseilAuto,
        nombreAbsences: nbAbsences,
        absencesJustifiees: nbJustifiees,
        effectifClasse: eleves.length,
        genereParAdmin: req.utilisateur._id,
        dateGeneration: Date.now(),
      },
      { upsert: true, new: true }
    );

    // Génération PDF
    const bulletinPeuple = await Bulletin.findById(bulletin._id)
      .populate({ path: 'eleve', select: 'nom prenom niveauLibelle' })
      .populate({ path: 'classe', select: 'nom niveau' });

    const cheminPDF = await genererBulletinPDF(bulletinPeuple);
    bulletin.cheminPDF = cheminPDF;
    await bulletin.save();

    bulletinsGeneres.push(bulletin);
  }

  res.status(201).json({
    message:  `${bulletinsGeneres.length} bulletin(s) généré(s) pour le trimestre ${trimestre}`,
    bulletins: bulletinsGeneres,
  });
});

// ════════════════════════════════════════════════════════════════════════════════
// ABSENCES
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/professeur/absences
 * Historique des absences (par classe ou par élève).
 */
const getAbsences = asyncHandler(async (req, res) => {
  const { classeId, eleveId, date } = req.query;
  const filtre = { professeur: req.utilisateur._id };

  if (classeId) filtre.classe = classeId;
  if (eleveId)  filtre.eleve  = eleveId;
  if (date)     filtre.date   = { $gte: new Date(date), $lt: new Date(new Date(date).getTime() + 86400000) };

  const absences = await Absence.find(filtre)
    .populate('eleve', 'nom prenom')
    .populate('classe', 'nom')
    .sort({ date: -1 });

  res.json({ absences });
});

/**
 * POST /api/professeur/absences
 * Pointe une absence ou un retard pour un ou plusieurs élèves.
 */
const pointerAbsence = asyncHandler(async (req, res) => {
  const { eleveIds, classeId, date, heureDebut, heureFin, matiere, type, remarque } = req.body;

  if (!eleveIds?.length || !classeId) {
    res.status(400);
    throw new Error('eleveIds (tableau) et classeId sont obligatoires');
  }

  const io = req.app.get('io');
  const absencesCreees = [];

  for (const eleveId of eleveIds) {
    const absence = await Absence.create({
      eleve:      eleveId,
      professeur: req.utilisateur._id,
      classe:     classeId,
      date:       date ? new Date(date) : Date.now(),
      heureDebut,
      heureFin,
      matiere,
      type:       type || 'absence',
      remarque,
    });
    absencesCreees.push(absence);

    // Notifier les parents
    const eleve = await Eleve.findById(eleveId).populate('parents');
    if (eleve) {
      for (const parent of eleve.parents || []) {
        await envoyerNotification(io, {
          destinataireId: parent._id,
          titre:          `⏰ ${type === 'retard' ? 'Retard' : 'Absence'} signalé`,
          message:        `${eleve.prenom} ${eleve.nom} a été ${type === 'retard' ? 'en retard' : 'absent(e)'} le ${new Date(date || Date.now()).toLocaleDateString('fr-FR')} — ${matiere || ''}`,
          type:           'absence',
          donnees:        { eleveId: eleve._id, absenceId: absence._id },
        });
      }
    }
  }

  res.status(201).json({ message: `${absencesCreees.length} absence(s) pointée(s)`, absences: absencesCreees });
});

/**
 * PUT /api/professeur/absences/:id/justifier
 * Met à jour le statut de justification d'une absence.
 */
const justifierAbsence = asyncHandler(async (req, res) => {
  const absence = await Absence.findOne({ _id: req.params.id, professeur: req.utilisateur._id });
  if (!absence) {
    res.status(404);
    throw new Error('Absence introuvable');
  }

  absence.statut             = req.body.statut || 'justifiee';
  absence.motifJustification = req.body.motif || '';
  absence.appelParentEffectue = req.body.appelEffectue ?? absence.appelParentEffectue;
  await absence.save();

  res.json({ message: 'Absence mise à jour', absence });
});

// ════════════════════════════════════════════════════════════════════════════════
// ALERTES & URGENCES
// ════════════════════════════════════════════════════════════════════════════════

/**
 * POST /api/professeur/alertes
 * Déclenche une alerte urgence vers la direction / l'infirmerie.
 */
const envoyerAlerte = asyncHandler(async (req, res) => {
  const { eleveId, classeId, type, titre, description, priorite } = req.body;

  if (!type || !titre || !description) {
    res.status(400);
    throw new Error('type, titre et description sont obligatoires');
  }

  const alerte = await Alerte.create({
    emetteur:      req.utilisateur._id,
    eleve:         eleveId,
    classe:        classeId,
    type,
    titre,
    description,
    priorite:      priorite || 'haute',
    destinataires: type === 'eleve_malade' ? ['admin', 'direction', 'infirmerie'] : ['admin', 'direction'],
  });

  // Diffusion Socket.io en temps réel aux admins
  const io = req.app.get('io');
  if (io) {
    io.to('role:admin').emit('alerteUrgence', {
      alerteId:    alerte._id,
      type,
      titre,
      description,
      priorite:    alerte.priorite,
      emetteur:    `${req.utilisateur.prenom} ${req.utilisateur.nom}`,
      date:        alerte.createdAt,
    });
  }

  // Notification DB pour les admins
  const admins = await User.find({ role: 'admin' }).select('_id email nom prenom');
  for (const admin of admins) {
    await envoyerNotification(io, {
      destinataireId: admin._id,
      titre:          `🚨 URGENCE — ${titre}`,
      message:        description.substring(0, 200),
      type:           'alerte_urgence',
      donnees:        { alerteId: alerte._id, eleveId },
    });

    // Email aussi
    await sendEmail({
      to:      admin.email,
      subject: `🚨 URGENCE Mon École — ${titre}`,
      html:    `<h2>Alerte urgence</h2><p><strong>Type :</strong> ${type}</p><p>${description}</p><p><strong>Émis par :</strong> ${req.utilisateur.prenom} ${req.utilisateur.nom}</p>`,
    });
  }

  res.status(201).json({ message: 'Alerte envoyée', alerte });
});

// ════════════════════════════════════════════════════════════════════════════════
// MESSAGERIE SÉCURISÉE
// ════════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/professeur/messages
 * Liste les conversations du professeur (par parent).
 */
const getMessages = asyncHandler(async (req, res) => {
  const { avecUserId, eleveId } = req.query;
  const profId = req.utilisateur._id;

  const filtre = {
    $or: [{ expediteur: profId }, { destinataire: profId }],
    supprimePar: { $ne: profId },
  };
  if (avecUserId) {
    filtre.$or = [
      { expediteur: profId, destinataire: avecUserId },
      { expediteur: avecUserId, destinataire: profId },
    ];
  }
  if (eleveId) filtre.eleve = eleveId;

  const messages = await Message.find(filtre)
    .populate('expediteur', 'nom prenom role photoProfil')
    .populate('destinataire', 'nom prenom role photoProfil')
    .populate('eleve', 'nom prenom')
    .sort({ createdAt: 1 });

  // Marquer comme lus les messages reçus
  await Message.updateMany(
    { destinataire: profId, lu: false, ...(avecUserId ? { expediteur: avecUserId } : {}) },
    { lu: true, dateLecture: Date.now() }
  );

  res.json({ messages });
});

/**
 * POST /api/professeur/messages
 * Envoie un message à un parent (avec analyse anti-fraude).
 */
const envoyerMessage = asyncHandler(async (req, res) => {
  const { destinataireId, eleveId, contenu } = req.body;

  if (!destinataireId || !contenu) {
    res.status(400);
    throw new Error('destinataireId et contenu sont obligatoires');
  }

  // Vérifier que le destinataire est un parent
  const destinataire = await User.findById(destinataireId);
  if (!destinataire || destinataire.role !== 'parent') {
    res.status(403);
    throw new Error('Le destinataire doit être un parent');
  }

  // ── Analyse anti-fraude ───────────────────────────────────────────────────
  const analyse = analyserMessage(contenu);
  let messageAvertissement = null;

  const message = await Message.create({
    expediteur:        req.utilisateur._id,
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

    // Créer une alerte fraude
    const description = genererDescriptionAlerte({
      expediteurNom:    `${req.utilisateur.prenom} ${req.utilisateur.nom}`,
      destinataireNom:  `${destinataire.prenom} ${destinataire.nom}`,
      contenu,
      motsClesDetectes: analyse.motsClesDetectes,
    });

    const alerte = await Alerte.create({
      emetteur:      req.utilisateur._id,
      type:          'fraude_suspectee',
      titre:         'Suspicion de corruption dans la messagerie',
      description,
      priorite:      'critique',
      destinataires: ['admin'],
      preuve:        contenu,
    });

    // Notifier les admins en temps réel
    const io = req.app.get('io');
    if (io) {
      io.to('role:admin').emit('suspicionFraude', {
        alerteId: alerte._id,
        description: description.substring(0, 300),
      });
    }
  }

  // Notifier le destinataire
  const io = req.app.get('io');
  if (io) {
    io.to(`user:${destinataireId}`).emit('nouveauMessage', {
      _id:          message._id,
      expediteurId: req.utilisateur._id,
      expediteurNom: `${req.utilisateur.prenom} ${req.utilisateur.nom}`,
      contenu,
      date:         message.createdAt,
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

/**
 * POST /api/professeur/mon-absence
 * Permet au professeur de déclarer sa propre absence avec justificatif optionnel.
 */
const declarerAbsenceProfesseur = asyncHandler(async (req, res) => {
  const { dateDebut, dateFin, motif } = req.body;

  if (!dateDebut || !dateFin || !motif) {
    res.status(400);
    throw new Error('dateDebut, dateFin et motif sont obligatoires');
  }

  const justificatifPath = req.file ? `/uploads/cours/${req.file.filename}` : undefined;

  const absence = await AbsenceProfesseur.create({
    professeur: req.utilisateur._id,
    dateDebut: new Date(dateDebut),
    dateFin: new Date(dateFin),
    motif,
    justificatif: justificatifPath,
    statut: 'en_attente',
  });

  // Notifier la direction / les admins
  const io = req.app.get('io');
  const admins = await User.find({ role: 'admin' }).select('_id email');
  for (const admin of admins) {
    await envoyerNotification(io, {
      destinataireId: admin._id,
      titre: '📋 Déclaration d\'absence enseignant',
      message: `${req.utilisateur.prenom} ${req.utilisateur.nom} a déclaré une absence du ${new Date(dateDebut).toLocaleDateString('fr-FR')} au ${new Date(dateFin).toLocaleDateString('fr-FR')}. Motif : ${motif}`,
      type: 'absence_professeur',
      donnees: { absenceId: absence._id },
    });
  }

  res.status(201).json({ message: 'Absence déclarée avec succès. En attente de validation par la direction.', absence });
});

/**
 * POST /api/professeur/signalement-directeur
 * Notification auto au directeur pour les 4 cas : absent, examen manqué, devoirs non faits, mauvais comportement.
 */
const signalementDirecteur = asyncHandler(async (req, res) => {
  const { eleveId, classeId, cas, description } = req.body; // cas: 'absent' | 'examen_manque' | 'devoir_non_fait' | 'comportement'

  if (!eleveId || !cas || !description) {
    res.status(400);
    throw new Error('eleveId, cas et description sont obligatoires');
  }

  const eleve = await Eleve.findById(eleveId).populate('classe', 'nom');
  if (!eleve) {
    res.status(404);
    throw new Error('Élève introuvable');
  }

  const casTitres = {
    absent: 'élève absent(e)',
    examen_manque: 'Examen manqué',
    devoir_non_fait: 'Devoirs non faits de façon répétée',
    comportement: 'Incident de comportement / discipline',
  };

  const titreAlerte = `📢 Signalement Direction : ${casTitres[cas] || cas} (${eleve.prenom} ${eleve.nom})`;

  const alerte = await Alerte.create({
    emetteur: req.utilisateur._id,
    eleve: eleveId,
    classe: classeId || eleve.classe?._id,
    type: 'urgence_classe',
    titre: titreAlerte,
    description,
    priorite: 'haute',
    destinataires: ['admin', 'direction'],
  });

  const io = req.app.get('io');
  if (io) {
    io.to('role:admin').emit('alerteUrgence', {
      alerteId: alerte._id,
      cas,
      titre: titreAlerte,
      description,
      emetteur: `${req.utilisateur.prenom} ${req.utilisateur.nom}`,
      date: alerte.createdAt,
    });
  }

  const admins = await User.find({ role: 'admin' }).select('_id');
  for (const admin of admins) {
    await envoyerNotification(io, {
      destinataireId: admin._id,
      titre: titreAlerte,
      message: description,
      type: cas === 'examen_manque' ? 'examen_manque' : cas === 'devoir_non_fait' ? 'devoir_non_fait' : 'comportement',
      donnees: { eleveId, alerteId: alerte._id },
    });
  }

  res.status(201).json({ message: 'Signalement transmis à la direction', alerte });
});

module.exports = {
  getEmploiDuTemps,
  getCours, ajouterCours, modifierCours, supprimerCours,
  getEleves, getMesClasses,
  getNotes, ajouterNote, modifierNote, validerNotes,
  genererBulletin,
  getAbsences, pointerAbsence, justifierAbsence,
  envoyerAlerte,
  getMessages, envoyerMessage,
  declarerAbsenceProfesseur,
  signalementDirecteur,
};

