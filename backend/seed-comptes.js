require('dotenv').config();
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const MONGO_URI = process.env.MONGO_URI || 'mongodb://localhost:27017/mon_école';

const seed = async () => {
  await mongoose.connect(MONGO_URI);
  console.log('✅ Connecté à MongoDB :', MONGO_URI, '\n');

  const col = mongoose.connection.collection('users');

  // Hash passwords
  const hashAdmin  = await bcrypt.hash('admin123!', 10);
  const hashProf   = await bcrypt.hash('prof123!',  10);
  const hashParent = await bcrypt.hash('parent123!', 10);

  // Verify hashes before inserting
  console.log('🔑 Vérification hashes :');
  console.log('   admin123!  =>', await bcrypt.compare('admin123!',  hashAdmin)  ? '✅' : '❌');
  console.log('   prof123!   =>', await bcrypt.compare('prof123!',   hashProf)   ? '✅' : '❌');
  console.log('   parent123! =>', await bcrypt.compare('parent123!', hashParent) ? '✅' : '❌');
  console.log();

  const now = new Date();

  const comptes = [
    {
      nom: 'Bargouigui', prenom: 'Chahed',
      email: 'chahedbargouigui@gmail.com',
      motDePasse: hashAdmin,
      role: 'admin',
      emailVerifie: true,
      banni: false,
      telephone: '+216 99 000 001',
      createdAt: now, updatedAt: now,
    },
    {
      nom: 'Martin', prenom: 'Sophie',
      email: 'prof.test@monecole.tn',
      motDePasse: hashProf,
      role: 'professeur',
      emailVerifie: true,
      banni: false,
      matiere: 'Mathématiques',
      classes: '6ème A, 5ème B',
      telephone: '+216 99 000 002',
      createdAt: now, updatedAt: now,
    },
    {
      nom: 'Dupont', prenom: 'Jean',
      email: 'parent.test@monecole.tn',
      motDePasse: hashParent,
      role: 'parent',
      emailVerifie: true,
      compteValideAdmin: true,
      banni: false,
      nomPere: 'Dupont', prenomPere: 'Jean', telephonePere: '+216 99 000 003',
      nomMere: 'Dupont', prenomMere: 'Marie', telephoneMere: '+216 99 000 004',
      telephone: '+216 99 000 003',
      ville: 'Tunis',
      adresseDomicile: '12 Rue de la Liberté, Tunis',
      createdAt: now, updatedAt: now,
    },
  ];

  for (const c of comptes) {
    const result = await col.findOneAndReplace(
      { email: c.email },
      c,
      { upsert: true, returnDocument: 'after' }
    );
    // Verify it's actually in DB now
    const inDb = await col.findOne({ email: c.email });
    const pwOk = await bcrypt.compare(
      c.role === 'admin' ? 'admin123!' : c.role === 'professeur' ? 'prof123!' : 'parent123!',
      inDb.motDePasse
    );
    console.log(`${pwOk ? '✅' : '❌'} [${c.role.toUpperCase()}] ${c.email} — hash en DB: ${pwOk ? 'correct' : 'ERREUR'}`);
  }

  // Final count
  const total = await col.countDocuments();
  console.log(`\n📦 Total utilisateurs dans la base : ${total}`);

  console.log('\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('🎉  Comptes prêts !\n');
  console.log('  👑 ADMIN     → http://localhost:3000');
  console.log('     chahedbargouigui@gmail.com / admin123!\n');
  console.log('  👨‍🏫 PROF      → http://localhost:8080');
  console.log('     prof.test@monecole.tn / prof123!\n');
  console.log('  👨‍👩‍👧 PARENT    → http://localhost:8080');
  console.log('     parent.test@monecole.tn / parent123!');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');

  await mongoose.connection.close();
};

seed().catch(e => { console.error('❌', e); process.exit(1); });
