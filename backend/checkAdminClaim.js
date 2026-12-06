const { auth } = require('./src/config/firebase');

async function checkAdminClaim() {
  try {
    const email = 'admin@wardly.com';

    const user = await auth.getUserByEmail(email);

    console.log('Admin account found.');
    console.log('UID:', user.uid);
    console.log('Custom claims:', user.customClaims || {});
    console.log('Is Admin:', user.customClaims?.admin === true);
  } catch (error) {
    console.error('Error:', error.message);
  }

  process.exit();
}

checkAdminClaim();