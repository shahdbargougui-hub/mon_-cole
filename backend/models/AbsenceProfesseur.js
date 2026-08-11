const mongoose = require('mongoose');

const absenceProfesseurSchema = new mongoose.Schema(
  {
    professeur:  { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    dateDebut:   { type: Date, required: true },
    dateFin:     { type: Date, required: true },
    motif:       { type: String, required: true, trim: true },
    justificatif:{ type: String }, // chemin d'accès au fichier uploadé
    statut:      { type: String, enum: ['en_attente', 'validee', 'refusee'], default: 'en_attente' },
    motifRefus:  { type: String },
    validePar:   { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    dateDecision:{ type: Date },
  },
  { timestamps: true }
);

absenceProfesseurSchema.index({ professeur: 1, dateDebut: -1 });

module.exports = mongoose.model('AbsenceProfesseur', absenceProfesseurSchema);
