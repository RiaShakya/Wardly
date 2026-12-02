
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore db = FirebaseFirestore.instance;

  User? get currentUser => auth.currentUser;

  // REGISTER CITIZEN
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String municipality,
    required String wardNumber,
    required String password,
  }) async {
    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;

    await user.updateDisplayName(name.trim());

    // Create the user model using the actual registration details.
    final userModel = UserModel(
      uid: user.uid,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      role: 'citizen',
      municipality: municipality.trim(),
      wardNumber: wardNumber.trim(),
    );

    // Save the profile to Firestore.
    final userData = userModel.toMap();

    // Keep address for compatibility with existing app data.
    userData['address'] =
    '${municipality.trim()}, Ward No. ${wardNumber.trim()}';

    await db
        .collection('users')
        .doc(user.uid)
        .set(userData);
  }

  // LOGIN
  Future<void> login(String email, String password) async {
    await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // RESET PASSWORD
  Future<void> resetPassword(String email) async {
    await auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  // LOGOUT
  Future<void> logout() async {
    await auth.signOut();
  }

  // GET LIVE USER PROFILE
  Stream<UserModel?> userStream(String uid) {
    return db.collection('users').doc(uid).snapshots().map(
          (document) {
        if (!document.exists) return null;

        return UserModel.fromMap(
          document.id,
          document.data()!,
        );
      },
    );
  }

  // FRIENDLY ERROR MESSAGES
  static String friendlyError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'This email is already registered.';

        case 'invalid-email':
          return 'Please enter a valid email address.';

        case 'weak-password':
          return 'Password must contain at least 6 characters.';

        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';

        case 'network-request-failed':
          return 'No internet connection.';

        default:
          return error.message ?? 'Authentication failed.';
      }
    }

    return 'Something went wrong. Please try again.';
  }
}
