const asyncHandler = require('express-async-handler');
const { getAIResponseForUser } = require('../utils/aiService');

/**
 * POST /api/chatbot/message
 * Proxy pour communiquer avec le chatbot AI depuis les clients HTTP (ex: Web Admin Panel).
 */
const sendMessageToChatbot = asyncHandler(async (req, res) => {
  const { message, history } = req.body;

  if (!message) {
    res.status(400);
    throw new Error('Le message est requis');
  }

  // Obtenir la réponse de l'IA
  const reply = await getAIResponseForUser(req.utilisateur, message, history || []);

  res.json({ reply });
});

module.exports = {
  sendMessageToChatbot
};
