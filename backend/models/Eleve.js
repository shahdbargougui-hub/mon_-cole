const mongoose = require('mongoose');

const eleveSchema = new mongoose.Schema(
  {
    nom:    { type: String, required: true, trim: true },
    prenom: { type: String, required: true, trim: true },
    dateNaissance: { type: Date },
    sexe: { type: String, enum: ['M', 'F'] },
    photoEleve: { type: String }, // chemin fichier

    // Scolarité
    classe: { type: mongoose.Schema.Types.ObjectId, ref: 'Classe', required: true },
    niveauLibelle: { type: String }, // ex: "3ème Année Primaire"
    anneeScol: { type: String, default: '2024-2025' }, // ex: "2024-2025"
    numeroInscription: { type: String, unique: true, sparse: true },

    // Famille — liens vers les comptes User de type "parent"
    parents: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],

    // Localisation & transport
    localisation: { type: mongoose.Schema.Types.ObjectId, ref: 'Localisation' },

    // Statut
    actif: { type: Boolean, default: true },
    noteMedicale: { type: String },  // allergies, traitements, besoins spéciaux
  },
  { timestamps: true }
);

// Index utile pour les recherches par classe
eleveSchema.index({ classe: 1, anneeScol: 1 });

module.exports = mongoose.model('Eleve', eleveSchema);
