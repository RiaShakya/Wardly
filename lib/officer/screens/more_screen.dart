
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/app_settings.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';
import 'help_support_screen.dart';
import 'about_screen.dart';

String moreText(String english) {
  if (AppSettings.instance.selectedLanguage != 'Nepali') {
    return english;
  }

  const translations = {
    'More Options': 'थप विकल्पहरू',
    'Ward Officer': 'वडा अधिकारी',
    'Welcome to Wardly': 'वार्डलीमा स्वागत छ',
    'ACCOUNT & SUPPORT': 'खाता र सहयोग',
    'My Profile': 'मेरो प्रोफाइल',
    'View your officer information': 'आफ्नो अधिकारीसम्बन्धी जानकारी हेर्नुहोस्',
    'Notifications': 'सूचनाहरू',
    'Stay updated with ward activities': 'वडाका गतिविधिहरूबारे जानकारी राख्नुहोस्',
    'Settings': 'सेटिङहरू',
    'Manage your app preferences': 'एपका प्राथमिकताहरू व्यवस्थापन गर्नुहोस्',
    'Help & Support': 'सहयोग र समर्थन',
    'Get assistance using Wardly': 'वार्डली प्रयोग गर्न सहयोग प्राप्त गर्नुहोस्',
    'About Wardly': 'वार्डलीको बारेमा',
    'Learn more about Wardly': 'वार्डलीबारे थप जानकारी लिनुहोस्',
    'WARDLY • OFFICER APPLICATION': 'वार्डली • वडा अधिकारी एप',
    'Version 1.0.0': 'संस्करण १.०.०',
    'Sign Out': 'साइन आउट',
    'Sign Out?': 'साइन आउट गर्ने?',
    'Are you sure you want to sign out of your Wardly account?':
    'के तपाईं आफ्नो Wardly खाताबाट साइन आउट गर्न निश्चित हुनुहुन्छ?',
    'Cancel': 'रद्द गर्नुहोस्',
  };

  return translations[english] ?? english;
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  static const Color green = Color(0xFF07834B);
  static const Color darkGreen = Color(0xFF075B38);

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(moreText('Sign Out?')),
        content: Text(
          moreText(
            'Are you sure you want to sign out of your Wardly account?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(moreText('Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(moreText('Sign Out')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      '/',
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        return Scaffold(
          backgroundColor: isDark
              ? colors.surface
              : const Color(0xFFF5F8F6),
          appBar: AppBar(
            backgroundColor: isDark ? colors.surface : green,
            foregroundColor: isDark ? colors.onSurface : Colors.white,
            elevation: 0,
            title: Text(
              moreText('More Options'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [green, darkGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 29,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person_rounded,
                        color: green,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          moreText('Ward Officer'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          moreText('Welcome to Wardly'),
                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              Text(
                moreText('ACCOUNT & SUPPORT'),
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),

              const SizedBox(height: 12),

              _option(
                context,
                Icons.person_outline_rounded,
                'My Profile',
                'View your officer information',
              ),

              _option(
                context,
                Icons.notifications_none_rounded,
                'Notifications',
                'Stay updated with ward activities',
              ),

              _option(
                context,
                Icons.settings_outlined,
                'Settings',
                'Manage your app preferences',
              ),

              _option(
                context,
                Icons.help_outline_rounded,
                'Help & Support',
                'Get assistance using Wardly',
              ),

              _option(
                context,
                Icons.info_outline_rounded,
                'About Wardly',
                'Learn more about Wardly',
              ),

              // SIGN OUT BUTTON
              Container(
                margin: const EdgeInsets.only(top: 13),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.red.withValues(alpha: 0.2),
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  leading: Container(
                    height: 43,
                    width: 43,
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      color: Colors.red,
                    ),
                  ),
                  title: Text(
                    moreText('Sign Out'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.red,
                    ),
                  ),
                  subtitle: Text(
                    moreText('Sign Out'),
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 15,
                    color: Colors.red,
                  ),
                  onTap: () => _confirmSignOut(context),
                ),
              ),

              const SizedBox(height: 25),

              Center(
                child: Text(
                  moreText('WARDLY • OFFICER APPLICATION'),
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Center(
                child: Text(
                  moreText('Version 1.0.0'),
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  Widget _option(
      BuildContext context,
      IconData icon,
      String title,
      String subtitle,
      ) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 7,
        ),
        leading: Container(
          height: 43,
          width: 43,
          decoration: BoxDecoration(
            color: green.withValues(
              alpha: isDark ? 0.20 : 0.10,
            ),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: green,
          ),
        ),
        title: Text(
          moreText(title),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: colors.onSurface,
          ),
        ),
        subtitle: Text(
          moreText(subtitle),
          style: TextStyle(
            fontSize: 12,
            color: colors.onSurfaceVariant,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 15,
          color: green,
        ),
        onTap: () {
          Widget? page;

          if (title == 'My Profile') {
            page = const ProfileScreen();
          } else if (title == 'Notifications') {
            page = const NotificationsScreen();
          } else if (title == 'Settings') {
            page = const SettingsScreen();
          } else if (title == 'Help & Support') {
            page = const HelpSupportScreen();
          } else if (title == 'About Wardly') {
            page = const AboutScreen();
          }

          if (page != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => page!,
              ),
            );
          }
        },
      ),
    );
  }
}
