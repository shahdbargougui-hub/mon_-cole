const mongoose = require('mongoose');

const notificationSchema = new mongoose.Schema(
  {
    destinataire: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },

    // Contenu
    titre:   { type: String, required: true },
    message: { type: String, required: true },
    type: {
      type: String,
      enum: [
        'nouvelle_note',
        'bulletin_publie',
        'absence',
        'alerte_urgence',
        'nouveau_message',
        'franchissement_gps',
        'nouveau_cours',
        'chatbot_proactif',
        'annonce',
        'inscription_validee',
        'inscription_rejetee',
        'soutien_scolaire_ai',
        'suspension',
        'absence_professeur',
        'reunion',
        'examen_manque',
        'devoir_non_fait',
        'comportement',
        'systeme',
      ],
      default: 'systeme',
    },

    // Canaux de diffusion
    canalEmail: { type: Boolean, default: true },
    canalPush:  { type: Boolean, default: true },
    emailEnvoye: { type: Boolean, default: false },
    pushEnvoye:  { type: Boolean, default: false },

    // Données contextuelles (lien vers ressource concernée)
    donnees: {
      eleveId:    { type: mongoose.Schema.Types.ObjectId, ref: 'Eleve' },
      noteId:     { type: mongoose.Schema.Types.ObjectId, ref: 'Note' },
      bulletinId: { type: mongoose.Schema.Types.ObjectId, ref: 'Bulletin' },
      absenceId:  { type: mongoose.Schema.Types.ObjectId, ref: 'Absence' },
      messageId:  { type: mongoose.Schema.Types.ObjectId, ref: 'Message' },
      alerteId:   { type: mongoose.Schema.Types.ObjectId, ref: 'Alerte' },
      coursId:    { type: mongoose.Schema.Types.ObjectId, ref: 'Cours' },
      lienAction: { type: String }, // deep-link mobile
    },

    // Statut lecture
    lue:       { type: Boolean, default: false },
    dateLue:   { type: Date },
  },
  { timestamps: true }
);

notificationSchema.index({ destinataire: 1, lue: 1, createdAt: -1 });

// Post-save middleware for sending email notification
notificationSchema.post('save', async function (doc, next) {
  if (doc.emailEnvoye || !doc.canalEmail) {
    return next();
  }

  try {
    const User = mongoose.model('User');
    const envoyerEmail = require('../utils/sendEmail');
    
    const user = await User.findById(doc.destinataire);
    if (user && user.email) {
      envoyerEmail({
        to: user.email,
        sujet: `🏫 Mon École — ${doc.titre}`,
        html: `
          <div style="font-family: Arial, sans-serif; max-width: 600px; margin: auto; padding: 32px; background: #f9fbfd; border: 1px solid #e8edf7; border-radius: 16px;">
            <h2 style="color: #6C4CF1; text-align: center; margin-top: 0; font-family: 'Poppins', sans-serif;">🏫 Mon École</h2>
            <div style="background: white; padding: 24px; border-radius: 12px; border: 1px solid #e8edf7; box-shadow: 0 4px 12px rgba(0,0,0,0.02);">
              <h3 style="color: #1A1D2E; margin-top: 0;">${doc.titre}</h3>
              <p style="color: #7A7F9A; font-size: 15px; line-height: 1.6; margin-bottom: 0;">${doc.message}</p>
            </div>
            <p style="color: #a0a5ba; font-size: 11px; text-align: center; margin-top: 24px;">
              Vous recevez cet e-mail car vous êtes membre de la plateforme Mon École.<br/>
              Pour toute question, veuillez contacter l'administration de l'école.
            </p>
          </div>
        `
      }).then(async () => {
        await mongoose.model('Notification').updateOne({ _id: doc._id }, { emailEnvoye: true });
      }).catch(err => {
        console.error('⚠️ Erreur lors de l\'envoi de l\'e-mail de notification :', err.message);
      });
    }
  } catch (err) {
    console.error('⚠️ Erreur dans le hook post-save Notification :', err.message);
  }
  next();
});

module.exports = mongoose.model('Notification', notificationSchema);
