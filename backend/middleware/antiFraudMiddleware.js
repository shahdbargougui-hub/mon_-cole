/**
 * Middleware anti-fraude et modération de contenu.
 *
 * Rôle :
 * Intercepte les requêtes d'envoi de messages entre parents et enseignants pour
 * analyser le texte via le moteur d'anti-fraude (`antiFraud.js`). Si des mots-clés
 * ou expressions suspectes sont détectés ("Jaala", "Hija", "Sous la table", "بدل النوت", etc.),
 * le payload est marqué avec `isFlagged = true` et `analyseAntiFraude`, et une alerte
 * Socket.io `fraud_warning` est émise aux administrateurs.
 *
 * Paramètres attendus :
 * @param {object} req - Objet requête Express contenant `req.body.contenu` ou `req.body.message`.
 * @param {object} res - Objet réponse Express.
 * @param {function} next - Fonction de passage au middleware suivant.
 *
 * Valeur de retour :
 * Appelle `next()` pour continuer la requête, en enrichissant `req.body` avec les données de modération.
 *
 * Effets de bord / Cas d'erreur :
 * Ne bloque pas brutalement le message mais le marque `isFlagged: true` et injecte un avertissement
 * système si la sévérité est élevée.
 */
const { analyserMessage, getMessageAvertissement, genererDescriptionAlerte } = require('../utils/antiFraud');

const analyserSuspicionCorruption = (req, res, next) => {
  try {
    const texte = req.body.contenu || req.body.message || '';
    if (!texte || typeof texte !== 'string') {
      return next();
    }

    const resultatAnalyse = analyserMessage(texte);

    if (resultatAnalyse.suspect) {
      req.body.isFlagged = true;
      req.body.analyseAntiFraude = resultatAnalyse;
      
      // Placer en quarantaine si la sévérité est élevée ou critique
      if (['high', 'critical'].includes(resultatAnalyse.severite)) {
        req.body.isQuarantined = true;
      }

      // Injecter le message d'avertissement si la sévérité est medium, high ou critical
      if (['medium', 'high', 'critical'].includes(resultatAnalyse.severite)) {
        req.body.avertissementSysteme = getMessageAvertissement();
      }

      // Émettre une alerte Socket.io si le serveur Socket est disponible
      const io = req.app.get('io');
      if (io) {
        io.emit('fraud_warning', {
          expediteurId: req.utilisateur?._id,
          expediteurNom: req.utilisateur ? `${req.utilisateur.prenom} ${req.utilisateur.nom}` : 'Utilisateur',
          score: resultatAnalyse.score,
          severite: resultatAnalyse.severite,
          motsCles: resultatAnalyse.motsClesDetectes,
          horodatage: new Date(),
        });
      }
    } else {
      req.body.isFlagged = false;
    }

    next();
  } catch (erreur) {
    console.error('Erreur dans le middleware anti-fraude :', erreur);
    // En cas d'erreur de modération, on laisse passer sans bloquer la requête
    next();
  }
};

module.exports = { analyserSuspicionCorruption };
