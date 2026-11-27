
import 'package:flutter/material.dart';
import '../services/app_settings.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const Color green = Color(0xFF07834B);
  static const Color darkGreen = Color(0xFF075B38);

  String _t(BuildContext context, String english) {
    if (AppSettings.instance.selectedLanguage != 'Nepali') {
      return english;
    }

    const nepali = {
      'About Wardly': 'वार्डलीको बारेमा',
      'Making Communities Better': 'समुदायलाई अझ राम्रो बनाउँदै',
      'ABOUT THE APPLICATION': 'एप्लिकेसनको बारेमा',
      'What is Wardly?': 'वार्डली के हो?',
      'Wardly is a digital civic management platform designed to connect citizens and Ward Officers. It helps communities report local problems, manage complaints, share public notices, and monitor ward development projects.':
      'वार्डली नागरिक र वडा अधिकारीहरूलाई जोड्ने डिजिटल नागरिक व्यवस्थापन प्लेटफर्म हो। यसले समुदायका समस्याहरू रिपोर्ट गर्न, गुनासाहरू व्यवस्थापन गर्न, सार्वजनिक सूचनाहरू साझा गर्न र वडाका विकास परियोजनाहरूको अनुगमन गर्न मद्दत गर्छ।',

      'OUR PURPOSE': 'हाम्रो उद्देश्य',
      'Our Mission': 'हाम्रो लक्ष्य',
      'To make local governance more accessible, transparent, and efficient through digital technology and better communication.':
      'डिजिटल प्रविधि र राम्रो सञ्चारमार्फत स्थानीय शासनलाई अझ सहज, पारदर्शी र प्रभावकारी बनाउनु।',

      'KEY FEATURES': 'मुख्य सुविधाहरू',
      'Complaint Management': 'गुनासो व्यवस्थापन',
      'Manage and track civic complaints submitted by citizens.':
      'नागरिकहरूले पठाएका गुनासाहरू व्यवस्थापन र अनुगमन गर्नुहोस्।',
      'Public Notices': 'सार्वजनिक सूचनाहरू',
      'Publish important announcements and community updates.':
      'महत्त्वपूर्ण सूचना र सामुदायिक जानकारी प्रकाशित गर्नुहोस्।',
      'Project Management': 'परियोजना व्यवस्थापन',
      'Monitor ward development projects and their progress.':
      'वडाका विकास परियोजना र तिनको प्रगतिको अनुगमन गर्नुहोस्।',
      'Notifications': 'सूचनाहरू',
      'Stay informed about ward activities and updates.':
      'वडाका गतिविधि र नयाँ जानकारीबारे जानकार रहनुहोस्।',
      'Officer Management': 'अधिकारी व्यवस्थापन',
      'Provide approved Ward Officers with tools to manage ward activities.':
      'स्वीकृत वडा अधिकारीहरूलाई वडाका गतिविधि व्यवस्थापन गर्ने साधनहरू प्रदान गर्नुहोस्।',

      'WHO WE SERVE': 'हामी कसलाई सेवा गर्छौँ',
      'Citizens and Ward Officers': 'नागरिक र वडा अधिकारीहरू',
      'Wardly supports citizens in reporting community problems and helps Ward Officers manage reports, communicate with residents, and monitor local development activities.':
      'वार्डलीले नागरिकहरूलाई सामुदायिक समस्याहरू रिपोर्ट गर्न सहयोग गर्छ र वडा अधिकारीहरूलाई रिपोर्ट व्यवस्थापन गर्न, बासिन्दाहरूसँग सञ्चार गर्न तथा स्थानीय विकास गतिविधिहरूको अनुगमन गर्न मद्दत गर्छ।',

      'DEVELOPMENT TEAM': 'विकास टोली',
      'Developed as a Group Project': 'समूह परियोजनाको रूपमा विकसित',
      'Wardly is developed as an academic group project with separate Citizen and Ward Officer applications working together through a shared backend.':
      'वार्डली शैक्षिक समूह परियोजनाको रूपमा विकसित गरिएको हो। यसमा साझा ब्याकएन्डमार्फत एकसाथ काम गर्ने नागरिक र वडा अधिकारीका छुट्टाछुट्टै एप्लिकेसनहरू छन्।',
    };

    return nepali[english] ?? english;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;
        final isDark =
            Theme.of(context).brightness == Brightness.dark;

        return Scaffold(
          backgroundColor: colors.surface,
          appBar: AppBar(
            backgroundColor: isDark ? colors.surface : green,
            foregroundColor:
            isDark ? colors.onSurface : Colors.white,
            elevation: 0,
            title: Text(
              _t(context, 'About Wardly'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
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
                        Icons.location_city_rounded,
                        size: 48,
                        color: green,
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'WARDLY',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      _t(context, 'Making Communities Better'),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Version 1.0.0',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              _heading(context, _t(context, 'ABOUT THE APPLICATION')),
              const SizedBox(height: 12),

              _infoCard(
                context,
                icon: Icons.info_outline_rounded,
                title: 'What is Wardly?',
                description:
                'Wardly is a digital civic management platform designed to connect citizens and Ward Officers. It helps communities report local problems, manage complaints, share public notices, and monitor ward development projects.',
              ),

              const SizedBox(height: 22),

              _heading(context, _t(context, 'OUR PURPOSE')),
              const SizedBox(height: 12),

              _infoCard(
                context,
                icon: Icons.flag_outlined,
                title: 'Our Mission',
                description:
                'To make local governance more accessible, transparent, and efficient through digital technology and better communication.',
              ),

              const SizedBox(height: 22),

              _heading(context, _t(context, 'KEY FEATURES')),
              const SizedBox(height: 12),

              _featureCard(
                context,
                Icons.report_problem_outlined,
                'Complaint Management',
                'Manage and track civic complaints submitted by citizens.',
              ),

              _featureCard(
                context,
                Icons.campaign_outlined,
                'Public Notices',
                'Publish important announcements and community updates.',
              ),

              _featureCard(
                context,
                Icons.construction_outlined,
                'Project Management',
                'Monitor ward development projects and their progress.',
              ),

              _featureCard(
                context,
                Icons.notifications_active_outlined,
                'Notifications',
                'Stay informed about ward activities and updates.',
              ),

              _featureCard(
                context,
                Icons.admin_panel_settings_outlined,
                'Officer Management',
                'Provide approved Ward Officers with tools to manage ward activities.',
              ),

              const SizedBox(height: 22),

              _heading(context, _t(context, 'WHO WE SERVE')),
              const SizedBox(height: 12),

              _infoCard(
                context,
                icon: Icons.groups_outlined,
                title: 'Citizens and Ward Officers',
                description:
                'Wardly supports citizens in reporting community problems and helps Ward Officers manage reports, communicate with residents, and monitor local development activities.',
              ),

              const SizedBox(height: 22),

              _heading(context, _t(context, 'DEVELOPMENT TEAM')),
              const SizedBox(height: 12),

              _infoCard(
                context,
                icon: Icons.people_alt_outlined,
                title: 'Developed as a Group Project',
                description:
                'Wardly is developed as an academic group project with separate Citizen and Ward Officer applications working together through a shared backend.',
              ),

              const SizedBox(height: 25),

              Text(
                '© 2026 Wardly',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                _t(context, 'Making Communities Better'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _heading(BuildContext context, String title) {
    final colors = Theme.of(context).colorScheme;

    return Text(
      title,
      style: TextStyle(
        color: colors.onSurfaceVariant,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1,
      ),
    );
  }

  Widget _infoCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String description,
      }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBox(context, icon),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _t(context, title),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _t(context, description),
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureCard(
      BuildContext context,
      IconData icon,
      String title,
      String description,
      ) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          _iconBox(context, icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t(context, title),
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _t(context, description),
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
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

  Widget _iconBox(BuildContext context, IconData icon) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 43,
      width: 43,
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF153D2B)
            : const Color(0xFFE8F5EC),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(
        icon,
        color: green,
        size: 23,
      ),
    );
  }
}
