const mongoose = require('mongoose');

/**
 * Établit la connexion à la base de données MongoDB (Atlas dans le cloud ou instance locale).
 *
 * @returns {Promise<void>} Ne retourne rien, configure l'instance globale de Mongoose.
 * @throws {Error} Affiche un message explicatif en cas d'échec de connexion ou d'identifiants incorrects.
 */
const connecterDB = async () => {
  const uri = process.env.MONGO_URI || 'mongodb://localhost:27017/mon_ecole';

  try {
    const options = {
      serverSelectionTimeoutMS: 8000,
    };

    // Si nous utilisons une connexion distante Atlas (mongodb+srv), autoriser les certificats TLS Windows
    if (uri.startsWith('mongodb+srv://') || uri.includes('mongodb.net')) {
      options.tls = true;
      options.tlsAllowInvalidCertificates = true;
    }

    const conn = await mongoose.connect(uri, options);
    console.log(`✅ MongoDB connecté : ${conn.connection.host}`);
  } catch (erreur) {
    console.error(`\n❌ Erreur de connexion MongoDB : ${erreur.message}`);

    if (erreur.message.includes('authentication failed') || erreur.message.includes('bad auth')) {
      console.error('💡 Cause : Le nom d\'utilisateur ou le mot de passe dans MONGO_URI (.env) est incorrect.');
      console.error('   👉 Rendez-vous dans MongoDB Atlas > Database Access > Database Users pour vérifier ou réinitialiser le mot de passe.');
    } else if (erreur.message.includes('whitelisted') || erreur.message.includes('Could not connect to any servers')) {
      console.error('💡 Cause : Problème d\'accès réseau ou adresse IP non autorisée sur MongoDB Atlas.');
      console.error('   👉 Rendez-vous dans MongoDB Atlas > Network Access pour ajouter votre adresse IP (ou 0.0.0.0/0).');
    }

    process.exit(1);
  }
};

module.exports = connecterDB;

