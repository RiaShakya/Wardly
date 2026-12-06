
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;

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
    User? user = auth.currentUser;

    // If a previous registration created the Firebase account
    // but the API request failed, allow the same signed-in user
    // to retry saving their SQL profile.
    if (user == null ||
        user.email?.toLowerCase() != email.trim().toLowerCase()) {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      user = credential.user;
    }

    if (user == null) {
      throw Exception('Unable to create your account. Please try again.');
    }

    await user.updateDisplayName(name.trim());

    // Get a fresh Firebase ID token.
    await user.getIdToken(true);

    // Save the Citizen profile through Node.js into SQL Server.
    await ApiService.registerProfile(
      fullName: name.trim(),
      phone: phone.trim(),
      municipality: municipality.trim(),
      wardNumber: wardNumber.trim(),
      address:
      '${municipality.trim()}, Ward No. ${wardNumber.trim()}',
    );
  }

  // LOGIN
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

      // Verify that the user also has a profile in SQL Server.
      final result = await ApiService.getMyProfile();

      print('USER PROFILE: $result');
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

  // GET USER PROFILE FROM SQL SERVER
  Future<UserModel?> getUserProfile(String uid) async {
    final user = auth.currentUser;

    if (user == null || user.uid != uid) {
      return null;
    }

    final response = await ApiService.getMyProfile();

    final userData = response['user'];

    if (userData == null) {
      return null;
    }

    return UserModel.fromMap(
      uid,
      Map<String, dynamic>.from(userData),
    );
  }

  // COMPATIBILITY METHOD FOR EXISTING StreamBuilder SCREENS.
  // This emits the profile once; it is not a live SQL change stream.
  Stream<UserModel?> userStream(String uid) {
    return Stream<UserModel?>.fromFuture(
      getUserProfile(uid),
    );
  }

  // FRIENDLY ERROR MESSAGES
  static String friendlyError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'This email is already registered. Please sign in.';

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
          return 'Login failed (${error.code}): '
              '${error.message ?? 'Please try again.'}';
      }
    }

    return error.toString().replaceFirst('Exception: ', '');
  }
}
