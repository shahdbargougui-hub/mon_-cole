const CLOUDFLARE_AI_URL = 'https://livescore.achourahmed709.workers.dev';

/**
 * Appelle l'API Google Gemini 1.5.
 * @param {string} prompt
 * @returns {Promise<string>}
 */
async function callGeminiAI(prompt) {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) return null;

  try {
    const response = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${apiKey}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        contents: [{ parts: [{ text: prompt }] }]
      })
    });
    const data = await response.json();
    const reply = data?.candidates?.[0]?.content?.parts?.[0]?.text;
    return reply || null;
  } catch (error) {
    console.error('❌ Erreur lors de l\'appel à Gemini AI :', error.message);
    return null;
  }
}

/**
 * Appelle l'API IA (Gemini avec fallback sur Cloudflare Workers AI).
 * @param {string} prompt Le prompt formaté envoyé au modèle de langage.
 * @returns {Promise<string>} La réponse générée par l'IA.
 */
async function callAI(prompt) {
  const geminiResponse = await callGeminiAI(prompt);
  if (geminiResponse) return geminiResponse;

  try {
    const response = await fetch(CLOUDFLARE_AI_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ message: prompt })
    });
    const data = await response.json();
    return data?.reply || "Désolé, je ne parviens pas à traiter votre demande actuellement.";
  } catch (error) {
    console.error('❌ Erreur lors de l\'appel à Cloudflare AI :', error.message);
    return "Désolé, je rencontre des difficultés de connexion avec mon module d'intelligence artificielle.";
  }
}

async function callCloudflareAI(prompt) {
  return callAI(prompt);
}

/**
 * Génère un prompt enrichi par le contexte utilisateur et historique de chat.
 * @param {object} user L'utilisateur Mongoose qui discute.
 * @param {string} userMessage Le dernier message de l'utilisateur.
 * @param {Array<{role: string, content: string}>} conversationHistory L'historique récent des messages.
 * @returns {Promise<string>} La réponse personnalisée.
 */
async function getAIResponseForUser(user, userMessage, conversationHistory = []) {
  let systemPrompt = `Tu es l'Assistant AI de l'application "Mon École", une plateforme scolaire primaire en Tunisie. `;
  
  if (user.role === 'parent') {
    systemPrompt += `Tu t'adresses au parent ${user.prenomPere || user.prenom || ''} ${user.nomPere || user.nom || ''}. `;
    systemPrompt += `Ton rôle est d'accompagner ce parent en lui expliquant le fonctionnement de l'application, en lui donnant des conseils d'apprentissage à la maison pour son enfant, ou en répondant à ses questions. Réponds de façon bienveillante, constructive, claire et polie. S'il te parle en français ou en arabe, réponds-lui dans la même langue. `;
  } else if (user.role === 'professeur') {
    systemPrompt += `Tu t'adresses à l'enseignant ${user.prenom} ${user.nom}. `;
    systemPrompt += `Aide-le sur des aspects pédagogiques (idées d'exercices, méthodes d'enseignement du primaire) ou techniques concernant l'application. `;
  } else {
    systemPrompt += `Tu t'adresses à l'administrateur de l'école. `;
    systemPrompt += `Fournis-lui de l'assistance technique ou des informations de gestion d'école. `;
  }

  systemPrompt += `\nConsignes strictes :\n- Fais des réponses courtes (2 à 4 phrases max).\n- Reste poli et cordial.\n- Réponds dans la langue du dernier message.\n\n`;

  let formattedHistory = "";
  if (conversationHistory && conversationHistory.length > 0) {
    formattedHistory = "Historique de la conversation :\n" + conversationHistory.map(m => `${m.role === 'user' ? 'Utilisateur' : 'Assistant'}: ${m.content}`).join('\n') + '\n\n';
  }

  const fullPrompt = `${systemPrompt}${formattedHistory}Utilisateur: ${userMessage}\nAssistant:`;

  return await callCloudflareAI(fullPrompt);
}

async function generateProactiveSupportMessage(parentName, studentName, subject, grade, noteMax, remark) {
  const prompt = `Tu es l'Assistant AI de l'application scolaire "Mon École".
Génère un message d'accompagnement et de soutien très bienveillant à envoyer au parent ${parentName} au sujet de son enfant ${studentName}.
L'enfant vient d'avoir une note de ${grade}/${noteMax} en ${subject}.
Le commentaire du professeur est : "${remark || 'Aucun commentaire'}".

Rédige un message chaleureux et constructif qui :
1. Dédramatise la note et encourage le parent.
2. Donne exactement 2 conseils concrets et simples de révision ou d'aide à la maison pour cette matière (${subject}).
3. Invite le parent à te répondre directement s'il souhaite d'autres conseils d'exercices ou d'organisation.
4. Réponds en français. Fais court (max 4-5 phrases). Signe simplement "Assistant AI".`;

  return await callCloudflareAI(prompt);
}

module.exports = {
  callCloudflareAI,
  getAIResponseForUser,
  generateProactiveSupportMessage
};
