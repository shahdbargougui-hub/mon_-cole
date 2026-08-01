/**
 * Génère un code OTP numérique à 6 chiffres.
 * @returns {string} code à 6 chiffres
 */
const genererCodeOTP = () => {
  return Math.floor(100000 + Math.random() * 900000).toString();
};

module.exports = genererCodeOTP;
