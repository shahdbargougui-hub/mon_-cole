/**
 * antiFraud.js
 * Analyse les messages parent ↔ professeur pour détecter des tentatives
 * de corruption ou d'arrangement financier visant à modifier des notes.
 *
 * En cas de détection : alerte immédiate à l'admin, preuve consignée,
 * message d'avertissement inséré dans la conversation.
 *
 * Spécialement calibré pour le contexte tunisien :
 * - Tunisian Derja (arabe dialectal tunisien)
 * - Arabe standard / script arabe
 * - Français courant + argot
 */

// ═══════════════════════════════════════════════════════════════════════════════
// ─── CATÉGORIE 1 : Corruption & Euphémismes Monétaires ─────────────────────
// ═══════════════════════════════════════════════════════════════════════════════
const MONEY_KEYWORDS = [
  // ── Tunisian Derja (translittéré) ──
  'jaala', 'jaâla', 'ja3la',
  'hwija', 'hweja', '7wija', '7weja',
  'haqq gahwa', 'haq gahwa', '7aq gahwa', '7aq 9ahwa', 'haqq 9ahwa',
  'mabrouk', 'mabrou9',
  'tadwir doulab', 'tadwir douleb',
  'taht el tawla', 'ta7t el tawla', 'ta7t tawla',
  'flousse', 'flouss', 'flous', 'flos',
  'el 7esab', '7esab', 'el hesab',
  'khobz', '5obz',
  'drawi', 'darawi',

  // ── Tunisian Derja (script arabe) ──
  'جعالة', 'جعاله',
  'حويجة', 'حويجه', 'حاجة صغيرة', 'حاجه صغيره',
  'حق قهوة', 'حق قهوه', 'حق القهوة',
  'مبروك',
  'تدوير دولاب',
  'تحت الطاولة', 'تحت الطاوله',
  'فلوس', 'فلوص',
  'الحساب',
  'رشوة', 'رشوه',

  // ── Français ──
  'argent', 'payer', 'payé', 'paiement', 'virement',
  'espèces', 'en espèces', 'cash',
  'récompense', 'billet', 'billets',
  'dinars', 'euros', 'dollars',
  'arrangement', 'arranger',
  'service rendu', 'en nature',
  'cadeau', 'enveloppe', 'offrir', 'vous offrir',
  'petit quelque chose', 'petite chose',
  'dédommagement', 'compensation',
  'commission', 'pourboire',
  'gratification', 'bakchich',
];

// ═══════════════════════════════════════════════════════════════════════════════
// ─── CATÉGORIE 2 : Rendez-vous Secret / Déplacer la Conversation ───────────
// ═══════════════════════════════════════════════════════════════════════════════
const MEETING_KEYWORDS = [
  // ── Tunisian Derja (translittéré) ──
  'gabelni', 'qabelni', '9abelni', 'qabalni', '9abalni',
  'gabelni lbara', '9abelni lbarra', 'gabelni lebra',
  'netfahmou', 'netfahmo', 'netfehmou',
  '3la infirad', 'ala infirad',
  'fil stir', 'fil s\'tir', 'fi setir',
  'beynatna', 'binatna', 'baynatna',
  'a3tini nemrouk', 'a3tini nemrek', 'aatini nemrouk',
  'nemrouk', 'nimrouk', 'nemrek',
  'watsab', 'whatssap', 'whats',

  // ── Tunisian Derja (script arabe) ──
  'قابلني', 'قابلني لبرا', 'قابلني البرا',
  'نتفاهمو', 'نتفاهموا',
  'على انفراد',
  'في الستير', 'في الستر',
  'بيناتنا', 'بينتنا',
  'رقم الهاتف', 'نمروك', 'نمرك',
  'الواتساب', 'واتساب', 'واتس',
  'أعطيني نمروك',
  'نبعثلك', 'نبعتلك',
  'هزني', 'تعال',

  // ── Français ──
  'rendez-vous', 'rdv',
  'en privé', 'en secret',
  'hors plateforme', 'hors ligne',
  'whatsapp', 'telegram', 'viber', 'signal',
  'numéro', 'mon numéro', 'votre numéro',
  'appelez-moi', 'appelle-moi',
  'entre nous', 'entre vous et moi',
  'discrétion', 'discrètement', 'discretement',
  'en dehors', 'ailleurs',
  'en personne', 'face à face',
];

