const express = require('express');
const router = express.Router();
const { protect } = require('../middleware/authMiddleware');
const { uploadPhoto } = require('../middleware/uploadMiddleware');
const {
  inscription,
  connexion,
  verifierOTP,
  renvoyerOTPVerification,
  connexionGoogle,
  motDePasseOublie,
  reinitialiserMotDePasse,
  changerMotDePasse,
  monProfil,
  mettreAJourProfil,
  deconnexion,
  rafraichirToken,
} = require('../controllers/authController');

// Routes publiques
router.post('/inscription', inscription);
router.post('/connexion', connexion);
router.post('/verifier-otp', verifierOTP);
router.post('/renvoyer-otp-verification', renvoyerOTPVerification);
router.post('/google', connexionGoogle);
router.post('/mot-de-passe-oublie', motDePasseOublie);
router.post('/reinitialiser-mot-de-passe', reinitialiserMotDePasse);
router.post('/rafraichir-token', rafraichirToken);

// Routes protégées (nécessitent un token JWT valide)
router.post('/deconnexion', protect, deconnexion);
router.put('/changer-mot-de-passe', protect, changerMotDePasse);
router.get('/moi', protect, monProfil);
router.put('/profil', protect, uploadPhoto.single('photo'), mettreAJourProfil);

module.exports = router;
