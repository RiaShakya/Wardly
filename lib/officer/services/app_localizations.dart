
import 'package:flutter/material.dart';
import 'app_settings.dart';

class AppLocalizations {
  AppLocalizations._();

  static String text(BuildContext context, String english) {
    if (AppSettings.instance.selectedLanguage != 'Nepali') {
      return english;
    }

    return _nepali[english] ?? english;
  }

  static const Map<String, String> _nepali = {
    // Navigation
    'Home': 'गृहपृष्ठ',
    'Reports': 'रिपोर्टहरू',
    'Notices': 'सूचनाहरू',
    'Projects': 'परियोजनाहरू',
    'More': 'थप',

    // General
    'Save': 'सुरक्षित गर्नुहोस्',
    'Cancel': 'रद्द गर्नुहोस्',
    'Delete': 'मेटाउनुहोस्',
    'Edit': 'सम्पादन गर्नुहोस्',
    'Search': 'खोज्नुहोस्',
    'Settings': 'सेटिङहरू',
    'My Profile': 'मेरो प्रोफाइल',
    'Notifications': 'सूचनाहरू',
    'Help & Support': 'सहयोग र समर्थन',
    'About Wardly': 'वार्डलीको बारेमा',
    'Sign Out': 'साइन आउट',
    'English': 'अंग्रेजी',
    'Nepali': 'नेपाली',

    // Dashboard
    'Welcome to Wardly': 'वार्डलीमा स्वागत छ',
    'Ward Officer': 'वडा अधिकारी',

    // Reports
    'All Reports': 'सबै रिपोर्टहरू',
    'Pending': 'बाँकी',
    'In Progress': 'प्रगतिमा',
    'Resolved': 'समाधान भएको',

    // Notices and projects
    'Add Notice': 'सूचना थप्नुहोस्',
    'Add Project': 'परियोजना थप्नुहोस्',

    // Help and About
    'How can we help you?': 'हामी तपाईंलाई कसरी सहयोग गर्न सक्छौँ?',
    'FREQUENTLY ASKED QUESTIONS': 'बारम्बार सोधिने प्रश्नहरू',
    'SUPPORT SERVICES': 'सहयोग सेवाहरू',
    'KEY FEATURES': 'मुख्य सुविधाहरू',
    'OUR PURPOSE': 'हाम्रो उद्देश्य',
    'OUR MISSION': 'हाम्रो लक्ष्य',
    'WHO WE SERVE': 'हामी कसलाई सेवा गर्छौँ',
    'DEVELOPMENT TEAM': 'विकास टोली',
  };
}
