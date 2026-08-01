require('dotenv').config();
const mongoose = require('mongoose');
const User = require('../models/User');

const seedTeacher = async () => {
  try {
    const mongoUri = process.env.MONGO_URI || 'mongodb://localhost:27017/mon_école';
    await mongoose.connect(mongoUri);
    console.log(`✅ Connecté à MongoDB: ${mongoUri}`);

    const email = 'enseignant.test@ecole.tn';
    const password = 'Prof123!';

    // Remove old test teacher if exists to prevent duplication issues
    await User.deleteOne({ email });

    const teacher = await User.create({
      nom: 'Salah',
      prenom: 'Ali',
      email,
      role: 'professeur',
      emailVerifie: true,
      motDePasse: password,
      telephone: '+216 98 765 432',
      matiere: 'Mathématiques',
      classes: '3AP, 4AP'
    });

    console.log(`\n🎉 Enseignant créé avec succès !`);
    console.log(`📧 E-mail : ${teacher.email}`);
    console.log(`🔑 Mot de passe : ${password}`);
    console.log(`📚 Matière : ${teacher.matiere}`);

    mongoose.connection.close();
    process.exit(0);
  } catch (error) {
    console.error('❌ Erreur lors de la création du professeur :', error);
    process.exit(1);
  }
};

seedTeacher();
