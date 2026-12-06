import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../shared/services/auth_services.dart';

import '../widgets/custom_bottom_nav.dart';

import 'my_reports_screen.dart';
import 'notices_screen.dart';
import 'project_tracker_screen.dart';
import 'report_screen.dart';
import 'ward_services_screen.dart';
import 'community_screen.dart';
import 'profile_screen.dart';
import 'more_screen.dart';
import 'notifications_screen.dart';

class CitizenHomeScreen extends StatefulWidget {
  const CitizenHomeScreen({super.key});

  @override
  State<CitizenHomeScreen> createState() =>
      _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends State<CitizenHomeScreen> {
  static const Color green = Color(0xFF07834B);
  static const Color darkGreen = Color(0xFF075B38);

  int selectedIndex = 0;

  void openScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => screen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildHome(),
      const MyReportsScreen(),
      const NoticesScreen(),
      const ProjectTrackerScreen(),
      const MoreScreen(),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: green,
                  borderRadius: BorderRadius.circular(15),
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
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      'CITIZEN PORTAL',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 9,
                        letterSpacing: 1.3,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: () {
                  openScreen(const CitizenNotificationsScreen());
                },
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: darkGreen,
                  size: 27,
                ),
              ),

              InkWell(
                onTap: () {
                  openScreen(const ProfileScreen());
                },
                borderRadius: BorderRadius.circular(30),
                child: const CircleAvatar(
                  backgroundColor: Color(0xFFE0F1E7),
                  child: Icon(
                    Icons.person_rounded,
                    color: green,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // Greeting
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
                  Text(
                    'Hello, $name! 👋',
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Stay connected with your ward and community.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 23),

          // Welcome card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [green, darkGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(23),
              boxShadow: [
                BoxShadow(
                  color: green.withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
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
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 9),
                      Text(
                        'Report local problems, follow development '
                            'projects and stay updated with your ward.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                const Icon(
                  Icons.record_voice_over_rounded,
                  color: Colors.white,
                  size: 48,
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // Quick actions heading
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    selectedIndex = 4;
                  });
                },
                child: const Text(
                  'View all',
                  style: TextStyle(
                    color: green,
                    fontWeight: FontWeight.bold,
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
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: [
              _buildFeatureCard(
                title: 'Report an Issue',
                subtitle: 'Submit local problems',
                icon: Icons.report_problem_outlined,
                color: Colors.orange,
                onTap: () {
                  openScreen(const ReportScreen());
                },
              ),

              _buildFeatureCard(
                title: 'My Reports',
                subtitle: 'Track your complaints',
                icon: Icons.assignment_outlined,
                color: Colors.blue,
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
                color: Colors.indigo,
                onTap: () {
                  setState(() {
                    selectedIndex = 2;
                  });
                },
              ),

              _buildFeatureCard(
                title: 'Projects',
                subtitle: 'Ward development updates',
                icon: Icons.track_changes_rounded,
                color: Colors.teal,
                onTap: () {
                  setState(() {
                    selectedIndex = 3;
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
                color: Colors.purple,
                onTap: () {
                  openScreen(const CommunityScreen());
                },
              ),
            ],
          ),

          const SizedBox(height: 25),

          // Footer
          Center(
            child: Text(
              'WARDLY • SMART WARD MANAGEMENT',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 10,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 45,
              width: 45,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}