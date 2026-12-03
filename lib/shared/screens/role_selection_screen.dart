
import 'package:flutter/material.dart';

import 'package:wardly_app/citizen/onboarding/onboarding_screen.dart';
import 'package:wardly_app/officer/screens/login_screen.dart' as officer;
import 'package:wardly_app/admin/screens/admin_login_screen.dart';
import 'package:wardly_app/worker/screens/login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  static const Color primaryGreen = Color(0xFF07834B);
  static const Color darkGreen = Color(0xFF075B38);

  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 25),

              Center(
                child: Container(
                  height: 75,
                  width: 75,
                  decoration: BoxDecoration(
                    color: primaryGreen,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(
                    Icons.location_city_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              const Center(
                child: Text(
                  'Welcome to Wardly',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              const Center(
                child: Text(
                  'Select your role to continue',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                ),
              ),

              const SizedBox(height: 35),

              _roleCard(
                context: context,
                icon: Icons.people_alt_rounded,
                title: 'Citizen',
                subtitle: 'Report issues and stay updated',
                onTap: () {
                  _navigateTo(context, const OnboardingScreen());
                },
              ),

              _roleCard(
                context: context,
                icon: Icons.admin_panel_settings_rounded,
                title: 'Ward Officer',
                subtitle: 'Manage complaints and ward activities',
                onTap: () {
                  _navigateTo(context, const officer.LoginScreen());
                },
              ),

              _roleCard(
                context: context,
                icon: Icons.engineering_rounded,
                title: 'Field Worker',
                subtitle: 'View and complete assigned tasks',
                onTap: () {
                  _navigateTo(context, const WorkerLoginScreen());
                },
              ),

              _roleCard(
                context: context,
                icon: Icons.security_rounded,
                title: 'Admin',
                subtitle: 'Manage the Wardly platform',
                onTap: () {
                  _navigateTo(context, const AdminLoginScreen());
                },
              ),

              const SizedBox(height: 25),

              const Center(
                child: Text(
                  'WARDLY • SMART WARD MANAGEMENT',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    color: Colors.black45,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  height: 55,
                  width: 55,
                  decoration: BoxDecoration(
                    color: primaryGreen.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    icon,
                    color: primaryGreen,
                    size: 28,
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: darkGreen,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 17,
                  color: primaryGreen,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
