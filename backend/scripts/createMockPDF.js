const PDFDocument = require('pdfkit');
const fs = require('fs');
const path = require('path');

const doc = new PDFDocument();
const dest = path.join(__dirname, '..', 'uploads', 'fiche_inscription_dupont.pdf');

// Ensure uploads folder exists
if (!fs.existsSync(path.dirname(dest))) {
  fs.mkdirSync(path.dirname(dest), { recursive: true });
}

doc.pipe(fs.createWriteStream(dest));

doc.fontSize(24).text('FICHE D\'INSCRIPTION SCOLAIRE', { align: 'center' });
doc.moveDown();
doc.fontSize(14).text('Élève : Jean Dupont');
doc.text('Date de naissance : 12/04/2018');
doc.text('Classe demandée : 3ème Année Primaire (3AP)');
doc.moveDown();
doc.text('Père : Jean Dupont (Téléphone: 0612345678)');
doc.text('Mère : Marie Dupont (Téléphone: 0687654321)');
doc.text('Adresse : Rue de la Paix, Tunis');
doc.moveDown();
doc.fontSize(12).text('Statut du dossier : Complet', { underline: true });
doc.moveDown(2);
doc.fontSize(10).text('Document généré automatiquement à des fins de test.', { align: 'center', color: 'gray' });

doc.end();
console.log('✅ Mock PDF created successfully at:', dest);
