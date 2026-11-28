
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'citizen/screens/citizen_home_screen.dart';
import 'citizen/auth/login_screen.dart';
import 'officer/screens/dashboard_screen.dart';

class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const LoadingScreen();
        }

        final user = authSnapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        // First check whether the account is an approved officer.
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('officers')
              .doc(user.uid)
              .snapshots(),
          builder: (context, officerSnapshot) {
            if (officerSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const LoadingScreen();
            }

            if (officerSnapshot.hasError) {
              return const Scaffold(
                body: Center(
                  child: Text('Unable to load officer profile.'),
                ),
              );
            }

            final officerData = officerSnapshot.data?.data();

            if (officerData != null &&
                officerData['approved'] == true) {
              return const DashboardScreen();
            }

            // If not an approved officer, check the citizen profile.
            return StreamBuilder<
                DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .snapshots(),
              builder: (context, profileSnapshot) {
                if (profileSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const LoadingScreen();
                }

                if (profileSnapshot.hasError) {
                  return const Scaffold(
                    body: Center(
                      child: Text('Unable to load user profile.'),
                    ),
                  );
                }

                final profile = profileSnapshot.data?.data();
                final role = profile?['role']
                    ?.toString()
                    .toLowerCase();

                if (profile != null && role == 'citizen') {
                  return const CitizenHomeScreen();
                }

                return const Scaffold(
                  body: Center(
                    child: Text(
                      'Your account profile is not configured. '
                          'Please contact the administrator.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
