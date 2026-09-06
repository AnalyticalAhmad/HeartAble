const { applicationDefault, cert, getApps, initializeApp } = require('firebase-admin/app');
const { getMessaging } = require('firebase-admin/messaging');
const DeviceToken = require('../models/DeviceToken');

let isConfigured = false;

function messaging() {
  if (isConfigured) return getMessaging();
  const serviceAccountPath = process.env.FIREBASE_SERVICE_ACCOUNT_KEY_PATH;
  if (!process.env.GOOGLE_APPLICATION_CREDENTIALS && !serviceAccountPath) return null;
  if (!getApps().length) {
    initializeApp({
      credential: serviceAccountPath ? cert(require(serviceAccountPath)) : applicationDefault(),
      projectId: process.env.FIREBASE_PROJECT_ID || 'heartable-9ba2f'
    });
  }
  isConfigured = true;
  return getMessaging();
}

async function sendPush(userId, { title, body, type, data = {} }) {
  const client = messaging();
  if (!client) {
    console.warn('Push notification skipped: GOOGLE_APPLICATION_CREDENTIALS is not configured.');
    return;
  }

  const devices = await DeviceToken.find({ userId }).lean();
  if (!devices.length) return;
  const response = await client.sendEachForMulticast({
    tokens: devices.map((device) => device.token),
    notification: { title, body },
    data: Object.fromEntries(Object.entries({ type, ...data }).map(([key, value]) => [key, String(value)])),
    android: {
      priority: 'high',
      notification: {
        channelId: 'heartable_updates',
        sound: 'default',
        priority: 'high',
        visibility: 'public'
      }
    },
    apns: {
      headers: { 'apns-priority': '10' },
      payload: { aps: { sound: 'default', contentAvailable: true } }
    },
    webpush: {
      headers: { Urgency: 'high' },
      notification: {
        icon: '/icons/Icon-192.png',
        badge: '/icons/Icon-192.png'
      }
    }
  });

  const invalidTokens = response.responses
    .map((result, index) => (!result.success && ['messaging/registration-token-not-registered', 'messaging/invalid-registration-token'].includes(result.error?.code) ? devices[index].token : null))
    .filter(Boolean);
  if (invalidTokens.length) await DeviceToken.deleteMany({ token: { $in: invalidTokens } });
}

module.exports = { sendPush };