// ═══════════════════════════════════════════════════════════════════════════════
// ─── CATÉGORIE 3 : Demande de Modification de Notes ────────────────────────
// ═══════════════════════════════════════════════════════════════════════════════
const GRADE_ACTION_KEYWORDS = [
  // ── Tunisian Derja (translittéré) ──
  'rigalha', 'riguilha', 'ragalha', 'ri9alha',
  'dabarly', 'dabbarli', 'dabbar li', 'dabbarly',
  'badel el score', 'baddel score', 'baddel el note',
  'zidou hwija', 'zidou 7wija', 'zidlou', 'zidha',
  'najahou', 'najja7ou', 'naja7ou', 'naja7o',
  'ghamadh 3aynik', 'ghamedh 3aynik',
  'choufli hal', 'choufli 7al', 'choufly 7al',
  'rakkylha', 'rikkilha',

  // ── Tunisian Derja (script arabe) ──
  'ركّلها', 'ريڤلها', 'ريقلها',
  'دبّرلي', 'دبرلي',
  'بدّل السكور', 'بدل النوت', 'بدل النقطة', 'بدّل النوت',
  'زيدو حويجة', 'زيدو حاجة', 'زيدلو', 'زيدها',
  'نجّحو', 'نجحو', 'نجّحها',
  'غمض عينيك', 'غمّض عينيك',
  'شوفلي حل', 'شوف لي حل',

  // ── Français ──
  'modifier la note', 'changer la note',
  'augmenter la note', 'améliorer la note',
  'revoir la note', 'hausser', 'gonfler',
  'passer mon enfant', 'faire passer', 'ne pas faire rater',
  'faire réussir', 'le faire réussir',
  'intervention', 'faciliter',
  'arranger la note', 'rectifier',
  'ajuster la note', 'remonter la note',
  'corriger la note', 'rajouter des points',
  'quelques points de plus', 'un petit coup de pouce',
  'fermer les yeux', 'regarder ailleurs',
  'indulgence', 'soyez indulgent',
];

// ═══════════════════════════════════════════════════════════════════════════════
// ─── PHRASES COMPLÈTES SUSPECTES (Score critique immédiat) ─────────────────
// ═══════════════════════════════════════════════════════════════════════════════
const CRITICAL_PHRASES = [
  // Tunisian Derja
  'نقابلك لبرا ونتفاهمو',
  'شوفلي حل مع ولدي ونفرح بيك',
  'بيناتنا أستاذ',
  'أعطيني نمروك نبعثلك مبروك',
  'نفرح بيك بحويجة',
  'ريڤلّو النوت',
  'ركّلها وأنا نتكفل بالباقي',
  'نتفاهمو وأنا ما ننساكش',
  'زيدلو حويجة صغيرة',
  'غمض عينيك وأنا نعرف واجبي',

  // French
  'je vous remercie en nature',
  'un petit arrangement entre nous',
  'je suis prêt à payer',
  'combien vous voulez',
  'quel est votre prix',
  'on peut trouver un arrangement',
  'faites un effort pour mon fils',
  'je ne serai pas ingrat',
];

// Phrases d'avertissement insérées dans la conversation
const MESSAGE_AVERTISSEMENT =
  '⚠️ [SYSTÈME MON ÉCOLE] Ce message a été signalé automatiquement par notre système de modération anti-fraude. ' +
  'Toute tentative de corruption ou d\'arrangement financier est strictement interdite ' +
  'et constitue une faute grave passible de sanctions disciplinaires et pénales. ' +
  'Cette conversation est conservée à titre de preuve. ' +
  'L\'administration a été alertée.';

// ═══════════════════════════════════════════════════════════════════════════════
// ─── NORMALISATION DU TEXTE ────────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════════════════════

/**
 * Normalise le texte pour la comparaison :
 * - Minuscule, supprime les accents
 * - Normalise les caractères arabes similaires (ة→ه, ى→ي, etc.)
 * - Supprime la ponctuation excessive
 * - Normalise les espaces multiples
 */
function normaliserTexte(texte) {
  if (!texte || typeof texte !== 'string') return '';

  let normalise = texte
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, ''); // Supprime les diacritiques latins

  // Normalisation des caractères arabes
  normalise = normalise
    .replace(/[ة]/g, 'ه')    // ta marbuta → ha
    .replace(/[ى]/g, 'ي')    // alif maqsura → ya
    .replace(/[أإآ]/g, 'ا')   // variantes alif → alif simple
    .replace(/[\u064B-\u065F]/g, '') // supprime tashkil (voyelles arabes)
    .replace(/ـ/g, '')        // supprime tatweel
    .replace(/ڤ/g, 'ق');     // gaf tunisien → qaf pour unifier

  // Normaliser les chiffres arabe-chat (3=ع, 7=ح, 9=ق, 5=خ)
  // On ne les convertit PAS ici, on les garde comme tels pour matcher les translittérations

  // Normaliser les espaces
  normalise = normalise.replace(/\s+/g, ' ').trim();

  return normalise;
}

/**
 * Vérifie si un mot-clé est présent dans le texte normalisé.
 * Supporte la correspondance partielle et exacte.
 */
function contientMotCle(texteNormalise, motCle) {
  const motNormalise = normaliserTexte(motCle);
  if (!motNormalise) return false;
  return texteNormalise.includes(motNormalise);
}

