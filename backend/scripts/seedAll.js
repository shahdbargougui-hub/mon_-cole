require('dotenv').config();
const mongoose = require('mongoose');
const User = require('../models/User');
const Classe = require('../models/Classe');
const Eleve = require('../models/Eleve');
const Note = require('../models/Note');
const Bulletin = require('../models/Bulletin');

const seedCompleteEnv = async () => {
  try {
    const mongoUri = process.env.MONGO_URI || 'mongodb://localhost:27017/mon_école';
    await mongoose.connect(mongoUri);
    console.log(`✅ Connecté à MongoDB pour le seeding : ${mongoUri}`);

    // --- 1. NETTOYAGE ---
    console.log('🧹 Nettoyage des anciennes données de test...');
    await User.deleteMany({ email: { $in: ['admin.test@ecole.tn', 'enseignant.test@ecole.tn', 'parent.test@ecole.tn', 'assistant.ai@ecole.tn'] } });
    await Classe.deleteMany({ nom: '3AP' });
    await Eleve.deleteMany({ nom: 'Ben Ali', prenom: 'Yassine' });
    
    // --- 2. CRÉATION DES UTILISATEURS ---
    console.log('👤 Création des comptes (Admin, Assistant AI, Professeur, Parent)...');

    // Admin
    const admin = await User.create({
      nom: 'Admin',
      prenom: 'Chahed',
      email: 'admin.test@ecole.tn',
      role: 'admin',
      emailVerifie: true,
      motDePasse: 'Admin123!',
      telephone: '+216 99 999 999'
    });

    // Assistant AI (Compte système fixe)
    const aiAssistant = await User.create({
      _id: new mongoose.Types.ObjectId("660000000000000000000001"),
      nom: 'AI',
      prenom: 'Assistant',
      email: 'assistant.ai@ecole.tn',
      role: 'professeur',
      emailVerifie: true,
      motDePasse: 'AssistantAI123!',
      telephone: '+216 00 000 000'
    });

    // Enseignant
    const teacher = await User.create({
      nom: 'Salah',
      prenom: 'Ali',
      email: 'enseignant.test@ecole.tn',
      role: 'professeur',
      emailVerifie: true,
      motDePasse: 'Prof123!',
      telephone: '+216 98 765 432',
      matiere: 'Mathématiques',
      classes: '3AP'
    });

    // Parent
    const parent = await User.create({
      nom: 'Ben Ali',
      prenom: 'Ahmed',
      email: 'parent.test@ecole.tn',
      role: 'parent',
      emailVerifie: true,
      motDePasse: 'Parent123!',
      nomPere: 'Ben Ali',
      prenomPere: 'Ahmed',
      telephonePere: '+216 98 123 456',
      nomMere: 'Ben Ali',
      prenomMere: 'Fatma',
      telephoneMere: '+216 98 654 321',
      ville: 'Tunis',
      adresseDomicile: 'Avenue Habib Bourguiba, Tunis'
    });

    console.log('✅ Utilisateurs créés avec succès.');

    // --- 3. CRÉATION DE LA CLASSE ---
    console.log('🏫 Création de la classe 3AP...');
    const classe = await Classe.create({
      nom: '3AP',
      niveau: '3AP',
      cycle: 'Cycle2',
      anneeScol: '2024-2025',
      capaciteMax: 25,
      effectif: 1,
      matieres: [
        { nom: 'Arabe', coefficient: 3, professeur: teacher._id },
        { nom: 'Français', coefficient: 3, professeur: teacher._id },
        { nom: 'Mathématiques', coefficient: 3, professeur: teacher._id },
        { nom: 'Éveil scientifique', coefficient: 3, professeur: teacher._id }
      ],
      emploiDuTemps: [
        { jour: 'Lundi', heureDebut: '08:00', heureFin: '10:00', matiere: 'Mathématiques', professeur: teacher._id, salle: 'Salle 12' },
        { jour: 'Mardi', heureDebut: '10:00', heureFin: '12:00', matiere: 'Français', professeur: teacher._id, salle: 'Salle 12' },
        { jour: 'Mercredi', heureDebut: '08:00', heureFin: '10:00', matiere: 'Arabe', professeur: teacher._id, salle: 'Salle 12' }
      ]
    });

    // --- 4. CRÉATION DE L'ÉLÈVE ---
    console.log('👦 Création de l\'élève Yassine Ben Ali (affecté à la classe 3AP)...');
    const eleve = await Eleve.create({
      nom: 'Ben Ali',
      prenom: 'Yassine',
      dateNaissance: new Date('2016-05-15'),
      sexe: 'M',
      classe: classe._id,
      parents: [parent._id],
      niveauLibelle: '3ème Année Primaire',
      anneeScol: '2024-2025',
      numeroInscription: 'INS-2024-0099',
      actif: true
    });

    // Nettoyer anciennes notes de l'élève
    await Note.deleteMany({ eleve: eleve._id });

    // --- 5. ENREGISTREMENT DES NOTES (TRIMESTRE 1) ---
    console.log('📝 Insertion des notes de test pour le premier trimestre...');
    
    // Notes de Mathématiques (Contrôle et Examen)
    const notesMath = [
      { eleve: eleve._id, professeur: teacher._id, classe: classe._id, matiere: 'Mathématiques', trimestre: 1, type: 'devoir', valeur: 14, remarque: 'Très bon travail à l\'oral.' },
      { eleve: eleve._id, professeur: teacher._id, classe: classe._id, matiere: 'Mathématiques', trimestre: 1, type: 'examen', valeur: 11, remarque: 'Examen correct mais attention aux étourderies.' }
    ];
    // Formule: (14 + 11*2) / 3 = 12.00

    // Notes d'Arabe
    const notesArabe = [
      { eleve: eleve._id, professeur: teacher._id, classe: classe._id, matiere: 'Arabe', trimestre: 1, type: 'devoir', valeur: 15, remarque: 'Bonne participation.' },
      { eleve: eleve._id, professeur: teacher._id, classe: classe._id, matiere: 'Arabe', trimestre: 1, type: 'examen', valeur: 13, remarque: 'Très bonne synthèse.' }
    ];
    // Formule: (15 + 13*2) / 3 = 13.67

    // Notes de Français
    const notesFrancais = [
      { eleve: eleve._id, professeur: teacher._id, classe: classe._id, matiere: 'Français', trimestre: 1, type: 'devoir', valeur: 12, remarque: 'Des efforts à poursuivre.' },
      { eleve: eleve._id, professeur: teacher._id, classe: classe._id, matiere: 'Français', trimestre: 1, type: 'examen', valeur: 10, remarque: 'Ensemble convenable.' }
    ];
    // Formule: (12 + 10*2) / 3 = 10.67

    // Notes d'Éveil scientifique
    const notesEveil = [
      { eleve: eleve._id, professeur: teacher._id, classe: classe._id, matiere: 'Éveil scientifique', trimestre: 1, type: 'devoir', valeur: 13, remarque: 'Curieux et attentif.' },
      { eleve: eleve._id, professeur: teacher._id, classe: classe._id, matiere: 'Éveil scientifique', trimestre: 1, type: 'examen', valeur: 12, remarque: 'Bonne compréhension.' }
    ];
    // Formule: (13 + 12*2) / 3 = 12.33

    const toutesNotes = [...notesMath, ...notesArabe, ...notesFrancais, ...notesEveil];
    await Note.insertMany(toutesNotes);

    // --- 6. CRÉATION DU BULLETIN PRÉ-CALCULÉ ---
    console.log('📊 Génération du bulletin de test pour le Trimestre 1...');
    
    // Moyenne générale = (12.00 + 13.67 + 10.67 + 12.33) / 4 = 12.17
    await Bulletin.deleteMany({ eleve: eleve._id, trimestre: 1 });
    await Bulletin.create({
      eleve: eleve._id,
      classe: classe._id,
      trimestre: 1,
      anneeScol: '2024-2025',
      resultatsParMatiere: [
        { matiere: 'Mathématiques', moyenneEcrite: 11, moyenneOrale: 14, moyenneFinale: 12.00, coefficient: 3, remarqueProfesseur: 'Bon trimestre dans l\'ensemble.', professeur: 'Salah Ali' },
        { matiere: 'Arabe', moyenneEcrite: 13, moyenneOrale: 15, moyenneFinale: 13.67, coefficient: 3, remarqueProfesseur: 'Excellente participation en classe.', professeur: 'Salah Ali' },
        { matiere: 'Français', moyenneEcrite: 10, moyenneOrale: 12, moyenneFinale: 10.67, coefficient: 3, remarqueProfesseur: 'Doit continuer ses efforts en lecture.', professeur: 'Salah Ali' },
        { matiere: 'Éveil scientifique', moyenneEcrite: 12, moyenneOrale: 13, moyenneFinale: 12.33, coefficient: 3, remarqueProfesseur: 'Élève actif et rigoureux.', professeur: 'Salah Ali' }
      ],
      moyenneGenerale: 12.17,
      rangClasse: 1,
      effectifClasse: 1,
      mentionGeneral: 'Assez Bien',
      nombreAbsences: 0,
      absencesJustifiees: 0,
      appreciationGenerale: 'Un premier trimestre très encourageant. Continuez ainsi !',
      decisionConseil: 'Félicitations',
      genereParAdmin: admin._id,
      publie: true
    });

    console.log('\n=============================================================');
    console.log('🎉 TOUTES LES DONNÉES DE TEST ONT ÉTÉ SEEDÉES AVEC SUCCÈS !');
    console.log('=============================================================');
    console.log('📧 Comptes de test créés :');
    console.log('-------------------------------------------------------------');
    console.log('👤 ADMIN WEB PANEL :');
    console.log('   - E-mail : admin.test@ecole.tn');
    console.log('   - Mot de passe : Admin123!');
    console.log('-------------------------------------------------------------');
    console.log('👤 PROFESSEUR (Enseignant) :');
    console.log('   - E-mail : enseignant.test@ecole.tn');
    console.log('   - Mot de passe : Prof123!');
    console.log('-------------------------------------------------------------');
    console.log('👤 PARENT D\'ÉLÈVE :');
    console.log('   - E-mail : parent.test@ecole.tn');
    console.log('   - Mot de passe : Parent123!');
    console.log('   - Élève suivi : Yassine Ben Ali (avec notes + bulletin T1)');
    console.log('=============================================================');

    mongoose.connection.close();
    process.exit(0);
  } catch (error) {
    console.error('❌ Erreur lors du seeding complet :', error);
    process.exit(1);
  }
};

seedCompleteEnv();
