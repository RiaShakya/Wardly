
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';
import 'package:flutter/foundation.dart';
import 'api_service.dart';
import 'package:flutter/foundation.dart';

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

    final userModel = UserModel(
      uid: user.uid,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      role: 'citizen',
      municipality: municipality.trim(),
      wardNumber: wardNumber.trim(),
    );

    final userData = userModel.toMap();

    userData['address'] =
    '${municipality.trim()}, Ward No. ${wardNumber.trim()}';

    await db.collection('users').doc(user.uid).set(userData);
  }


  // LOGIN CITIZEN
  Future<void> login(String email, String password) async {
    final cleanEmail = email.trim();

    if (cleanEmail.isEmpty || password.isEmpty) {
      throw Exception('Please enter your email and password.');
    }

    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      if (credential.user == null) {
        throw Exception('Login failed. Please try again.');
      }

      // Test connection with the Node.js backend.
      final result = await ApiService.checkAuthentication();

      debugPrint('BACKEND RESPONSE: $result');


    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      rethrow;
    }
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
        case 'invalid-login-credentials':
          return 'Incorrect email or password.';

        case 'user-disabled':
          return 'This account has been disabled.';

        case 'network-request-failed':
          return 'No internet connection. Please try again.';

        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';

        case 'operation-not-allowed':
          return 'Email and password login is not enabled in Firebase.';

        default:
          return 'Login failed (${error.code}): ${error.message ?? 'Please try again.'}';
      }
    }

    return error.toString().replaceFirst('Exception: ', '');
  }
}
