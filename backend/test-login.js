/**
 * Script rapide pour tester la connexion des comptes de test
 * Vérifie que le parent et le prof peuvent se connecter correctement
 */
const http = require('http');

function testerLogin(email, motDePasse) {
  return new Promise((resolve, reject) => {
    const data = JSON.stringify({ email, motDePasse });
    const req = http.request({
      hostname: '127.0.0.1',
      port: 5002,
      path: '/api/auth/connexion',
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(data) }
    }, (res) => {
      let body = '';
      res.on('data', c => body += c);
      res.on('end', () => {
        console.log(`\n[${email}] Status: ${res.statusCode}`);
        try { console.log(JSON.stringify(JSON.parse(body), null, 2)); } catch { console.log(body); }
        resolve();
      });
    });
    req.on('error', e => { console.error(`[${email}] Erreur:`, e.message); resolve(); });
    req.write(data);
    req.end();
  });
}

(async () => {
  await testerLogin('prof.test@monecole.tn', 'prof123!');
  await testerLogin('parent.test@monecole.tn', 'parent123!');
})();
