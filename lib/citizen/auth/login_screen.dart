
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wardly_app/shared/services/api_service.dart';
import 'package:wardly_app/shared/widgets/role_login_layout.dart';

import '../screens/citizen_home_screen.dart';
import 'register_screen.dart';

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

      final profile = response['user'] ??
          response['profile'] ??
          response['data'] ??
          response;

      if (profile is! Map) {
        throw Exception('Citizen profile not found.');
      }

      final role = (profile['Role'] ?? profile['role'] ?? '')
          .toString()
          .toLowerCase();

      if (role != 'citizen') {
        await FirebaseAuth.instance.signOut();
        throw Exception('This account is not registered as a citizen.');
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const CitizenHomeScreen(),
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
      portalLabel: 'Citizen Portal',
      badgeLabel: 'Citizen Access',
      title: 'Welcome back!',
      subtitle:
      'Sign in to report issues and stay connected with your ward.',
      emailHint: 'Enter your email address',
      passwordHint: 'Enter your password',
      buttonText: 'Sign In to Dashboard',
      securityText: 'Your citizen account is protected.',
      bottomText: 'New citizen? ',
      bottomActionText: 'Register here',
      onBottomAction: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const RegisterScreen(),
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
