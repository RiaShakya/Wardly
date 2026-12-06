
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:wardly_app/shared/services/api_service.dart';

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

  static const Color darkGreen = Color(0xFF102E25);
  static const Color emerald = Color(0xFF087F5B);
  static const Color deepGreen = Color(0xFF176B45);
  static const Color pageColor = Color(0xFFF3F7F5);
  static const Color softMint = Color(0xFFA7F3D0);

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
      SnackBar(
        content: Text(t(english, nepali)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: darkGreen,
      ),
    );
  }

  // OFFICER LOGIN USING FIREBASE AUTH + SQL SERVER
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
      // STEP 1: Authenticate using Firebase
      final credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;

      if (user == null) {
        throw Exception('account');
      }

      // STEP 2: Retrieve officer profile from SQL Server
      final response = await ApiService.getMyProfile();

      final officerData = response['user'];

      if (officerData == null) {
        throw Exception('no_officer');
      }

      // STEP 3: Verify officer role
      final role = (officerData['Role'] ??
          officerData['role'] ??
          '')
          .toString()
          .toLowerCase();

      if (role != 'officer') {
        throw Exception('not_officer');
      }

      // STEP 4: Verify administrator approval
      final approvedValue = officerData['Approved'] ??
          officerData['approved'];

      final isApproved = approvedValue == true ||
          approvedValue == 1 ||
          approvedValue.toString().toLowerCase() == 'true';

      if (!isApproved) {
        throw Exception('not_approved');
      }

      // STEP 5: Open officer dashboard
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
          e.code == 'wrong-password' ||
          e.code == 'invalid-login-credentials') {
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
      final error = e.toString().toLowerCase();

      if (error.contains('no_officer') ||
          error.contains('profile not found') ||
          error.contains('register your profile')) {
        _showMessage(
          'No officer registration was found for this account.',
          'यस खाताका लागि वडा अधिकारीको दर्ता फेला परेन।',
        );
      } else if (error.contains('not_approved')) {
        _showMessage(
          'Your account is waiting for administrator approval.',
          'तपाईंको खाता प्रशासकको स्वीकृतिको प्रतीक्षामा छ।',
        );
      } else if (error.contains('not_officer')) {
        _showMessage(
          'This account is not registered as an officer.',
          'यो खाता वडा अधिकारीको रूपमा दर्ता गरिएको छैन।',
        );
      } else {
        _showMessage(
          'Unable to verify your officer account. Please try again.',
          'तपाईंको वडा अधिकारी खाता प्रमाणित गर्न सकिएन। कृपया फेरि प्रयास गर्नुहोस्।',
        );
      }

      // Sign out if verification fails
      await FirebaseAuth.instance.signOut();

    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // FORGOT PASSWORD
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

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF9AA8A1),
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: emerald,
        size: 21,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF8FAF9),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE2EAE5),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE2EAE5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: emerald,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _fieldLabel(String english, String nepali) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        t(english, nepali),
        style: const TextStyle(
          color: Color(0xFF263B31),
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(25, 25, 25, 35),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0B211B),
            Color(0xFF103A2B),
            Color(0xFF075B43),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF2B8A68),
                      Color(0xFF14543C),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.16),
                  ),
                ),
                child: const Icon(
                  Icons.location_city_rounded,
                  color: Colors.white,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WARDLY',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'MUNICIPAL MANAGEMENT PLATFORM',
                      style: TextStyle(
                        color: Color(0xFFA7C9B8),
                        fontSize: 8,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: softMint.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: softMint.withOpacity(0.25),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.badge_rounded,
                      color: softMint,
                      size: 14,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'OFFICER',
                      style: TextStyle(
                        color: softMint,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t(
                        'WARD OFFICER PORTAL',
                        'वडा अधिकारी पोर्टल',
                      ),
                      style: const TextStyle(
                        color: Color(0xFF9FE4C2),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      t(
                        'Welcome Back!',
                        'पुनः स्वागत छ!',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 29,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t(
                        'Sign in to manage your ward services.',
                        'आफ्नो वडा सेवाहरू व्यवस्थापन गर्न लगइन गर्नुहोस्।',
                      ),
                      style: const TextStyle(
                        color: Color(0xFFC4DCCF),
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                height: 72,
                width: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFB7F7D7),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.5),
                    width: 3,
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Color(0xFF10432F),
                  size: 42,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFFE8EFEB),
        ),
        boxShadow: [
          BoxShadow(
            color: darkGreen.withOpacity(0.055),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t('Sign In', 'लगइन गर्नुहोस्'),
            style: const TextStyle(
              color: darkGreen,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t(
              'Enter your official account details below.',
              'तल आफ्नो आधिकारिक खाता विवरण राख्नुहोस्।',
            ),
            style: const TextStyle(
              color: Color(0xFF78877F),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 25),

          _fieldLabel(
            'Official Email Address',
            'आधिकारिक इमेल ठेगाना',
          ),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(
              hint: t(
                'Enter your official email',
                'आफ्नो आधिकारिक इमेल राख्नुहोस्',
              ),
              icon: Icons.email_outlined,
            ),
          ),

          const SizedBox(height: 20),

          _fieldLabel('Password', 'पासवर्ड'),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!_isLoading) _login();
            },
            decoration: _inputDecoration(
              hint: t(
                'Enter your password',
                'आफ्नो पासवर्ड राख्नुहोस्',
              ),
              icon: Icons.lock_outline_rounded,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: const Color(0xFF718078),
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              SizedBox(
                height: 35,
                width: 35,
                child: Checkbox(
                  value: _rememberMe,
                  activeColor: emerald,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _rememberMe = value ?? false;
                    });
                  },
                ),
              ),
              Expanded(
                child: Text(
                  t('Remember me', 'मलाई सम्झनुहोस्'),
                  style: const TextStyle(
                    color: Color(0xFF53635A),
                    fontSize: 12,
                  ),
                ),
              ),
              TextButton(
                onPressed: _forgotPassword,
                child: Text(
                  t(
                    'Forgot Password?',
                    'पासवर्ड बिर्सनुभयो?',
                  ),
                  style: const TextStyle(
                    color: emerald,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _login,
              style: ElevatedButton.styleFrom(
                backgroundColor: emerald,
                disabledBackgroundColor: emerald.withOpacity(0.6),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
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
                  : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.login_rounded,
                    size: 19,
                  ),
                  const SizedBox(width: 9),
                  Text(
                    t('Sign In', 'लगइन गर्नुहोस्'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  t(
                    'New officer? ',
                    'नयाँ वडा अधिकारी हुनुहुन्छ? ',
                  ),
                  style: const TextStyle(
                    color: Color(0xFF78877F),
                    fontSize: 12,
                  ),
                ),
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
                  style: const TextStyle(
                    color: emerald,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildApprovalNotice() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5EF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFD4EBDD),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: emerald.withOpacity(0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              color: emerald,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(
                    'Secure Officer Access',
                    'सुरक्षित अधिकारी पहुँच',
                  ),
                  style: const TextStyle(
                    color: darkGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  t(
                    'Dashboard access is available only to officers approved by the administrator.',
                    'प्रशासकबाट स्वीकृत वडा अधिकारीहरूले मात्र ड्यासबोर्ड प्रयोग गर्न पाउनेछन्।',
                  ),
                  style: const TextStyle(
                    color: Color(0xFF53635A),
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: pageColor,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      25,
                      20,
                      25,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildLoginCard(),

                        const SizedBox(height: 18),

                        _buildApprovalNotice(),

                        const SizedBox(height: 25),

                        Center(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.eco_outlined,
                                color: emerald,
                                size: 25,
                              ),
                              const SizedBox(height: 7),
                              const Text(
                                'WARDLY',
                                style: TextStyle(
                                  color: darkGreen,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t(
                                  'SMART WARD MANAGEMENT SYSTEM',
                                  'स्मार्ट वडा व्यवस्थापन प्रणाली',
                                ),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF84928A),
                                  fontSize: 9,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
