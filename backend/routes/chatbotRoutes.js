const express = require('express');
const router  = express.Router();
const { protect } = require('../middleware/authMiddleware');
const { sendMessageToChatbot } = require('../controllers/chatbotController');

// Protection : toutes les requêtes nécessitent d'être connecté
router.use(protect);

router.post('/message', sendMessageToChatbot);

module.exports = router;
