/**
 * generateDoc.js
 * Utilitaire d'exportation de documents sous différents formats (.txt, .docx, .html).
 */

const fs   = require('fs');
const path = require('path');

/**
 * Génère le contenu texte brut d'un cours ou support pédagogique.
 * @param {object} cours
 * @returns {string}
 */
const genererTexteCours = (cours) => {
  let output = `==================================================\n`;
  output += `TITRE : ${cours.titre}\n`;
  output += `MATIERE : ${cours.matiere} | CLASSE : ${cours.classe?.nom || 'N/A'}\n`;
  output += `DATE : ${new Date(cours.createdAt || Date.now()).toLocaleDateString('fr-FR')}\n`;
  output += `==================================================\n\n`;

  if (cours.description) {
    output += `DESCRIPTION :\n${cours.description}\n\n`;
  }

  if (cours.youtubeUrl) {
    output += `LIEN VIDEO YOUTUBE :\n${cours.youtubeUrl}\n\n`;
  }

  if (cours.quiz && cours.quiz.length > 0) {
    output += `--------------------------------------------------\n`;
    output += `QUIZ / EXERCICES ASSOCIES :\n`;
    output += `--------------------------------------------------\n`;
    cours.quiz.forEach((q, idx) => {
      output += `\nQuestion ${idx + 1} : ${q.question}\n`;
      (q.options || []).forEach((opt, oIdx) => {
        output += `  [${String.fromCharCode(65 + oIdx)}] ${opt}\n`;
      });
    });
  }

  return output;
};

/**
 * Génère une structure HTML propre pouvant être enregistrée sous forme de .docx / HTML.
 * @param {object} cours
 * @returns {string}
 */
const genererHtmlDocxCours = (cours) => {
  return `
    <!DOCTYPE html>
    <html>
    <head>
      <meta charset="utf-8">
      <title>${cours.titre}</title>
      <style>
        body { font-family: Arial, sans-serif; margin: 40px; color: #333; line-height: 1.6; }
        h1 { color: #1A3C5E; border-bottom: 2px solid #1A3C5E; padding-bottom: 8px; }
        .meta { background: #F4F6F9; padding: 12px; border-radius: 6px; margin-bottom: 20px; font-size: 14px; }
        .quiz-item { background: #FFF; border: 1px solid #DDD; padding: 12px; border-radius: 6px; margin-bottom: 12px; }
      </style>
    </head>
    <body>
      <h1>${cours.titre}</h1>
      <div class="meta">
        <strong>Matière :</strong> ${cours.matiere} &nbsp;|&nbsp;
        <strong>Classe :</strong> ${cours.classe?.nom || '—'} &nbsp;|&nbsp;
        <strong>Date :</strong> ${new Date(cours.createdAt || Date.now()).toLocaleDateString('fr-FR')}
      </div>
      ${cours.description ? `<h3>Description / Contenu du cours :</h3><p>${cours.description.replace(/\n/g, '<br>')}</p>` : ''}
      ${cours.youtubeUrl ? `<p><strong>Support Vidéo :</strong> <a href="${cours.youtubeUrl}">${cours.youtubeUrl}</a></p>` : ''}
      ${cours.quiz && cours.quiz.length > 0 ? `
        <h3>Quiz & Exercices</h3>
        ${cours.quiz.map((q, i) => `
          <div class="quiz-item">
            <strong>Q${i + 1}. ${q.question}</strong>
            <ul>
              ${(q.options || []).map(opt => `<li>${opt}</li>`).join('')}
            </ul>
          </div>
        `).join('')}
      ` : ''}
    </body>
    </html>
  `;
};

module.exports = {
  genererTexteCours,
  genererHtmlDocxCours,
};
