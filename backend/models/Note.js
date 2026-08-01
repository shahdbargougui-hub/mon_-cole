const mongoose = require('mongoose');

const noteSchema = new mongoose.Schema(
  {
    eleve:      { type: mongoose.Schema.Types.ObjectId, ref: 'Eleve', required: true },
    professeur: { type: mongoose.Schema.Types.ObjectId, ref: 'User',  required: true },
    classe:     { type: mongoose.Schema.Types.ObjectId, ref: 'Classe', required: true },

    matiere:   { type: String, required: true },
    trimestre: { type: Number, enum: [1, 2, 3], required: true },
    anneeScol: { type: String, default: '2024-2025' },

    // Types de notes
    type: {
      type: String,
      enum: ['ecrite', 'orale', 'participation', 'devoir', 'examen'],
      required: true,
    },

    valeur:      { type: Number, min: 0, max: 20, required: true },
    noteMax:     { type: Number, default: 20 }, // base de la note (sur 10, sur 20...)
    coefficient: { type: Number, default: 1 },

    // Date de l'évaluation
    dateEvaluation: { type: Date, default: Date.now },

    // Remarque personnalisée du professeur (visible par le parent)
    remarque: { type: String, trim: true },

    // Séance de participation orale (lien avec pointage d'absence)
    seance: { type: Date },

    // ── Validation / Verrouillage ─────────────────────────────────────────────
    // Mis à true par le professeur via POST /api/professeur/notes/valider.
    // Une fois valide=true, toute tentative de modification est rejetée (409).
    valide:         { type: Boolean, default: false },
    dateValidation: { type: Date },
    valideePar:     { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  },
  { timestamps: true }
);

// Index de performance
noteSchema.index({ eleve: 1, trimestre: 1, matiere: 1 });
noteSchema.index({ classe: 1, matiere: 1, trimestre: 1 });

module.exports = mongoose.model('Note', noteSchema);
