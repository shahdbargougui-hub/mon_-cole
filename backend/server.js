require('dotenv').config();
const express = require('express');
const http    = require('http');
const cors    = require('cors');
const path    = require('path');
const { Server } = require('socket.io');

const connecterDB       = require('./config/db');
const mongoose          = require('mongoose');
const authRoutes        = require('./routes/authRoutes');
const professeurRoutes  = require('./routes/professeurRoutes');
const parentRoutes      = require('./routes/parentRoutes');
const adminRoutes       = require('./routes/adminRoutes');
const mapRoutes         = require('./routes/mapRoutes');
const iotRoutes         = require('./routes/iotRoutes');
const notificationRoutes = require('./routes/notificationRoutes');
const chatbotRoutes = require('./routes/chatbotRoutes');
const { notFound, errorHandler } = require('./middleware/errorMiddleware');
const socketHandler     = require('./socket/socketHandler');

// Connexion à MongoDB
connecterDB();

const app = express();

// ── Middlewares globaux ────────────────────────────────────────────────────────
const allowedOrigins = [
  process.env.CLIENT_URL || 'http://localhost:3000',
  'http://localhost:3000',
];

app.use(cors({
  origin: (origin, callback) => {
    // Permettre les requêtes sans origine (comme les applications mobiles natives, curl, postman)
    if (!origin) return callback(null, true);
    
    const isAllowed = allowedOrigins.includes(origin) ||
                      /^http:\/\/localhost(:\d+)?$/.test(origin) ||
                      /^http:\/\/127\.0\.0\.1(:\d+)?$/.test(origin);
                      
    if (isAllowed) {
      callback(null, true);
    } else {
      callback(new Error('Non autorisé par CORS'));
    }
  },
  credentials: true,
}));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// ── Fichiers statiques (uploads) ───────────────────────────────────────────────
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// ── Routes API ─────────────────────────────────────────────────────────────────
app.use('/api/auth',           authRoutes);
app.use('/api/admin',          adminRoutes);
app.use('/api/admin/carte',    mapRoutes);
app.use('/api/iot',            iotRoutes);
app.use('/api/professeur',     professeurRoutes);
app.use('/api/parent',         parentRoutes);
app.use('/api/notifications',  notificationRoutes);
app.use('/api/chatbot',        chatbotRoutes);

// ── Route de santé ─────────────────────────────────────────────────────────────
app.get('/', (req, res) => {
  res.json({
    status: 'OK ✅',
    message: 'API Mon École — opérationnelle',
    version: '2.0.0',
    routes: [
      'POST   /api/auth/inscription',
      'POST   /api/auth/connexion',
      'GET    /api/professeur/emploi-du-temps',
      'GET    /api/professeur/cours',
      'POST   /api/professeur/cours',
      'GET    /api/professeur/eleves',
      'GET    /api/professeur/notes',
      'POST   /api/professeur/notes',
      'POST   /api/professeur/bulletins/generer',
      'GET    /api/professeur/absences',
      'POST   /api/professeur/absences',
      'POST   /api/professeur/alertes',
      'GET    /api/professeur/messages',
      'POST   /api/professeur/messages',
      'GET    /api/parent/enfants',
      'GET    /api/parent/enfants/:id/emploi-du-temps',
      'GET    /api/parent/enfants/:id/notes',
      'GET    /api/parent/enfants/:id/absences',
      'GET    /api/parent/enfants/:id/bulletins',
      'GET    /api/parent/enfants/:id/cours',
      'GET    /api/parent/enfants/:id/localisation',
      'POST   /api/parent/enfants/:id/localisation',
      'GET    /api/parent/messages',
      'POST   /api/parent/messages',
      'GET    /api/notifications',
      'PUT    /api/notifications/tout-lire',
    ],
  });
});

// ── Gestion des erreurs (toujours en dernier) ─────────────────────────────────
app.use(notFound);
app.use(errorHandler);

// ── Serveur HTTP + Socket.io ───────────────────────────────────────────────────
const server = http.createServer(app);

const io = new Server(server, {
  cors: {
    origin:      process.env.CLIENT_URL || '*',
    credentials: true,
  },
});

// Rendre io accessible dans les controllers via req.app.get('io')
app.set('io', io);

socketHandler(io);

const PORT = process.env.PORT || 5002;

// Handle server errors (EADDRINUSE etc.)
server.on('error', (err) => {
  if (err && err.code === 'EADDRINUSE') {
    console.error(`❌ Port ${PORT} déjà utilisé (EADDRINUSE). Arrêt.`);
    process.exit(1);
  }
  console.error('Server error:', err);
});

server.listen(PORT, () => {
  console.log(`🚀 Serveur Mon École v2 démarré sur le port ${PORT}`);
  console.log(`📡 Socket.io actif`);
  console.log(`🌍 Environnement : ${process.env.NODE_ENV || 'development'}`);
});

// Graceful shutdown on signals
const gracefulShutdown = (signal) => {
  console.log(`
⚠️  Reçu ${signal} — fermeture propre du serveur...
`);
  server.close(() => {
    console.log('HTTP server fermé.');
    mongoose.connection.close(false, () => {
      console.log('Connexion MongoDB fermée.');
      process.exit(0);
    });
  });
  // Force exit after 10s
  setTimeout(() => {
    console.error('Fermeture forcée après timeout');
    process.exit(1);
  }, 10000).unref();
};

process.on('SIGINT', () => gracefulShutdown('SIGINT'));
process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
process.on('uncaughtException', (err) => {
  console.error('Uncaught exception:', err);
  gracefulShutdown('uncaughtException');
});
process.on('unhandledRejection', (reason) => {
  console.error('Unhandled Rejection:', reason);
});
