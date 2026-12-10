
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wardly_app/shared/services/api_service.dart';
import 'package:wardly_app/shared/widgets/role_login_layout.dart';

import 'dashboard_screen.dart';
import 'registration_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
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
      final credential =
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw Exception('Unable to sign in.');
      }

      final response = await ApiService.getMyProfile();

      final officerData = response['user'] ??
          response['profile'] ??
          response['data'] ??
          response;

      if (officerData is! Map) {
        throw Exception('No officer registration was found.');
      }

      final role = (officerData['Role'] ??
          officerData['role'] ??
          '')
          .toString()
          .toLowerCase();

      if (role != 'officer') {
        await FirebaseAuth.instance.signOut();
        throw Exception(
          'This account is not registered as an officer.',
        );
      }

      final approvedValue =
          officerData['Approved'] ?? officerData['approved'];

      final isApproved = approvedValue == true ||
          approvedValue == 1 ||
          approvedValue?.toString().toLowerCase() == 'true' ||
          approvedValue?.toString() == '1';

      if (!isApproved) {
        await FirebaseAuth.instance.signOut();
        throw Exception(
          'Your account is waiting for administrator approval.',
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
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
      _showMessage(e.message ?? 'Could not send reset email.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoleLoginLayout(
      portalLabel: 'Officer Portal',
      badgeLabel: 'Officer Access',
      title: 'Welcome back!',
      subtitle:
      'Sign in to manage ward services and respond to citizen reports.',
      emailHint: 'Enter your official email',
      passwordHint: 'Enter your password',
      buttonText: 'Sign In to Dashboard',
      securityText:
      'Only administrator-approved officers can access the dashboard.',
      bottomText: 'New officer? ',
      bottomActionText: 'Register here',
      onBottomAction: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const RegistrationScreen(),
          ),
        );
      },
      emailController: _emailController,
      passwordController: _passwordController,
      isLoading: _isLoading,
      onLogin: _login,
      onForgotPassword: _forgotPassword,
    );
  }
}
