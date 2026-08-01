const asyncHandler = require('express-async-handler');
const User         = require('../models/User');
const Localisation = require('../models/Localisation');
const Eleve        = require('../models/Eleve');
const { verifierGeofencing, getPerimetreEcole, calculerDistance } = require('../utils/geofencing');

// ════════════════════════════════════════════════════════════════════════════
// ADMIN — Carte des parents (coordonnées GPS)
// ════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/admin/carte/parents
 * Retourne tous les parents ayant des coordonnées GPS enregistrées.
 * Utilisé par le dashboard admin pour afficher la carte.
 */
const getParentsLocations = asyncHandler(async (req, res) => {
  const parents = await User.find({
    role: 'parent',
    coordGPS: { $exists: true, $ne: '', $ne: null },
  }).select('prenomPere nomPere prenomMere nomMere email telephonePere ville adresseDomicile coordGPS emailVerifie createdAt');

  const perimetre = getPerimetreEcole();

  const localisations = parents.map(p => {
    const [lat, lng] = (p.coordGPS || '').split(',').map(Number);
    if (isNaN(lat) || isNaN(lng)) return null;

    const distance = calculerDistance(lat, lng, perimetre.latitude, perimetre.longitude);

    return {
      _id:          p._id,
      nom:          `${p.prenomPere || ''} ${p.nomPere || ''}`.trim(),
      nomMere:      `${p.prenomMere || ''} ${p.nomMere || ''}`.trim(),
      email:        p.email,
      telephone:    p.telephonePere,
      ville:        p.ville,
      adresse:      p.adresseDomicile,
      latitude:     lat,
      longitude:    lng,
      coordGPS:     p.coordGPS,
      emailVerifie: p.emailVerifie,
      inscritLe:    p.createdAt,
      distanceEcoleMetres: Math.round(distance),
      dansPerimetre: distance <= perimetre.rayonMetres,
    };
  }).filter(Boolean);

  res.json({
    total: localisations.length,
    perimetre,
    localisations,
  });
});

/**
 * GET /api/admin/carte/ecole
 * Retourne les coordonnées et le périmètre de l'école.
 */
const getSchoolInfo = asyncHandler(async (req, res) => {
  const perimetre = getPerimetreEcole();
  res.json({
    ecole: {
      latitude:    perimetre.latitude,
      longitude:   perimetre.longitude,
      rayonMetres: perimetre.rayonMetres,
    },
  });
});

/**
 * GET /api/admin/carte/stats
 * Statistiques de la carte (nombre de parents avec/sans GPS, distance moyenne, etc.)
 */
const getMapStats = asyncHandler(async (req, res) => {
  const totalParents    = await User.countDocuments({ role: 'parent' });
  const parentsAvecGPS  = await User.countDocuments({
    role: 'parent', coordGPS: { $exists: true, $ne: '', $ne: null },
  });
  const parentsSansGPS  = totalParents - parentsAvecGPS;

  const perimetre = getPerimetreEcole();

  // Compute average distance for parents with GPS
  const parentsGPS = await User.find({
    role: 'parent', coordGPS: { $exists: true, $ne: '', $ne: null },
  }).select('coordGPS');

  let totalDistance = 0;
  let validCount   = 0;
  let dansPerimetre = 0;

  parentsGPS.forEach(p => {
    const [lat, lng] = (p.coordGPS || '').split(',').map(Number);
    if (!isNaN(lat) && !isNaN(lng)) {
      const d = calculerDistance(lat, lng, perimetre.latitude, perimetre.longitude);
      totalDistance += d;
      validCount++;
      if (d <= perimetre.rayonMetres) dansPerimetre++;
    }
  });

  res.json({
    totalParents,
    parentsAvecGPS,
    parentsSansGPS,
    distanceMoyenneMetres: validCount > 0 ? Math.round(totalDistance / validCount) : 0,
    parentsDansPerimetre:  dansPerimetre,
    parentsHorsPerimetre:  validCount - dansPerimetre,
    perimetre,
  });
});

// ════════════════════════════════════════════════════════════════════════════
// IOT — Endpoints pour les appareils IoT (boîtiers GPS bus, etc.)
// ════════════════════════════════════════════════════════════════════════════

