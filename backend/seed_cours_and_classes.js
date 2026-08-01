const mongoose = require('mongoose');
const dotenv = require('dotenv');
dotenv.config();

const User = require('./models/User');
const Classe = require('./models/Classe');
const Eleve = require('./models/Eleve');
const Cours = require('./models/Cours');

/**
 * Seed Script pour la génération complète des Cours et Classes (1AP à 6AP)
 * Garantit qu'au minimum TOUS LES QUIZ contiennent AU MOINS 2 QUESTIONS (2, 3, 4...).
 */
async function seedDatabase() {
  try {
    await mongoose.connect(process.env.MONGO_URI || 'mongodb://localhost:27017/mon_école');
    console.log('⚡ Connecté à MongoDB');

    // 1. Enseignant principal
    let prof = await User.findOne({ role: 'professeur' });
    if (!prof) {
      prof = await User.create({
        nom: 'Bargougui',
        prenom: 'Shahd',
        email: 'shahdbargougui@gmail.com',
        motDePasse: 'shahd123',
        role: 'professeur',
        emailVerifie: true,
        compteValideAdmin: true,
        matiere: 'Mathématiques & Sciences',
        classes: '1AP, 2AP, 3AP, 4AP, 5AP, 6AP',
      });
      console.log('✅ Professeur créé:', prof.email);
    }

    // 2. Classes (1AP à 6AP)
    const niveauxData = [
      { niveau: '1AP', nom: '1ère Année A', cycle: 'Cycle1' },
      { niveau: '2AP', nom: '2ème Année A', cycle: 'Cycle1' },
      { niveau: '3AP', nom: '3ème Année A', cycle: 'Cycle2' },
      { niveau: '4AP', nom: '4ème Année A', cycle: 'Cycle2' },
      { niveau: '5AP', nom: '5ème Année A', cycle: 'Cycle3' },
      { niveau: '6AP', nom: '6ème Année A', cycle: 'Cycle3' },
    ];

    const classesCreated = {};
    for (const data of niveauxData) {
      let classe = await Classe.findOne({ niveau: data.niveau, anneeScol: '2024-2025' });
      if (!classe) {
        classe = await Classe.create({
          nom: data.nom,
          niveau: data.niveau,
          cycle: data.cycle,
          anneeScol: '2024-2025',
          matieres: [
            { nom: 'Mathématiques', coefficient: 2, professeur: prof._id },
            { nom: 'Langue Arabe', coefficient: 3, professeur: prof._id },
            { nom: 'Langue Française', coefficient: 2, professeur: prof._id },
            { nom: 'Éveil Scientifique', coefficient: 1.5, professeur: prof._id },
            { nom: 'Informatique / TIC', coefficient: 1, professeur: prof._id },
          ],
          effectif: 25,
          capaciteMax: 30,
        });
      }
      classesCreated[data.niveau] = classe;
    }

    // 3. Élèves & Parents
    const parents = await User.find({ role: 'parent' });
    for (const parent of parents) {
      let enfants = await Eleve.find({ parents: parent._id });
      if (enfants.length === 0) {
        await Eleve.create({
          nom: parent.nom || parent.nomPere || 'Élève',
          prenom: 'Youssef',
          dateNaissance: new Date('2017-05-12'),
          sexe: 'M',
          classe: classesCreated['3AP']._id,
          niveauLibelle: '3ème Année Primaire',
          parents: [parent._id],
          numeroInscription: `INS-3AP-${Math.floor(1000 + Math.random() * 9000)}`,
        });
        await Eleve.create({
          nom: parent.nom || parent.nomPere || 'Élève',
          prenom: 'Amina',
          dateNaissance: new Date('2014-09-20'),
          sexe: 'F',
          classe: classesCreated['6AP']._id,
          niveauLibelle: '6ème Année Primaire',
          parents: [parent._id],
          numeroInscription: `INS-6AP-${Math.floor(1000 + Math.random() * 9000)}`,
        });
      }
    }

    // 4. Seeding des Cours avec AU MOINS 2 QUESTIONS par Quiz
    console.log('📚 Réinitialisation et création des cours (Quiz >= 2 questions)...');

    // Nettoyer les anciens cours du seed pour reconstruire des quiz complets
    await Cours.deleteMany({});

    const sampleCoursesPerNiveau = {
      '1AP': [
        {
          titre: 'Les Chiffres et le Dénombrement de 1 à 20',
          description: 'Apprendre à compter, écrire et comparer les nombres entiers jusqu\'à 20 avec des exemples illustrés.',
          matiere: 'Mathématiques',
          type: 'cours',
          trimestre: 1,
          youtubeUrl: 'https://www.youtube.com/watch?v=5qap5aO4i9A',
          quiz: [
            {
              question: 'Quel est le nombre qui vient juste après 9 ?',
              options: ['8', '10', '11', '12'],
              correctOptionIndex: 1,
            },
            {
              question: 'Combien fait 5 + 3 ?',
              options: ['7', '8', '9', '6'],
              correctOptionIndex: 1,
            },
            {
              question: 'Quel nombre est le plus grand ?',
              options: ['4', '12', '9', '2'],
              correctOptionIndex: 1,
            },
          ],
          fichier: { nom: 'Les_Chiffres_1_20.pdf', nomStocke: 'sample_chiffres.pdf', chemin: '/uploads/cours/sample.pdf', formatExport: 'pdf' },
        },
        {
          titre: 'حروف الهجاء العربية - الحركات القصيرة والطويلة',
          description: 'تعلم الحروف العربية الأساسية مع الفتحة، الضمة، الكسرة والسكون.',
          matiere: 'Langue Arabe',
          type: 'cours',
          trimestre: 1,
          youtubeUrl: 'https://www.youtube.com/watch?v=k_nCqO3uQzE',
          quiz: [
            {
              question: 'ما هي الحركة المناسبة للحرف "بَ" ؟',
              options: ['الفتحة', 'الضمة', 'الكسرة', 'السكون'],
              correctOptionIndex: 0,
            },
            {
              question: 'ما هي الحركة المناسبة للحرف "بُ" ؟',
              options: ['الفتحة', 'الضمة', 'الكسرة', 'السكون'],
              correctOptionIndex: 1,
            },
          ],
        },
        {
          titre: 'Mon Premier Vocabulaire Français: Les Couleurs et les Formes',
          description: 'Découvrir les mots simples de la vie quotidienne: rouge, bleu, carré, cercle.',
          matiere: 'Langue Française',
          type: 'exercice',
          trimestre: 1,
          quiz: [
            {
              question: 'Quelle est la couleur du soleil ?',
              options: ['Bleu', 'Jaune', 'Vert', 'Noir'],
              correctOptionIndex: 1,
            },
            {
              question: 'Comment dit-on "Cat" en français ?',
              options: ['Chien', 'Chat', 'Oiseau', 'Poisson'],
              correctOptionIndex: 1,
            },
          ],
        },
      ],

      '2AP': [
        {
          titre: 'L\'Addition Posée avec Retenue',
          description: 'Méthodologie pour effectuer une addition en colonnes avec retenues simples.',
          matiere: 'Mathématiques',
          type: 'cours',
          trimestre: 1,
          youtubeUrl: 'https://www.youtube.com/watch?v=2Z4m4lF0wU8',
          quiz: [
            {
              question: 'Combien fait 25 + 17 ?',
              options: ['32', '42', '45', '38'],
              correctOptionIndex: 1,
            },
            {
              question: 'Où place-t-on la retenue quand la somme des unités dépasse 9 ?',
              options: ['En dessous', 'Sur la colonne des dizaines', 'Sur la colonne des unités', 'On ne la note pas'],
              correctOptionIndex: 1,
            },
          ],
        },
        {
          titre: 'الكتابة والقراءة - الجملة الإسمية البسيطة',
          description: 'تركيب وقراءة جمل اسمية مكونة من مبتدأ وخبر مع تمارين تطبيقية.',
          matiere: 'Langue Arabe',
          type: 'devoir',
          trimestre: 1,
          quiz: [
            {
              question: 'مما تتكون الجملة الإسمية ؟',
              options: ['فعل وفاعل', 'مبتدأ وخبر', 'اسم وحرف', 'فعل ومفعول به'],
              correctOptionIndex: 1,
            },
            {
              question: 'أي من الجمل التالية تعتبر جملة إسمية ؟',
              options: ['يقرأُ أحمدُ الكتابَ', 'العلمُ نورٌ', 'ذهبَ التلميذُ إلى المدرسةِ', 'يكتبُ المعلمُ'],
              correctOptionIndex: 1,
            },
          ],
        },
        {
          titre: 'Les Cinq Sens et leur Rôle',
          description: 'Découvrir la vue, l\'ouïe, le toucher, l\'odorat et le goût à travers des expériences simples.',
          matiere: 'Éveil Scientifique',
          type: 'cours',
          trimestre: 2,
          quiz: [
            {
              question: 'Quel organe utilise-t-on pour l\'ouïe ?',
              options: ['Les yeux', 'Les oreilles', 'La langue', 'La peau'],
              correctOptionIndex: 1,
            },
            {
              question: 'Quel sens nous permet de goûter les aliments ?',
              options: ['La vue', 'L\'odorat', 'Le goût', 'L\'ouïe'],
              correctOptionIndex: 2,
            },
          ],
        },
      ],

      '3AP': [
        {
          titre: 'La Multiplication: Table de 2, 3, 4 et 5',
          description: 'Techniques de mémorisation et exercices pratiques sur les premières tables de multiplication.',
          matiere: 'Mathématiques',
          type: 'cours',
          trimestre: 1,
          youtubeUrl: 'https://www.youtube.com/watch?v=68w8hGgL8hQ',
          quiz: [
            {
              question: 'Combien fait 4 x 6 ?',
              options: ['20', '24', '28', '18'],
              correctOptionIndex: 1,
            },
            {
              question: 'Quel est le résultat de 5 x 7 ?',
              options: ['30', '35', '40', '25'],
              correctOptionIndex: 1,
            },
            {
              question: 'Tout nombre multiplié par 0 donne :',
              options: ['0', '1', 'Le même nombre', '10'],
              correctOptionIndex: 0,
            },
          ],
          fichier: { nom: 'Tables_Multiplication_3AP.pdf', nomStocke: 'sample_maths_3ap.pdf', chemin: '/uploads/cours/sample.pdf', formatExport: 'pdf' },
        },
        {
          titre: 'Grammaire Français: Le Sujet et le Verbe dans la Phrase',
          description: 'Identifier le verbe d\'action et le sujet dans des textes narratifs courts.',
          matiere: 'Langue Française',
          type: 'cours',
          trimestre: 1,
          quiz: [
            {
              question: 'Dans la phrase "Le petit chat dort sur le tapis", quel est le verbe ?',
              options: ['chat', 'dort', 'petit', 'tapis'],
              correctOptionIndex: 1,
            },
            {
              question: 'Dans la phrase "Elle mange une pomme", quel est le sujet ?',
              options: ['mange', 'pomme', 'Elle', 'une'],
              correctOptionIndex: 2,
            },
          ],
        },
        {
          titre: 'Initiation à l\'Informatique & Composants de l\'Ordinateur',
          description: 'Découvrir l\'écran, la souris, le clavier et l\'unité centrale.',
          matiere: 'Informatique / TIC',
          type: 'cours',
          trimestre: 2,
          quiz: [
            {
              question: 'Quel composant permet d\'entrer du texte dans l\'ordinateur ?',
              options: ['L\'écran', 'Le clavier', 'L\'imprimante', 'Les haut-parleurs'],
              correctOptionIndex: 1,
            },
            {
              question: 'Quel composant affiche les images et le texte ?',
              options: ['La souris', 'L\'écran', 'Le clavier', 'Le disque dur'],
              correctOptionIndex: 1,
            },
          ],
        },
      ],

      '4AP': [
        {
          titre: 'Géométrie: Les Triangles et leurs Propriétés',
          description: 'Triangle rectangle, isocèle, équilatéral et quelconque: définitions et traçage à la règle.',
          matiere: 'Mathématiques',
          type: 'cours',
          trimestre: 2,
          youtubeUrl: 'https://www.youtube.com/watch?v=3g8Kk7_z8iE',
          quiz: [
            {
              question: 'Un triangle qui a 3 côtés égaux est un triangle :',
              options: ['Isocèle', 'Équilatéral', 'Rectangle', 'Quelconque'],
              correctOptionIndex: 1,
            },
            {
              question: 'Combien un triangle a-t-il de sommets ?',
              options: ['2', '3', '4', '6'],
              correctOptionIndex: 1,
            },
          ],
        },
        {
          titre: 'Conjugaison: Le Présent de l\'Indicatif (1er et 2ème groupe)',
          description: 'Règles de conjugaison pour les verbes en -er et -ir au présent.',
          matiere: 'Langue Française',
          type: 'exercice',
          trimestre: 2,
          quiz: [
            {
              question: 'Quelle est la terminaison avec "Nous" au présent pour les verbes du 1er groupe ?',
              options: ['-ons', '-ez', '-ent', '-es'],
              correctOptionIndex: 0,
            },
            {
              question: 'Conjuguez le verbe "Chanter" avec "Je" au présent :',
              options: ['Je chantes', 'Je chante', 'Je chantons', 'Je chantez'],
              correctOptionIndex: 1,
            },
          ],
        },
      ],

      '5AP': [
        {
          titre: 'Les Fractions: Comparaison et Simplification',
          description: 'Comprendre le numérateur, le dénominateur et comparer des fractions de même dénominateur.',
          matiere: 'Mathématiques',
          type: 'cours',
          trimestre: 2,
          youtubeUrl: 'https://www.youtube.com/watch?v=4xNlF7K5m3Y',
          quiz: [
            {
              question: 'Dans la fraction 3/4, quel est le numérateur ?',
              options: ['3', '4', '7', '1'],
              correctOptionIndex: 0,
            },
            {
              question: 'La fraction 2/4 est égale à :',
              options: ['1/2', '1/3', '3/4', '2/2'],
              correctOptionIndex: 0,
            },
            {
              question: 'Laquelle de ces fractions est supérieure à 1 ?',
              options: ['1/2', '3/4', '5/4', '2/3'],
              correctOptionIndex: 2,
            },
          ],
          fichier: { nom: 'Cours_Fractions_5AP.pdf', nomStocke: 'fractions_5ap.pdf', chemin: '/uploads/cours/sample.pdf', formatExport: 'pdf' },
        },
        {
          titre: 'Sciences Naturelles: Le Système Respiratoire Humain',
          description: 'Les poumons, la réspiration, l\'échange gazeux et la préservation de la santé pulmonaire.',
          matiere: 'Sciences Naturelles',
          type: 'cours',
          trimestre: 2,
          quiz: [
            {
              question: 'Quel gaz inhalons-nous principalement pour vivre ?',
              options: ['Le dioxyde de carbone', 'L\'oxygène', 'L\'azote', 'Le néon'],
              correctOptionIndex: 1,
            },
            {
              question: 'Quel est l\'organe principal de la respiration chez l\'humain ?',
              options: ['Le cœur', 'L\'estomac', 'Les poumons', 'Le foie'],
              correctOptionIndex: 2,
            },
          ],
        },
        {
          titre: 'Programmation Visuelle avec Scratch / Algorithmie',
          description: 'Créer de petites animations interactives avec des blocs de commande.',
          matiere: 'Informatique / TIC',
          type: 'exercice',
          trimestre: 3,
          quiz: [
            {
              question: 'Quel est le lutin (sprite) par défaut dans Scratch ?',
              options: ['Un chien', 'Un chat', 'Un robot', 'Un oiseau'],
              correctOptionIndex: 1,
            },
            {
              question: 'Comment fait-on déplacer un personnage dans Scratch ?',
              options: ['Avancer de 10 pas', 'Mettre en pause', 'Supprimer', 'Changer la couleur'],
              correctOptionIndex: 0,
            },
          ],
        },
      ],

      '6AP': [
        {
          titre: 'Préparation Concours 6ème: Résolution de Problèmes Complexes',
          description: 'Exercices d\'entraînement et méthodologie complète pour réussir l\'épreuve de Mathématiques du Concours 6ème.',
          matiere: 'Mathématiques',
          type: 'evaluation',
          trimestre: 3,
          youtubeUrl: 'https://www.youtube.com/watch?v=7z1Xg3_Nq28',
          quiz: [
            {
              question: 'Une voiture roule à 60 km/h pendant 2 heures. Quelle distance a-t-elle parcourue ?',
              options: ['100 km', '120 km', '80 km', '150 km'],
              correctOptionIndex: 1,
            },
            {
              question: 'Quel est l\'aire d\'un rectangle de longueur 8 cm et de largeur 5 cm ?',
              options: ['13 cm²', '40 cm²', '26 cm²', '30 cm²'],
              correctOptionIndex: 1,
            },
            {
              question: 'Le périmètre d\'un carré de côté 7 cm est égal à :',
              options: ['28 cm', '49 cm', '14 cm', '21 cm'],
              correctOptionIndex: 0,
            },
            {
              question: 'Quelle est la somme des angles d\'un triangle ?',
              options: ['90°', '180°', '360°', '270°'],
              correctOptionIndex: 1,
            },
          ],
          fichier: { nom: 'Epreuve_Maths_Concours6AP.pdf', nomStocke: 'concours_maths_6ap.pdf', chemin: '/uploads/cours/sample.pdf', formatExport: 'pdf' },
        },
        {
          titre: 'Expression Écrite et Production de Texte en Français',
          description: 'Rédiger un récit structuré avec introduction, développement et conclusion pour le concours.',
          matiere: 'Langue Française',
          type: 'devoir',
          trimestre: 3,
          quiz: [
            {
              question: 'Quel connecteur logique exprime la cause ?',
              options: ['Car', 'Donc', 'Mais', 'Ensuite'],
              correctOptionIndex: 0,
            },
            {
              question: 'Quel temps est le plus utilisé dans un récit au passé ?',
              options: ['Futur simple', 'Présent de l\'indicatif', 'Passé simple / Imparfait', 'Conditionnel'],
              correctOptionIndex: 2,
            },
          ],
        },
        {
          titre: 'قواعد اللغة العربية - المفعول مطلق والمفعول لأجله',
          description: 'شرح مفصل مع إعراب نموذجي وتمارين مراجعة لامتحان السنة السادسة.',
          matiere: 'Langue Arabe',
          type: 'cours',
          trimestre: 3,
          quiz: [
            {
              question: 'ما هو إعراب المفعول لأجله دائماً ؟',
              options: ['مرفوع', 'منصوب', 'مجرور', 'مجزوم'],
              correctOptionIndex: 1,
            },
            {
              question: 'في الجملة "نجحَ الطالبُ نجاحاً باهراً"، كلمة "نجاحاً" هي :',
              options: ['مفعول به', 'مفعول مطلق', 'مفعول لأجله', 'حال'],
              correctOptionIndex: 1,
            },
          ],
        },
        {
          titre: 'العلوم الفيزيائية والطبية - الكهرباء والطاقة',
          description: 'الدارة الكهربائية البسيطة والمغلقة، الموصلات والعوازل.',
          matiere: 'Sciences Naturelles',
          type: 'cours',
          trimestre: 2,
          quiz: [
            {
              question: 'أي من المواد التالية تعتبر موصلة للكهرباء ؟',
              options: ['خشب', 'بلاستيك', 'النحاس', 'زجاج'],
              correctOptionIndex: 2,
            },
            {
              question: 'ماذا يحدث في الدارة الكهربائية إذا كانت المادة عازلة ؟',
              options: ['يمر التيار الكهربائي', 'لا يمر التيار الكهربائي', 'تنفجر البطارية', 'يضيء المصباح بأقوى طاقة'],
              correctOptionIndex: 1,
            },
          ],
        },
      ],
    };

    let totalCoursCreated = 0;
    for (const [niveau, coursList] of Object.entries(sampleCoursesPerNiveau)) {
      const classe = classesCreated[niveau];
      if (!classe) continue;

      for (const item of coursList) {
        await Cours.create({
          titre: item.titre,
          description: item.description,
          professeur: prof._id,
          classe: classe._id,
          matiere: item.matiere,
          anneeScol: '2024-2025',
          trimestre: item.trimestre || 1,
          type: item.type || 'cours',
          youtubeUrl: item.youtubeUrl || '',
          quiz: item.quiz || [],
          fichier: item.fichier || null,
          publie: true,
          nombreTelechargements: Math.floor(Math.random() * 25) + 3,
        });
        totalCoursCreated++;
      }
    }

    console.log(`🎉 Seeding terminé avec succès! ${totalCoursCreated} cours créés avec au moins 2 à 4 questions par quiz.`);
    process.exit(0);
  } catch (err) {
    console.error('❌ Erreur lors du seeding :', err);
    process.exit(1);
  }
}

seedDatabase();
