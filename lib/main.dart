
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'citizen/onboarding/onboarding_screen.dart';
import 'firebase_options.dart';
import 'app_gate.dart';
import 'shared/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();

  // TEMPORARY: Reset onboarding so it appears again.
  await prefs.remove('wardly_onboarding_completed');

  final completed =
      prefs.getBool('wardly_onboarding_completed') ?? false;

  runApp(WardlyApp(showOnboarding: !completed));
}

class WardlyApp extends StatelessWidget {
  final bool showOnboarding;

  const WardlyApp({
    super.key,
    required this.showOnboarding,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WARDLY',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: showOnboarding
          ? const OnboardingScreen()
          : const AppGate(),
    );
  }
}
