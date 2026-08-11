const asyncHandler = require('express-async-handler');
const crypto = require('crypto');
const path = require('path');
const fs = require('fs');
const jwt = require('jsonwebtoken');
const User = require('../models/User');
const OTP = require('../models/OTP');
const TokenBlacklist = require('../models/TokenBlacklist');
const { genererToken, genererRefreshToken } = require('../utils/generateToken');
const genererCodeOTP = require('../utils/generateOTP');
const envoyerEmail = require('../utils/sendEmail');
const verifierTokenGoogle = require('../utils/verifyGoogleToken');

// @desc   Inscription - envoie OTP une seule fois
// @route  POST /api/auth/inscription
const inscription = asyncHandler(async (req, res) => {
  const {
    // Common
    email, motDePasse, role,
    // Professeur fields
    nom, prenom, telephone, matiere, classes,
    // Parent fields (père + mère)
    nomPere, prenomPere, telephonePere,
    nomMere, prenomMere, telephoneMere,
    // Parent residence
    ville, adresseDomicile, coordGPS,
    dossierEleve,
  } = req.body;

  if (!email || !motDePasse || !role) {
    res.status(400);
    throw new Error('Email, mot de passe et rôle sont obligatoires');
  }

  // Role-specific required fields
  if (role === 'professeur' && (!nom || !prenom)) {
    res.status(400);
    throw new Error('Nom et prénom obligatoires pour un professeur');
  }
  if (role === 'parent' && (!prenomPere || !nomPere || !prenomMere || !nomMere)) {
    res.status(400);
    throw new Error('Les noms et prénoms du père et de la mère sont obligatoires');
  }

  const utilisateurExiste = await User.findOne({ email });
  if (utilisateurExiste) {
    res.status(400);
    throw new Error('Un compte avec cet email existe déjà');
  }

  // Build user data depending on role
  const userData = {
    email, motDePasse, role,
    emailVerifie: false,
  };

  if (role === 'parent') {
    Object.assign(userData, {
      nom:      nomPere,
      prenom:   prenomPere,
      telephone: telephonePere,
      nomPere, prenomPere, telephonePere,
      nomMere, prenomMere, telephoneMere,
      ville, adresseDomicile, coordGPS,
      dossierEleve,
    });
  } else {
    Object.assign(userData, {
      nom, prenom, telephone, matiere, classes,
    });
  }

  const utilisateur = await User.create(userData);

  // Send verification OTP — wrapped so email failure doesn't block registration
  try {
    const code = genererCodeOTP();
    await OTP.create({ email, code, type: 'verification' });

    await envoyerEmail({
      to: email,
      sujet: 'Vérification de votre compte - Plateforme Éducative',
      html: `
        <div style="font-family: Arial, sans-serif; max-width: 500px; margin: auto; padding: 32px; background: #f0f7ff; border-radius: 16px;">
          <h2 style="color: #1E3A8A; text-align: center;">🏫 Plateforme Éducative</h2>
          <p>Bonjour <strong>${userData.prenom || userData.prenomPere || 'utilisateur'}</strong>,</p>
          <p>Votre code de vérification est :</p>
          <div style="background: #1E3A8A; color: white; font-size: 32px; font-weight: bold; text-align: center; padding: 20px; border-radius: 12px; letter-spacing: 8px;">
            ${code}
          </div>
          <p style="color: #666; margin-top: 16px;">Ce code expire dans <strong>10 minutes</strong>.</p>
          <p style="color: #666; font-size: 12px;">Vous ne devrez le saisir qu'une seule fois.</p>
        </div>
      `,
    });
  } catch (emailErr) {
    console.error('⚠️ Email non envoyé :', emailErr.message);
    // Continue — account created, OTP may have been saved
  }

  res.status(201).json({
    message: 'Compte créé. Vérifiez votre email pour activer votre compte.',
    email,
    requiresOTP: true,
  });
});

/**
 * Authentifie un utilisateur (Admin, Professeur, Parent) avec son email et son mot de passe.
 * 
 * Rôle :
 *   Vérifie l'adresse e-mail, le mot de passe, la validation de l'adresse e-mail par OTP,
 *   et s'assure que le dossier du parent a été validé par la direction avant d'accorder le jeton JWT.
 * 
 * Paramètres (req.body) :
 *   - email {string} : Adresse e-mail de l'utilisateur.
 *   - motDePasse {string} : Mot de passe associé.
 * 
 * Retour (res) :
 *   - HTTP 200 avec jeton d'accès (token), jeton de rafraîchissement (refreshToken) et objet utilisateur sécurisé.
 * 
 * Cas d'erreur :
 *   - HTTP 400 : Identifiants manquants.
 *   - HTTP 401 : Email ou mot de passe incorrect.
 *   - HTTP 403 : E-mail non vérifié via OTP ou compte parent non validé par l'administration.
 */
