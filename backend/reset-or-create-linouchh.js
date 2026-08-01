require('dotenv').config();
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const MONGO_URI = process.env.MONGO_URI || 'mongodb://localhost:27017/mon_école';

async function main() {
  await mongoose.connect(MONGO_URI);
  console.log('✅ Connecté à MongoDB :', MONGO_URI);

  const col = mongoose.connection.collection('users');

  // Search for any user with linouchh in email or name
  const users = await col.find({
    $or: [
      { email: { $regex: 'linouchh', $options: 'i' } },
      { nom: { $regex: 'linouchh', $options: 'i' } },
      { prenom: { $regex: 'linouchh', $options: 'i' } }
    ]
  }).toArray();

  const newPassword = 'parent123!';
  const hashedPassword = await bcrypt.hash(newPassword, 10);
  const now = new Date();

  if (users.length > 0) {
    console.log(`\n🔍 Trouvé ${users.length} utilisateur(s) correspondant à "linouchh" :`);
    for (const u of users) {
      await col.updateOne(
        { _id: u._id },
        {
          $set: {
            motDePasse: hashedPassword,
            role: 'parent',
            emailVerifie: true,
            banni: false,
            updatedAt: now
          }
        }
      );
      console.log(`  ✅ Compte mis à jour : ${u.email} (${u.prenom} ${u.nom})`);
      console.log(`     Nouveau rôle : parent`);
      console.log(`     Nouveau mot de passe : ${newPassword}`);
    }
  } else {
    console.log('\n➕ Aucun compte existant trouvé pour "linouchh". Création d\'un nouveau compte Parent...');

    const email = 'linouchh@monecole.tn';
    const linouchhUser = {
      nom: 'Linouchh',
      prenom: 'Parent',
      email: email,
      motDePasse: hashedPassword,
      role: 'parent',
      emailVerifie: true,
      banni: false,
      nomPere: 'Linouchh',
      prenomPere: 'Parent',
      telephonePere: '+216 99 123 456',
      nomMere: 'Linouchh',
      prenomMere: 'Mère',
      telephoneMere: '+216 99 123 457',
      telephone: '+216 99 123 456',
      ville: 'Tunis',
      adresseDomicile: 'Avenue Habib Bourguiba, Tunis',
      createdAt: now,
      updatedAt: now
    };

    await col.findOneAndReplace({ email }, linouchhUser, { upsert: true });
    console.log(`  ✅ Compte Parent créé avec succès !`);
    console.log(`     Email : ${email}`);
    console.log(`     Mot de passe : ${newPassword}`);
  }

  // Ensure also a child is attached if needed
  const parent = await col.findOne({ email: { $regex: 'linouchh', $options: 'i' } });
  if (parent) {
    const elevesCol = mongoose.connection.collection('eleves');
    const existingChild = await elevesCol.findOne({ parent: parent._id });
    if (!existingChild) {
      console.log('\n👶 Aucun enfant trouvé pour ce parent. Attachement d\'un enfant de test...');
      const childId = new mongoose.Types.ObjectId();
      await elevesCol.insertOne({
        _id: childId,
        nom: parent.nom,
        prenom: 'Youssef',
        dateNaissance: new Date('2015-05-14'),
        sexe: 'M',
        numeroInscription: 'INS-2026-99',
        parent: parent._id,
        noteMedicale: 'Aucune allergie particulière.',
        createdAt: now,
        updatedAt: now
      });
      console.log(`  ✅ Enfant "Youssef ${parent.nom}" créé et rattaché au compte !`);
    } else {
      console.log(`\n👶 Enfant déjà rattaché : ${existingChild.prenom} ${existingChild.nom}`);
    }
  }

  console.log('\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('🎉 COMPTE PARENT PRÊT À L\'EMPLOI !');
  console.log(`   Identifiant / Email : ${parent ? parent.email : 'linouchh@monecole.tn'}`);
  console.log(`   Mot de passe        : ${newPassword}`);
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');

  await mongoose.connection.close();
}

main().catch(err => {
  console.error('❌ Erreur :', err);
  process.exit(1);
});
