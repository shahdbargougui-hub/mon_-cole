const multer = require('multer');
const path   = require('path');
const fs     = require('fs');

// ─── Dossiers de stockage ────────────────────────────────────────────────────
const UPLOAD_BASE = path.join(__dirname, '..', 'uploads');

const creerDossierSiAbsent = (dir) => {
  if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
};

// ─── Moteur de stockage — Cours / Devoirs ───────────────────────────────────
const stockageCours = multer.diskStorage({
  destination(req, file, cb) {
    const dir = path.join(UPLOAD_BASE, 'cours');
    creerDossierSiAbsent(dir);
    cb(null, dir);
  },
  filename(req, file, cb) {
    const ext   = path.extname(file.originalname);
    const base  = path.basename(file.originalname, ext).replace(/\s+/g, '_');
    const stamp = Date.now();
    cb(null, `${base}_${stamp}${ext}`);
  },
});

// ─── Moteur de stockage — Photos de profil / élèves ─────────────────────────
const stockagePhotos = multer.diskStorage({
  destination(req, file, cb) {
    const dir = path.join(UPLOAD_BASE, 'photos');
    creerDossierSiAbsent(dir);
    cb(null, dir);
  },
  filename(req, file, cb) {
    const ext = path.extname(file.originalname);
    cb(null, `photo_${req.utilisateur?._id || 'inconnu'}_${Date.now()}${ext}`);
  },
});

// ─── Filtres de type MIME ────────────────────────────────────────────────────
const filtreDocuments = (req, file, cb) => {
  const typesAutorises = [
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'text/plain',
    'image/png',
    'image/jpeg',
    'image/jpg',
  ];
  if (typesAutorises.includes(file.mimetype)) {
    cb(null, true);
  } else {
    cb(new Error('Format non supporté. Formats acceptés : PDF, DOCX, TXT, PNG, JPG'), false);
  }
};

const filtreImages = (req, file, cb) => {
  if (['image/png', 'image/jpeg', 'image/jpg', 'image/webp'].includes(file.mimetype)) {
    cb(null, true);
  } else {
    cb(new Error('Seules les images PNG, JPG et WEBP sont acceptées'), false);
  }
};

// ─── Instances Multer exportées ──────────────────────────────────────────────
const uploadCours = multer({
  storage: stockageCours,
  limits: { fileSize: 25 * 1024 * 1024 }, // 25 MB max
  fileFilter: filtreDocuments,
});

const uploadPhoto = multer({
  storage: stockagePhotos,
  limits: { fileSize: 5 * 1024 * 1024 }, // 5 MB max
  fileFilter: filtreImages,
});

module.exports = { uploadCours, uploadPhoto };
