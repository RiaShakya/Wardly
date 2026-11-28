
import 'package:flutter/material.dart';
import '../services/app_settings.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() =>
      _RegistrationScreenState();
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

  bool agreeToTerms = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  final Color green = const Color(0xFF07834B);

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
      SnackBar(content: Text(t(english, nepali))),
    );
  }

  void submitRegistration() {
    if (!formKey.currentState!.validate()) return;

    if (!agreeToTerms) {
      showMessage(
        'Please accept the Terms and Conditions.',
        'कृपया नियम तथा सर्तहरू स्वीकार गर्नुहोस्।',
      );
      return;
    }

    showMessage(
      'Registration form completed. Firebase connection is coming next.',
      'दर्ता फाराम पूरा भयो। Firebase जडानको काम पछि गरिनेछ।',
    );
  }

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t(label, nepaliLabel),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: isPassword
              ? obscurePassword
              : isConfirmPassword
              ? obscureConfirmPassword
              : false,
          decoration: InputDecoration(
            hintText: t(hint, nepaliHint),
            hintStyle: const TextStyle(fontSize: 13),
            prefixIcon: Icon(icon, color: Colors.grey),
            suffixIcon: isPassword || isConfirmPassword
                ? IconButton(
              icon: Icon(
                (isPassword
                    ? obscurePassword
                    : obscureConfirmPassword)
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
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
            filled: true,
            fillColor: const Color(0xFFF7F9F7),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 18),

                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.location_on,
                          color: green,
                          size: 22,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'WARDLY',
                          style: TextStyle(
                            color: green,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(width: 45),
                      ],
                    ),

                    const SizedBox(height: 22),

                    Text(
                      t(
                        'OFFICER REGISTRATION',
                        'वडा अधिकारी दर्ता',
                      ),
                      style: TextStyle(
                        color: green,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.4,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      t(
                        'Create your officer account',
                        'आफ्नो अधिकारी खाता बनाउनुहोस्',
                      ),
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF202B25),
                      ),
                    ),

                    const SizedBox(height: 9),

                    Text(
                      t(
                        'Submit your official details to request access to the Wardly Officer Portal.',
                        'वार्डली अधिकारी पोर्टलमा पहुँच माग गर्न आफ्नो आधिकारिक विवरण पेश गर्नुहोस्।',
                      ),
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 25),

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
                      nepaliHint: 'आफ्नो आधिकारिक परिचयपत्र नम्बर राख्नुहोस्',
                      icon: Icons.badge_outlined,
                      controller: officerIdController,
                    ),

                    const SizedBox(height: 18),

                    buildField(
                      label: 'Municipality',
                      nepaliLabel: 'नगरपालिका / गाउँपालिका',
                      hint: 'Enter municipality name',
                      nepaliHint: 'नगरपालिका वा गाउँपालिकाको नाम राख्नुहोस्',
                      icon: Icons.location_city_outlined,
                      controller: municipalityController,
                    ),

                    const SizedBox(height: 18),

                    buildField(
                      label: 'Ward number',
                      nepaliLabel: 'वडा नम्बर',
                      hint: 'Enter your ward number',
                      nepaliHint: 'आफ्नो वडा नम्बर राख्नुहोस्',
                      icon: Icons.home_work_outlined,
                      controller: wardController,
                      keyboardType: TextInputType.number,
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

                    const SizedBox(height: 15),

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
                      title: Text(
                        t(
                          'I agree to the Terms and Conditions and Privacy Policy.',
                          'म नियम तथा सर्तहरू र गोपनीयता नीतिसँग सहमत छु।',
                        ),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),

                    const SizedBox(height: 15),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: submitRegistration,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          t(
                            'Submit Registration Request',
                            'दर्ता अनुरोध पेश गर्नुहोस्',
                          ),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          t(
                            'Already registered? Sign in',
                            'पहिले नै दर्ता गर्नुभएको छ? लगइन गर्नुहोस्',
                          ),
                          style: TextStyle(
                            color: green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    Center(
                      child: Text(
                        t(
                          'ACCOUNT ACCESS REQUIRES ADMIN APPROVAL',
                          'खाता प्रयोग गर्न प्रशासकको स्वीकृति आवश्यक छ',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),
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
