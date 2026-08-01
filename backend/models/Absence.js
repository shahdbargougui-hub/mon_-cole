const mongoose = require('mongoose');

const absenceSchema = new mongoose.Schema(
  {
    eleve:      { type: mongoose.Schema.Types.ObjectId, ref: 'Eleve', required: true },
    professeur: { type: mongoose.Schema.Types.ObjectId, ref: 'User',  required: true },
    classe:     { type: mongoose.Schema.Types.ObjectId, ref: 'Classe', required: true },

    // Date et période
    date:      { type: Date, required: true, default: Date.now },
    heureDebut: { type: String }, // "08:00"
    heureFin:   { type: String }, // "09:00"
    matiere:    { type: String },

    // Type
    type: {
      type: String,
      enum: ['absence', 'retard'],
      required: true,
      default: 'absence',
    },

    // Statut de justification
    statut: {
      type: String,
      enum: ['non_justifiee', 'justifiee', 'en_attente'],
      default: 'non_justifiee',
    },
    motifJustification: { type: String },
    pieceJustificative: { type: String }, // chemin fichier

    // Notification parent envoyée
    notifParentEnvoyee: { type: Boolean, default: false },
    appelParentEffectue: { type: Boolean, default: false },

    // Alerte déclenchée si absence non validée rapidement
    alerteDepassement: { type: Boolean, default: false },

    remarque: { type: String },
  },
  { timestamps: true }
);

// Index de performance
absenceSchema.index({ eleve: 1, date: -1 });
absenceSchema.index({ classe: 1, date: -1 });

module.exports = mongoose.model('Absence', absenceSchema);
