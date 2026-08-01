const express = require('express');
const router  = express.Router();

const { protect } = require('../middleware/authMiddleware');

const {
  getNotifications,
  marquerLue,
  marquerToutesLues,
  supprimerNotification,
  getCompteurNonLues,
} = require('../controllers/notificationController');

// Toutes les routes nécessitent un JWT valide (tous les rôles)
router.use(protect);

router.get('/',               getNotifications);
router.get('/compteur',       getCompteurNonLues);
router.put('/tout-lire',      marquerToutesLues);
router.put('/:id/lue',        marquerLue);
router.delete('/:id',         supprimerNotification);

module.exports = router;
