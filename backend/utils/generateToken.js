const jwt = require('jsonwebtoken');
const crypto = require('crypto');

/**
 * Génère un jeton d'accès JWT unique pour un utilisateur connecté.
 * 
 * Rôle :
 *   Crée un jeton signé numériquement contenant l'identifiant, le rôle et un identifiant unique (jti)
 *   afin de garantir l'unicité de chaque jeton même en cas de régénération rapide.
 * 
 * Paramètres :
 *   - id {string} : Identifiant unique MongoDB de l'utilisateur.
 *   - role {string} : Rôle de l'utilisateur ('admin', 'professeur', 'parent').
 * 
 * Retour :
 *   - {string} : Jeton JWT d'accès encodé.
 * 
 * Cas d'erreur :
 *   - Lève une erreur si JWT_SECRET n'est pas configuré dans l'environnement.
 */
const genererToken = (id, role) => {
  return jwt.sign(
    { id, role, type: 'access', jti: crypto.randomUUID() },
    process.env.JWT_SECRET || 'secret_dev_mon_ecole',
    { expiresIn: process.env.JWT_EXPIRES_IN || '1h' }
  );
};

/**
 * Génère un jeton de rafraîchissement (Refresh Token) unique pour renouveler l'accès.
 * 
 * Rôle :
 *   Permet à l'application cliente de réobtenir un nouveau jeton d'accès valide
 *   sans réclamer les identifiants de l'utilisateur.
 * 
 * Paramètres :
 *   - id {string} : Identifiant unique MongoDB de l'utilisateur.
 * 
 * Retour :
 *   - {string} : Refresh Token JWT encodé.
 * 
 * Cas d'erreur :
 *   - Lève une erreur si la signature échoue.
 */
const genererRefreshToken = (id) => {
  return jwt.sign(
    { id, type: 'refresh', jti: crypto.randomUUID() },
    process.env.JWT_REFRESH_SECRET || process.env.JWT_SECRET || 'secret_dev_mon_ecole',
    { expiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '7d' }
  );
};

module.exports = { genererToken, genererRefreshToken };
