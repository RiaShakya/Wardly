
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wardly_app/shared/services/api_service.dart';

import '../screens/citizen_home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  // WARDLY Design System
  static const Color emerald = Color(0xFF087F68);
  static const Color deepGreen = Color(0xFF073D35);
  static const Color mint = Color(0xFFE5F5EF);
  static const Color surface = Color(0xFFF5F8F6);
  static const Color textDark = Color(0xFF173D35);
  static const Color textMuted = Color(0xFF7B8983);

  // --------------------------------------------------
  // AUTHENTICATION
  // --------------------------------------------------

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      final credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        throw Exception('Unable to sign in.');
      }

      // Fetch citizen profile from backend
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

      // Verify citizen role
      if (role != 'citizen') {
        await FirebaseAuth.instance.signOut();

        throw Exception(
          'This account is not registered as a citizen.',
        );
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

  // --------------------------------------------------
  // FORGOT PASSWORD
  // --------------------------------------------------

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
      String message = e.message ?? 'Could not send reset email.';

      if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      }

      if (e.code == 'user-not-found') {
        message = 'No account found with this email.';
      }

      _showMessage(message);
    }
  }

  // --------------------------------------------------
  // MESSAGE
  // --------------------------------------------------

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF073D35),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // MAIN RESPONSIVE LAYOUT
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: deepGreen,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 850;

          return Stack(
            children: [
              // Background gradient
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF052F2A),
                      Color(0xFF087F68),
                      Color(0xFF0B6A59),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),

              // Decorative circles
              Positioned(
                top: -130,
                right: -100,
                child: _circle(
                  360,
                  Colors.white.withValues(alpha: 0.045),
                ),
              ),

              Positioned(
                bottom: -170,
                left: -120,
                child: _circle(
                  420,
                  Colors.white.withValues(alpha: 0.045),
                ),
              ),

              Positioned(
                top: 180,
                left: isWide ? 80 : -100,
                child: _circle(
                  160,
                  Colors.white.withValues(alpha: 0.035),
                ),
              ),

              // Responsive content
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 30,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 1100,
                      ),
                      child: isWide
                          ? _desktopLayout()
                          : _mobileLayout(),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  // --------------------------------------------------
  // DESKTOP LAYOUT
  // --------------------------------------------------

  Widget _desktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 11,
          child: _brandingPanel(),
        ),
        const SizedBox(width: 65),
        Expanded(
          flex: 9,
          child: _loginCard(),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // MOBILE LAYOUT
  // --------------------------------------------------

  Widget _mobileLayout() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 460,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _mobileBranding(),
            const SizedBox(height: 32),
            _loginCard(),
            const SizedBox(height: 25),
            _footer(),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // BRANDING PANEL
  // --------------------------------------------------

  Widget _brandingPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _logo(),

        const SizedBox(height: 75),

        const Text(
          'Your city.\nYour voice.\nYour community.',
          style: TextStyle(
            fontSize: 46,
            height: 1.17,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: -1.5,
          ),
        ),

        const SizedBox(height: 22),

        const Text(
          'Connect with your local government, '
              'report community issues and stay updated '
              'about the services that matter to you.',
          style: TextStyle(
            color: Color(0xFFC5DED7),
            fontSize: 15,
            height: 1.8,
          ),
        ),

        const SizedBox(height: 42),

        _feature(
          Icons.report_problem_rounded,
          'Report local issues easily',
        ),

        const SizedBox(height: 20),

        _feature(
          Icons.notifications_active_rounded,
          'Stay updated on your complaints',
        ),

        const SizedBox(height: 20),

        _feature(
          Icons.groups_rounded,
          'Stay connected with your ward',
        ),

        const SizedBox(height: 65),

        const Text(
          'WARDLY  •  MUNICIPAL MANAGEMENT SYSTEM',
          style: TextStyle(
            color: Color(0xFFB0CEC5),
            fontSize: 10,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _mobileBranding() {
    return Column(
      children: [
        _logo(),

        const SizedBox(height: 15),

        const Text(
          'Your city. Your community. Better connected.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFD0E6DE),
            fontSize: 12,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // WARDLY LOGO
  // --------------------------------------------------

  Widget _logo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 55,
          width: 55,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: const Icon(
            Icons.location_city_rounded,
            color: emerald,
            size: 30,
          ),
        ),

        const SizedBox(width: 14),

        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'WARDLY',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 25,
                letterSpacing: 3,
              ),
            ),
            Text(
              'CITIZEN PORTAL',
              style: TextStyle(
                color: Color(0xFFB8D7CD),
                fontSize: 9,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // --------------------------------------------------
  // FEATURE ITEMS
  // --------------------------------------------------

  Widget _feature(IconData icon, String text) {
    return Row(
      children: [
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: const Color(0xFFB7E8D5),
            size: 20,
          ),
        ),

        const SizedBox(width: 15),

        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // LOGIN CARD
  // --------------------------------------------------

  Widget _loginCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 45,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Citizen badge
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: mint,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.person_rounded,
                    color: emerald,
                    size: 16,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'CITIZEN ACCESS',
                    style: TextStyle(
                      color: emerald,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.7,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 27),

            const Text(
              'Welcome back!',
              style: TextStyle(
                color: textDark,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),

            const SizedBox(height: 9),

            const Text(
              'Sign in to report issues and stay connected with your ward.',
              style: TextStyle(
                color: textMuted,
                fontSize: 13,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 32),

            _fieldLabel('Email address'),

            const SizedBox(height: 10),

            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: _inputDecoration(
                'Enter your email address',
                Icons.mail_outline_rounded,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your email address';
                }

                if (!RegExp(
                  r'^[^@]+@[^@]+\.[^@]+$',
                ).hasMatch(value.trim())) {
                  return 'Please enter a valid email';
                }

                return null;
              },
            ),

            const SizedBox(height: 23),

            _fieldLabel('Password'),

            const SizedBox(height: 10),

            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) {
                if (!_isLoading) _login();
              },
              decoration: _inputDecoration(
                'Enter your password',
                Icons.lock_outline_rounded,
              ).copyWith(
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: const Color(0xFF899791),
                    size: 20,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }

                return null;
              },
            ),

            const SizedBox(height: 12),

            // Forgot password
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _forgotPassword,
                style: TextButton.styleFrom(
                  foregroundColor: emerald,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 5,
                  ),
                ),
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Sign in button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: emerald,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                  emerald.withValues(alpha: 0.6),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
                    : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Sign In to Dashboard',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 12),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 19,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Divider(
              color: Color(0xFFEDF1EF),
            ),

            const SizedBox(height: 17),

            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.verified_user_rounded,
                  color: emerald,
                  size: 17,
                ),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Your citizen account is protected.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF788780),
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Registration navigation
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'New citizen? ',
                    style: TextStyle(
                      color: textMuted,
                      fontSize: 12,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Register here',
                      style: TextStyle(
                        color: emerald,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // FORM COMPONENTS
  // --------------------------------------------------

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF29443D),
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  InputDecoration _inputDecoration(
      String hint,
      IconData icon,
      ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFABB5B0),
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: emerald,
        size: 20,
      ),
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE7EEEA),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFFE7EEEA),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: emerald,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.5,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // FOOTER
  // --------------------------------------------------

  Widget _footer() {
    return const Text(
      'WARDLY  •  MUNICIPAL MANAGEMENT SYSTEM',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Color(0xFFB8D7CD),
        fontSize: 9,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
