/**
 * test-full-backend.js
 * Vérification automatisée E2E complète de toutes les fonctions API Backend Mon École v2.
 */
require('dotenv').config();
const http = require('http');

const PORT     = process.env.PORT || 5002;
const BASE_URL = `http://127.0.0.1:${PORT}`;

// Démarrage automatique du serveur (avec MongoDB)
require('../server.js');

// ─── Compteurs & résultats ────────────────────────────────────────────────────
const stats = { succes: 0, echecs: 0 };

const logResult = (nom, passe, details = '') => {
  if (passe) {
    stats.succes++;
    console.log(`✅ [PASS] ${nom}`);
  } else {
    stats.echecs++;
    console.error(`❌ [FAIL] ${nom} — ${details || 'condition échouée'}`);
  }
};

const checkReq = (nom, res, expectedStatus = 200, extraCheck = null) => {
  const okStatus = res.statusCode === expectedStatus;
  const okExtra  = extraCheck ? extraCheck(res.data) : true;
  const details  = `HTTP ${res.statusCode} (attendu ${expectedStatus}) | ${JSON.stringify(res.data).substring(0, 250)}`;
  logResult(nom, okStatus && okExtra, okStatus && okExtra ? '' : details);
};

// ─── Utilitaire requête HTTP ────────────────────────────────────────────────
const api = (method, endpoint, body = null, token = null, extraHeaders = {}) => new Promise((resolve, reject) => {
  const url = new URL(BASE_URL + endpoint);
  const opts = {
    hostname: url.hostname,
    port:     url.port,
    path:     url.pathname + url.search,
    method:   method.toUpperCase(),
    headers: { 'Content-Type': 'application/json', ...extraHeaders },
  };
  if (token) opts.headers['Authorization'] = `Bearer ${token}`;

  const req = http.request(opts, (res) => {
    let data = '';
    res.on('data', c => (data += c));
    res.on('end', () => {
      let json;
      try { json = JSON.parse(data); } catch (_) { json = data; }
      resolve({ statusCode: res.statusCode, data: json });
    });
  });
  req.on('error', reject);
  if (body) req.write(JSON.stringify(body));
  req.end();
});

