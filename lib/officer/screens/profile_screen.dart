
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../shared/services/api_service.dart';

import '../services/app_settings.dart';

String profileText(String english) {
  if (AppSettings.instance.selectedLanguage != 'Nepali') {
    return english;
  }

  const translations = {
    'My Profile': 'मेरो प्रोफाइल',
    'Try Again': 'फेरि प्रयास गर्नुहोस्',
    'Ward Officer': 'वडा अधिकारी',
    'Approved Officer': 'स्वीकृत वडा अधिकारी',
    'Pending Approval': 'स्वीकृतिको प्रतीक्षामा',
    'Officer Information': 'अधिकारीको जानकारी',
    'Full Name': 'पूरा नाम',
    'Official Email': 'आधिकारिक इमेल',
    'Phone Number': 'फोन नम्बर',
    'Municipality': 'नगरपालिका',
    'Ward Number': 'वडा नम्बर',
    'Not provided': 'उपलब्ध छैन',
    'Please log in again.': 'कृपया फेरि लगइन गर्नुहोस्।',
    'Officer profile not found.': 'वडा अधिकारीको प्रोफाइल भेटिएन।',
    'Your officer information is securely retrieved from Wardly.':
    'तपाईंको अधिकारीसम्बन्धी जानकारी वार्डलीबाट सुरक्षित रूपमा प्राप्त गरिएको हो।',
  };

  return translations[english] ?? english;
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color green = Color(0xFF07834B);
  static const Color darkGreen = Color(0xFF075B38);

  Map<String, dynamic>? officerData;
  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Please log in again.');
      }

      final response = await ApiService.getMyProfile();

      if (response['success'] != true || response['user'] == null) {
        throw Exception('Officer profile not found.');
      }

      final userData = Map<String, dynamic>.from(response['user']);

      if (userData['Role']?.toString().toLowerCase() != 'officer') {
        throw Exception('Officer profile not found.');
      }

      if (mounted) {
        setState(() {
          officerData = userData;
          loading = false;
          errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.toString();
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final data = officerData;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        String translatedError = errorMessage ?? '';

        if (translatedError.startsWith('Exception: ')) {
          translatedError =
              translatedError.replaceFirst('Exception: ', '');
        }

        translatedError = profileText(translatedError);

        return Scaffold(
          backgroundColor: colors.surface,
          appBar: AppBar(
            backgroundColor: isDark ? colors.surface : green,
            foregroundColor: isDark ? colors.onSurface : Colors.white,
            elevation: 0,
            title: Text(
              profileText('My Profile'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: loading
              ? const Center(
            child: CircularProgressIndicator(color: green),
          )
              : errorMessage != null
              ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 45,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    translatedError,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        loading = true;
                        errorMessage = null;
                      });
                      loadProfile();
                    },
                    child: Text(profileText('Try Again')),
                  ),
                ],
              ),
            ),
          )
              : RefreshIndicator(
            color: green,
            onRefresh: loadProfile,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [green, darkGreen],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 42,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.person_rounded,
                          size: 48,
                          color: green,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        data?['name'] ?? 'Ward Officer',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        data?['email'] ?? '',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(
                            alpha: 0.18,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              color: Colors.white,
                              size: 17,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              profileText(
                                data?['approved'] == true
                                    ? 'Approved Officer'
                                    : 'Pending Approval',
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                Text(
                  profileText('Officer Information'),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 14),

                _infoCard(
                  context,
                  Icons.person_outline,
                  'Full Name',
                  data?['name'] ?? 'Not provided',
                ),

                _infoCard(
                  context,
                  Icons.email_outlined,
                  'Official Email',
                  data?['email'] ??
                      FirebaseAuth.instance.currentUser?.email ??
                      'Not provided',
                ),

                _infoCard(
                  context,
                  Icons.phone_outlined,
                  'Phone Number',
                  data?['phone'] ??
                      data?['phoneNumber'] ??
                      'Not provided',
                ),

                _infoCard(
                  context,
                  Icons.location_city_outlined,
                  'Municipality',
                  data?['municipality'] ?? 'Not provided',
                ),

                _infoCard(
                  context,
                  Icons.location_on_outlined,
                  'Ward Number',
                  data?['wardNumber']?.toString() ??
                      'Not provided',
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF153D2B)
                        : const Color(0xFFE8F5EC),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF285B40)
                          : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.security_rounded,
                        color: Color(0xFF36B477),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          profileText(
                            'Your officer information is securely retrieved from Wardly.',
                          ),
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFB8E8CA)
                                : darkGreen,
                            fontSize: 12,
                            height: 1.4,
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
      },
    );
  }

  Widget _infoCard(
      BuildContext context,
      IconData icon,
      String title,
      String value,
      ) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF153D2B)
                  : const Color(0xFFE8F5EC),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: green),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profileText(title),
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  profileText(value),
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
