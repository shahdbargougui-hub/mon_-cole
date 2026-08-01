const nodemailer = require('nodemailer');

/**
 * Envoie un email via nodemailer (configuré pour Gmail par défaut).
 * @param {{to: string, sujet: string, html: string}} params
 */
const envoyerEmail = async ({ to, sujet, html }) => {
  const transporteur = nodemailer.createTransport({
    service: 'gmail',
    auth: {
      user: process.env.EMAIL_USER,
      pass: process.env.EMAIL_PASS, // ← corrigé
    },
  });

  await transporteur.sendMail({
    from: `"Plateforme Éducative" <${process.env.EMAIL_USER}>`,
    to,
    subject: sujet,
    html,
  });
};

module.exports = envoyerEmail;