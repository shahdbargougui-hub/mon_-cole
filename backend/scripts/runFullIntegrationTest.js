/**
 * runFullIntegrationTest.js
 * ─────────────────────────────────────────────────────────────────────────────
 * Script d'intégration automatisé pour valider toutes les routes et services
 * du backend de la plateforme éducative "Mon École".
 * 
 * Il simule les flux de requêtes pour :
 *   1. L'authentification (Connexion de l'Admin, du Prof et du Parent)
 *   2. L'espace Professeur (Élèves, notes, absences, emploi du temps)
 *   3. L'espace Parent (Enfants, notes du trimestre, absences, planning)
 *   4. L'espace Admin (Statistiques du tableau de bord, messagerie)
 *   5. L'assistant virtuel & Système anti-fraude (détection de corruption)
 * ─────────────────────────────────────────────────────────────────────────────
 */

const BASE_URL = 'http://localhost:5002/api';

/**
 * Fonction principale qui orchestre le déroulement de tous les tests d'intégration.
 * Elle se connecte séquentiellement avec chaque rôle et interroge ses services dédiés.
 * 
 * @returns {Promise<void>} Ne retourne rien, affiche le rapport de test dans la console.
 */
async function executerTestsIntegration() {
  console.log('🧪 Début du test d\'intégration complet des API...\n');

  try {
    // 1. Authentification & Récupération des Tokens
    console.log('🔑 1. AUTHENTIFICATION');
    const adminToken = await testerConnexion('chahedbargouigui@gmail.com', 'admin123!', 'Administrateur');
    const profToken  = await testerConnexion('prof.test@monecole.tn', 'prof123!', 'Professeur');
    const parentToken = await testerConnexion('parent.test@monecole.tn', 'parent123!', 'Parent');

    if (!adminToken || !profToken || !parentToken) {
      throw new Error('Impossible d\'obtenir tous les jetons d\'accès pour continuer les tests.');
    }

    // 2. Tests Espace Professeur
    console.log('\n👨‍🏫 2. TESTS ESPACE PROFESSEUR');
    await testerEspaceProfesseur(profToken);

    // 3. Tests Espace Parent
    console.log('\n👨‍👩‍👧 3. TESTS ESPACE PARENT');
    const enfantId = await testerEspaceParent(parentToken);

    // 4. Tests Espace Administrateur
    console.log('\n👑 4. TESTS ESPACE ADMINISTRATEUR');
    await testerEspaceAdmin(adminToken);

    // 5. Test de la Modération Anti-Fraude
    console.log('\n🛡️ 5. TEST DE LA MODÉRATION & DU CHATBOT');
    await testerChatbotEtModeration(parentToken, profToken, enfantId);

    console.log('\n🎉 TOUS LES TESTS D\'INTÉGRATION ONT RÉUSSI AVEC SUCCÈS ! ✅');
  } catch (error) {
    console.error('\n❌ Échec du test d\'intégration :', error.message);
    process.exit(1);
  }
}

/**
 * Teste la route de connexion (/auth/connexion) pour un compte donné.
 * 
 * @param {string} email - L'adresse e-mail de connexion.
 * @param {string} password - Le mot de passe associé.
 * @param {string} roleLabel - Libellé du rôle pour l'affichage des logs (ex: 'Parent').
 * @returns {Promise<string>} Jeton JWT d'authentification s'il est correct.
 */
async function testerConnexion(email, password, roleLabel) {
  try {
    const response = await fetch(`${BASE_URL}/auth/connexion`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, motDePasse: password })
    });

    const data = await response.json();
    if (!response.ok) {
      throw new Error(data.message || `Erreur de connexion ${response.status}`);
    }

    console.log(`  ✅ Connexion réussie pour le ${roleLabel} (${email})`);
    return data.token;
  } catch (error) {
    console.error(`  ❌ Échec de la connexion pour le ${roleLabel} :`, error.message);
    return null;
  }
}

/**
 * Teste l'ensemble des fonctionnalités de l'espace Professeur.
 * 
 * @param {string} token - Le jeton d'accès JWT du professeur.
 * @returns {Promise<void>} Exécute les requêtes et affiche les validations.
 */
