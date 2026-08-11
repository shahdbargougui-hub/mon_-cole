const mongoose = require('mongoose');

const bulletinSchema = new mongoose.Schema(
  {
    eleve:      { type: mongoose.Schema.Types.ObjectId, ref: 'Eleve', required: true },
    classe:     { type: mongoose.Schema.Types.ObjectId, ref: 'Classe', required: true },
    trimestre:  { type: Number, enum: [1, 2, 3], required: true },
    anneeScol:  { type: String, default: '2024-2025' },

    // Résultats par matière (calculé automatiquement depuis les notes)
    resultatsParMatiere: [
      {
        matiere:        { type: String },
        moyenneEcrite:  { type: Number },
        moyenneOrale:   { type: Number },
        moyenneFinale:  { type: Number },
        coefficient:    { type: Number, default: 1 },
        remarqueProfesseur: { type: String }, // appréciation détaillée
        professeur:     { type: String }, // nom affiché
      },
    ],

    // Résultats globaux
    moyenneGenerale:      { type: Number },
    moyenneAnnuelle:      { type: Number },
    appreciationDescriptive: { type: String }, // pour 1AP / 2AP : "Acquis", "En cours d'acquisition", "Non acquis"
    rangClasse:           { type: Number },
    effectifClasse:       { type: Number },
    mentionGeneral:       { type: String }, // "Très bien", "Bien", "Assez bien"...

    // Absences du trimestre
    nombreAbsences:   { type: Number, default: 0 },
    absencesJustifiees: { type: Number, default: 0 },

    // Appréciation générale du conseil de classe
    appreciationGenerale: { type: String },
    decisionConseil:      { type: String }, // "Passage", "Redoublement", "Félicitations"

    // Généré par
    genereParAdmin: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    dateGeneration: { type: Date, default: Date.now },

    // Fichier PDF généré
    cheminPDF: { type: String },

    // Statut
    publie: { type: Boolean, default: false }, // visible par le parent uniquement si publié
  },
  { timestamps: true }
);

// Un seul bulletin par élève/trimestre/annéeScol
bulletinSchema.index({ eleve: 1, trimestre: 1, anneeScol: 1 }, { unique: true });

module.exports = mongoose.model('Bulletin', bulletinSchema);