const connexion = asyncHandler(async (req, res) => {
  let { email, motDePasse } = req.body;

  if (!email || !motDePasse) {
    res.status(400);
    throw new Error('Email et mot de passe requis');
  }

  email = email.trim().toLowerCase();

  const utilisateur = await User.findOne({ email });

  if (!utilisateur || !(await utilisateur.verifierMotDePasse(motDePasse))) {
    res.status(401);
    throw new Error('Email ou mot de passe incorrect');
  }

  if (!utilisateur.emailVerifie) {
    res.status(403);
    throw new Error('Compte non vérifié. Vérifiez votre email pour le code OTP ou demandez un nouveau code.');
  }

  // Seul le compte dont le dossier d'inscription est validé par la direction peut se connecter
  if (utilisateur.role === 'parent' && utilisateur.compteValideAdmin === false) {
    res.status(403);
    throw new Error('Votre compte est en attente de validation par la direction. Vous recevrez une notification par email une fois votre dossier accepté.');
  }

  const token = genererToken(utilisateur._id, utilisateur.role);
  const refreshToken = genererRefreshToken(utilisateur._id);

  res.json({
    token,
    refreshToken,
    utilisateur: utilisateur.toSafeObject(),
  });
});

// @desc   Renvoyer OTP de vérification (inscription)
// @route  POST /api/auth/renvoyer-otp-verification
const renvoyerOTPVerification = asyncHandler(async (req, res) => {
  const { email } = req.body;

  const utilisateur = await User.findOne({ email });
  if (!utilisateur) {
    res.status(404);
    throw new Error('Aucun compte associé à cet email');
  }

  if (utilisateur.emailVerifie) {
    res.status(400);
    throw new Error('Cet email est déjà vérifié');
  }

  // Supprimer les anciens OTP de vérification et en créer un nouveau
  await OTP.deleteMany({ email, type: 'verification' });
  const code = genererCodeOTP();
  await OTP.create({ email, code, type: 'verification' });

  await envoyerEmail({
    to: email,
    sujet: 'Nouveau code de vérification - Plateforme Éducative',
    html: `
      <div style="font-family: Arial, sans-serif; max-width: 500px; margin: auto; padding: 32px; background: #f0f7ff; border-radius: 16px;">
        <h2 style="color: #1E3A8A; text-align: center;">🏫 Plateforme Éducative</h2>
        <p>Bonjour <strong>${utilisateur.prenom || utilisateur.prenomPere || 'utilisateur'}</strong>,</p>
        <p>Votre nouveau code de vérification est :</p>
        <div style="background: #1E3A8A; color: white; font-size: 32px; font-weight: bold; text-align: center; padding: 20px; border-radius: 12px; letter-spacing: 8px;">
          ${code}
        </div>
        <p style="color: #666; margin-top: 16px;">Ce code expire dans <strong>10 minutes</strong>.</p>
        <p style="color: #666; font-size: 12px;">Vous ne devrez le saisir qu'une seule fois.</p>
      </div>
    `,
  });

  res.json({ message: 'Nouveau code de vérification envoyé par email.', email });
});

// @desc   Verification OTP (inscription uniquement)
// @route  POST /api/auth/verifier-otp
const verifierOTP = asyncHandler(async (req, res) => {
  const { email, code } = req.body;

  const otpRecord = await OTP.findOne({
    email,
    code,
    utilise: false,
    type: 'verification',
  });

  if (!otpRecord || otpRecord.expireA < new Date()) {
    res.status(400);
    throw new Error('Code invalide ou expiré');
  }

  otpRecord.utilise = true;
  await otpRecord.save();

  // Marquer l'email comme verifie
  const utilisateur = await User.findOneAndUpdate(
    { email },
    { emailVerifie: true },
    { new: true }
  );

  if (!utilisateur) {
    res.status(404);
    throw new Error('Utilisateur introuvable');
  }

  if (utilisateur.role === 'parent') {
    utilisateur.compteValideAdmin = false;
  } else if (utilisateur.role === 'professeur') {
    utilisateur.compteValideAdmin = true;
  }
  await utilisateur.save();

  if (utilisateur.role === 'parent' && !utilisateur.compteValideAdmin) {
    return res.json({
      message: 'Votre email est vérifié. Votre compte est en attente de validation par la direction. Vous recevrez une notification une fois validé.',
      utilisateur: utilisateur.toSafeObject(),
    });
  }

  const token = genererToken(utilisateur._id, utilisateur.role);
  const refreshToken = genererRefreshToken(utilisateur._id);

  res.json({
    token,
    refreshToken,
    utilisateur: utilisateur.toSafeObject(),
  });
});

