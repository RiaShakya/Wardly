
import 'package:flutter/material.dart';
import '../services/app_settings.dart';
import 'login_screen.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String selectedLanguage =
      AppSettings.instance.selectedLanguage;

  final Color green = const Color(0xFF07834B);

  bool get isNepali => selectedLanguage == 'Nepali';

  Future<void> selectLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });

    await AppSettings.instance.setLanguage(language);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(),

              Icon(
                Icons.location_on,
                size: 65,
                color: green,
              ),

              const SizedBox(height: 12),

              Text(
                'WARDLY',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                  color: green,
                ),
              ),

              const SizedBox(height: 45),

              Text(
                isNepali
                    ? 'आफ्नो भाषा छान्नुहोस्'
                    : 'Choose Your Language',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172B24),
                ),
              ),

              const SizedBox(height: 10),

              Text(
                isNepali
                    ? 'अगाडि बढ्न आफ्नो मनपर्ने भाषा छान्नुहोस्'
                    : 'Select your preferred language to continue',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF75837C),
                ),
              ),

              const SizedBox(height: 35),

              languageOption(
                language: 'English',
                subtitle: 'Continue in English',
                flag: '🇬🇧',
                value: 'English',
              ),

              const SizedBox(height: 16),

              languageOption(
                language: 'नेपाली',
                subtitle: 'नेपाली भाषामा अगाडि बढ्नुहोस्',
                flag: '🇳🇵',
                value: 'Nepali',
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                        const LoginScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isNepali ? 'अगाडि बढ्नुहोस्' : 'Continue',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }

  Widget languageOption({
    required String language,
    required String subtitle,
    required String flag,
    required String value,
  }) {
    final bool isSelected = selectedLanguage == value;

    return GestureDetector(
      onTap: () {
        selectLanguage(value);
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFE8F6EE)
              : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected
                ? green
                : const Color(0xFFE5EAE7),
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(
              flag,
              style: const TextStyle(fontSize: 30),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    language,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSelected ? green : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
