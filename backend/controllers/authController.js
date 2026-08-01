const asyncHandler = require('express-async-handler');
const crypto = require('crypto');
const path = require('path');
const fs = require('fs');
const User = require('../models/User');
const OTP = require('../models/OTP');
const genererToken = require('../utils/generateToken');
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

// @desc   Connexion DIRECTE - sans OTP (OTP seulement à l'inscription)
// @route  POST /api/auth/connexion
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

  if (utilisateur.role === 'parent' && utilisateur.compteValideAdmin === false) {
    res.status(403);
    throw new Error('Votre compte est en attente de validation par la direction. Vous recevrez une notification une fois validé.');
  }

  // Connexion directe - JWT immédiat
  const token = genererToken(utilisateur._id, utilisateur.role);

  res.json({
    token,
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

  res.json({
    token,
    utilisateur: utilisateur.toSafeObject(),
  });
});

// @desc   Connexion Google OAuth
// @route  POST /api/auth/google
const connexionGoogle = asyncHandler(async (req, res) => {
  const { email: reqEmail, nom: reqNom, prenom: reqPrenom, googleId: reqGoogleId, accessToken } = req.body;

  let email = reqEmail ? reqEmail.trim().toLowerCase() : reqEmail;
  let nom = reqNom;
  let prenom = reqPrenom;
  let googleId = reqGoogleId;

  if (accessToken) {
    try {
      const data = await verifierTokenGoogle(accessToken);
      email = data.email ? data.email.trim().toLowerCase() : data.email;
      nom = data.family_name || 'Utilisateur';
      prenom = data.given_name || '';
      googleId = data.id;
    } catch (err) {
      res.status(401);
      throw new Error(`Échec de la vérification du token Google: ${err.message}`);
    }
  }

  if (!email) {
    res.status(400);
    throw new Error('Email requis');
  }

  let utilisateur = await User.findOne({ email });

  if (!utilisateur) {
    utilisateur = await User.create({
      nom: nom || 'Utilisateur',
      prenom: prenom || '',
      email,
      googleId,
      role: 'parent',
      emailVerifie: true, // Google vérifie déjà l'email
    });
  } else {
    if (!utilisateur.googleId) {
      utilisateur.googleId = googleId;
    }
    utilisateur.emailVerifie = true;
    await utilisateur.save();
  }

  const token = genererToken(utilisateur._id, utilisateur.role);

  res.json({
    token,
    utilisateur: utilisateur.toSafeObject(),
  });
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
};
