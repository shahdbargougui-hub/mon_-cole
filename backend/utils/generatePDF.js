/**
 * generatePDF.js
 * Génère un bulletin trimestriel en PDF via PDFKit.
 */

const PDFDocument = require('pdfkit');
const fs          = require('fs');
const path        = require('path');

/**
 * Génère le PDF du bulletin et le sauvegarde sur le disque.
 * @param {object} bulletin  Document Bulletin peuplé (avec eleve, classe, résultats)
 * @returns {Promise<string>} Chemin du fichier PDF généré
 */
const genererBulletinPDF = (bulletin) => {
  return new Promise((resolve, reject) => {
    try {
      // ─── Dossier de sortie ──────────────────────────────────────────────────
      const dossierPDF = path.join(__dirname, '..', 'uploads', 'bulletins');
      if (!fs.existsSync(dossierPDF)) fs.mkdirSync(dossierPDF, { recursive: true });

      const nomFichier = `bulletin_${bulletin.eleve?._id || 'eleve'}_T${bulletin.trimestre}_${bulletin.anneeScol?.replace('/', '-')}.pdf`;
      const cheminFichier = path.join(dossierPDF, nomFichier);

      // ─── Création du document ───────────────────────────────────────────────
      const doc = new PDFDocument({ margin: 40, size: 'A4' });
      const stream = fs.createWriteStream(cheminFichier);
      doc.pipe(stream);

      // ── Couleurs & Polices ──────────────────────────────────────────────────
      const BLEU_ECOLE  = '#1A3C5E';
      const BLEU_CLAIR  = '#2D6A9F';
      const GRIS_FOND   = '#F4F6F9';
      const GRIS_TEXTE  = '#444444';
      const VERT        = '#27AE60';
      const ROUGE       = '#E74C3C';
      const ORANGE      = '#F39C12';

      // ── En-tête établissement ───────────────────────────────────────────────
      doc.rect(0, 0, doc.page.width, 90).fill(BLEU_ECOLE);
      doc
        .fillColor('white')
        .fontSize(20)
        .font('Helvetica-Bold')
        .text('MON ÉCOLE', 40, 20, { align: 'center' })
        .fontSize(11)
        .font('Helvetica')
        .text('Bulletin de notes officiel — École Primaire Privée', 40, 48, { align: 'center' });

      // ── Bandeau trimestre ───────────────────────────────────────────────────
      doc
        .rect(0, 90, doc.page.width, 30)
        .fill(BLEU_CLAIR)
        .fillColor('white')
        .fontSize(12)
        .font('Helvetica-Bold')
        .text(
          `Trimestre ${bulletin.trimestre} — Année scolaire ${bulletin.anneeScol || '2024-2025'}`,
          40, 99, { align: 'center' }
        );

      doc.moveDown(1);

      // ── Informations élève ──────────────────────────────────────────────────
      const eleve  = bulletin.eleve  || {};
      const classe = bulletin.classe || {};
      const nomComplet = `${eleve.prenom || ''} ${eleve.nom || ''}`.trim();

      doc.rect(40, doc.y, doc.page.width - 80, 65).fill(GRIS_FOND);
      doc
        .fillColor(BLEU_ECOLE)
        .fontSize(13)
        .font('Helvetica-Bold')
        .text(`Élève : ${nomComplet}`, 55, doc.y - 60)
        .fillColor(GRIS_TEXTE)
        .fontSize(10)
        .font('Helvetica')
        .text(`Classe : ${classe.nom || '—'}   |   Niveau : ${eleve.niveauLibelle || classe.niveau || '—'}`, 55)
        .text(
          `Rang : ${bulletin.rangClasse || '—'} / ${bulletin.effectifClasse || '—'}   |   Absences : ${bulletin.nombreAbsences || 0} (Justifiées : ${bulletin.absencesJustifiees || 0})`,
          55
        );

      doc.moveDown(1.2);

      // ── Tableau des résultats ───────────────────────────────────────────────
      const tableTop = doc.y;
      const colWidths = [170, 70, 70, 70, 60, 155]; // Matière | Écrite | Orale | Moy. | Coef. | Appréciation
      const headers   = ['Matière', 'Moy.Écrite', 'Moy.Orale', 'Moy.Finale', 'Coef.', 'Appréciation'];
      const ROW_H     = 22;

      // En-tête tableau
      let x = 40;
      doc.rect(40, tableTop, doc.page.width - 80, ROW_H).fill(BLEU_ECOLE);
      headers.forEach((h, i) => {
        doc
          .fillColor('white')
          .fontSize(8.5)
          .font('Helvetica-Bold')
          .text(h, x + 3, tableTop + 6, { width: colWidths[i] - 5, align: 'center' });
        x += colWidths[i];
      });

      // Lignes matières
      const resultats = bulletin.resultatsParMatiere || [];
      resultats.forEach((r, idx) => {
        const y     = tableTop + ROW_H + idx * ROW_H;
        const fond  = idx % 2 === 0 ? '#FFFFFF' : GRIS_FOND;

        doc.rect(40, y, doc.page.width - 80, ROW_H).fill(fond);

        const couleurMoy = (v) => {
          if (v === undefined || v === null) return GRIS_TEXTE;
          if (v >= 14) return VERT;
          if (v >= 10) return BLEU_CLAIR;
          return ROUGE;
        };

        x = 40;
        const colonnes = [
          { val: r.matiere     || '—',       color: GRIS_TEXTE,         bold: true },
          { val: r.moyenneEcrite  != null ? r.moyenneEcrite.toFixed(2)  : '—', color: couleurMoy(r.moyenneEcrite),  bold: false },
          { val: r.moyenneOrale   != null ? r.moyenneOrale.toFixed(2)   : '—', color: couleurMoy(r.moyenneOrale),   bold: false },
          { val: r.moyenneFinale  != null ? r.moyenneFinale.toFixed(2)  : '—', color: couleurMoy(r.moyenneFinale),  bold: true  },
          { val: String(r.coefficient || 1),                                    color: GRIS_TEXTE,                   bold: false },
          { val: (r.remarqueProfesseur || '').substring(0, 35),                 color: ORANGE,                       bold: false },
        ];

        colonnes.forEach(({ val, color, bold }, i) => {
          doc
            .fillColor(color)
            .fontSize(8)
            .font(bold ? 'Helvetica-Bold' : 'Helvetica')
            .text(String(val), x + 3, y + 7, { width: colWidths[i] - 5, align: 'center' });
          x += colWidths[i];
        });
      });

      // ── Moyenne générale ────────────────────────────────────────────────────
      const yFin = tableTop + ROW_H + resultats.length * ROW_H + 10;
      doc.rect(40, yFin, doc.page.width - 80, 28).fill(BLEU_ECOLE);
      doc
        .fillColor('white')
        .fontSize(12)
        .font('Helvetica-Bold')
        .text(
          `Moyenne Générale : ${bulletin.moyenneGenerale != null ? bulletin.moyenneGenerale.toFixed(2) + '/20' : '—'}     Mention : ${bulletin.mentionGeneral || '—'}`,
          40, yFin + 8,
          { align: 'center', width: doc.page.width - 80 }
        );

      doc.y = yFin + 50;

      // ── Appréciation générale ───────────────────────────────────────────────
      if (bulletin.appreciationGenerale) {
        doc
          .fillColor(BLEU_ECOLE)
          .fontSize(10)
          .font('Helvetica-Bold')
          .text('Appréciation générale du conseil de classe :', 40)
          .fillColor(GRIS_TEXTE)
          .font('Helvetica')
          .text(bulletin.appreciationGenerale, 40, doc.y + 4, { width: doc.page.width - 80 });
        doc.moveDown(0.8);
      }

      if (bulletin.decisionConseil) {
        doc
          .fillColor(BLEU_ECOLE)
          .fontSize(10)
          .font('Helvetica-Bold')
          .text(`Décision du conseil : `, 40, doc.y, { continued: true })
          .fillColor(bulletin.decisionConseil.toLowerCase().includes('passage') ? VERT : ROUGE)
          .text(bulletin.decisionConseil);
        doc.moveDown(0.8);
      }

      // ── Pied de page ────────────────────────────────────────────────────────
      doc
        .rect(0, doc.page.height - 50, doc.page.width, 50)
        .fill(BLEU_ECOLE)
        .fillColor('white')
        .fontSize(8)
        .font('Helvetica')
        .text(
          `Document généré le ${new Date().toLocaleDateString('fr-FR')} — Mon École © ${new Date().getFullYear()}`,
          40, doc.page.height - 33,
          { align: 'center', width: doc.page.width - 80 }
        );

      doc.end();

      stream.on('finish', () => {
        const cheminRelatif = `/uploads/bulletins/${nomFichier}`;
        resolve(cheminRelatif);
      });
      stream.on('error', reject);
    } catch (err) {
      reject(err);
    }
  });
};

module.exports = { genererBulletinPDF };
