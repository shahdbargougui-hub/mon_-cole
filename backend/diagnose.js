require('dotenv').config();
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const MONGO_URI = process.env.MONGO_URI || 'mongodb://localhost:27017/mon_école';

const diagnose = async () => {
  await mongoose.connect(MONGO_URI);
  console.log('✅ Connecté à MongoDB\n');

  const col = mongoose.connection.collection('users');
  const user = await col.findOne({ email: 'chahedbargouigui@gmail.com' });

  if (!user) {
    console.log('❌ UTILISATEUR INTROUVABLE dans la base !');
    console.log('   Vérifiez le nom de la base dans .env (MONGO_URI)');
    // List all databases
    const admin = mongoose.connection.db.admin();
    const dbs = await admin.listDatabases();
    console.log('\n📦 Bases de données disponibles :');
    dbs.databases.forEach(db => console.log(`   - ${db.name}`));
    
    // Also list all users in this DB
    const allUsers = await col.find({}).toArray();
    console.log(`\n👥 Utilisateurs dans cette base (${allUsers.length}) :`);
    allUsers.forEach(u => console.log(`   - ${u.email} [${u.role}]`));
    
    await mongoose.connection.close();
    return;
  }

  console.log('✅ Utilisateur trouvé :');
  console.log(`   email         : ${user.email}`);
  console.log(`   role          : ${user.role}`);
  console.log(`   emailVerifie  : ${user.emailVerifie}`);
  console.log(`   motDePasse    : ${user.motDePasse ? user.motDePasse.substring(0,20)+'...' : 'VIDE!'}`);

  // Test password
  const tests = ['admin123!', 'Admin123!', 'admin123'];
  for (const pwd of tests) {
    const ok = await bcrypt.compare(pwd, user.motDePasse || '');
    console.log(`\n   bcrypt.compare('${pwd}') => ${ok ? '✅ OUI' : '❌ NON'}`);
  }

  await mongoose.connection.close();
};

diagnose().catch(e => { console.error('❌', e.message); process.exit(1); });
