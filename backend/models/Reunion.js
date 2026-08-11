const mongoose = require('mongoose');

const reunionSchema = new mongoose.Schema(
  {
    titre:       { type: String, required: true, trim: true },
    description: { type: String, trim: true },
    dateDebut:   { type: Date, required: true },
    dateFin:     { type: Date, required: true },
    lieu:        { type: String, default: 'Salle de réunion' },
    type:        { type: String, enum: ['conseil_maitres', 'parent_professeur', 'administrative', 'autre'], default: 'parent_professeur' },
    participantsCibles: [{ type: String, enum: ['tous', 'parents', 'professeurs', 'admin'] }],
    classe:      { type: mongoose.Schema.Types.ObjectId, ref: 'Classe' },
    organisateur:{ type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  },
  { timestamps: true }
);

reunionSchema.index({ dateDebut: 1 });

module.exports = mongoose.model('Reunion', reunionSchema);
