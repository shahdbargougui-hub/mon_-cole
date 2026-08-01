const mongoose = require('mongoose');
const User = require('../models/User');
const Eleve = require('../models/Eleve');
const Classe = require('../models/Classe');
const Note = require('../models/Note');

const testCalculs = async () => {
  try {
    const mongoUri = 'mongodb://localhost:27017/mon_école';
    await mongoose.connect(mongoUri);
    console.log('✅ Connecté à MongoDB');

    // Trouver ou créer une classe (3AP) et un élève
    let classe = await Classe.findOne({ niveau: '3AP' });
    if (!classe) {
      classe = await Classe.create({ nom: '3ème A', niveau: '3AP', anneeScol: '2024-2025' });
    }
    
    let eleve = await Eleve.findOne({ nom: 'TestMoyenne' });
    if (!eleve) {
      eleve = await Eleve.create({ nom: 'TestMoyenne', prenom: 'Enfant', classe: classe._id, actif: true });
    }

    // Vider les anciennes notes de test
    await Note.deleteMany({ eleve: eleve._id });

    // Enseignant fictif
    const prof = await User.findOne({ role: 'professeur' }) || { _id: new mongoose.Types.ObjectId() };

    // Domaine 1 : Langue Arabe (Coef 3)
    // Matière 1: Lecture. Contrôle = 14, Examen = 11. Moyenne Finale = (14 + 11*2)/3 = 12.00
    await Note.create({ eleve: eleve._id, professeur: prof._id, classe: classe._id, matiere: 'Lecture', trimestre: 1, type: 'devoir', valeur: 14 });
    await Note.create({ eleve: eleve._id, professeur: prof._id, classe: classe._id, matiere: 'Lecture', trimestre: 1, type: 'examen', valeur: 11 });

    // Matière 2: Grammaire. Contrôle = 16, Examen = 10. Moyenne Finale = (16 + 10*2)/3 = 12.00
    await Note.create({ eleve: eleve._id, professeur: prof._id, classe: classe._id, matiere: 'Grammaire', trimestre: 1, type: 'devoir', valeur: 16 });
    await Note.create({ eleve: eleve._id, professeur: prof._id, classe: classe._id, matiere: 'Grammaire', trimestre: 1, type: 'examen', valeur: 10 });

    // Domaine 2 : Langues Étrangères (Coef 3)
    // Matière : Français. Contrôle = 15, Examen = 12. Moyenne Finale = (15 + 12*2)/3 = 13.00
    await Note.create({ eleve: eleve._id, professeur: prof._id, classe: classe._id, matiere: 'Français', trimestre: 1, type: 'devoir', valeur: 15 });
    await Note.create({ eleve: eleve._id, professeur: prof._id, classe: classe._id, matiere: 'Français', trimestre: 1, type: 'examen', valeur: 12 });

    // Domaine 3 : Sciences et Technologies (Coef 3)
    // Matière : Mathématiques. Contrôle = 17, Examen = 14. Moyenne Finale = (17 + 14*2)/3 = 15.00
    await Note.create({ eleve: eleve._id, professeur: prof._id, classe: classe._id, matiere: 'Mathématiques', trimestre: 1, type: 'devoir', valeur: 17 });
    await Note.create({ eleve: eleve._id, professeur: prof._id, classe: classe._id, matiere: 'Mathématiques', trimestre: 1, type: 'examen', valeur: 14 });

    // Domaine 4 : Social, Socialisation et Arts (Coef 2 pour 3AP)
    // Matière : Éducation Islamique. Contrôle = 14, Examen = 17. Moyenne Finale = (14 + 17*2)/3 = 16.00
    await Note.create({ eleve: eleve._id, professeur: prof._id, classe: classe._id, matiere: 'Éducation Islamique', trimestre: 1, type: 'devoir', valeur: 14 });
    await Note.create({ eleve: eleve._id, professeur: prof._id, classe: classe._id, matiere: 'Éducation Islamique', trimestre: 1, type: 'examen', valeur: 17 });

    // Calculs attendus :
    // Moyenne Domaine 1 (Arabe) = (12.00 + 12.00) / 2 = 12.00
    // Moyenne Domaine 2 (Étrangères) = 13.00
    // Moyenne Domaine 3 (Sciences) = 15.00
    // Moyenne Domaine 4 (Social/Arts) = 16.00
    // Moyenne Trimestrielle = (12.00 * 3 + 13.00 * 3 + 15.00 * 3 + 16.00 * 2) / 11 = 152 / 11 = 13.82

    console.log('\nCalcul des moyennes via le modèle du contrôleur...');
    const getDomaineMatiere = (matiere) => {
      const m = matiere.toLowerCase();
      if (m.includes('arabe') || m.includes('lecture') || m.includes('grammaire')) return 'Langue Arabe';
      if (m.includes('français') || m.includes('francais')) return 'Langues Étrangères';
      if (m.includes('math') || m.includes('éveil')) return 'Sciences et Technologies';
      return 'Social, Socialisation et Arts';
    };

    const notesFromDb = await Note.find({ eleve: eleve._id, trimestre: 1 });
    const matiereMap = {};
    notesFromDb.forEach(n => {
      if (!matiereMap[n.matiere]) matiereMap[n.matiere] = { examens: [], controles: [] };
      if (n.type === 'examen') matiereMap[n.matiere].examens.push(n);
      else matiereMap[n.matiere].controles.push(n);
    });

    const calculateAverage = (arr) => {
      if (!arr.length) return null;
      return arr.reduce((s, n) => s + n.valeur, 0) / arr.length;
    };

    const domainMap = { 'Langue Arabe': [], 'Langues Étrangères': [], 'Sciences et Technologies': [], 'Social, Socialisation et Arts': [] };
    const results = [];

    for (const [matiere, data] of Object.entries(matiereMap)) {
      const ctrl = calculateAverage(data.controles);
      const exam = calculateAverage(data.examens);
      const final = ctrl !== null && exam !== null ? parseFloat(((ctrl + exam * 2)/3).toFixed(2)) : (ctrl ?? exam);
      results.push({ matiere, ctrl, exam, final });
      if (final !== null) {
        domainMap[getDomaineMatiere(matiere)].push(final);
      }
    }

    console.log('\n📊 Moyennes par matière :');
    results.forEach(r => {
      console.log(`  - ${r.matiere} : Contrôle=${r.ctrl}, Examen=${r.exam} => Moy.Finale=${r.final}`);
    });

    const domainAverages = {};
    for (const [dom, list] of Object.entries(domainMap)) {
      if (list.length > 0) domainAverages[dom] = list.reduce((a,b)=>a+b,0) / list.length;
    }
    console.log('\n💼 Moyennes par domaine :');
    console.log(domainAverages);

    const isLowerGrade = false; // 3AP
    const domainCoefs = {
      'Langue Arabe': 3,
      'Langues Étrangères': isLowerGrade ? 0 : 3,
      'Sciences et Technologies': 3,
      'Social, Socialisation et Arts': isLowerGrade ? 1 : 2
    };

    let score = 0, coefSum = 0;
    for (const [dom, avg] of Object.entries(domainAverages)) {
      score += avg * domainCoefs[dom];
      coefSum += domainCoefs[dom];
    }
    const finalMoyenne = score / coefSum;
    console.log(`\n🎉 Moyenne générale finale calculée : ${finalMoyenne.toFixed(2)}/20 (Attendu: 13.82)`);

    mongoose.connection.close();
    process.exit(0);
  } catch (err) {
    console.error(err);
    process.exit(1);
  }
};

testCalculs();
