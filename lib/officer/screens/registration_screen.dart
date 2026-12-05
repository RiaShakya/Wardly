
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/app_settings.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final officerIdController = TextEditingController();
  final municipalityController = TextEditingController();
  final wardController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String? selectedMunicipalityId;
  String? selectedWard;

  bool agreeToTerms = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isSubmitting = false;

  static const Color darkGreen = Color(0xFF102E25);
  static const Color green = Color(0xFF087F5B);
  static const Color pageBackground = Color(0xFFF3F7F5);
  static const Color fieldBackground = Color(0xFFF7F9F7);

  bool get isNepali =>
      AppSettings.instance.selectedLanguage == 'Nepali';

  String t(String english, String nepali) {
    return isNepali ? nepali : english;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    officerIdController.dispose();
    municipalityController.dispose();
    wardController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void showMessage(String english, String nepali) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t(english, nepali)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // REGISTER OFFICER USING FIREBASE
  Future<void> submitRegistration() async {
    if (isSubmitting) return;

    if (!formKey.currentState!.validate()) return;

    if (!agreeToTerms) {
      showMessage(
        'Please accept the Terms and Conditions.',
        'कृपया नियम तथा सर्तहरू स्वीकार गर्नुहोस्।',
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    User? createdUser;
    bool profileSaved = false;

    try {
      // Step 1: Create Firebase Authentication account.
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      createdUser = credential.user;

      if (createdUser == null) {
        throw Exception('Could not create user account.');
      }

      // Step 2: Save officer information in Firestore.
      await FirebaseFirestore.instance
          .collection('officers')
          .doc(createdUser.uid)
          .set({
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'officerId': officerIdController.text.trim(),
        'municipality': municipalityController.text.trim(),
        'wardNumber': wardController.text.trim(),
        'approved': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      profileSaved = true;

      // Step 3: Sign out because the account is awaiting approval.
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      showMessage(
        'Registration successful! Please wait for Admin approval.',
        'दर्ता सफल भयो! प्रशासकको स्वीकृतिको लागि प्रतीक्षा गर्नुहोस्।',
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message = 'Registration failed. Please try again.';

      if (e.code == 'email-already-in-use') {
        message = 'This email is already registered.';
      } else if (e.code == 'weak-password') {
        message = 'Please choose a stronger password.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else if (e.code == 'network-request-failed') {
        message = 'Please check your internet connection.';
      }

      showMessage(
        message,
        'दर्ता असफल भयो। कृपया फेरि प्रयास गर्नुहोस्।',
      );
    } catch (e) {
      // If Firestore saving fails, try to remove the
      // newly created Authentication account.
      if (!profileSaved && createdUser != null) {
        try {
          await createdUser.delete();
        } catch (_) {
          // Account cleanup may require another attempt.
        }
      }

      if (!mounted) return;

      showMessage(
        'Something went wrong while saving your details. Please try again.',
        'तपाईंको विवरण सुरक्षित गर्दा समस्या भयो। फेरि प्रयास गर्नुहोस्।',
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  // REUSABLE INPUT DECORATION
  InputDecoration fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 13,
        color: Colors.grey.shade500,
      ),
      prefixIcon: Icon(
        icon,
        color: green,
        size: 20,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: fieldBackground,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: green,
          width: 1.4,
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
        ),
      ),
    );
  }

  // FIELD LABEL
  Widget fieldLabel(String english, String nepali) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        t(english, nepali),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF263B32),
        ),
      ),
    );
  }

  // NORMAL TEXT FIELDS
  Widget buildField({
    required String label,
    required String nepaliLabel,
    required String hint,
    required String nepaliHint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
    bool isConfirmPassword = false,
  }) {
    final isObscured = isPassword
        ? obscurePassword
        : isConfirmPassword
        ? obscureConfirmPassword
        : false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel(label, nepaliLabel),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: isObscured,
          style: const TextStyle(
            fontSize: 14,
            color: darkGreen,
          ),
          decoration: fieldDecoration(
            hint: t(hint, nepaliHint),
            icon: icon,
            suffixIcon: isPassword || isConfirmPassword
                ? IconButton(
              icon: Icon(
                isObscured
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.grey.shade600,
                size: 20,
              ),
              onPressed: () {
                setState(() {
                  if (isPassword) {
                    obscurePassword = !obscurePassword;
                  } else {
                    obscureConfirmPassword =
                    !obscureConfirmPassword;
                  }
                });
              },
            )
                : null,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return t(
                'This field is required',
                'यो विवरण भर्न आवश्यक छ',
              );
            }

            if (controller == emailController &&
                !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                    .hasMatch(value.trim())) {
              return t(
                'Enter a valid email address',
                'मान्य इमेल ठेगाना राख्नुहोस्',
              );
            }

            if (controller == phoneController &&
                value.trim().length < 7) {
              return t(
                'Enter a valid phone number',
                'मान्य फोन नम्बर राख्नुहोस्',
              );
            }

            if (isPassword && value.length < 8) {
              return t(
                'Password must be at least 8 characters',
                'पासवर्ड कम्तीमा ८ अक्षरको हुनुपर्छ',
              );
            }

            if (isConfirmPassword &&
                value != passwordController.text) {
              return t(
                'Passwords do not match',
                'पासवर्डहरू मेल खाएनन्',
              );
            }

            return null;
          },
        ),
      ],
    );
  }

  // MUNICIPALITY DROPDOWN
  Widget buildMunicipalityDropdown(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> municipalities,
      ) {
    final validIds = municipalities.map((doc) => doc.id).toSet();

    final currentValue = validIds.contains(selectedMunicipalityId)
        ? selectedMunicipalityId
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel('Municipality', 'नगरपालिका / गाउँपालिका'),
        DropdownButtonFormField<String>(
          initialValue: currentValue,
          isExpanded: true,
          decoration: fieldDecoration(
            hint: t(
              'Select municipality',
              'नगरपालिका छान्नुहोस्',
            ),
            icon: Icons.location_city_outlined,
          ),
          items: municipalities.map((doc) {
            final name = doc.data()['name']?.toString() ?? '';

            return DropdownMenuItem<String>(
              value: doc.id,
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  color: darkGreen,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value == null) return;

            final selectedDoc = municipalities.firstWhere(
                  (doc) => doc.id == value,
            );

            setState(() {
              selectedMunicipalityId = value;
              selectedWard = null;

              municipalityController.text =
                  selectedDoc.data()['name']?.toString() ?? '';

              wardController.clear();
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return t(
                'Please select a municipality',
                'कृपया नगरपालिका छान्नुहोस्',
              );
            }
            return null;
          },
        ),
      ],
    );
  }

  // WARD DROPDOWN
  Widget buildWardDropdown(List<String> wards) {
    final currentWard =
    wards.contains(selectedWard) ? selectedWard : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel('Ward number', 'वडा नम्बर'),
        DropdownButtonFormField<String>(
          initialValue: currentWard,
          isExpanded: true,
          decoration: fieldDecoration(
            hint: t(
              'Select ward number',
              'वडा नम्बर छान्नुहोस्',
            ),
            icon: Icons.home_work_outlined,
          ),
          items: wards.map((ward) {
            return DropdownMenuItem<String>(
              value: ward,
              child: Text(
                ward,
                style: const TextStyle(
                  fontSize: 14,
                  color: darkGreen,
                ),
              ),
            );
          }).toList(),
          onChanged: wards.isEmpty
              ? null
              : (value) {
            setState(() {
              selectedWard = value;
              wardController.text = value ?? '';
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return t(
                'Please select a ward number',
                'कृपया वडा नम्बर छान्नुहोस्',
              );
            }
            return null;
          },
        ),
      ],
    );
  }

  // BRANDING HEADER
  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 15, 22, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            darkGreen,
            Color(0xFF176B45),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.location_on_rounded,
                color: Colors.white,
                size: 25,
              ),
              const SizedBox(width: 6),
              const Text(
                'WARDLY',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.7,
                ),
              ),
              const Spacer(),
              const SizedBox(width: 45),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              t(
                'OFFICER REGISTRATION',
                'वडा अधिकारी दर्ता',
              ),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            t(
              'Create your officer account',
              'आफ्नो अधिकारी खाता बनाउनुहोस्',
            ),
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            t(
              'Submit your official details to request access to the Wardly Officer Portal.',
              'वार्डली अधिकारी पोर्टलमा पहुँच माग गर्न आफ्नो आधिकारिक विवरण पेश गर्नुहोस्।',
            ),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // APPROVAL INFORMATION
  Widget buildApprovalNotice() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4EE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFD4E8DA),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            color: green,
            size: 23,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(
                    'Admin approval required',
                    'प्रशासकको स्वीकृति आवश्यक',
                  ),
                  style: const TextStyle(
                    color: darkGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  t(
                    'Your account will remain pending until an administrator approves your registration.',
                    'प्रशासकले तपाईंको दर्ता स्वीकृत नगरेसम्म खाता प्रतीक्षामा रहनेछ।',
                  ),
                  style: const TextStyle(
                    color: Color(0xFF52665B),
                    fontSize: 12,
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
          backgroundColor: pageBackground,

          // HEADER AND FORM NOW SCROLL TOGETHER
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  buildHeader(),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 600,
                        ),
                        child: Form(
                          key: formKey,
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: const Color(0xFFE8EEEA),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: darkGreen.withValues(alpha: 0.05),
                                  blurRadius: 20,
                                  offset: const Offset(0, 7),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // OFFICER DETAILS HEADING
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8F4ED),
                                        borderRadius:
                                        BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.badge_outlined,
                                        color: green,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            t(
                                              'Officer Details',
                                              'अधिकारी विवरण',
                                            ),
                                            style: const TextStyle(
                                              color: darkGreen,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            t(
                                              'Enter your official information',
                                              'आफ्नो आधिकारिक जानकारी भर्नुहोस्',
                                            ),
                                            style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 24),

                                buildField(
                                  label: 'Full name',
                                  nepaliLabel: 'पूरा नाम',
                                  hint: 'Enter your full name',
                                  nepaliHint: 'आफ्नो पूरा नाम राख्नुहोस्',
                                  icon: Icons.person_outline,
                                  controller: nameController,
                                ),

                                const SizedBox(height: 18),

                                buildField(
                                  label: 'Official email address',
                                  nepaliLabel: 'आधिकारिक इमेल ठेगाना',
                                  hint: 'Enter your official email',
                                  nepaliHint: 'आफ्नो आधिकारिक इमेल राख्नुहोस्',
                                  icon: Icons.email_outlined,
                                  controller: emailController,
                                  keyboardType: TextInputType.emailAddress,
                                ),

                                const SizedBox(height: 18),

                                buildField(
                                  label: 'Phone number',
                                  nepaliLabel: 'फोन नम्बर',
                                  hint: 'Enter your phone number',
                                  nepaliHint: 'आफ्नो फोन नम्बर राख्नुहोस्',
                                  icon: Icons.phone_outlined,
                                  controller: phoneController,
                                  keyboardType: TextInputType.phone,
                                ),

                                const SizedBox(height: 18),

                                buildField(
                                  label: 'Officer ID / Employee ID',
                                  nepaliLabel: 'अधिकारी परिचयपत्र नम्बर',
                                  hint: 'Enter your official ID',
                                  nepaliHint:
                                  'आफ्नो आधिकारिक परिचयपत्र नम्बर राख्नुहोस्',
                                  icon: Icons.badge_outlined,
                                  controller: officerIdController,
                                ),

                                const SizedBox(height: 25),

                                const Divider(
                                  color: Color(0xFFE9EFEB),
                                  height: 1,
                                ),

                                const SizedBox(height: 22),

                                Text(
                                  t(
                                    'Work Location',
                                    'कार्य क्षेत्र',
                                  ),
                                  style: const TextStyle(
                                    color: darkGreen,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  t(
                                    'Select the municipality and ward assigned to you.',
                                    'तपाईंलाई तोकिएको नगरपालिका र वडा छान्नुहोस्।',
                                  ),
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),

                                const SizedBox(height: 18),

                                StreamBuilder<
                                    QuerySnapshot<Map<String, dynamic>>>(
                                  stream: FirebaseFirestore.instance
                                      .collection('municipalities')
                                      .orderBy('name')
                                      .snapshots(),
                                  builder: (context, snapshot) {
                                    if (snapshot.hasError) {
                                      return Text(
                                        t(
                                          'Could not load municipalities. Please try again.',
                                          'नगरपालिका लोड गर्न सकिएन। फेरि प्रयास गर्नुहोस्।',
                                        ),
                                        style: const TextStyle(
                                          color: Colors.red,
                                          fontSize: 12,
                                        ),
                                      );
                                    }

                                    if (snapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return const Center(
                                        child: Padding(
                                          padding: EdgeInsets.all(20),
                                          child: CircularProgressIndicator(
                                            color: green,
                                          ),
                                        ),
                                      );
                                    }

                                    final municipalities =
                                        snapshot.data?.docs ?? [];

                                    if (municipalities.isEmpty) {
                                      return Text(
                                        t(
                                          'No municipalities have been added by Admin yet.',
                                          'प्रशासकले अहिलेसम्म नगरपालिका थप्नुभएको छैन।',
                                        ),
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 12,
                                        ),
                                      );
                                    }

                                    final selectedExists =
                                    municipalities.any(
                                          (doc) =>
                                      doc.id == selectedMunicipalityId,
                                    );

                                    if (!selectedExists &&
                                        selectedMunicipalityId != null) {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                        if (!mounted) return;

                                        setState(() {
                                          selectedMunicipalityId = null;
                                          selectedWard = null;
                                          municipalityController.clear();
                                          wardController.clear();
                                        });
                                      });
                                    }

                                    final selectedDocs =
                                    municipalities.where(
                                          (doc) =>
                                      doc.id == selectedMunicipalityId,
                                    );

                                    final selectedData =
                                    selectedDocs.isEmpty
                                        ? null
                                        : selectedDocs.first.data();

                                    final wards =
                                    selectedData?['wards'] is List
                                        ? (selectedData!['wards'] as List)
                                        .map(
                                          (ward) => ward.toString(),
                                    )
                                        .toList()
                                        : <String>[];

                                    return Column(
                                      children: [
                                        buildMunicipalityDropdown(
                                          municipalities,
                                        ),
                                        const SizedBox(height: 18),
                                        buildWardDropdown(wards),
                                      ],
                                    );
                                  },
                                ),

                                const SizedBox(height: 25),

                                const Divider(
                                  color: Color(0xFFE9EFEB),
                                  height: 1,
                                ),

                                const SizedBox(height: 22),

                                Text(
                                  t(
                                    'Account Security',
                                    'खाता सुरक्षा',
                                  ),
                                  style: const TextStyle(
                                    color: darkGreen,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 18),

                                buildField(
                                  label: 'Password',
                                  nepaliLabel: 'पासवर्ड',
                                  hint: 'Minimum 8 characters',
                                  nepaliHint: 'कम्तीमा ८ अक्षर राख्नुहोस्',
                                  icon: Icons.lock_outline,
                                  controller: passwordController,
                                  isPassword: true,
                                ),

                                const SizedBox(height: 18),

                                buildField(
                                  label: 'Confirm password',
                                  nepaliLabel: 'पासवर्ड पुनः राख्नुहोस्',
                                  hint: 'Re-enter your password',
                                  nepaliHint: 'आफ्नो पासवर्ड फेरि राख्नुहोस्',
                                  icon: Icons.lock_outline,
                                  controller: confirmPasswordController,
                                  isConfirmPassword: true,
                                ),

                                const SizedBox(height: 18),

                                CheckboxListTile(
                                  value: agreeToTerms,
                                  onChanged: (value) {
                                    setState(() {
                                      agreeToTerms = value ?? false;
                                    });
                                  },
                                  activeColor: green,
                                  controlAffinity:
                                  ListTileControlAffinity.leading,
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                  title: Text(
                                    t(
                                      'I agree to the Terms and Conditions and Privacy Policy.',
                                      'म नियम तथा सर्तहरू र गोपनीयता नीतिसँग सहमत छु।',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF52665B),
                                      height: 1.4,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 18),

                                SizedBox(
                                  width: double.infinity,
                                  height: 53,
                                  child: ElevatedButton(
                                    onPressed: isSubmitting
                                        ? null
                                        : submitRegistration,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: green,
                                      foregroundColor: Colors.white,
                                      disabledBackgroundColor:
                                      green.withValues(alpha: 0.6),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(13),
                                      ),
                                    ),
                                    child: isSubmitting
                                        ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                        : Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.person_add_alt_1,
                                          size: 19,
                                        ),
                                        const SizedBox(width: 9),
                                        Text(
                                          t(
                                            'Submit Registration Request',
                                            'दर्ता अनुरोध पेश गर्नुहोस्',
                                          ),
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 20),

                                buildApprovalNotice(),

                                const SizedBox(height: 18),

                                Center(
                                  child: TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context),
                                    child: Text(
                                      t(
                                        'Already registered? Sign in',
                                        'पहिले नै दर्ता गर्नुभएको छ? लगइन गर्नुहोस्',
                                      ),
                                      style: const TextStyle(
                                        color: green,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Center(
                                  child: Text(
                                    t(
                                      'SMART WARD MANAGEMENT SYSTEM',
                                      'स्मार्ट वडा व्यवस्थापन प्रणाली',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1,
                                    ),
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
          ),
        );
      },
    );
  }
}
