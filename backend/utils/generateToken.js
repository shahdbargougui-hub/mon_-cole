const jwt = require('jsonwebtoken');

/**
 * Génère un JWT signé contenant l'id et le rôle de l'utilisateur.
 * @param {string} id - ObjectId Mongo de l'utilisateur
 * @param {string} role - rôle de l'utilisateur (admin / professeur / parent)
 * @returns {string} token JWT
 */
const genererToken = (id, role) => {
  return jwt.sign({ id, role }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || '30d',
  });
};

module.exports = genererToken;
