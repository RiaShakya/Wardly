
const { initializeApp, cert } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");

const serviceAccount = require("../../serviceAccountKey.json");

// Initialize Firebase Admin
initializeApp({
  credential: cert(serviceAccount),
});

// Firebase services
const db = getFirestore();
const auth = getAuth();

module.exports = {
  db,
  auth,
};
