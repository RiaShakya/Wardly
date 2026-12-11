
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wardly_app/shared/services/api_service.dart';
import 'package:wardly_app/shared/widgets/role_login_layout.dart';

import 'home_screen.dart';

class WorkerLoginScreen extends StatefulWidget {
  const WorkerLoginScreen({super.key});

  @override
  State<WorkerLoginScreen> createState() =>
      _WorkerLoginScreenState();
}

class _WorkerLoginScreenState extends State<WorkerLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF073D35),
      ),
    );
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Please enter your email and password.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // STEP 1: Sign in using Firebase Authentication.
      final credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = credential.user;

      if (firebaseUser == null) {
        throw Exception('Unable to sign in.');
      }

      // STEP 2: Refresh the Firebase authentication token.
      await firebaseUser.getIdToken(true);

      // STEP 3: Retrieve the worker profile from SQL Server.
      final response = await ApiService.getMyProfile();

      debugPrint('========== WORKER PROFILE DEBUG ==========');
      debugPrint('Firebase UID: ${firebaseUser.uid}');
      debugPrint('API response: $response');

      // STEP 4: Extract the user profile.
      final dynamic workerData =
          response['user'] ??
              response['profile'] ??
              response['data'];

      if (workerData is! Map) {
        throw Exception(
          'The backend did not return a valid worker profile.',
        );
      }

      debugPrint('Worker data: $workerData');

      // STEP 5: Check the user's role.
      final role = (workerData['Role'] ??
          workerData['role'] ??
          '')
          .toString()
          .trim()
          .toLowerCase();

      if (role != 'worker' && role != 'field worker') {
        await FirebaseAuth.instance.signOut();

        throw Exception(
          'This account is not registered as a worker.',
        );
      }

      // STEP 6: Check worker approval.
      final approvedValue =
          workerData['Approved'] ??
              workerData['approved'];

      final isApproved =
          approvedValue == true ||
              approvedValue == 1 ||
              approvedValue?.toString().toLowerCase() == 'true' ||
              approvedValue?.toString() == '1';

      if (!isApproved) {
        await FirebaseAuth.instance.signOut();

        throw Exception(
          'Your worker account is waiting for approval.',
        );
      }

      debugPrint('Worker login successful.');
      debugPrint('==========================================');

      // STEP 7: Open the worker dashboard.
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const WorkerHomeScreen(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed. Please try again.';

      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        message = 'Invalid email or password.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else if (e.code == 'too-many-requests') {
        message = 'Too many attempts. Please try again later.';
      } else if (e.code == 'network-request-failed') {
        message = 'Network error. Check your internet connection.';
      }

      _showMessage(message);
    } catch (e) {
      debugPrint('WORKER LOGIN ERROR: $e');

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _showMessage('Enter your email address first.');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      _showMessage('Password reset email sent.');
    } on FirebaseAuthException catch (e) {
      _showMessage(
        e.message ?? 'Could not send reset email.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoleLoginLayout(
      portalLabel: 'Worker Portal',
      badgeLabel: 'Worker Access',
      title: 'Welcome back!',
      subtitle:
      'Sign in to view your assigned tasks and update ward activities.',
      emailHint: 'Enter your registered email',
      passwordHint: 'Enter your password',
      buttonText: 'Sign In to Dashboard',
      securityText: 'Your worker account is protected.',
      emailController: _emailController,
      passwordController: _passwordController,
      isLoading: _isLoading,
      onLogin: _login,
      onForgotPassword: _forgotPassword,
    );
  }
}
