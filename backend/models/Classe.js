const mongoose = require('mongoose');

/**
 * Structure pédagogique primaire tunisienne (6 niveaux, 3 cycles)
 * Cycle 1 : 1ère & 2ème Année (6 matières)
 * Cycle 2 : 3ème & 4ème Année (9 matières)
 * Cycle 3 : 5ème & 6ème Année (11 matières)
 */
const classeSchema = new mongoose.Schema(
  {
    nom:     { type: String, required: true, trim: true }, // ex: "3A", "6B"
    niveau:  {
      type: String,
      required: true,
      enum: ['1AP', '2AP', '3AP', '4AP', '5AP', '6AP'],
    },
    cycle: {
      type: String,
      enum: ['Cycle1', 'Cycle2', 'Cycle3'],
    },
    anneeScol: { type: String, default: '2024-2025' },

    // Matières enseignées dans cette classe
    matieres: [
      {
        nom:       { type: String, required: true },
        coefficient: { type: Number, default: 1 },
        professeur: { type: mongoose.Schema.Types.ObjectId, ref: 'User' }, // prof assigné
      },
    ],

    // Emploi du temps (créneaux hebdomadaires)
    emploiDuTemps: [
      {
        jour:      { type: String, enum: ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'] },
        heureDebut: { type: String }, // "08:00"
        heureFin:   { type: String }, // "09:00"
        matiere:    { type: String },
        professeur: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
        salle:      { type: String },
      },
    ],

    // Capacité & effectif
    effectif: { type: Number, default: 0 },
    capaciteMax: { type: Number, default: 30 },

    actif: { type: Boolean, default: true },
  },
  { timestamps: true }
);

// Attribution automatique du cycle selon le niveau
classeSchema.pre('save', function (next) {
  const cycleMap = {
    '1AP': 'Cycle1', '2AP': 'Cycle1',
    '3AP': 'Cycle2', '4AP': 'Cycle2',
    '5AP': 'Cycle3', '6AP': 'Cycle3',
  };
  this.cycle = cycleMap[this.niveau] || this.cycle;
  next();
});

module.exports = mongoose.model('Classe', classeSchema);
