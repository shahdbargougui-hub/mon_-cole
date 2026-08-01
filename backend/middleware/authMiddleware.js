const jwt = require('jsonwebtoken');
const asyncHandler = require('express-async-handler');
const User = require('../models/User');

// Vérifie le JWT envoyé dans le header Authorization et attache l'utilisateur à req
const protect = asyncHandler(async (req, res, next) => {
  let token;

  if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
    token = req.headers.authorization.split(' ')[1];
  }

  if (!token) {
    res.status(401);
    throw new Error('Non autorisé, aucun token fourni');
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.utilisateur = await User.findById(decoded.id).select('-motDePasse');

    if (!req.utilisateur) {
      res.status(401);
      throw new Error('Utilisateur introuvable');
    }

    next();
  } catch (erreur) {
    res.status(401);
    throw new Error('Non autorisé, token invalide ou expiré');
  }
});

// Restreint l'accès à certains rôles uniquement (ex: protect, autoriser('admin'))
const autoriser = (...roles) => {
  return (req, res, next) => {
    if (!roles.includes(req.utilisateur.role)) {
      res.status(403);
      throw new Error(`Accès interdit pour le rôle : ${req.utilisateur.role}`);
    }
    next();
  };
};

module.exports = { protect, autoriser };
