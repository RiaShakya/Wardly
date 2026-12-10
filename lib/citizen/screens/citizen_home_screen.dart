
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../shared/services/auth_services.dart';

import '../widgets/custom_bottom_nav.dart';

import 'my_reports_screen.dart';
import 'notices_screen.dart';
import 'report_screen.dart';
import 'ward_services_screen.dart';
import 'community_screen.dart';
import 'profile_screen.dart';
import 'more_screen.dart';
import 'notifications_screen.dart';

class CitizenHomeScreen extends StatefulWidget {
  const CitizenHomeScreen({super.key});

  @override
  State<CitizenHomeScreen> createState() => _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends State<CitizenHomeScreen> {
  static const Color green = Color(0xFF087F5B);
  static const Color darkGreen = Color(0xFF064E3B);
  static const Color background = Color(0xFFF7FAF8);
  static const Color textPrimary = Color(0xFF202B26);
  static const Color textSecondary = Color(0xFF718078);
  static const Color borderColor = Color(0xFFE5ECE8);

  int selectedIndex = 0;

  void openScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildHome(),
      const MyReportsScreen(),
      NoticesScreen(
        onBackPressed: () {
          setState(() {
            selectedIndex = 0;
          });
        },
      ),
      const MoreScreen(),
    ];

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }

  Widget buildHome() {
    final user = FirebaseAuth.instance.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: green,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.location_city_rounded,
                  color: Colors.white,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WARDLY',
                      style: TextStyle(
                        color: darkGreen,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.3,
                      ),
                    ),
                    Text(
                      'CITIZEN PORTAL',
                      style: TextStyle(
                        color: textSecondary,
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              _headerButton(
                icon: Icons.notifications_none_rounded,
                onTap: () {
                  openScreen(const CitizenNotificationsScreen());
                },
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  openScreen(const CitizenProfileScreen());
                },
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: green.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const CircleAvatar(
                    radius: 20,
                    backgroundColor: Color(0xFFE0F1E7),
                    child: Icon(
                      Icons.person_rounded,
                      color: green,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          // GREETING
          StreamBuilder(
            stream: user == null
                ? null
                : AuthService().userStream(user.uid),
            builder: (context, snapshot) {
              final name = snapshot.data?.name ??
                  user?.displayName ??
                  'Citizen';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome back,',
                    style: TextStyle(
                      fontSize: 14,
                      color: textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '$name 👋',
                    style: const TextStyle(
                      fontSize: 25,
                      color: textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Stay connected with your ward and community.',
                    style: TextStyle(
                      fontSize: 13,
                      color: textSecondary,
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 25),

          // WELCOME CARD
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [green, darkGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: green.withValues(alpha: 0.16),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Ward, Your Voice!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 9),
                      Text(
                        'Report local problems and stay updated with your ward and community.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(
                  Icons.record_voice_over_rounded,
                  color: Colors.white,
                  size: 45,
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // QUICK ACTIONS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 19,
                  color: textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    selectedIndex = 3;
                  });
                },
                child: const Text(
                  'View all',
                  style: TextStyle(
                    color: green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 13,
            mainAxisSpacing: 13,
            childAspectRatio: 1.12,
            children: [
              _buildFeatureCard(
                title: 'Report an Issue',
                subtitle: 'Submit local problems',
                icon: Icons.report_problem_outlined,
                color: const Color(0xFFE58A32),
                onTap: () {
                  openScreen(const ReportScreen());
                },
              ),
              _buildFeatureCard(
                title: 'My Reports',
                subtitle: 'Track your reports',
                icon: Icons.assignment_outlined,
                color: const Color(0xFF3984C6),
                onTap: () {
                  setState(() {
                    selectedIndex = 1;
                  });
                },
              ),
              _buildFeatureCard(
                title: 'Ward Notices',
                subtitle: 'Latest announcements',
                icon: Icons.campaign_outlined,
                color: const Color(0xFF6875C5),
                onTap: () {
                  setState(() {
                    selectedIndex = 2;
                  });
                },
              ),
              _buildFeatureCard(
                title: 'Ward Services',
                subtitle: 'Municipal services',
                icon: Icons.account_balance_outlined,
                color: green,
                onTap: () {
                  openScreen(const WardServicesScreen());
                },
              ),
              _buildFeatureCard(
                title: 'Community',
                subtitle: 'Explore your community',
                icon: Icons.groups_outlined,
                color: const Color(0xFF9565B5),
                onTap: () {
                  openScreen(const CommunityScreen());
                },
              ),
            ],
          ),

          const SizedBox(height: 28),

          // FOOTER
          Center(
            child: Column(
              children: [
                Container(
                  height: 1,
                  width: 55,
                  color: borderColor,
                ),
                const SizedBox(height: 14),
                const Text(
                  'WARDLY • SMART WARD MANAGEMENT',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 10,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // HEADER BUTTON
  Widget _headerButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Icon(
          icon,
          color: darkGreen,
          size: 23,
        ),
      ),
    );
  }

  // QUICK ACTION CARD
  Widget _buildFeatureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 23,
                ),
              ),
              const SizedBox(height: 13),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  color: textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