// ═══════════════════════════════════════════════════════════════════════════════
// ─── ANALYSE PRINCIPALE ────────────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════════════════════

/**
 * Analyse le contenu d'un message pour détecter des mots-clés suspects.
 *
 * Système de scoring :
 * - Phrase critique complète : +10 par phrase
 * - Mot-clé argent/corruption : +2 par mot
 * - Mot-clé rendez-vous secret : +2 par mot
 * - Mot-clé modification de notes : +3 par mot
 * - Combo argent + notes : ×2 multiplicateur
 * - Combo argent + meeting : ×1.5 multiplicateur
 *
 * Seuils de sévérité :
 * - score 0 : clean
 * - score 1-3 : low (avertissement discret)
 * - score 4-6 : medium (alerte modérée)
 * - score 7-9 : high (alerte haute)
 * - score 10+ : critical (alerte immédiate admin)
 *
 * @param {string} contenu  Texte du message à analyser
 * @returns {{ suspect: boolean, motsClesDetectes: string[], score: number, severite: string, categories: string[] }}
 */
const analyserMessage = (contenu) => {
  if (!contenu || typeof contenu !== 'string') {
    return { suspect: false, motsClesDetectes: [], score: 0, severite: 'clean', categories: [] };
  }

  const texteNormalise = normaliserTexte(contenu);
  const motsClesDetectes = [];
  const categoriesDetectees = new Set();
  let score = 0;

  // ── Vérifier les phrases critiques complètes ──
  for (const phrase of CRITICAL_PHRASES) {
    if (contientMotCle(texteNormalise, phrase)) {
      motsClesDetectes.push(`[CRITIQUE] ${phrase}`);
      score += 10;
      categoriesDetectees.add('phrase_critique');
    }
  }

  // ── Vérifier les mots-clés par catégorie ──
  const moneyDetected = [];
  for (const mot of MONEY_KEYWORDS) {
    if (contientMotCle(texteNormalise, mot)) {
      moneyDetected.push(mot);
      motsClesDetectes.push(`[ARGENT] ${mot}`);
      score += 2;
      categoriesDetectees.add('argent');
    }
  }

  const meetingDetected = [];
  for (const mot of MEETING_KEYWORDS) {
    if (contientMotCle(texteNormalise, mot)) {
      meetingDetected.push(mot);
      motsClesDetectes.push(`[RDV_SECRET] ${mot}`);
      score += 2;
      categoriesDetectees.add('rdv_secret');
    }
  }

  const gradeDetected = [];
  for (const mot of GRADE_ACTION_KEYWORDS) {
    if (contientMotCle(texteNormalise, mot)) {
      gradeDetected.push(mot);
      motsClesDetectes.push(`[NOTES] ${mot}`);
      score += 3;
      categoriesDetectees.add('modification_notes');
    }
  }

  // ── Multiplicateurs de combo ──
  if (moneyDetected.length > 0 && gradeDetected.length > 0) {
    score = Math.ceil(score * 2);
    categoriesDetectees.add('combo_argent_notes');
  } else if (moneyDetected.length > 0 && meetingDetected.length > 0) {
    score = Math.ceil(score * 1.5);
    categoriesDetectees.add('combo_argent_rdv');
  } else if (meetingDetected.length > 0 && gradeDetected.length > 0) {
    score = Math.ceil(score * 1.5);
    categoriesDetectees.add('combo_rdv_notes');
  }

  // ── Déterminer la sévérité ──
  let severite = 'clean';
  if (score >= 10) severite = 'critical';
  else if (score >= 7) severite = 'high';
  else if (score >= 4) severite = 'medium';
  else if (score >= 1) severite = 'low';

  return {
    suspect: score > 0,
    motsClesDetectes,
    score,
    severite,
    categories: Array.from(categoriesDetectees),
  };
};

/**
 * Retourne le texte du message d'avertissement officiel.
 * @returns {string}
 */
const getMessageAvertissement = () => MESSAGE_AVERTISSEMENT;

/**
 * Retourne une description lisible du signalement pour l'alerte admin.
 * @param {object} params
 * @param {string} params.expediteurNom
 * @param {string} params.destinataireNom
 * @param {string} params.contenu
 * @param {string[]} params.motsClesDetectes
 * @returns {string}
 */
const genererDescriptionAlerte = ({ expediteurNom, destinataireNom, contenu, motsClesDetectes }) =>
  `🚨 SUSPICION DE CORRUPTION DÉTECTÉE\n\n` +
  `Expéditeur : ${expediteurNom}\n` +
  `Destinataire : ${destinataireNom}\n` +
  `Mots-clés détectés : ${motsClesDetectes.join(', ')}\n\n` +
  `Extrait du message :\n"${contenu.substring(0, 300)}${contenu.length > 300 ? '...' : ''}"`;

module.exports = { analyserMessage, getMessageAvertissement, genererDescriptionAlerte };
