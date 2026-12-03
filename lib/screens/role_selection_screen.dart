
import 'package:flutter/material.dart';

import 'package:wardly_app/citizen/onboarding/onboarding_screen.dart';
import 'package:wardly_app/officer/screens/login_screen.dart' as officer;
import 'package:wardly_app/admin/screens/admin_login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16834A);
    const darkGreen = Color(0xFF075B35);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F5),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  const SizedBox(height: 30),

                  Container(
                    height: 95,
                    width: 95,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [green, darkGreen],
                      ),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Icon(
                      Icons.location_city_rounded,
                      size: 55,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Welcome to Wardly',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF183B2A),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Choose your account type to continue',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 35),

                  // Citizen
                  _RoleCard(
                    title: 'Citizen',
                    subtitle: 'Report issues and track their progress',
                    icon: Icons.people_alt_rounded,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const OnboardingScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  // Officer
                  _RoleCard(
                    title: 'Officer',
                    subtitle: 'Access your ward management portal',
                    icon: Icons.badge_rounded,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const officer.LoginScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  // Field Worker
                  _RoleCard(
                    title: 'Field Worker',
                    subtitle: 'Coming soon',
                    icon: Icons.engineering_rounded,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Field Worker login is not available yet. Coming soon!',
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  // Admin
                  _RoleCard(
                    title: 'Admin',
                    subtitle: 'Manage and monitor the system',
                    icon: Icons.admin_panel_settings_rounded,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminLoginScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 35),

                  const Text(
                    'Wardly • Smart Ward Management',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFE1EBE4),
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 58,
                width: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F4EB),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF16834A),
                  size: 32,
                ),
              ),

              const SizedBox(width: 17),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
                color: Color(0xFF16834A),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
