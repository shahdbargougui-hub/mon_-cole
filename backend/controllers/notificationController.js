const asyncHandler  = require('express-async-handler');
const Notification  = require('../models/Notification');

/**
 * GET /api/notifications
 * Liste les notifications de l'utilisateur connecté.
 * Query params : ?nonLuesSeulement=true&type=nouvelle_note&limit=20&page=1
 */
const getNotifications = asyncHandler(async (req, res) => {
  const { nonLuesSeulement, type, limit = 20, page = 1 } = req.query;
  const userId = req.utilisateur._id;

  const filtre = { destinataire: userId };
  if (nonLuesSeulement === 'true') filtre.lue = false;
  if (type) filtre.type = type;

  const skip  = (Number(page) - 1) * Number(limit);
  const total = await Notification.countDocuments(filtre);

  const notifications = await Notification.find(filtre)
    .sort({ createdAt: -1 })
    .skip(skip)
    .limit(Number(limit))
    .populate('donnees.eleveId',    'nom prenom')
    .populate('donnees.noteId',     'valeur matiere')
    .populate('donnees.bulletinId', 'trimestre anneeScol')
    .populate('donnees.absenceId',  'date type')
    .populate('donnees.messageId',  'contenu')
    .populate('donnees.alerteId',   'titre type');

  res.json({
    notifications,
    nonLues: await Notification.countDocuments({ destinataire: userId, lue: false }),
    total,
    page:    Number(page),
    pages:   Math.ceil(total / Number(limit)),
  });
});

/**
 * PUT /api/notifications/:id/lue
 * Marque une notification comme lue.
 */
const marquerLue = asyncHandler(async (req, res) => {
  const notif = await Notification.findOne({
    _id:          req.params.id,
    destinataire: req.utilisateur._id,
  });

  if (!notif) {
    res.status(404);
    throw new Error('Notification introuvable');
  }

  notif.lue     = true;
  notif.dateLue = Date.now();
  await notif.save();

  res.json({ message: 'Notification marquée comme lue', notification: notif });
});

/**
 * PUT /api/notifications/tout-lire
 * Marque toutes les notifications de l'utilisateur comme lues.
 */
const marquerToutesLues = asyncHandler(async (req, res) => {
  const result = await Notification.updateMany(
    { destinataire: req.utilisateur._id, lue: false },
    { lue: true, dateLue: Date.now() }
  );

  res.json({ message: `${result.modifiedCount} notification(s) marquée(s) comme lues` });
});

/**
 * DELETE /api/notifications/:id
 * Supprime une notification.
 */
const supprimerNotification = asyncHandler(async (req, res) => {
  const result = await Notification.deleteOne({
    _id:          req.params.id,
    destinataire: req.utilisateur._id,
  });

  if (result.deletedCount === 0) {
    res.status(404);
    throw new Error('Notification introuvable');
  }

  res.json({ message: 'Notification supprimée' });
});

/**
 * GET /api/notifications/compteur
 * Retourne le nombre de notifications non lues (pour le badge UI).
 */
const getCompteurNonLues = asyncHandler(async (req, res) => {
  const count = await Notification.countDocuments({
    destinataire: req.utilisateur._id,
    lue:          false,
  });

  res.json({ nonLues: count });
});

module.exports = {
  getNotifications,
  marquerLue,
  marquerToutesLues,
  supprimerNotification,
  getCompteurNonLues,
};