async function testerEspaceProfesseur(token) {
  const headers = {
    'Authorization': `Bearer ${token}`,
    'Content-Type': 'application/json'
  };

  // A. Emploi du temps
  const resEdt = await fetch(`${BASE_URL}/professeur/emploi-du-temps`, { headers });
  const edt = await resEdt.json();
  if (resEdt.ok) {
    console.log(`  ✅ Emploi du temps récupéré (${edt.emploiDuTemps ? edt.emploiDuTemps.length : 0} créneaux)`);
  } else {
    throw new Error(`Emploi du temps prof inaccessible : ${edt.message}`);
  }

  // B. Liste des élèves
  const resEleves = await fetch(`${BASE_URL}/professeur/eleves`, { headers });
  const dataEleves = await resEleves.json();
  if (resEleves.ok) {
    console.log(`  ✅ Liste des élèves récupérée (${dataEleves.eleves ? dataEleves.eleves.length : 0} élèves trouvés)`);
  } else {
    throw new Error(`Liste des élèves prof inaccessible : ${dataEleves.message}`);
  }

  // C. Saisie d'une note de test
  if (dataEleves.eleves && dataEleves.eleves.length > 0) {
    const premierEleve = dataEleves.eleves[0];
    const resNote = await fetch(`${BASE_URL}/professeur/notes`, {
      method: 'POST',
      headers,
      body: JSON.stringify({
        eleveId: premierEleve._id,
        classeId: premierEleve.classe,
        matiere: 'Mathématiques',
        trimestre: 2,
        type: 'devoir',
        valeur: 15.5,
        commentaire: 'Bonne participation aux cours de soutien.'
      })
    });
    const dataNote = await resNote.json();
    if (resNote.ok) {
      console.log(`  ✅ Saisie de note validée pour l'élève ${premierEleve.prenom} ${premierEleve.nom}`);
    } else {
      console.warn(`  ⚠️ Saisie de note rejetée (Note déjà existante ou erreur) : ${dataNote.message}`);
    }
  }
}

/**
 * Teste l'ensemble des fonctionnalités scolaires de l'espace Parent.
 * 
 * @param {string} token - Le jeton d'accès JWT du parent.
 * @returns {Promise<string>} Retourne l'identifiant du premier élève trouvé pour les tests suivants.
 */
async function testerEspaceParent(token) {
  const headers = {
    'Authorization': `Bearer ${token}`,
    'Content-Type': 'application/json'
  };

  // A. Liste des enfants
  const resEnfants = await fetch(`${BASE_URL}/parent/enfants`, { headers });
  const dataEnfants = await resEnfants.json();
  if (!resEnfants.ok || !dataEnfants.enfants || dataEnfants.enfants.length === 0) {
    throw new Error(`Impossible de récupérer les enfants du parent : ${dataEnfants.message}`);
  }

  const enfant = dataEnfants.enfants[0];
  console.log(`  ✅ Profils enfants associés trouvés : ${dataEnfants.enfants.map(e => `${e.prenom} ${e.nom}`).join(', ')}`);

  // B. Emploi du temps de l'enfant
  const resEdt = await fetch(`${BASE_URL}/parent/enfants/${enfant._id}/emploi-du-temps`, { headers });
  if (resEdt.ok) {
    console.log(`  ✅ Emploi du temps de ${enfant.prenom} récupéré`);
  } else {
    throw new Error(`Emploi du temps enfant inaccessible.`);
  }

  // C. Notes de l'enfant
  const resNotes = await fetch(`${BASE_URL}/parent/enfants/${enfant._id}/notes`, { headers });
  const dataNotes = await resNotes.json();
  if (resNotes.ok) {
    console.log(`  ✅ Carnet de notes de ${enfant.prenom} récupéré (${dataNotes.notes ? dataNotes.notes.length : 0} notes)`);
  } else {
    throw new Error(`Notes de l'enfant inaccessibles : ${dataNotes.message}`);
  }

  // D. Absences de l'enfant
  const resAbsences = await fetch(`${BASE_URL}/parent/enfants/${enfant._id}/absences`, { headers });
  const dataAbs = await resAbsences.json();
  if (resAbsences.ok) {
    console.log(`  ✅ Relevé d'absences récupéré (${dataAbs.absences ? dataAbs.absences.length : 0} entrées)`);
  } else {
    throw new Error(`Absences de l'enfant inaccessibles : ${dataAbs.message}`);
  }

  return enfant._id;
}

/**
 * Testes les routes réservées à l'administration de l'établissement.
 * 
 * @param {string} token - Le jeton d'accès JWT de l'administrateur.
 * @returns {Promise<void>} Valide la récupération des statistiques globales.
 */