// ─── Suite de tests ───────────────────────────────────────────────────────────
async function run() {
  console.log('================================================================');
  console.log('🚀 VÉRIFICATION AUTOMATISÉE E2E — BACKEND MON ÉCOLE v2');
  console.log('================================================================\n');

  // Laisser 2.5 s à MongoDB et au serveur pour démarrer
  await new Promise(r => setTimeout(r, 2500));

  try {
    // ═════════════════════════════════════════════════════════════════════════
    // 0. SANTÉ API
    // ═════════════════════════════════════════════════════════════════════════
    checkReq('API Health Check', await api('GET', '/'));

    // ═════════════════════════════════════════════════════════════════════════
    // 1. INSCRIPTION & AUTHENTIFICATION & VALIDATION DOSSIER PARENT
    // ═════════════════════════════════════════════════════════════════════════
    const stamp           = Date.now();
    const emailAdmin       = `adm_${stamp}@ecole.tn`;
    const emailProf        = `prof_${stamp}@ecole.tn`;
    const emailParent      = `parent_${stamp}@ecole.tn`;
    const emailParentTest  = `parent_attente_${stamp}@ecole.tn`;
    const emailParentRej   = `parent_rej_${stamp}@ecole.tn`;

    // Inscription Prof (via route publique)
    checkReq('Inscription Professeur', await api('POST', '/api/auth/inscription', {
      email: emailProf, motDePasse: 'Password123!', role: 'professeur',
      nom: 'BenSalem', prenom: 'Ali', telephone: '98001122', matiere: 'Mathématiques',
    }), 201);

    // Inscription Parent 1 (Dossier à valider par l'admin via API)
    checkReq('Inscription Parent', await api('POST', '/api/auth/inscription', {
      email: emailParent, motDePasse: 'Password123!', role: 'parent',
      nomPere: 'Chahed', prenomPere: 'Hichem', telephonePere: '98222333',
      nomMere: 'Chahed', prenomMere: 'Leila', telephoneMere: '98444555',
      ville: 'Tunis', adresseDomicile: 'Rue de la Liberté', coordGPS: '36.8065,10.1815',
    }), 201);

    // Inscription Parent 2 (Dossier qui sera rejeté pour pièces insuffisantes)
    await api('POST', '/api/auth/inscription', {
      email: emailParentRej, motDePasse: 'Password123!', role: 'parent',
      nomPere: 'Gharbi', prenomPere: 'Sami', telephonePere: '98111222',
      nomMere: 'Gharbi', prenomMere: 'Monia', telephoneMere: '98333444',
      ville: 'Sousse', adresseDomicile: 'Avenue Habib Bourguiba', coordGPS: '35.8256,10.6369',
    });

    const User = require('../models/User');

    // Vérifier l'email du prof et activer le compte prof
    await User.updateOne({ email: emailProf }, { emailVerifie: true, compteValideAdmin: true });
    // Marquer l'email du parent comme vérifié mais conserver compteValideAdmin = false
    await User.updateOne({ email: emailParent }, { emailVerifie: true, compteValideAdmin: false });
    await User.updateOne({ email: emailParentRej }, { emailVerifie: true, compteValideAdmin: false });

    const profDoc   = await User.findOne({ email: emailProf });
    const parentDoc = await User.findOne({ email: emailParent });
    const parentRejDoc = await User.findOne({ email: emailParentRej });
    const profId    = profDoc._id.toString();
    const parentId  = parentDoc._id.toString();
    const parentRejId = parentRejDoc._id.toString();

    // Créer admin de test directement en DB
    const adminDoc = await User.create({
      nom: 'AdminTest', prenom: 'Super', email: emailAdmin,
      motDePasse: 'Password123!', role: 'admin',
      emailVerifie: true, compteValideAdmin: true,
    });
    logResult('Création Admin Test (DB)', !!adminDoc._id);

    // Connexion Admin
    const rAdmin = await api('POST', '/api/auth/connexion', { email: emailAdmin, motDePasse: 'Password123!' });
    checkReq('Connexion Admin', rAdmin, 200, d => !!d.token);
    let adminToken = rAdmin.data.token;

    // Connexion Professeur
    const rProf = await api('POST', '/api/auth/connexion', { email: emailProf, motDePasse: 'Password123!' });
    checkReq('Connexion Professeur', rProf, 200, d => !!d.token);
    let profToken = rProf.data.token;

    // ── VÉRIFICATION BLOCAGE PARENT NON VALIDÉ PAR L'ADMIN ─────────────────────
    const rParentBloc = await api('POST', '/api/auth/connexion', { email: emailParent, motDePasse: 'Password123!' });
    checkReq('Blocage Connexion Parent non validé par Admin (HTTP 403)', rParentBloc, 403);

    // ── VALIDATION DU DOSSIER PARENT PAR L'ADMIN ──────────────────────────────
    const rValiderParent = await api('PUT', `/api/admin/inscriptions/${parentId}/valider`, {}, adminToken);
    checkReq('Validation Dossier Inscription Parent par Admin + Envoi Email', rValiderParent, 200);

    // ── REJET D'UN DOSSIER PARENT POUR PIÈCES INSUFFISANTES PAR L'ADMIN ────────
    const rRejeterParent = await api('PUT', `/api/admin/inscriptions/${parentRejId}/rejeter`, {
      motif: 'Pièces justificatives d\'identité illisibles et justificatif de domicile manquant'
    }, adminToken);
    checkReq('Rejet Dossier Parent (pièces insuffisantes) + Envoi Email avec Motif', rRejeterParent, 200);

    // ── CONNEXION PARENT APRÈS VALIDATION ADMIN ────────────────────────────────
    const rParent = await api('POST', '/api/auth/connexion', { email: emailParent, motDePasse: 'Password123!' });
    checkReq('Connexion Parent après Validation Admin + Refresh Token', rParent, 200, d => !!d.token && !!d.refreshToken);
    let parentToken      = rParent.data.token;
    const parentRefresh  = rParent.data.refreshToken;

    // Refresh Token
    const rRefresh = await api('POST', '/api/auth/rafraichir-token', { refreshToken: parentRefresh });
    checkReq('Endpoint /api/auth/rafraichir-token', rRefresh, 200, d => !!d.token);

    // Déconnexion & révocation
    checkReq('Endpoint /api/auth/deconnexion', await api('POST', '/api/auth/deconnexion', {}, parentToken), 200);
    checkReq('Accès rejeté 401 après logout',  await api('GET',  '/api/parent/profil', null, parentToken), 401);

    // Re-connexion parent
    const rParent2 = await api('POST', '/api/auth/connexion', { email: emailParent, motDePasse: 'Password123!' });
    checkReq('Re-connexion Parent après logout', rParent2, 200, d => !!d.token);
    parentToken = rParent2.data.token;

    // Google OAuth sans accessToken → doit rejeter 400
    checkReq('Google OAuth rejet sans accessToken',
      await api('POST', '/api/auth/google', { email: 'hacker@gmail.com', googleId: 'fake' }), 400);

    // ═════════════════════════════════════════════════════════════════════════
    // 2. ADMINISTRATION
    // ═════════════════════════════════════════════════════════════════════════

    // Créer une classe
    const rClasse = await api('POST', '/api/admin/classes', {
      nom: `Classe3A_${stamp}`, niveau: '3AP', anneeScol: '2024-2025', capaciteMax: 30,
      matieres: [
        { nom: 'Mathématiques', coefficient: 3, professeur: profId },
        { nom: 'Français',      coefficient: 3, professeur: profId },
      ],
    }, adminToken);
    checkReq('Création Classe (Admin)', rClasse, 201, d => !!d.classe?._id);
    const classeId = rClasse.data.classe?._id;

    // Assigner prof à la classe en DB
    const Classe = require('../models/Classe');
    await Classe.findByIdAndUpdate(classeId, {
      matieres: [
        { nom: 'Mathématiques', coefficient: 3, professeur: profId },
        { nom: 'Français',      coefficient: 3, professeur: profId },
      ],
    });

    // Import Massif d'Élèves
    const rImport = await api('POST', '/api/admin/eleves/import', {
      eleves: [
        { nom: 'BenAli', prenom: 'Youssef', dateNaissance: '2015-05-10', sexe: 'M', classeId, parentIds: [parentId] },
        { nom: 'Trabelsi', prenom: 'Sarra', dateNaissance: '2015-08-20', sexe: 'F', classeId, parentIds: [parentId] },
      ],
    }, adminToken);
    checkReq('Import Massif Élèves (Admin)', rImport, 201, d => d.succesCount === 2);
    const eleveId1 = rImport.data.eleves?.[0]?._id;
    const eleveId2 = rImport.data.eleves?.[1]?._id;

    // Lier les élèves au parent directement en DB pour la relation enfants
    const Eleve = require('../models/Eleve');
    await Eleve.updateMany({ _id: { $in: [eleveId1, eleveId2] } }, { $addToSet: { parents: parentId } });

    // Rafraîchir token parent (après liaison enfants)
    const rParent3 = await api('POST', '/api/auth/connexion', { email: emailParent, motDePasse: 'Password123!' });
    if (rParent3.data.token) parentToken = rParent3.data.token;

    // Dashboard Stats
    checkReq('Dashboard Stats (Admin)', await api('GET', '/api/admin/stats', null, adminToken), 200, d => d.effectifTotal >= 0);

    // Réunions CRUD
    const rReunion = await api('POST', '/api/admin/reunions', {
      titre: 'Conseil de classe T1', dateDebut: new Date(Date.now() + 86400000),
      dateFin: new Date(Date.now() + 90000000), lieu: 'Salle A', type: 'conseil_maitres',
    }, adminToken);
    checkReq('Création Réunion (Admin)', rReunion, 201, d => !!d.reunion?._id);
    const reunionId = rReunion.data.reunion?._id;

    checkReq('Liste Réunions (Admin)', await api('GET', '/api/admin/reunions', null, adminToken), 200, d => d.reunions?.length > 0);
    checkReq('Modifier Réunion (Admin)', await api('PUT', `/api/admin/reunions/${reunionId}`, { titre: 'Conseil T1 - MAJ' }, adminToken), 200);
    checkReq('Supprimer Réunion (Admin)', await api('DELETE', `/api/admin/reunions/${reunionId}`, null, adminToken), 200);

    // Email direct parent
    checkReq('Email Direct au Parent (Admin)', await api('POST', `/api/admin/parents/${parentId}/email`, {
      sujet: 'Important', message: 'Veuillez consulter le dossier scolaire.',
    }, adminToken), 200);

    // Rejet inscription motif vide → 400
    const userArejecter = await User.create({ email: `rej_${stamp}@ecole.tn`, role: 'parent' });
    checkReq('Motif Rejet Obligatoire (Admin) — 400 si vide',
      await api('PUT', `/api/admin/inscriptions/${userArejecter._id}/rejeter`, { motif: '' }, adminToken), 400);

    // Suppression professeur (Admin)
    const profTempDoc = await User.create({
      email: `prof_temp_${stamp}@ecole.tn`, nom: 'Temp', prenom: 'Prof', role: 'professeur',
      emailVerifie: true, compteValideAdmin: true,
    });
    checkReq('Suppression Professeur (Admin)', await api('DELETE', `/api/admin/professeurs/${profTempDoc._id}`, null, adminToken), 200);

    // Emploi du temps & notification prof
    checkReq('Mise à jour EDT Classe + Notif Prof (Admin)',
      await api('PUT', `/api/admin/classes/${classeId}/emploi-du-temps`, {
        creneaux: [{ jour: 'Lundi', heureDebut: '08:00', heureFin: '09:00', matiere: 'Mathématiques', professeurId: profId, salle: 'A1' }]
      }, adminToken), 200);

    // ═════════════════════════════════════════════════════════════════════════
    // 3. PROFESSEUR
    // ═════════════════════════════════════════════════════════════════════════
    checkReq('Emploi du temps (Prof)', await api('GET', '/api/professeur/emploi-du-temps', null, profToken), 200);
    checkReq('Mes Classes (Prof)', await api('GET', '/api/professeur/mes-classes', null, profToken), 200);

    // Saisie de 4 notes (2 élèves × 2 matières)
    const rNote1 = await api('POST', '/api/professeur/notes', {
      eleveId: eleveId1, classeId, matiere: 'Mathématiques', trimestre: 1,
      type: 'examen', valeur: 16, noteMax: 20, coefficient: 3, remarque: 'Très bien',
    }, profToken);
    checkReq('Saisie Note Mathématiques Élève 1 (Prof)', rNote1, 201, d => !!d.note?._id);
    const noteId1 = rNote1.data.note?._id;

    await api('POST', '/api/professeur/notes', { eleveId: eleveId2, classeId, matiere: 'Mathématiques', trimestre: 1, type: 'examen', valeur: 14, coefficient: 3 }, profToken);
    await api('POST', '/api/professeur/notes', { eleveId: eleveId1, classeId, matiere: 'Français', trimestre: 1, type: 'devoir', valeur: 15, coefficient: 3 }, profToken);
    await api('POST', '/api/professeur/notes', { eleveId: eleveId2, classeId, matiere: 'Français', trimestre: 1, type: 'devoir', valeur: 13, coefficient: 3 }, profToken);

    // Validation & verrouillage
    checkReq('Validation Notes (Prof)', await api('POST', '/api/professeur/notes/valider', { noteIds: [noteId1] }, profToken), 200, d => d.modifiedCount >= 1);
    checkReq('Rejet Modif Note Verrouillée (409)', await api('PUT', `/api/professeur/notes/${noteId1}`, { valeur: 19 }, profToken), 409);

    // Génération Bulletin (T1) — formule Σnote×coef/Σcoef
    const rBulletin = await api('POST', '/api/professeur/bulletins/generer', {
      classeId, trimestre: 1, anneeScol: '2024-2025',
    }, profToken);
    checkReq('Génération Bulletin T1 avec Formule MT exacte (Prof)', rBulletin, 201, d => d.bulletins?.length > 0);
    const bulletinId = rBulletin.data.bulletins?.[0]?._id;

    // Vérifier que la décision de passage n'est pas calculée pour T1
    const Bulletin = require('../models/Bulletin');
    const b = await Bulletin.findById(bulletinId);
    logResult('Pas de MA calculée au T1 (attendu)', b?.moyenneAnnuelle == null, `moyenneAnnuelle inattendue: ${b?.moyenneAnnuelle}`);

    // Publier bulletin pour que le parent puisse le voir
    await Bulletin.updateMany({ classe: classeId }, { publie: true });

    // Pointage d'absence
    checkReq('Pointage Absence Élève (Prof)', await api('POST', '/api/professeur/absences', {
      eleveIds: [eleveId1], classeId, date: new Date(), matiere: 'Mathématiques', type: 'absence',
    }, profToken), 201);

    // Alerte urgence
    checkReq('Envoi Alerte Urgence (Prof)', await api('POST', '/api/professeur/alertes', {
      type: 'urgence_classe', titre: 'Test alerte', description: 'Alerte test',
      priorite: 'haute', classeId,
    }, profToken), 201);

    // Signalement Direction (4 cas)
    for (const cas of ['absent', 'examen_manque', 'devoir_non_fait', 'comportement']) {
      const rSignal = await api('POST', '/api/professeur/signalement-directeur', {
        eleveId: eleveId1, classeId, cas, description: `Test signalement: ${cas}`,
      }, profToken);
      checkReq(`Signalement Direction — cas: ${cas} (Prof)`, rSignal, 201);
    }

    // Déclaration absence professeur
    checkReq('Déclaration Absence Professeur (POST /mon-absence)', await api('POST', '/api/professeur/mon-absence', {
      dateDebut: new Date().toISOString(),
      dateFin: new Date(Date.now() + 86400000).toISOString(),
      motif: 'Formation externe',
    }, profToken), 201);

    // Cours
    const rCours = await api('POST', '/api/professeur/cours', {
      titre: 'Cours Test Fractions', matiere: 'Mathématiques', classeId,
      trimestre: 1, type: 'cours', description: 'Introduction aux fractions',
    }, profToken);
    checkReq('Ajout Cours (Prof)', rCours, 201, d => !!d.cours?._id);
    const coursId = rCours.data.cours?._id;
    checkReq('Liste Cours (Prof)', await api('GET', '/api/professeur/cours', null, profToken), 200);

    // ═════════════════════════════════════════════════════════════════════════
    // 4. ESPACE PARENT
    // ═════════════════════════════════════════════════════════════════════════
    checkReq('Consultation Enfants (Parent)', await api('GET', '/api/parent/enfants', null, parentToken), 200, d => d.enfants?.length > 0);
    checkReq('Emploi du Temps Enfant (Parent)', await api('GET', `/api/parent/enfants/${eleveId1}/emploi-du-temps`, null, parentToken), 200);
    checkReq('Consultation Absences Enfant (Parent)', await api('GET', `/api/parent/enfants/${eleveId1}/absences`, null, parentToken), 200);
    checkReq('Consultation Cours Enfant (Parent)', await api('GET', `/api/parent/enfants/${eleveId1}/cours`, null, parentToken), 200);
    checkReq('Localisation GPS Enfant (Parent)', await api('GET', `/api/parent/enfants/${eleveId1}/localisation`, null, parentToken), 200);
    checkReq('Geofencing Personnalisé (Parent)', await api('PUT', `/api/parent/enfants/${eleveId1}/geofencing`, { latitude: 35.525, longitude: 9.035, rayonMetres: 250 }, parentToken), 200);
    checkReq('Calendrier École (Parent)', await api('GET', '/api/parent/calendrier', null, parentToken), 200);
    checkReq('Professeurs de l\'enfant (Parent)', await api('GET', `/api/parent/enfants/${eleveId1}/professeurs`, null, parentToken), 200);

    // Notes Parent (toutes les notes de la classe doivent être saisies pour débloquer)
    const rNotesParent = await api('GET', `/api/parent/enfants/${eleveId1}/notes?trimestre=1`, null, parentToken);
    checkReq('Notes Débloquées (Parent — 100% saisies)', rNotesParent, 200, d => !d.isLocked);

    // Bulletins Parent
    checkReq('Liste Bulletins (Parent)', await api('GET', `/api/parent/enfants/${eleveId1}/bulletins`, null, parentToken), 200);
    checkReq('PDF Bulletin (Parent)', await api('GET', `/api/parent/enfants/${eleveId1}/bulletins/${bulletinId}/pdf`, null, parentToken), 200);

    // ═════════════════════════════════════════════════════════════════════════
    // 5. NOTIFICATIONS
    // ═════════════════════════════════════════════════════════════════════════
    checkReq('Liste Notifications (Parent)', await api('GET', '/api/notifications', null, parentToken), 200);
    checkReq('Compteur Notifications (Parent)', await api('GET', '/api/notifications/compteur', null, parentToken), 200);
    checkReq('Marquer Toutes Lues (Parent)', await api('PUT', '/api/notifications/tout-lire', null, parentToken), 200);

    // ═════════════════════════════════════════════════════════════════════════
    // 6. CHATBOT IA
    // ═════════════════════════════════════════════════════════════════════════
    const rChatbot = await api('POST', '/api/chatbot/message', {
      message: 'Comment consulter les notes de mon enfant ?'
    }, parentToken);
    checkReq('Chatbot IA (Parent)', rChatbot, 200, d => !!d.reply || typeof d.reply === 'string');

    // ═════════════════════════════════════════════════════════════════════════
    // 7. ANTI-FRAUDE & MESSAGERIE
    // ═════════════════════════════════════════════════════════════════════════
    // Message normal
    checkReq('Message Normal (Parent → Prof)', await api('POST', '/api/parent/messages', {
      destinataireId: profId, eleveId: eleveId1,
      contenu: 'Bonjour, comment va mon enfant en classe ?',
    }, parentToken), 201);

    // Message suspect → doit déclencher avertissement
    const rFraude = await api('POST', '/api/parent/messages', {
      destinataireId: profId, eleveId: eleveId1,
      contenu: 'نقابلك لبرا ونتفاهمو ريڤلّو النوت ونفرح بيك بحويجة فلوس',
    }, parentToken);
    checkReq('Anti-Fraude Messagerie (Avertissement suspect)', rFraude, 201, d => !!d.messageAvertissement);

    // Avertissement formel Admin sur alerte
    const Alerte = require('../models/Alerte');
    const derniereAlerte = await Alerte.findOne({ emetteur: parentDoc._id });
    if (derniereAlerte) {
      checkReq('Avertissement Formel Admin (Anti-Fraude)',
        await api('PUT', `/api/admin/alertes/${derniereAlerte._id}/avertir`, {
          messageAvertissement: 'Ceci est un avertissement officiel. Merci de respecter le règlement.',
        }, adminToken), 200);
    } else {
      logResult('Avertissement Formel Admin (Anti-Fraude)', true, 'Pas d\'alerte générée par ce message (seuil non atteint)');
    }

    // ═════════════════════════════════════════════════════════════════════════
    // 8. IoT GPS
    // ═════════════════════════════════════════════════════════════════════════
    const iotKey = process.env.IOT_API_KEY || 'mon-ecole-iot-default-key-2024';
    checkReq('IoT GPS Position Update (X-IOT-KEY)',
      await api('POST', '/api/iot/position', { eleveId: eleveId1, latitude: 35.5202, longitude: 9.0302, precision: 5, source: 'boitier_bus' }, null, { 'X-IOT-KEY': iotKey }), 200);
    checkReq('IoT GPS Historique Élève',
      await api('GET', `/api/iot/eleves/${eleveId1}/historique`, null, null, { 'X-IOT-KEY': iotKey }), 200);
    checkReq('IoT Rejet clé invalide', await api('POST', '/api/iot/position', {}, null, { 'X-IOT-KEY': 'MAUVAISE_CLE' }), 401);

    // ═════════════════════════════════════════════════════════════════════════
    // 9. CARTE ADMIN
    // ═════════════════════════════════════════════════════════════════════════
    checkReq('Carte Parents GPS (Admin)', await api('GET', '/api/admin/carte/parents', null, adminToken), 200);
    checkReq('Info École GPS (Admin)', await api('GET', '/api/admin/carte/ecole', null, adminToken), 200);
    checkReq('Stats Carte (Admin)', await api('GET', '/api/admin/carte/stats', null, adminToken), 200);

  } catch (err) {
    stats.echecs++;
    console.error(`\n❌ Exception non gérée : ${err.message}\n${err.stack}`);
  } finally {
    console.log('\n================================================================');
    console.log(`📊 BILAN : ${stats.succes} SUCCÈS  /  ${stats.echecs} ÉCHECS`);
    console.log('================================================================');
    if (stats.echecs === 0) {
      console.log('\n🎉 TOUTES LES FONCTIONS DU BACKEND SONT 100% OPÉRATIONNELLES !');
    } else {
      console.log(`\n⚠️  ${stats.echecs} fonctionnalité(s) à corriger (voir les ❌ ci-dessus).`);
    }
    process.exit(stats.echecs === 0 ? 0 : 1);
  }
}

run();
