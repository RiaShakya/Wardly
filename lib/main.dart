
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:wardly_app/officer/screens/login_screen.dart';
import 'package:wardly_app/screens/role_selection_screen.dart';
import 'firebase_options.dart';
import 'officer/services/app_settings.dart';
import 'officer/services/notification_service.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await AppSettings.instance.loadSettings();

  // Initialize notification service.
  await NotificationService.instance.initialize();

  runApp(const WardlyApp());
}

class WardlyApp extends StatelessWidget {
  const WardlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final settings = AppSettings.instance;

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Wardly',

          theme: ThemeData(
            primarySwatch: Colors.green,
            brightness: Brightness.light,
            scaffoldBackgroundColor: Colors.white,
          ),

          darkTheme: ThemeData(
            primarySwatch: Colors.green,
            brightness: Brightness.dark,
          ),

          themeMode: settings.darkModeEnabled
              ? ThemeMode.dark
              : ThemeMode.light,

          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(settings.fontScale),
              ),
              child: child!,
            );
          },

          home: const RoleSelectionScreen(),
        );
      },
    );
  }
}
