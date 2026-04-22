const { onRequest } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');
const admin = require('firebase-admin');

const REVENUECAT_AUTH = defineSecret('REVENUECAT_AUTH');

// product_id do RevenueCat -> créditos concedidos.
const CREDITS_BY_PRODUCT = {
  starter_pack_100: 100, // US$ 67,90 — acesso inicial
  recharge_100:     100, // US$ 6,00  / R$ 18,90
  recharge_200:     200, // US$ 9,99  / R$ 27,90
  recharge_500:     500, // US$ 30,00 / R$ 67,90
};

exports.revenueCatWebhook = onRequest(
  { secrets: [REVENUECAT_AUTH] },
  async (req, res) => {
    const expected = REVENUECAT_AUTH.value();
    if (!expected || req.get('Authorization') !== `Bearer ${expected}`) {
      return res.status(401).send('Unauthorized');
    }

    const event = (req.body && req.body.event) || {};
    if (!['INITIAL_PURCHASE', 'NON_RENEWING_PURCHASE', 'RENEWAL'].includes(event.type)) {
      return res.status(200).send('ignored');
    }

    const uid = event.app_user_id;
    const productId = event.product_id;
    const txId = event.transaction_id;
    const credits = CREDITS_BY_PRODUCT[productId];
    if (!uid || !credits || !txId) return res.status(400).send('Missing fields');

    const db = admin.firestore();
    const userRef = db.collection('users').doc(uid);
    const txRef = userRef.collection('transactions').doc(txId);

    // Idempotência pelo transaction_id — se o RevenueCat reentregar, não credita duas vezes.
    await db.runTransaction(async (tx) => {
      const already = await tx.get(txRef);
      if (already.exists) return;
      tx.set(userRef, {
        photo_credits: admin.firestore.FieldValue.increment(credits),
        last_topup_at: admin.firestore.FieldValue.serverTimestamp(),
      }, { merge: true });
      tx.set(txRef, {
        productId,
        credits,
        type: event.type,
        processed_at: admin.firestore.FieldValue.serverTimestamp(),
      });
    });

    return res.status(200).send('ok');
  },
);
