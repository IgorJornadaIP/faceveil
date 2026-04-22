const { onRequest } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');
const admin = require('firebase-admin');
const Busboy = require('busboy');

const RUNPOD_ENDPOINT = defineSecret('RUNPOD_ENDPOINT'); // https://api.runpod.ai/v2/<id>/runsync
const RUNPOD_API_KEY  = defineSecret('RUNPOD_API_KEY');
const VERTEX_ENDPOINT = defineSecret('VERTEX_ENDPOINT'); // opcional, fallback
const GPU_PROVIDER    = defineSecret('GPU_PROVIDER');    // 'runpod' (default) | 'vertex'

exports.protectPhoto = onRequest(
  {
    cors: true,
    memory: '1GiB',
    timeoutSeconds: 60,
    maxInstances: 50,
    secrets: [RUNPOD_ENDPOINT, RUNPOD_API_KEY, VERTEX_ENDPOINT, GPU_PROVIDER],
  },
  async (req, res) => {
    if (req.method !== 'POST') return res.status(405).send('Method not allowed');

    // 1. Autenticação via Firebase ID Token.
    const m = (req.headers.authorization || '').match(/^Bearer (.+)$/);
    if (!m) return res.status(401).send('Missing token');
    let decoded;
    try { decoded = await admin.auth().verifyIdToken(m[1]); }
    catch { return res.status(401).send('Invalid token'); }
    const uid = decoded.uid;

    // 2. Upload em memória — sem disco, sem Storage.
    let imageBuffer;
    try { imageBuffer = await readImage(req); }
    catch (e) { return res.status(400).send(`Bad upload: ${e.message}`); }

    // 3. Débito atômico de 1 crédito.
    const userRef = admin.firestore().collection('users').doc(uid);
    try {
      await admin.firestore().runTransaction(async (tx) => {
        const snap = await tx.get(userRef);
        const credits = (snap.data() || {}).photo_credits || 0;
        if (credits < 1) throw new Error('NO_CREDITS');
        tx.update(userRef, {
          photo_credits: admin.firestore.FieldValue.increment(-1),
          last_debit_at: admin.firestore.FieldValue.serverTimestamp(),
        });
      });
    } catch (err) {
      return res.status(err.message === 'NO_CREDITS' ? 402 : 500).send(err.message);
    }

    // 4. Chama GPU. Se falhar, devolve o crédito.
    try {
      const out = await callGpu(imageBuffer, {
        provider: (GPU_PROVIDER.value() || 'runpod').toLowerCase(),
      });
      res.set('Content-Type', 'image/png');
      res.set('Cache-Control', 'no-store');
      return res.status(200).send(out);
    } catch (err) {
      console.error('GPU error', err);
      await userRef.update({
        photo_credits: admin.firestore.FieldValue.increment(1),
      }).catch(() => {});
      return res.status(502).send('Falha no motor de proteção');
    } finally {
      imageBuffer = null; // libera pro GC
    }
  },
);

function readImage(req) {
  return new Promise((resolve, reject) => {
    const bb = Busboy({
      headers: req.headers,
      limits: { fileSize: 15 * 1024 * 1024, files: 1 },
    });
    let data = null;
    bb.on('file', (_name, file) => {
      const chunks = [];
      file.on('data', (c) => chunks.push(c));
      file.on('limit', () => reject(new Error('Arquivo grande demais')));
      file.on('end', () => { data = Buffer.concat(chunks); });
    });
    bb.on('finish', () => (data ? resolve(data) : reject(new Error('Sem imagem'))));
    bb.on('error', reject);
    req.pipe(bb);
  });
}

async function callGpu(buffer, { provider }) {
  return provider === 'vertex' ? callVertex(buffer) : callRunpod(buffer);
}

async function callRunpod(buffer) {
  const endpoint = RUNPOD_ENDPOINT.value();
  const apiKey   = RUNPOD_API_KEY.value();
  const r = await fetch(endpoint, {
    method: 'POST',
    headers: { Authorization: `Bearer ${apiKey}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ input: { image_b64: buffer.toString('base64') } }),
  });
  if (!r.ok) throw new Error(`RunPod ${r.status}: ${await r.text()}`);
  const json = await r.json();
  const b64 = json.output && json.output.image_b64;
  if (!b64) throw new Error('RunPod sem imagem no output');
  return Buffer.from(b64, 'base64');
}

async function callVertex(buffer) {
  // Fallback Vertex AI — mesma interface ({ image_b64 } in/out).
  const endpoint = VERTEX_ENDPOINT.value();
  const token = (await admin.credential.applicationDefault().getAccessToken()).access_token;
  const r = await fetch(endpoint, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ instances: [{ image_b64: buffer.toString('base64') }] }),
  });
  if (!r.ok) throw new Error(`Vertex ${r.status}: ${await r.text()}`);
  const json = await r.json();
  const b64 = json.predictions && json.predictions[0] && json.predictions[0].image_b64;
  if (!b64) throw new Error('Vertex sem imagem');
  return Buffer.from(b64, 'base64');
}
