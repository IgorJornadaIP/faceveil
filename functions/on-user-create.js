const functions = require('firebase-functions/v1');
const admin = require('firebase-admin');

exports.onUserCreate = functions.auth.user().onCreate(async (user) => {
  await admin.firestore().collection('users').doc(user.uid).set({
    email: user.email || null,
    photo_credits: 0,
    created_at: admin.firestore.FieldValue.serverTimestamp(),
  }, { merge: true });
});
