const mongoose = require('mongoose');
const User = require('../models/User');

const testRegister = async () => {
  try {
    const mongoUri = 'mongodb://localhost:27017/mon_école';
    await mongoose.connect(mongoUri);
    console.log('✅ Connecté à MongoDB');

    const email = 'parent_test@gmail.com';
    await User.deleteOne({ email });

    const testParent = await User.create({
      email,
      motDePasse: 'Parent123!',
      role: 'parent',
      nomPere: 'Dupont',
      prenomPere: 'Jean',
      telephonePere: '0612345678',
      nomMere: 'Dupont',
      prenomMere: 'Marie',
      telephoneMere: '0687654321',
      ville: 'Tunis',
      adresseDomicile: 'Rue de la Paix',
      dossierEleve: 'fiche_inscription_dupont.pdf',
      emailVerifie: false,
    });

    console.log('\n🎉 Utilisateur parent de test créé avec succès dans MongoDB :');
    console.log({
      email: testParent.email,
      role: testParent.role,
      nomPere: testParent.nomPere,
      dossierEleve: testParent.dossierEleve,
      emailVerifie: testParent.emailVerifie,
    });

    mongoose.connection.close();
    process.exit(0);
  } catch (error) {
    console.error('❌ Erreur :', error);
    process.exit(1);
  }
};

testRegister();
