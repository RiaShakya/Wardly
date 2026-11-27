
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/app_settings.dart';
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

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  final Color green = const Color(0xFF07834B);

  bool get isNepali =>
      AppSettings.instance.selectedLanguage == 'Nepali';

  String t(String english, String nepali) {
    return isNepali ? nepali : english;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String english, String nepali) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t(english, nepali))),
    );
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage(
        'Please enter your email and password.',
        'कृपया आफ्नो इमेल र पासवर्ड राख्नुहोस्।',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;

      if (user == null) {
        throw Exception('account');
      }

      final officerDocument = await FirebaseFirestore.instance
          .collection('officers')
          .doc(user.uid)
          .get();

      if (!officerDocument.exists) {
        await FirebaseAuth.instance.signOut();
        throw Exception('no_officer');
      }

      final officerData = officerDocument.data();

      if (officerData == null ||
          officerData['approved'] != true) {
        await FirebaseAuth.instance.signOut();
        throw Exception('not_approved');
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const DashboardScreen(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String english = 'Login failed. Please try again.';
      String nepali = 'लगइन असफल भयो। कृपया फेरि प्रयास गर्नुहोस्।';

      if (e.code == 'user-not-found' ||
          e.code == 'invalid-credential' ||
          e.code == 'wrong-password') {
        english = 'Invalid email or password.';
        nepali = 'इमेल वा पासवर्ड गलत छ।';
      } else if (e.code == 'invalid-email') {
        english = 'Please enter a valid email address.';
        nepali = 'कृपया मान्य इमेल ठेगाना राख्नुहोस्।';
      } else if (e.code == 'too-many-requests') {
        english = 'Too many attempts. Please try again later.';
        nepali = 'धेरै पटक प्रयास गर्नुभयो। केही समयपछि फेरि प्रयास गर्नुहोस्।';
      } else if (e.code == 'network-request-failed') {
        english = 'Network error. Check your internet connection.';
        nepali = 'नेटवर्क समस्या भयो। आफ्नो इन्टरनेट जाँच गर्नुहोस्।';
      }

      _showMessage(english, nepali);
    } catch (e) {
      final error = e.toString();

      if (error.contains('no_officer')) {
        _showMessage(
          'No officer registration was found for this account.',
          'यस खाताका लागि वडा अधिकारीको दर्ता फेला परेन।',
        );
      } else if (error.contains('not_approved')) {
        _showMessage(
          'Your account is waiting for administrator approval.',
          'तपाईंको खाता प्रशासकको स्वीकृतिको प्रतीक्षामा छ।',
        );
      } else {
        _showMessage(
          'Unable to identify your account. Please try again.',
          'तपाईंको खाता पहिचान गर्न सकिएन। कृपया फेरि प्रयास गर्नुहोस्।',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _showMessage(
        'Enter your email address first.',
        'कृपया पहिले आफ्नो इमेल ठेगाना राख्नुहोस्।',
      );
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      _showMessage(
        'Password reset email sent.',
        'पासवर्ड रिसेट गर्ने इमेल पठाइएको छ।',
      );
    } on FirebaseAuthException catch (e) {
      String english = 'Could not send reset email.';
      String nepali = 'रिसेट इमेल पठाउन सकिएन।';

      if (e.code == 'user-not-found') {
        english = 'No account found with this email.';
        nepali = 'यो इमेलसँग सम्बन्धित खाता फेला परेन।';
      } else if (e.code == 'invalid-email') {
        english = 'Please enter a valid email address.';
        nepali = 'कृपया मान्य इमेल ठेगाना राख्नुहोस्।';
      }

      _showMessage(english, nepali);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),

                    Center(
                      child: Container(
                        height: 85,
                        width: 85,
                        decoration: BoxDecoration(
                          color: green.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Icon(
                          Icons.location_city_rounded,
                          size: 48,
                          color: green,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'WARDLY',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                        color: Color(0xFF07834B),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      t(
                        'WARD OFFICER PORTAL',
                        'वडा अधिकारी पोर्टल',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        letterSpacing: 2,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 38),

                    Text(
                      t('Welcome Back!', 'पुनः स्वागत छ!'),
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF222222),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      t(
                        'Sign in to your Wardly Officer account',
                        'आफ्नो वार्डली वडा अधिकारी खातामा लगइन गर्नुहोस्',
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 30),

                    Text(
                      t('Official Email Address', 'आधिकारिक इमेल ठेगाना'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 9),

                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: t(
                          'Enter your official email',
                          'आफ्नो आधिकारिक इमेल राख्नुहोस्',
                        ),
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: green,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      t('Password', 'पासवर्ड'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 9),

                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        hintText: t(
                          'Enter your password',
                          'आफ्नो पासवर्ड राख्नुहोस्',
                        ),
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: green,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          activeColor: green,
                          onChanged: (value) {
                            setState(() {
                              _rememberMe = value ?? false;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            t('Remember me', 'मलाई सम्झनुहोस्'),
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        TextButton(
                          onPressed: _forgotPassword,
                          child: Text(
                            t('Forgot Password?', 'पासवर्ड बिर्सनुभयो?'),
                            style: TextStyle(
                              color: green,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                          height: 23,
                          width: 23,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : Text(
                          t('Sign In', 'लगइन गर्नुहोस्'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          t('New officer? ', 'नयाँ वडा अधिकारी हुनुहुन्छ? '),
                          style: const TextStyle(color: Colors.grey),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                const RegistrationScreen(),
                              ),
                            );
                          },
                          child: Text(
                            t('Register here', 'यहाँ दर्ता गर्नुहोस्'),
                            style: TextStyle(
                              color: green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF8F2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: green,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              t(
                                'Dashboard access is available only to officers approved by the administrator.',
                                'प्रशासकबाट स्वीकृत वडा अधिकारीहरूले मात्र ड्यासबोर्ड प्रयोग गर्न पाउनेछन्।',
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF444444),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    Text(
                      t(
                        'SMART WARD MANAGEMENT SYSTEM',
                        'स्मार्ट वडा व्यवस्थापन प्रणाली',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.5,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
