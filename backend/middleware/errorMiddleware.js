// Gère les routes inexistantes
const notFound = (req, res, next) => {
  res.status(404);
  next(new Error(`Route introuvable - ${req.originalUrl}`));
};

// Gestionnaire d'erreurs global (doit être déclaré en dernier dans server.js)
const errorHandler = (err, req, res, next) => {
  const statusCode = res.statusCode && res.statusCode !== 200 ? res.statusCode : 500;

  res.status(statusCode).json({
    message: err.message,
    stack: process.env.NODE_ENV === 'production' ? null : err.stack,
  });
};

module.exports = { notFound, errorHandler };
