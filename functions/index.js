const admin = require('firebase-admin');
admin.initializeApp();

exports.protectPhoto      = require('./protect').protectPhoto;
exports.revenueCatWebhook = require('./revenuecat-webhook').revenueCatWebhook;
exports.onUserCreate      = require('./on-user-create').onUserCreate;
