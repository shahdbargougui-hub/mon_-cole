const express = require('express');
const router  = express.Router();

const {
  iotGetLocalisations,
  iotUpdatePosition,
  iotGetHistorique,
} = require('../controllers/mapController');

// ════════════════════════════════════════════════════════════════════════════
// IoT Authentication Middleware
// Authenticates IoT devices via X-IOT-KEY header (set IOT_API_KEY in .env).
// This allows hardware devices (GPS trackers, bus modules) to push and
// pull location data without needing a JWT user token.
// ════════════════════════════════════════════════════════════════════════════
const iotAuth = (req, res, next) => {
  const key = req.headers['x-iot-key'];
  const serverKey = process.env.IOT_API_KEY;

  if (!serverKey && process.env.NODE_ENV === 'production') {
    return res.status(500).json({ message: 'Erreur de configuration serveur : IOT_API_KEY non définie.' });
  }

  const expectedKey = serverKey || 'mon-ecole-iot-default-key-2024';

  if (!key || key !== expectedKey) {
    return res.status(401).json({ message: 'Clé IoT invalide ou manquante. Ajoutez le header X-IOT-KEY.' });
  }
  next();
};

router.use(iotAuth);

// ── Lecture positions ──────────────────────────────────────────────────────
router.get('/localisations',                iotGetLocalisations);
router.get('/eleves/:eleveId/historique',    iotGetHistorique);

// ── Mise à jour position (push depuis appareil IoT) ──────────────────────
router.post('/position',                    iotUpdatePosition);

module.exports = router;
