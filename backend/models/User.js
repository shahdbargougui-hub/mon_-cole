const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema(
  {
    nom:    { type: String },
    prenom: { type: String },
    email: { type: String, required: true, unique: true, lowercase: true, trim: true },
    motDePasse: { type: String }, // pas required : un compte Google peut ne pas en avoir
    role: {
      type: String,
      enum: ['admin', 'professeur', 'parent'],
      default: 'parent',
    },
    googleId: { type: String },
    emailVerifie: { type: Boolean, default: false },
    compteValideAdmin: { type: Boolean, default: false },

    // Champs optionnels selon le rôle
    ville:           { type: String },
    adresseDomicile: { type: String },
    coordGPS:        { type: String },
    matiere:         { type: String },  // professeur
    classes:         { type: String },  // professeur
    telephone:       { type: String },
    photoProfil:     { type: String },

    // Parent — père
    nomPere:       { type: String },
    prenomPere:    { type: String },
    telephonePere: { type: String },

    // Parent — mère
    nomMere:       { type: String },
    prenomMere:    { type: String },
    telephoneMere: { type: String },

    // Parent — dossier élève (chemin fichier uploadé)
    dossierEleve:  { type: String },

    // Modération
    banni:      { type: Boolean, default: false },
    raisonBan:  { type: String },
    typeBan:    { type: String, enum: ['temporaire', 'definitif', 'lever'] },
    dateBan:    { type: Date },
  },
  { timestamps: true }
);

// Hash du mot de passe avant sauvegarde (uniquement s'il a été modifié)
userSchema.pre('save', async function (next) {
  if (!this.isModified('motDePasse') || !this.motDePasse) return next();
  const salt = await bcrypt.genSalt(10);
  this.motDePasse = await bcrypt.hash(this.motDePasse, salt);
  next();
});

// Vérifie le mot de passe en clair par rapport au hash stocké
userSchema.methods.verifierMotDePasse = async function (motDePasseSaisi) {
  if (!this.motDePasse) return false; // compte créé via Google, pas de mot de passe local
  return bcrypt.compare(motDePasseSaisi, this.motDePasse);
};

// Renvoie l'utilisateur sans les champs sensibles
userSchema.methods.toSafeObject = function () {
  const {
    _id, nom, prenom, email, role, emailVerifie, compteValideAdmin,
    ville, adresseDomicile, coordGPS, matiere, classes,
    telephone, photoProfil, createdAt,
    nomPere, prenomPere, telephonePere,
    nomMere, prenomMere, telephoneMere,
    dossierEleve, banni, raisonBan, typeBan,
  } = this;
  return {
    _id, nom, prenom, email, role, emailVerifie, compteValideAdmin,
    ville, adresseDomicile, coordGPS, matiere, classes,
    telephone, photoProfil, createdAt,
    nomPere, prenomPere, telephonePere,
    nomMere, prenomMere, telephoneMere,
    dossierEleve, banni, raisonBan, typeBan,
  };
};

module.exports = mongoose.model('User', userSchema);
