/**
 * geofencing.js
 * Utilitaires de calcul géographique pour le suivi GPS des élèves.
 */

const RAYON_TERRE_M = 6371000; // mètres

/**
 * Calcule la distance entre deux coordonnées GPS (formule de Haversine).
 * @param {number} lat1  Latitude point A
 * @param {number} lng1  Longitude point A
 * @param {number} lat2  Latitude point B
 * @param {number} lng2  Longitude point B
 * @returns {number} Distance en mètres
 */
const calculerDistance = (lat1, lng1, lat2, lng2) => {
  const toRad = (deg) => (deg * Math.PI) / 180;

  const dLat = toRad(lat2 - lat1);
  const dLng = toRad(lng2 - lng1);

  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLng / 2) ** 2;

  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return RAYON_TERRE_M * c;
};

/**
 * Détermine si une position est dans le périmètre de l'école.
 * @param {number} latitude   Position de l'élève
 * @param {number} longitude  Position de l'élève
 * @param {object} perimetre  { latitude, longitude, rayonMetres }
 * @returns {{ estDedans: boolean, distanceMetres: number }}
 */
const verifierGeofencing = (latitude, longitude, perimetre) => {
  const { latitude: latEcole, longitude: lngEcole, rayonMetres } = perimetre;
  const distance = calculerDistance(latitude, longitude, latEcole, lngEcole);
  return {
    estDedans: distance <= rayonMetres,
    distanceMetres: Math.round(distance),
  };
};

/**
 * Récupère les paramètres du périmètre depuis les variables d'environnement.
 * @returns {{ latitude: number, longitude: number, rayonMetres: number }}
 */
const getPerimetreEcole = () => ({
  latitude:    parseFloat(process.env.SCHOOL_LAT)            || 35.52,
  longitude:   parseFloat(process.env.SCHOOL_LNG)            || 9.03,
  rayonMetres: parseInt(process.env.SCHOOL_RADIUS_METERS, 10) || 200,
});

/**
 * Vérifie si l'heure actuelle est dans une plage horaire de suivi actif.
 * @param {Array} plagesHoraires  [{ heureDebut, heureFin, jours }]
 * @returns {boolean}
 */
const estDansPlageHoraire = (plagesHoraires = []) => {
  if (!plagesHoraires.length) return true; // si aucune plage définie → suivi permanent

  const now   = new Date();
  const jours = ['Dimanche', 'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'];
  const jourActuel = jours[now.getDay()];
  const heureActuelle = `${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}`;

  return plagesHoraires.some(({ heureDebut, heureFin, jours: joursPlage }) => {
    const jourOk = joursPlage.includes(jourActuel);
    const heureOk = heureActuelle >= heureDebut && heureActuelle <= heureFin;
    return jourOk && heureOk;
  });
};

module.exports = { calculerDistance, verifierGeofencing, getPerimetreEcole, estDansPlageHoraire };