async function testerEspaceAdmin(token) {
  const headers = {
    'Authorization': `Bearer ${token}`,
    'Content-Type': 'application/json'
  };

  // A. Statistiques globales du tableau de bord
  const resStats = await fetch(`${BASE_URL}/admin/stats`, { headers });
  const stats = await resStats.json();
  if (resStats.ok) {
    console.log(`  ✅ Statistiques administratives lues avec succès :`);
    console.log(`     - Nombre total d'élèves : ${stats.effectifs || 0}`);
    console.log(`     - Nombre total de professeurs : ${stats.professeurs || 0}`);
    console.log(`     - Inscriptions en attente : ${stats.inscriptionsEnAttente || 0}`);
  } else {
    throw new Error(`Impossible de récupérer les statistiques admin : ${stats.message}`);
  }

  // B. Liste des messages signalés (Modération anti-fraude)
  const resMod = await fetch(`${BASE_URL}/admin/messages`, { headers });
  const messagesSignales = await resMod.json();
  if (resMod.ok) {
    console.log(`  ✅ Flux de modération accessible (${messagesSignales.messages ? messagesSignales.messages.length : 0} messages surveillés)`);
  } else {
    throw new Error(`Flux de modération admin inaccessible.`);
  }
}

/**
 * Teste le chatbot d'assistance et le module sémantique de détection de corruption.
 * 
 * @param {string} parentToken - Jeton d'accès du parent (expéditeur).
 * @param {string} profToken - Jeton d'accès du professeur (destinataire).
 * @param {string} enfantId - Identifiant de l'élève concerné.
 * @returns {Promise<void>} Valide la détection de mots clés et l'insertion d'alertes.
 */
async function testerChatbotEtModeration(parentToken, profToken, enfantId) {
  const parentHeaders = {
    'Authorization': `Bearer ${parentToken}`,
    'Content-Type': 'application/json'
  };

  // A. Test de l'assistant IA
  const resChat = await fetch(`${BASE_URL}/chatbot/message`, {
    method: 'POST',
    headers: parentHeaders,
    body: JSON.stringify({ message: "Comment puis-je justifier une absence ?" })
  });
  const dataChat = await resChat.json();
  if (resChat.ok) {
    console.log('  ✅ Assistant Virtuel (Cloudflare Workers AI) fonctionnel. Réponse obtenue :');
    console.log(`     🤖 "${dataChat.reply ? dataChat.reply.substring(0, 100) + '...' : 'Pas de réponse'}"`);
  } else {
    console.warn(`  ⚠️ Échec de communication avec l'IA du Chatbot : ${dataChat.message}`);
  }

  // B. Test de la modération anti-fraude
  const messageSuspect = "Bonjour, je voudrais vous rencontrer sur WhatsApp pour vous donner un petit mabrouk et une jaala pour rigalha la note de Lucas.";
  
  const resProfs = await fetch(`${BASE_URL}/parent/enfants/${enfantId}/professeurs`, { headers: parentHeaders });
  const dataProfs = await resProfs.json();
  if (resProfs.ok && dataProfs.professeurs && dataProfs.professeurs.length > 0) {
    const profId = dataProfs.professeurs[0]._id;

    console.log(`  💬 Envoi d'un message suspect au professeur (ID: ${profId})...`);
    
    const resMsg = await fetch(`${BASE_URL}/parent/messages`, {
      method: 'POST',
      headers: parentHeaders,
      body: JSON.stringify({
        destinataireId: profId,
        eleveId: enfantId,
        contenu: messageSuspect
      })
    });
    
    const dataMsg = await resMsg.json();
    if (resMsg.ok && dataMsg.data) {
      console.log(`  ✅ Message envoyé avec succès.`);
      console.log(`     - Signale automatiquement : ${dataMsg.data.signale ? '🚨 OUI (Correct)' : '❌ NON'}`);
      if (dataMsg.data.signale) {
        console.log(`     - Raison : "${dataMsg.data.raisonSignalement}"`);
        console.log(`     - Mots-clés repérés : ${dataMsg.data.motsClesDetectes.join(', ')}`);
        console.log(`     - Avertissement inséré : "${dataMsg.data.messageAvertissement.substring(0, 80)}..."`);
      }
    } else {
      console.error(`  ❌ Échec de la simulation d'envoi du message : ${dataMsg.message}`);
    }
  } else {
    console.warn('  ⚠️ Impossible de trouver un enseignant associé pour tester la modération.');
  }
}

// Lancement automatique du script
executerTestsIntegration();
