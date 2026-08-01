require('dotenv').config();
const mongoose = require('mongoose');

const MONGO_URI = process.env.MONGO_URI || 'mongodb://localhost:27017/mon_école';

async function approve() {
  await mongoose.connect(MONGO_URI);
  console.log('✅ Connecté à MongoDB :', MONGO_URI);

  const res = await mongoose.connection.collection('users').updateMany(
    { role: 'parent' },
    { $set: { compteValideAdmin: true, emailVerifie: true, banni: false } }
  );

  console.log(`✅ ${res.modifiedCount || res.matchedCount} compte(s) parent(s) validé(s) par l'administration avec succès !`);

  // Verify linouchh account
  const linouchh = await mongoose.connection.collection('users').findOne({ email: { $regex: 'linouchh', $options: 'i' } });
  if (linouchh) {
    console.log(`\n📋 Détails du compte Linouchh :`);
    console.log(`   Email              : ${linouchh.email}`);
    console.log(`   Rôle               : ${linouchh.role}`);
    console.log(`   compteValideAdmin  : ${linouchh.compteValideAdmin}`);
    console.log(`   emailVerifie       : ${linouchh.emailVerifie}`);
  }

  await mongoose.connection.close();
}

approve().catch(err => {
  console.error('❌ Erreur :', err);
  process.exit(1);
});
