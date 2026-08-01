const mongoose = require('mongoose');

const coursSchema = new mongoose.Schema(
  {
    titre:       { type: String, required: true, trim: true },
    description: { type: String, trim: true },

    // Association pédagogique
    professeur: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    classe:     { type: mongoose.Schema.Types.ObjectId, ref: 'Classe', required: true },
    matiere:    { type: String, required: true },
    anneeScol:  { type: String, default: '2024-2025' },
    trimestre:  { type: Number, enum: [1, 2, 3] },

    // Type de ressource
    type: {
      type: String,
      enum: ['cours', 'exercice', 'devoir', 'evaluation', 'correction', 'autre'],
      default: 'cours',
    },

    // Fichier uploadé (Multer)
    fichier: {
      nom:          { type: String },  // nom original
      nomStocke:    { type: String },  // nom sur le disque
      chemin:       { type: String },  // path relatif /uploads/cours/...
      taille:       { type: Number },  // en octets
      typeMime:     { type: String },  // application/pdf, image/png...
      formatExport: { type: String, enum: ['pdf', 'docx', 'txt', 'png', 'jpg', 'autre'] },
    },

    // YouTube link & Quiz features
    youtubeUrl: { type: String, trim: true },
    quiz: [
      {
        question: { type: String, required: true },
        options: [{ type: String, required: true }],
        correctOptionIndex: { type: Number, required: true }
      }
    ],

    // Visibilité
    publie:      { type: Boolean, default: true },
    datePubli:   { type: Date, default: Date.now },


    // Statistiques de téléchargement
    nombreTelechargements: { type: Number, default: 0 },
  },
  { timestamps: true }
);

coursSchema.index({ classe: 1, matiere: 1, type: 1 });
coursSchema.index({ professeur: 1, createdAt: -1 });

module.exports = mongoose.model('Cours', coursSchema);