/**
 * Authentifie un utilisateur via Google OAuth2 après vérification stricte du jeton Google.
 * 
 * Rôle :
 *   Valide le jeton d'accès Google auprès des serveurs Google, crée ou associe le compte parent,
 *   et vérifie impérativement que la direction a approuvé le dossier d'inscription avant de délivrer le jeton d'accès.
 * 
 * Paramètres (req.body) :
 *   - accessToken {string} : Jeton d'accès délivré par Google OAuth.
 * 
 * Retour (res) :
 *   - HTTP 200 avec jetons JWT et informations de l'utilisateur si le dossier est validé.
 * 
 * Cas d'erreur :
 *   - HTTP 400 : Jeton Google manquant ou email introuvable.
 *   - HTTP 401 : Jeton Google invalide ou rejeté.
 *   - HTTP 403 : Compte parent non validé par la direction.
 */
const connexionGoogle = asyncHandler(async (req, res) => {
  const { accessToken } = req.body;

  if (!accessToken) {
    res.status(400);
    throw new Error('Un jeton d\'accès Google (accessToken) valide est obligatoire');
  }

  let data;
  try {
    data = await verifierTokenGoogle(accessToken);
  } catch (err) {
    res.status(401);
    throw new Error(`Échec de la vérification du jeton Google : ${err.message}`);
  }

  const email = data.email ? data.email.trim().toLowerCase() : null;
  if (!email) {
    res.status(400);
    throw new Error('Adresse e-mail introuvable dans le jeton Google');
  }

  const nom = data.family_name || 'Utilisateur';
  const prenom = data.given_name || '';
  const googleId = data.id;

  let utilisateur = await User.findOne({ email });

  if (!utilisateur) {
    utilisateur = await User.create({
      nom,
      prenom,
      email,
      googleId,
      role: 'parent',
      emailVerifie: true,
      compteValideAdmin: false,
    });
  } else {
    if (!utilisateur.googleId) {
      utilisateur.googleId = googleId;
    }
    utilisateur.emailVerifie = true;
    await utilisateur.save();
  }

  // Blocage si le compte parent n'a pas été approuvé par la direction
  if (utilisateur.role === 'parent' && utilisateur.compteValideAdmin === false) {
    res.status(403);
    throw new Error('Votre compte est en attente de validation par la direction. Vous recevrez une notification par email une fois votre dossier accepté.');
  }

  const token = genererToken(utilisateur._id, utilisateur.role);
  const refreshToken = genererRefreshToken(utilisateur._id);

  res.json({
    token,
    refreshToken,
    utilisateur: utilisateur.toSafeObject(),
  });
});

// @desc   Déconnexion (Révocation du jeton JWT courant)
// @route  POST /api/auth/deconnexion
const deconnexion = asyncHandler(async (req, res) => {
  const token = req.token;
  if (token) {
    try {
      const decoded = jwt.decode(token);
      const expireA = decoded && decoded.exp ? new Date(decoded.exp * 1000) : new Date(Date.now() + 24 * 3600 * 1000);
      await TokenBlacklist.create({ token, expireA });
    } catch (err) {
      console.error('Erreur lors de la mise en liste noire du token:', err.message);
    }
  }
  res.json({ message: 'Déconnexion réussie. Jeton révoqué.' });
});

// @desc   Rafraîchir le jeton d'accès avec un Refresh Token
// @route  POST /api/auth/rafraichir-token
const rafraichirToken = asyncHandler(async (req, res) => {
  const { refreshToken } = req.body;
  if (!refreshToken) {
    res.status(400);
    throw new Error('Refresh token obligatoire');
  }

  try {
    const decoded = jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET || process.env.JWT_SECRET);
    if (decoded.type !== 'refresh') {
      res.status(401);
      throw new Error('Jeton invalide pour le rafraîchissement');
    }

    const utilisateur = await User.findById(decoded.id);
    if (!utilisateur) {
      res.status(401);
      throw new Error('Utilisateur non trouvé');
    }

    const nouveauToken = genererToken(utilisateur._id, utilisateur.role);
    const nouveauRefreshToken = genererRefreshToken(utilisateur._id);

    res.json({
      token: nouveauToken,
      refreshToken: nouveauRefreshToken,
    });
  } catch (err) {
    res.status(401);
    throw new Error('Refresh token invalide ou expiré');
  }
});