/**
 * GET /api/iot/localisations
 * Retourne les positions GPS des parents et de l'école.
 * Authentifié via header X-IOT-KEY (défini dans .env).
 */
const iotGetLocalisations = asyncHandler(async (req, res) => {
  const parents = await User.find({
    role: 'parent',
    coordGPS: { $exists: true, $ne: '', $ne: null },
  }).select('prenomPere nomPere coordGPS ville');

  const perimetre = getPerimetreEcole();

  const points = parents.map(p => {
    const [lat, lng] = (p.coordGPS || '').split(',').map(Number);
    if (isNaN(lat) || isNaN(lng)) return null;
    return {
      id:    p._id,
      nom:   `${p.prenomPere || ''} ${p.nomPere || ''}`.trim(),
      lat,
      lng,
      ville: p.ville || '',
    };
  }).filter(Boolean);

  res.json({
    ecole: {
      lat: perimetre.latitude,
      lng: perimetre.longitude,
      rayon: perimetre.rayonMetres,
    },
    parents: points,
    timestamp: new Date().toISOString(),
  });
});

/**
 * POST /api/iot/position
 * Reçoit une mise à jour de position d'un appareil IoT.
 * Body: { eleveId, latitude, longitude, precision, source }
 */
const iotUpdatePosition = asyncHandler(async (req, res) => {
  const { eleveId, latitude, longitude, precision, source } = req.body;

  if (!eleveId || latitude == null || longitude == null) {
    res.status(400);
    throw new Error('eleveId, latitude et longitude sont requis');
  }

  const eleve = await Eleve.findById(eleveId);
  if (!eleve) { res.status(404); throw new Error('Élève introuvable'); }

  const perimetre = getPerimetreEcole();
  const { estDedans, distanceMetres } = verifierGeofencing(latitude, longitude, perimetre);

  // Upsert localisation
  let loc = await Localisation.findOne({ eleve: eleveId });
  if (!loc) {
    loc = new Localisation({ eleve: eleveId });
  }

  loc.positionActuelle = {
    latitude, longitude,
    precision: precision || 0,
    horodatage: new Date(),
  };
  loc.estDansPerimetre = estDedans;
  loc.source = source || 'boitier_bus';

  // Push to historique (keep last 100 points)
  loc.historique.push({
    latitude, longitude,
    horodatage: new Date(),
    precision: precision || 0,
    estDansPerimetre: estDedans,
  });
  if (loc.historique.length > 100) {
    loc.historique = loc.historique.slice(-100);
  }

  // Track entry/exit events
  if (estDedans && !loc.derniereEntree) {
    loc.derniereEntree = new Date();
    loc.alertesFranchissement.push({ type: 'entree', horodatage: new Date() });
  } else if (!estDedans && loc.estDansPerimetre) {
    loc.derniereSortie = new Date();
    loc.alertesFranchissement.push({ type: 'sortie', horodatage: new Date() });
  }

  await loc.save();

  // Broadcast via Socket.io if available
  const io = req.app.get('io');
  if (io) {
    io.to(`suivi:${eleveId}`).emit('positionEleve', {
      eleveId, latitude, longitude, precision,
      estDansPerimetre: estDedans,
      distanceMetres,
      horodatage: new Date(),
      source: source || 'boitier_bus',
    });
  }

  res.json({
    message: 'Position mise à jour',
    estDansPerimetre: estDedans,
    distanceMetres,
  });
});

/**
 * GET /api/iot/eleves/:eleveId/historique
 * Retourne l'historique de positions pour un élève.
 */
const iotGetHistorique = asyncHandler(async (req, res) => {
  const loc = await Localisation.findOne({ eleve: req.params.eleveId })
    .populate('eleve', 'nom prenom');

  if (!loc) {
    return res.json({ historique: [], positionActuelle: null });
  }

  res.json({
    eleveId:          req.params.eleveId,
    positionActuelle: loc.positionActuelle,
    estDansPerimetre: loc.estDansPerimetre,
    historique:       loc.historique.slice(-50), // last 50 points
    alertes:          loc.alertesFranchissement.slice(-20),
  });
});

module.exports = {
  // Admin
  getParentsLocations,
  getSchoolInfo,
  getMapStats,
  // IoT
  iotGetLocalisations,
  iotUpdatePosition,
  iotGetHistorique,
};
