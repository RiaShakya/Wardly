
import 'package:flutter/material.dart';
import '../services/app_settings.dart';
import '../services/app_localizations.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const Color green = Color(0xFF07834B);
  static const Color darkGreen = Color(0xFF075B38);

  String _t(BuildContext context, String english) {
    final general = AppLocalizations.text(context, english);

    if (AppSettings.instance.selectedLanguage != 'Nepali') {
      return general;
    }

    const nepali = {
      'Help & Support': 'सहयोग र समर्थन',
      'How can we help you?': 'हामी तपाईंलाई कसरी सहयोग गर्न सक्छौँ?',
      'Find answers and get assistance while using Wardly.':
      'Wardly प्रयोग गर्दा आवश्यक उत्तर र सहयोग प्राप्त गर्नुहोस्।',

      'FREQUENTLY ASKED QUESTIONS': 'बारम्बार सोधिने प्रश्नहरू',

      'How can I manage citizen complaints?':
      'म नागरिकका गुनासाहरू कसरी व्यवस्थापन गर्न सक्छु?',
      'Open the Reports section to view complaints submitted by citizens in your ward. You can open a report and manage its status.':
      'तपाईंको वडाका नागरिकहरूले पठाएका गुनासाहरू हेर्न Reports खण्ड खोल्नुहोस्। रिपोर्ट खोलेर यसको अवस्था व्यवस्थापन गर्न सक्नुहुन्छ।',

      'How can I publish a notice?':
      'म सूचना कसरी प्रकाशित गर्न सक्छु?',
      'Open the Notices section and select the add option. Enter the notice details and publish it.':
      'Notices खण्ड खोल्नुहोस् र थप्ने विकल्प छान्नुहोस्। सूचनाको विवरण भरेर प्रकाशित गर्नुहोस्।',

      'How can I manage ward projects?':
      'म वडाका परियोजनाहरू कसरी व्यवस्थापन गर्न सक्छु?',
      'Open Projects to create, view, edit and manage projects belonging to your ward.':
      'तपाईंको वडाका परियोजनाहरू सिर्जना गर्न, हेर्न, सम्पादन गर्न र व्यवस्थापन गर्न Projects खोल्नुहोस्।',

      'How can I update my profile?':
      'म आफ्नो प्रोफाइल कसरी अपडेट गर्न सक्छु?',
      'Open More Options and select My Profile to view your officer information.':
      'More Options खोल्नुहोस् र आफ्नो अधिकारीको जानकारी हेर्न My Profile छान्नुहोस्।',

      'How can I change my password?':
      'म आफ्नो पासवर्ड कसरी परिवर्तन गर्न सक्छु?',
      'Open More Options, go to Settings, and select Change Password. A reset link will be sent to your registered email.':
      'More Options खोल्नुहोस्, Settings मा जानुहोस् र Change Password छान्नुहोस्। तपाईंको दर्ता गरिएको इमेलमा रिसेट लिंक पठाइनेछ।',

      'SUPPORT SERVICES': 'सहयोग सेवाहरू',

      'Contact Administrator': 'प्रशासकलाई सम्पर्क गर्नुहोस्',
      'Get assistance with your officer account.':
      'आफ्नो अधिकारी खातासम्बन्धी सहयोग प्राप्त गर्नुहोस्।',
      'Administrator contact details will be added later.':
      'प्रशासकको सम्पर्क विवरण पछि थपिनेछ।',

      'Technical Support': 'प्राविधिक सहयोग',
      'Get help with application-related problems.':
      'एपसम्बन्धी समस्याहरूमा सहयोग प्राप्त गर्नुहोस्।',
      'Technical support contact details will be added later.':
      'प्राविधिक सहयोगको सम्पर्क विवरण पछि थपिनेछ।',

      'Send Feedback': 'प्रतिक्रिया पठाउनुहोस्',
      'Share your suggestions to improve Wardly.':
      'Wardly सुधार गर्न आफ्ना सुझावहरू साझा गर्नुहोस्।',
      'Feedback submission will be available soon.':
      'प्रतिक्रिया पठाउने सुविधा चाँडै उपलब्ध हुनेछ।',

      'WARDLY • OFFICER APPLICATION':
      'WARDLY • वडा अधिकारी एप',
    };

    return nepali[english] ?? general;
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
              _t(context, 'Help & Support'),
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
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.support_agent_rounded,
                      color: Colors.white,
                      size: 42,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _t(context, 'How can we help you?'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      _t(
                        context,
                        'Find answers and get assistance while using Wardly.',
                      ),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              _heading(
                context,
                _t(context, 'FREQUENTLY ASKED QUESTIONS'),
              ),

              const SizedBox(height: 12),

              _faq(
                context,
                'How can I manage citizen complaints?',
                'Open the Reports section to view complaints submitted by citizens in your ward. You can open a report and manage its status.',
              ),

              _faq(
                context,
                'How can I publish a notice?',
                'Open the Notices section and select the add option. Enter the notice details and publish it.',
              ),

              _faq(
                context,
                'How can I manage ward projects?',
                'Open Projects to create, view, edit and manage projects belonging to your ward.',
              ),

              _faq(
                context,
                'How can I update my profile?',
                'Open More Options and select My Profile to view your officer information.',
              ),

              _faq(
                context,
                'How can I change my password?',
                'Open More Options, go to Settings, and select Change Password. A reset link will be sent to your registered email.',
              ),

              const SizedBox(height: 25),

              _heading(
                context,
                _t(context, 'SUPPORT SERVICES'),
              ),

              const SizedBox(height: 12),

              _supportCard(
                context,
                Icons.admin_panel_settings_outlined,
                'Contact Administrator',
                'Get assistance with your officer account.',
                'Administrator contact details will be added later.',
              ),

              _supportCard(
                context,
                Icons.build_outlined,
                'Technical Support',
                'Get help with application-related problems.',
                'Technical support contact details will be added later.',
              ),

              _supportCard(
                context,
                Icons.feedback_outlined,
                'Send Feedback',
                'Share your suggestions to improve Wardly.',
                'Feedback submission will be available soon.',
              ),

              const SizedBox(height: 25),

              Text(
                _t(context, 'WARDLY • OFFICER APPLICATION'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 11,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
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

  Widget _faq(
      BuildContext context,
      String question,
      String answer,
      ) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          iconColor: green,
          collapsedIconColor: colors.onSurfaceVariant,
          title: Text(
            _t(context, question),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            16, 0, 16, 16,
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _t(context, answer),
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _supportCard(
      BuildContext context,
      IconData icon,
      String title,
      String subtitle,
      String message,
      ) {
    final colors = Theme.of(context).colorScheme;
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: ListTile(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_t(context, message)),
            ),
          );
        },
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 7,
        ),
        leading: Container(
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
        title: Text(
          _t(context, title),
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          _t(context, subtitle),
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          color: green,
          size: 15,
        ),
      ),
    );
  }
}
