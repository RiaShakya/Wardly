import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/app_settings.dart';
import '../services/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color green = Color(0xFF07834B);

  bool notificationsEnabled = true;
  bool darkModeEnabled = false;
  bool soundEnabled = true;
  bool vibrationEnabled = true;

  String selectedLanguage = 'English';
  String selectedFontSize = 'Medium';

  String _t(String value) {
    final general = AppLocalizations.text(context, value);

    if (AppSettings.instance.selectedLanguage != 'Nepali') {
      return general;
    }

    const nepali = {
      'APP PREFERENCES': 'एप प्राथमिकताहरू',
      'PRIVACY & SECURITY': 'गोपनीयता र सुरक्षा',
      'ACCOUNT': 'खाता',
      'Settings': 'सेटिङहरू',
      'Notifications': 'सूचनाहरू',
      'Enable or disable notifications': 'सूचनाहरू सक्षम वा बन्द गर्नुहोस्',
      'Dark Mode': 'डार्क मोड',
      'Change app appearance': 'एपको स्वरूप परिवर्तन गर्नुहोस्',
      'Language': 'भाषा',
      'Choose your preferred language': 'आफ्नो मनपर्ने भाषा छान्नुहोस्',
      'English': 'अंग्रेजी',
      'Nepali': 'नेपाली',
      'Font Size': 'अक्षरको आकार',
      'Adjust text size throughout the app': 'एपभरि अक्षरको आकार मिलाउनुहोस्',
      'Small': 'सानो',
      'Medium': 'मध्यम',
      'Large': 'ठूलो',
      'Sound': 'ध्वनि',
      'Enable notification sounds': 'सूचनाको आवाज सक्षम गर्नुहोस्',
      'Vibration': 'कम्पन',
      'Enable vibration alerts': 'कम्पन सूचना सक्षम गर्नुहोस्',
      'Change Password': 'पासवर्ड परिवर्तन गर्नुहोस्',
      'Update your account password': 'आफ्नो खाताको पासवर्ड अपडेट गर्नुहोस्',
      'Privacy Policy': 'गोपनीयता नीति',
      'Read how your information is handled': 'तपाईंको जानकारी कसरी प्रयोग हुन्छ पढ्नुहोस्',
      'Account Security': 'खाता सुरक्षा',
      'View your account security information': 'आफ्नो खाता सुरक्षा जानकारी हेर्नुहोस्',
      'Sign Out': 'साइन आउट',
      'Sign out of your officer account': 'आफ्नो अधिकारी खाताबाट साइन आउट गर्नुहोस्',
      'Setting saved.': 'सेटिङ सुरक्षित भयो।',
      'English selected.': 'अंग्रेजी भाषा चयन गरियो।',
      'font size selected.': 'अक्षरको आकार चयन गरियो।',
      'No email address found for this account.': 'यस खाताको इमेल ठेगाना फेला परेन।',
      'Password Reset Email Sent': 'पासवर्ड रिसेट इमेल पठाइयो',
      'A password reset link has been sent to': 'पासवर्ड रिसेट गर्ने लिंक पठाइएको छ:',
      'Please check your inbox.': 'कृपया आफ्नो इमेल जाँच गर्नुहोस्।',
      'Unable to send password reset email. Please try again.': 'पासवर्ड रिसेट इमेल पठाउन सकिएन। कृपया फेरि प्रयास गर्नुहोस्।',
      'OK': 'ठीक छ',
      'Close': 'बन्द गर्नुहोस्',
      'Cancel': 'रद्द गर्नुहोस्',
      'Sign Out?': 'साइन आउट गर्ने?',
      'Are you sure you want to sign out of your Wardly account?': 'के तपाईं आफ्नो Wardly खाताबाट साइन आउट गर्न निश्चित हुनुहुन्छ?',
      'Not available': 'उपलब्ध छैन',
      'Wardly Privacy Policy': 'Wardly गोपनीयता नीति',
      'Wardly is a civic management application designed to help citizens report local issues and help ward officers manage those reports.': 'Wardly स्थानीय समस्याहरू रिपोर्ट गर्न नागरिकहरूलाई र ती रिपोर्टहरू व्यवस्थापन गर्न वडा अधिकारीहरूलाई सहयोग गर्ने नागरिक व्यवस्थापन एप हो।',
      'Account information is used for authentication and account management. Information submitted through the application may be shared with authorized officers or administrators for civic service purposes.': 'खाता जानकारी प्रमाणीकरण र खाता व्यवस्थापनका लागि प्रयोग गरिन्छ। एपमार्फत पठाइएको जानकारी नागरिक सेवाका लागि अधिकृत अधिकारी वा प्रशासकहरूसँग साझा हुन सक्छ।',
      'Users should not share passwords with anyone. Account information should only be accessed by authorized users.': 'प्रयोगकर्ताहरूले आफ्नो पासवर्ड कसैसँग साझा गर्नु हुँदैन। खाता जानकारी अधिकृत प्रयोगकर्ताले मात्र पहुँच गर्नुपर्छ।',
      'For questions about your data, contact your Wardly administrator.': 'तपाईंको डेटासम्बन्धी प्रश्नका लागि Wardly प्रशासकलाई सम्पर्क गर्नुहोस्।',
      'Signed-in account': 'लगइन गरिएको खाता',
      'Authentication provider': 'प्रमाणीकरण सेवा',
      'Firebase Authentication': 'Firebase प्रमाणीकरण',
      'Account UID': 'खाता UID',
      'Email verified:': 'इमेल प्रमाणित:',
      'Yes': 'हो',
      'No': 'होइन',
      'WARDLY • OFFICER APPLICATION': 'WARDLY • वडा अधिकारी एप',
      'Version 1.0.0': 'संस्करण १.०.०',
    };

    return nepali[value] ?? general;
  }

  @override
  void initState() {
    super.initState();

    final settings = AppSettings.instance;

    notificationsEnabled = settings.notificationsEnabled;
    darkModeEnabled = settings.darkModeEnabled;
    soundEnabled = settings.soundEnabled;
    vibrationEnabled = settings.vibrationEnabled;

    selectedLanguage = settings.selectedLanguage == 'नेपाली'
        ? 'Nepali'
        : settings.selectedLanguage;

    selectedFontSize = settings.selectedFontSize;
  }

  Future<void> _changeBool(String key, bool value) async {
    await AppSettings.instance.setBool(key, value);

    if (!mounted) return;

    setState(() {
      switch (key) {
        case 'notificationsEnabled':
          notificationsEnabled = value;
          break;
        case 'darkModeEnabled':
          darkModeEnabled = value;
          break;
        case 'soundEnabled':
          soundEnabled = value;
          break;
        case 'vibrationEnabled':
          vibrationEnabled = value;
          break;
      }
    });

    _message(_t('Setting saved.'));
  }

  Future<void> _changeLanguage(String value) async {
    await AppSettings.instance.setLanguage(value);

    if (!mounted) return;

    setState(() {
      selectedLanguage = value;
    });

    _message(
      value == 'Nepali'
          ? 'नेपाली भाषा चयन गरियो।'
          : _t('English selected.'),
    );
  }

  Future<void> _changeFontSize(String value) async {
    await AppSettings.instance.setFontSize(value);

    if (!mounted) return;

    setState(() {
      selectedFontSize = value;
    });

    _message('$value ${_t('font size selected.')}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: green,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _t('Settings'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionTitle('APP PREFERENCES'),
          const SizedBox(height: 12),

          _switchTile(
            icon: Icons.notifications_active_outlined,
            title: 'Notifications',
            subtitle: 'Enable or disable notifications',
            value: notificationsEnabled,
            onChanged: (value) {
              _changeBool('notificationsEnabled', value);
            },
          ),

          _switchTile(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            subtitle: 'Change app appearance',
            value: darkModeEnabled,
            onChanged: (value) {
              _changeBool('darkModeEnabled', value);
            },
          ),

          _dropdownTile(
            icon: Icons.language_rounded,
            title: 'Language',
            subtitle: 'Choose your preferred language',
            value: selectedLanguage,
            options: ['English', 'Nepali'],
            onChanged: _changeLanguage,
          ),

          _dropdownTile(
            icon: Icons.text_fields_rounded,
            title: 'Font Size',
            subtitle: 'Adjust text size throughout the app',
            value: selectedFontSize,
            options: ['Small', 'Medium', 'Large'],
            onChanged: _changeFontSize,
          ),

          _switchTile(
            icon: Icons.volume_up_outlined,
            title: 'Sound',
            subtitle: 'Enable notification sounds',
            value: soundEnabled,
            onChanged: (value) {
              _changeBool('soundEnabled', value);
            },
          ),

          _switchTile(
            icon: Icons.vibration_rounded,
            title: 'Vibration',
            subtitle: 'Enable vibration alerts',
            value: vibrationEnabled,
            onChanged: (value) {
              _changeBool('vibrationEnabled', value);
            },
          ),

          const SizedBox(height: 25),

          _sectionTitle('PRIVACY & SECURITY'),
          const SizedBox(height: 12),

          _actionTile(
            icon: Icons.lock_outline_rounded,
            title: 'Change Password',
            subtitle: 'Update your account password',
            onTap: _changePassword,
          ),

          _actionTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            subtitle: 'Read how your information is handled',
            onTap: _showPrivacyPolicy,
          ),

          _actionTile(
            icon: Icons.security_outlined,
            title: 'Account Security',
            subtitle: 'View your account security information',
            onTap: _showSecurityInfo,
          ),

          const SizedBox(height: 25),

          _sectionTitle('ACCOUNT'),
          const SizedBox(height: 12),

          _actionTile(
            icon: Icons.logout_rounded,
            title: 'Sign Out',
            subtitle: 'Sign out of your officer account',
            iconColor: Colors.red,
            onTap: _confirmSignOut,
          ),

          const SizedBox(height: 25),

          Center(
            child: Text(
              _t('WARDLY • OFFICER APPLICATION'),
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
                letterSpacing: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Center(
            child: Text(
              _t('Version 1.0.0'),
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      _t(title),
      style: const TextStyle(
        color: Colors.grey,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1,
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return _settingCard(
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing: Switch(
        value: value,
        activeThumbColor: green,
        onChanged: onChanged,
      ),
    );
  }

  Widget _dropdownTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return _settingCard(
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        items: options.map((option) {
          return DropdownMenuItem<String>(
            value: option,
            child: Text(
              _t(option),
              style: const TextStyle(fontSize: 12),
            ),
          );
        }).toList(),
        onChanged: (newValue) {
          if (newValue != null) {
            onChanged(newValue);
          }
        },
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = green,
  }) {
    return _settingCard(
      icon: icon,
      title: title,
      subtitle: subtitle,
      iconColor: iconColor,
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 15,
        color: iconColor,
      ),
      onTap: onTap,
    );
  }

  Widget _settingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    Color iconColor = green,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 7,
        ),
        leading: Container(
          height: 43,
          width: 43,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          _t(title),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          _t(subtitle),
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
          ),
        ),
        trailing: trailing,
      ),
    );
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _changePassword() async {
    final email = FirebaseAuth.instance.currentUser?.email;

    if (email == null) {
      _message(_t('No email address found for this account.'));
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(_t('Password Reset Email Sent')),
          content: Text(
            '${_t('A password reset link has been sent to')} $email. '
                '${_t('Please check your inbox.')}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(_t('OK')),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      _message(
        _t('Unable to send password reset email. Please try again.'),
      );
    }
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_t('Wardly Privacy Policy')),
        content: SingleChildScrollView(
          child: Text(
            _t(
              'Wardly is a civic management application designed to help citizens report local issues and help ward officers manage those reports.',
            ) +
                '\n\n' +
                _t(
                  'Account information is used for authentication and account management. Information submitted through the application may be shared with authorized officers or administrators for civic service purposes.',
                ) +
                '\n\n' +
                _t(
                  'Users should not share passwords with anyone. Account information should only be accessed by authorized users.',
                ) +
                '\n\n' +
                _t(
                  'For questions about your data, contact your Wardly administrator.',
                ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(_t('Close')),
          ),
        ],
      ),
    );
  }

  void _showSecurityInfo() {
    final user = FirebaseAuth.instance.currentUser;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_t('Account Security')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_t('Signed-in account')),
            const SizedBox(height: 5),
            Text(user?.email ?? _t('Not available')),

            const SizedBox(height: 15),

            Text(_t('Authentication provider')),
            const SizedBox(height: 5),
            Text(_t('Firebase Authentication')),

            const SizedBox(height: 15),

            Text(_t('Account UID')),
            const SizedBox(height: 5),
            SelectableText(user?.uid ?? _t('Not available')),

            const SizedBox(height: 15),

            Text(
              '${_t('Email verified:')} '
                  '${user?.emailVerified == true ? _t('Yes') : _t('No')}',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(_t('Close')),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_t('Sign Out?')),
        content: Text(
          _t(
            'Are you sure you want to sign out of your Wardly account?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_t('Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(_t('Sign Out')),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      '/',
          (route) => false,
    );
  }
}
