const mongoose = require('mongoose');

const calendrierSchema = new mongoose.Schema(
  {
    titre:       { type: String, required: true, trim: true },
    description: { type: String, trim: true },
    dateDebut:   { type: Date, required: true },
    dateFin:     { type: Date, required: true },
    type:        { type: String, enum: ['vacances', 'examen', 'evenement', 'fete', 'autre'], default: 'evenement' },
    concerne:    [{ type: String, enum: ['tous', 'parents', 'professeurs', '1AP', '2AP', '3AP', '4AP', '5AP', '6AP'] }],
    publie:      { type: Boolean, default: true },
  },
  { timestamps: true }
);

calendrierSchema.index({ dateDebut: 1 });

module.exports = mongoose.model('Calendrier', calendrierSchema);
