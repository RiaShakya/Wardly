
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  bool notificationsEnabled = true;
  bool darkModeEnabled = false;
  bool soundEnabled = true;
  bool vibrationEnabled = true;
  bool biometricEnabled = false;

  String selectedLanguage = 'English';
  String selectedFontSize = 'Medium';

  double get fontScale {
    switch (selectedFontSize) {
      case 'Small':
        return 0.85;
      case 'Large':
        return 1.20;
      default:
        return 1.0;
    }
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    notificationsEnabled =
        prefs.getBool('notificationsEnabled') ?? true;
    darkModeEnabled = prefs.getBool('darkModeEnabled') ?? false;
    soundEnabled = prefs.getBool('soundEnabled') ?? true;
    vibrationEnabled = prefs.getBool('vibrationEnabled') ?? true;
    biometricEnabled = prefs.getBool('biometricEnabled') ?? false;

    selectedLanguage =
        prefs.getString('selectedLanguage') ?? 'English';
    selectedFontSize =
        prefs.getString('selectedFontSize') ?? 'Medium';

    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    selectedLanguage = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedLanguage', value);
    notifyListeners();
  }

  Future<void> setFontSize(String value) async {
    selectedFontSize = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedFontSize', value);
    notifyListeners();
  }

  Future<void> setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);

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
      case 'biometricEnabled':
        biometricEnabled = value;
        break;
    }

    notifyListeners();
  }
}