// @desc   Mot de passe oublié - envoie OTP reset
// @route  POST /api/auth/mot-de-passe-oublie
const motDePasseOublie = asyncHandler(async (req, res) => {
  const { email } = req.body;

  const utilisateur = await User.findOne({ email });
  if (!utilisateur) {
    res.status(404);
    throw new Error('Aucun compte associé à cet email');
  }

  // Envoyer OTP de reinitialisation
  await OTP.deleteMany({ email, type: 'reinitialisation' });
  const code = genererCodeOTP();
  await OTP.create({ email, code, type: 'reinitialisation' });

  await envoyerEmail({
    to: email,
    sujet: 'Réinitialisation de mot de passe - Plateforme Éducative',
    html: `
      <div style="font-family: Arial, sans-serif; max-width: 500px; margin: auto; padding: 32px; background: #f0f7ff; border-radius: 16px;">
        <h2 style="color: #1E3A8A; text-align: center;">🔒 Réinitialisation</h2>
        <p>Votre code de réinitialisation :</p>
        <div style="background: #1E3A8A; color: white; font-size: 32px; font-weight: bold; text-align: center; padding: 20px; border-radius: 12px; letter-spacing: 8px;">
          ${code}
        </div>
        <p style="color: #666;">Expire dans <strong>10 minutes</strong>.</p>
      </div>
    `,
  });

  res.json({ message: 'Code de réinitialisation envoyé par email.', email });
});

// @desc   Reinitialiser le mot de passe avec OTP
// @route  POST /api/auth/reinitialiser-mot-de-passe
const reinitialiserMotDePasse = asyncHandler(async (req, res) => {
  const { email, code, nouveauMotDePasse } = req.body;

  const otpRecord = await OTP.findOne({
    email,
    code,
    utilise: false,
    type: 'reinitialisation',
  });

  if (!otpRecord || otpRecord.expireA < new Date()) {
    res.status(400);
    throw new Error('Code invalide ou expiré');
  }

  otpRecord.utilise = true;
  await otpRecord.save();

  const utilisateur = await User.findOne({ email });
  utilisateur.motDePasse = nouveauMotDePasse;
  await utilisateur.save();

  res.json({ message: 'Mot de passe réinitialisé avec succès.' });
});

// @desc   Changer le mot de passe (utilisateur connecté)
// @route  PUT /api/auth/changer-mot-de-passe
const changerMotDePasse = asyncHandler(async (req, res) => {
  const { ancienMotDePasse, nouveauMotDePasse } = req.body;
  const utilisateur = await User.findById(req.utilisateur._id);

  if (!(await utilisateur.verifierMotDePasse(ancienMotDePasse))) {
    res.status(401);
    throw new Error('Mot de passe actuel incorrect');
  }

  utilisateur.motDePasse = nouveauMotDePasse;
  await utilisateur.save();

  res.json({ message: 'Mot de passe changé avec succès.' });
});

// @desc   Profil utilisateur connecte
// @route  GET /api/auth/moi
const monProfil = asyncHandler(async (req, res) => {
  res.json(req.utilisateur.toSafeObject ? req.utilisateur.toSafeObject() : req.utilisateur);
});

// @desc   Mettre a jour le profil
// @route  PUT /api/auth/profil
const mettreAJourProfil = asyncHandler(async (req, res) => {
  const utilisateur = await User.findById(req.utilisateur._id);
  if (!utilisateur) {
    res.status(404);
    throw new Error('Utilisateur introuvable');
  }

  const fields = [
    'nom', 'prenom', 'telephone', 'ville', 'adresseDomicile', 'coordGPS', 'matiere', 'classes',
    'nomPere', 'prenomPere', 'telephonePere', 'nomMere', 'prenomMere', 'telephoneMere'
  ];
  fields.forEach(f => {
    if (req.body[f] !== undefined) utilisateur[f] = req.body[f];
  });

  // Suppression de la photo si demandée
  if (req.body.supprimerPhoto === 'true' || req.body.photoProfil === null || req.body.photoProfil === '') {
    if (utilisateur.photoProfil) {
      try {
        const filePath = path.join(__dirname, '..', utilisateur.photoProfil);
        if (fs.existsSync(filePath)) {
          fs.unlinkSync(filePath);
        }
      } catch (err) {
        console.error('Error deleting profile photo:', err.message);
      }
      utilisateur.photoProfil = '';
    }
  }

  // Ajout / Remplacement de la photo
  if (req.file) {
    if (utilisateur.photoProfil) {
      try {
        const filePath = path.join(__dirname, '..', utilisateur.photoProfil);
        if (fs.existsSync(filePath)) {
          fs.unlinkSync(filePath);
        }
      } catch (err) {
        console.error('Error deleting old profile photo:', err.message);
      }
    }
    utilisateur.photoProfil = `/uploads/photos/${req.file.filename}`;
  }

  const userMisAJour = await utilisateur.save();
  res.json(userMisAJour.toSafeObject());
});

module.exports = {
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
};
