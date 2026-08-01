const express = require('express');
const router  = express.Router();
const { protect, autoriser } = require('../middleware/authMiddleware');

const {
  getParentsLocations,
  getSchoolInfo,
  getMapStats,
} = require('../controllers/mapController');

// All map routes require valid JWT + admin role
router.use(protect, autoriser('admin'));

// ── Carte des parents ──────────────────────────────────────────────────────
router.get('/parents',  getParentsLocations);
router.get('/ecole',    getSchoolInfo);
router.get('/stats',    getMapStats);

module.exports = router;
