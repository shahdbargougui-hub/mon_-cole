require('dotenv').config();
const mongoose = require('mongoose');
const User = require('./models/User');

const seedAdmin = async () => {
  try {
    const mongoUri = process.env.MONGO_URI || 'mongodb://localhost:27017/mon_école';
    await mongoose.connect(mongoUri);
    console.log(`✅ Connecté à MongoDB: ${mongoUri}`);

    const email = 'chahedbargouigui@gmail.com';
    const password = 'Admin123!';

    let user = await User.findOne({ email });

    if (user) {
      user.role = 'admin';
      user.emailVerifie = true;
      user.motDePasse = password;
      await user.save();
      console.log(`\n🎉 L'utilisateur ${email} a été mis à jour avec le rôle 'admin' et le mot de passe '${password}' !`);
    } else {
      user = await User.create({
        nom: 'Bargouigui',
        prenom: 'Chahed',
        email,
        role: 'admin',
        emailVerifie: true,
        motDePasse: password,
      });
      console.log(`\n🎉 L'utilisateur admin ${email} a été créé avec le mot de passe '${password}' !`);
    }

    mongoose.connection.close();
    process.exit(0);
  } catch (error) {
    console.error('❌ Erreur lors de la création de l\'admin :', error);
    process.exit(1);
  }
};

seedAdmin();
