
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';


import '../../shared/services/auth_services.dart';
import '../../shared/theme.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/feature_card.dart';

import 'report_screen.dart';
import 'my_reports_screen.dart';
import 'notices_screen.dart';
import 'ward_services_screen.dart';
import 'community_screen.dart';
import 'project_tracker_screen.dart';
import 'profile_screen.dart';

class CitizenHomeScreen extends StatefulWidget {
  const CitizenHomeScreen({super.key});

  @override
  State<CitizenHomeScreen> createState() =>
      _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends State<CitizenHomeScreen> {
  int selectedIndex = 0;

  void changeTab(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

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
      const NoticesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'WARDLY',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => changeTab(2),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => changeTab(3),
          ),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: selectedIndex,
        onTap: changeTab,
      ),
    );
  }

  Widget buildHome() {
    final user = FirebaseAuth.instance.currentUser;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
                  'Hello, $name!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Welcome to Ward No. 8, Mahalaxmi Municipality.',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 20),

        // Welcome banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [
                kPrimary,
                Color(0xFF2A9BBF),
              ],
            ),
          ),
          child: const Row(
            children: [
              Expanded(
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
                    SizedBox(height: 8),
                    Text(
                      'Report problems and stay connected with your ward.',
                      style: TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.record_voice_over,
                color: Colors.white,
                size: 48,
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        const Text(
          'Our Services',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 14),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.12,
          children: [
            FeatureCard(
              title: 'Report & Resolve',
              subtitle: 'Report local problems',
              icon: Icons.report_problem_outlined,
              iconColor: Colors.orange,
              onTap: () => openScreen(const ReportScreen()),
            ),
            FeatureCard(
              title: 'My Reports',
              subtitle: 'Track submitted reports',
              icon: Icons.assignment_outlined,
              iconColor: Colors.blue,
              onTap: () => changeTab(1),
            ),
            FeatureCard(
              title: 'Ward Notices',
              subtitle: 'Latest announcements',
              icon: Icons.campaign_outlined,
              iconColor: Colors.indigo,
              onTap: () => changeTab(2),
            ),
            FeatureCard(
              title: 'Ward Services',
              subtitle: 'Municipal services',
              icon: Icons.account_balance_outlined,
              iconColor: Colors.green,
              onTap: () => openScreen(
                const WardServicesScreen(),
              ),
            ),
            FeatureCard(
              title: 'Community',
              subtitle: 'Connect with your ward',
              icon: Icons.groups_outlined,
              iconColor: Colors.purple,
              onTap: () => openScreen(
                const CommunityScreen(),
              ),
            ),
            FeatureCard(
              title: 'Project Tracker',
              subtitle: 'View development projects',
              icon: Icons.track_changes,
              iconColor: Colors.teal,
              onTap: () => openScreen(
                const ProjectTrackerScreen(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
