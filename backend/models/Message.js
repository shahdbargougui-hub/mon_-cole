const mongoose = require('mongoose');

const messageSchema = new mongoose.Schema(
  {
    // Participants
    expediteur:   { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    destinataire: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },

    // Lien élève concerné (contexte pédagogique)
    eleve: { type: mongoose.Schema.Types.ObjectId, ref: 'Eleve' },

    // Contenu
    contenu: { type: String, required: true, trim: true, maxlength: 2000 },

    // Pièce jointe optionnelle
    pieceJointe: {
      nom:   { type: String },
      chemin: { type: String },
      typeMime: { type: String },
    },

    // Statut lecture
    lu:   { type: Boolean, default: false },
    dateLecture: { type: Date },

    // Modération anti-fraude
    signale:           { type: Boolean, default: false },
    quarantaine:       { type: Boolean, default: false }, // retenu avant livraison si sévérité critique
    raisonSignalement: { type: String },
    motsClesDetectes:  [{ type: String }],
    alerteAdminEnvoyee: { type: Boolean, default: false },
    messageAvertissement: { type: String }, // message inséré par le système dans la conversation

    // Archivage
    supprimePar: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],
  },
  { timestamps: true }
);

// Index pour retrouver la conversation entre deux utilisateurs
messageSchema.index({ expediteur: 1, destinataire: 1, createdAt: -1 });
messageSchema.index({ signale: 1 });

module.exports = mongoose.model('Message', messageSchema);
