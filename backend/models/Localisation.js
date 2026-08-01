const mongoose = require('mongoose');

const localisationSchema = new mongoose.Schema(
  {
    eleve: { type: mongoose.Schema.Types.ObjectId, ref: 'Eleve', required: true },

    // Position actuelle
    positionActuelle: {
      latitude:  { type: Number },
      longitude: { type: Number },
      precision: { type: Number }, // mètres
      horodatage: { type: Date, default: Date.now },
    },

    // Historique de trajet (dernières 24h ou selon config)
    historique: [
      {
        latitude:   { type: Number },
        longitude:  { type: Number },
        horodatage: { type: Date },
        precision:  { type: Number },
        vitesse:    { type: Number }, // km/h (optionnel si GPS avancé)
        estDansPerimetre: { type: Boolean }, // calculé côté serveur
      },
    ],

    // Geofencing — périmètre école (récupéré depuis .env)
    perimetreEcole: {
      latitude:     { type: Number, default: parseFloat(process.env.SCHOOL_LAT) || 35.52 },
      longitude:    { type: Number, default: parseFloat(process.env.SCHOOL_LNG) || 9.03 },
      rayonMetres:  { type: Number, default: parseInt(process.env.SCHOOL_RADIUS_METERS) || 200 },
    },

    // Statut geofencing courant
    estDansPerimetre: { type: Boolean, default: false },
    derniereEntree:   { type: Date },
    derniereSortie:   { type: Date },

    // Alertes franchissement envoyées
    alertesFranchissement: [
      {
        type:       { type: String, enum: ['entree', 'sortie'] },
        horodatage: { type: Date },
        notifEnvoyee: { type: Boolean, default: false },
      },
    ],

    // Source du signal
    source: {
      type: String,
      enum: ['telephone_eleve', 'boitier_bus', 'manuel'],
      default: 'telephone_eleve',
    },

    // Planification confidentialité (suivi actif uniquement sur plages horaires)
    suiviActif:   { type: Boolean, default: true },
    plagesHorairesActives: [
      {
        heureDebut: { type: String }, // "07:30"
        heureFin:   { type: String }, // "18:00"
        jours:      [{ type: String }], // ["Lundi","Mardi",...]
      },
    ],
  },
  { timestamps: true }
);

localisationSchema.index({ eleve: 1 });

module.exports = mongoose.model('Localisation', localisationSchema);
