
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../auth/register_screen.dart';

import '../../shared/services/api_service.dart';
import '../screens/citizen_home_screen.dart';

class CitizenLoginScreen extends StatefulWidget {
  const CitizenLoginScreen({super.key});

  @override
  State<CitizenLoginScreen> createState() =>
      _CitizenLoginScreenState();
}

class _CitizenLoginScreenState extends State<CitizenLoginScreen> {
  static const Color primaryGreen = Color(0xFF07834B);
  static const Color darkGreen = Color(0xFF075B38);
  static const Color backgroundColor = Color(0xFFF6F8F7);
  static const Color textColor = Color(0xFF202B25);

  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;
  bool isResettingPassword = false;

  Map<String, dynamic> _extractProfile(dynamic result) {
    if (result is! Map) {
      throw Exception('Invalid profile response from server.');
    }

    Map<String, dynamic> profile =
    Map<String, dynamic>.from(result);

    for (int i = 0; i < 3; i++) {
      final nested =
          profile['user'] ?? profile['profile'] ?? profile['data'];

      if (nested is Map) {
        profile = Map<String, dynamic>.from(nested);
      } else {
        break;
      }
    }

    return profile;
  }

  dynamic _getField(
      Map<String, dynamic> profile,
      String field,
      ) {
    for (final entry in profile.entries) {
      if (entry.key.toLowerCase() == field.toLowerCase()) {
        return entry.value;
      }
    }

    return null;
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      // 1. Firebase Authentication
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      // 2. Get citizen profile from SQL Server.
      final result = await ApiService.getMyProfile();

      if (result == null) {
        throw Exception('Citizen profile was not found.');
      }

      final profile = _extractProfile(result);

      debugPrint('CITIZEN PROFILE: $profile');

      // 3. Check user role.
      final role = _getField(profile, 'Role')
          ?.toString()
          .trim()
          .toLowerCase();

      if (role != 'citizen') {
        await FirebaseAuth.instance.signOut();

        throw Exception(
          'This account is not registered as a citizen.',
        );
      }

      if (!mounted) return;

      // 4. Navigate to Citizen Dashboard.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const CitizenHomeScreen(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'user-not-found':
          message = 'No account found with this email.';
          break;
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Incorrect email or password.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        case 'network-request-failed':
          message = 'Check your internet connection.';
          break;
        default:
          message = e.message ?? 'Unable to sign in.';
      }

      _showMessage(message);
    } catch (e) {
      debugPrint('CITIZEN LOGIN ERROR: $e');

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // Firebase password reset.
  Future<void> _forgotPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      _showMessage(
        'Please enter your email address first.',
      );
      return;
    }

    setState(() => isResettingPassword = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (!mounted) return;

      _showMessage(
        'Password reset link sent to $email',
        success: true,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      _showMessage(
        e.message ?? 'Unable to send password reset email.',
      );
    } finally {
      if (mounted) {
        setState(() => isResettingPassword = false);
      }
    }
  }

  void _showMessage(
      String message, {
        bool success = false,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
        success ? primaryGreen : Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // BACK BUTTON
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 15,
                  top: 8,
                ),
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: darkGreen,
                    size: 21,
                  ),
                ),
              ),
            ),

            // LOGIN CONTENT
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 25,
                    vertical: 20,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 420,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          // WARDLY BRANDING
                          Center(
                            child: Column(
                              children: [
                                Container(
                                  height: 76,
                                  width: 76,
                                  decoration: BoxDecoration(
                                    color: primaryGreen,
                                    borderRadius:
                                    BorderRadius.circular(23),
                                  ),
                                  child: const Icon(
                                    Icons.location_city_rounded,
                                    color: Colors.white,
                                    size: 43,
                                  ),
                                ),
                                const SizedBox(height: 13),
                                const Text(
                                  'WARDLY',
                                  style: TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 2,
                                    color: darkGreen,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Your Ward, Your Voice.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 42),

                          // WELCOME
                          const Text(
                            'WELCOME BACK',
                            style: TextStyle(
                              color: primaryGreen,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),

                          const SizedBox(height: 9),

                          const Text(
                            'Sign in to Wardly',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Access your ward services and '
                                'stay updated on your reports.',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(height: 30),

                          // EMAIL
                          const Text(
                            'Email Address',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: textColor,
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 9),

                          TextFormField(
                            controller: emailController,
                            keyboardType:
                            TextInputType.emailAddress,
                            decoration: _inputDecoration(
                              hint: 'Enter your email',
                              icon: Icons.email_outlined,
                            ),
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return 'Please enter your email.';
                              }

                              if (!value.contains('@')) {
                                return 'Enter a valid email address.';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 22),

                          // PASSWORD
                          const Text(
                            'Password',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: textColor,
                              fontSize: 13,
                            ),
                          ),

                          const SizedBox(height: 9),

                          TextFormField(
                            controller: passwordController,
                            obscureText: obscurePassword,
                            decoration: _inputDecoration(
                              hint: 'Enter your password',
                              icon: Icons.lock_outline,
                            ).copyWith(
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    obscurePassword =
                                    !obscurePassword;
                                  });
                                },
                                icon: Icon(
                                  obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null ||
                                  value.isEmpty) {
                                return 'Please enter your password.';
                              }

                              return null;
                            },
                          ),

                          // FORGOT PASSWORD
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: isResettingPassword
                                  ? null
                                  : _forgotPassword,
                              child: isResettingPassword
                                  ? const SizedBox(
                                height: 16,
                                width: 16,
                                child:
                                CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                                  : const Text(
                                'Forgot Password?',
                                style: TextStyle(
                                  color: primaryGreen,
                                  fontWeight:
                                  FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // LOGIN BUTTON
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed:
                              isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(13),
                                ),
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                height: 23,
                                width: 23,
                                child:
                                CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                                  : const Text(
                                'Sign in securely',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),
                          // REGISTER BUTTON
                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  "Don't have an account?",
                                  style: TextStyle(
                                    color: Colors.black54,
                                    fontSize: 13,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const RegisterScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Register Now',
                                    style: TextStyle(
                                      color: primaryGreen,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),
                          // CITIZEN ACCESS NOTE
                          Center(
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.verified_user_outlined,
                                  color: primaryGreen,
                                  size: 22,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Citizen Portal',
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 5),

                                const SizedBox(height: 23),
                                const Text(
                                  'English  •  नेपाली',
                                  style: TextStyle(
                                    color: Colors.black45,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  '© Wardly • Smart Ward Management',
                                  style: TextStyle(
                                    color: Colors.black38,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.black38,
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: primaryGreen,
        size: 21,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE1EBE4),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE1EBE4),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: primaryGreen,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
    );
  }
}
