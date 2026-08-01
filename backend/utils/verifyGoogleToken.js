const { OAuth2Client } = require('google-auth-library');

const client = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

/**
 * Vérifie un access token Google en interrogeant l'endpoint userinfo de Google.
 * Utilisé pour confirmer que les infos envoyées par le frontend (email, nom...)
 * proviennent bien d'un compte Google authentifié, et pas d'une requête falsifiée.
 *
 * @param {string} accessToken - access token renvoyé par expo-auth-session
 * @returns {Promise<{email: string, given_name: string, family_name: string, id: string}>}
 */
const verifierTokenGoogle = async (accessToken) => {
  const response = await fetch('https://www.googleapis.com/oauth2/v2/userinfo', {
    headers: { Authorization: `Bearer ${accessToken}` },
  });

  if (!response.ok) {
    throw new Error('Token Google invalide ou expiré');
  }

  const data = await response.json();

  if (!data.email) {
    throw new Error('Impossible de récupérer l\'email Google');
  }

  return data;
};

module.exports = verifierTokenGoogle;
