
const { initializeApp, cert } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');

const serviceAccount = require('./serviceAccountKey.json');

initializeApp({
  credential: cert(serviceAccount),
});

const adminUID = 'pEUyaTOCm8htM0dTVnB9IVXLVNJ2';

async function setAdmin() {
  try {
    await getAuth().setCustomUserClaims(adminUID, {
      admin: true,
    });

    console.log('Success! Admin permission assigned.');
  } catch (error) {
    console.error('Error assigning Admin permission:', error);
  }
}

setAdmin();
