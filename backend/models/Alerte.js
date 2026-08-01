const mongoose = require('mongoose');

const alerteSchema = new mongoose.Schema(
  {
    // Émetteur
    emetteur: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },

    // Contexte
    eleve:   { type: mongoose.Schema.Types.ObjectId, ref: 'Eleve' },
    classe:  { type: mongoose.Schema.Types.ObjectId, ref: 'Classe' },

    // Type d'alerte
    type: {
      type: String,
      enum: [
        'urgence_classe',     // incident en classe, comportement grave
        'eleve_malade',       // élève malade → direction + infirmerie
        'absence_non_valide', // absence non validée après délai
        'fraude_suspectee',   // anti-fraude messagerie
        'franchissement_gps', // entrée/sortie périmètre école
        'autre',
      ],
      required: true,
    },

    // Contenu
    titre:       { type: String, required: true },
    description: { type: String, required: true },
    priorite:    { type: String, enum: ['normale', 'haute', 'critique'], default: 'haute' },

    // Destinataires de l'alerte (rôles notifiés)
    destinataires: [{ type: String, enum: ['admin', 'direction', 'infirmerie', 'parent', 'professeur'] }],

    // Traitement
    traitee:         { type: Boolean, default: false },
    traitePar:       { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    dateTraitement:  { type: Date },
    commentaireTraitement: { type: String },

    // Preuve (screenshot, log message frauduleux, etc.)
    preuve: { type: String }, // chemin fichier ou texte
  },
  { timestamps: true }
);

alerteSchema.index({ type: 1, traitee: 1, createdAt: -1 });
alerteSchema.index({ eleve: 1, createdAt: -1 });

module.exports = mongoose.model('Alerte', alerteSchema);
