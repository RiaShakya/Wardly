
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_users_screen.dart';
import 'admin_projects_screen.dart';
import 'admin_categories_screen.dart';
import 'admin_municipalities_screen.dart';
import 'admin_reports_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  static const Color green = Color(0xFF087F5B);
  static const Color darkGreen = Color(0xFF064E3B);
  static const Color background = Color(0xFFF5F8F7);

  final List<Widget> _pages = const [
    _HomePage(),
    AdminUsersScreen(),
    AdminReportsScreen(),
    _MorePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 15,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: NavigationBar(
            height: 68,
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xFFE1F3EB),
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people_alt_rounded),
                label: 'Users',
              ),
              NavigationDestination(
                icon: Icon(Icons.assignment_outlined),
                selectedIcon: Icon(Icons.assignment_rounded),
                label: 'Reports',
              ),
              NavigationDestination(
                icon: Icon(Icons.grid_view_rounded),
                selectedIcon: Icon(Icons.grid_view_rounded),
                label: 'More',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================= HOME PAGE =================

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AdminDashboardScreenState.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dashboard Overview',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF18352B),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Here is what is happening today.',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 18),

                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 1.4,
                      children: [
                        // TOTAL CITIZENS
                        StreamBuilder<
                            QuerySnapshot<Map<String, dynamic>>>(
                          stream: FirebaseFirestore.instance
                              .collection('users')
                              .where('role', isEqualTo: 'citizen')
                              .snapshots(),
                          builder: (context, snapshot) {
                            String citizenCount = '...';

                            if (snapshot.hasError) {
                              citizenCount = '!';
                            } else if (snapshot.hasData) {
                              citizenCount =
                                  snapshot.data!.docs.length.toString();
                            }

                            return _StatCard(
                              title: 'Total Citizens',
                              value: citizenCount,
                              icon: Icons.people_alt_rounded,
                              color: const Color(0xFF3478F6),
                              lightColor: const Color(0xFFEAF1FF),
                            );
                          },
                        ),

                        // TOTAL OFFICERS
                        StreamBuilder<
                            QuerySnapshot<Map<String, dynamic>>>(
                          stream: FirebaseFirestore.instance
                              .collection('officers')
                              .snapshots(),
                          builder: (context, snapshot) {
                            String officerCount = '...';

                            if (snapshot.hasError) {
                              officerCount = '!';
                            } else if (snapshot.hasData) {
                              officerCount =
                                  snapshot.data!.docs.length.toString();
                            }

                            return _StatCard(
                              title: 'Total Officers',
                              value: officerCount,
                              icon: Icons.badge_rounded,
                              color: const Color(0xFF159B70),
                              lightColor: const Color(0xFFE2F6EF),
                            );
                          },
                        ),

                        // TOTAL REPORTS
                        const _StatCard(
                          title: 'Total Reports',
                          value: '—',
                          icon: Icons.assignment_rounded,
                          color: Color(0xFF9B59B6),
                          lightColor: Color(0xFFF3EAFE),
                        ),

                        // PENDING REPORTS
                        const _StatCard(
                          title: 'Pending',
                          value: '—',
                          icon: Icons.pending_actions_rounded,
                          color: Color(0xFFE89A24),
                          lightColor: Color(0xFFFFF4DF),
                        ),

                        // RESOLVED REPORTS
                        const _StatCard(
                          title: 'Resolved',
                          value: '—',
                          icon: Icons.task_alt_rounded,
                          color: Color(0xFF159B70),
                          lightColor: Color(0xFFE2F6EF),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Recent Activity',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF18352B),
                      ),
                    ),
                    const SizedBox(height: 14),

                    _ActivityItem(
                      icon: Icons.person_add_alt_1_rounded,
                      title: 'New user registered',
                      subtitle: 'A new citizen joined Wardly',
                      color: Colors.blue,
                    ),

                    _ActivityItem(
                      icon: Icons.report_problem_rounded,
                      title: 'New report submitted',
                      subtitle: 'A complaint is waiting for review',
                      color: Colors.orange,
                    ),

                    _ActivityItem(
                      icon: Icons.check_circle_rounded,
                      title: 'Report resolved',
                      subtitle: 'A complaint was marked resolved',
                      color: Colors.green,
                    ),

                    const SizedBox(height: 24),

                    Center(
                      child: Text(
                        'WARDLY • ADMIN PANEL',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 2,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================= HEADER =================

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF087F5B),
            Color(0xFF064E3B),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.admin_panel_settings_rounded,
                color: Colors.white,
                size: 30,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WARDLY',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 19,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      'Administration Panel',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                  size: 27,
                ),
              ),
              const CircleAvatar(
                radius: 19,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person_rounded,
                  color: Color(0xFF064E3B),
                ),
              ),
            ],
          ),

          const SizedBox(height: 27),

          const Text(
            'Hello, Admin 👋',
            style: TextStyle(
              fontSize: 27,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Welcome back! Manage your ward from here.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.13),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white24),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.circle,
                  color: Color(0xFF75E6B1),
                  size: 10,
                ),
                SizedBox(width: 10),
                Text(
                  'System Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                Text(
                  'ONLINE',
                  style: TextStyle(
                    color: Color(0xFF9FF0C7),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================= STATISTICS CARD =================

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color lightColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.lightColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: lightColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF18352B),
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ================= ACTIVITY ITEM =================

class _ActivityItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _ActivityItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.12),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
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
          Text(
            'Recent',
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

// ================= USERS PAGE =================

class _UsersPage extends StatelessWidget {
  const _UsersPage();

  @override
  Widget build(BuildContext context) {
    return const _SimplePage(
      title: 'User Management',
      subtitle: 'Manage Wardly accounts',
      icon: Icons.people_alt_rounded,
      description:
      'View citizens, officers and workers. User management tools will be added here.',
    );
  }
}

// ================= REPORTS PAGE =================

class _ReportsPage extends StatelessWidget {
  const _ReportsPage();

  @override
  Widget build(BuildContext context) {
    return const _SimplePage(
      title: 'Report Management',
      subtitle: 'Monitor citizen complaints',
      icon: Icons.assignment_rounded,
      description:
      'Review reports, monitor complaint status and manage assignments here.',
    );
  }
}

// ================= MORE PAGE =================

class _MorePage extends StatelessWidget {
  const _MorePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AdminDashboardScreenState.background,
      appBar: AppBar(
        title: const Text(
          'More',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Other Management',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          _MoreTile(
            icon: Icons.category_rounded,
            title: 'Manage Categories',
            subtitle: 'Add, edit and organize categories',
            color: Colors.purple,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminCategoriesScreen(),
                ),
              );
            },
          ),

          _MoreTile(
            icon: Icons.location_city_rounded,
            title: 'Manage Municipalities',
            subtitle: 'Add municipalities and manage ward numbers',
            color: Colors.green,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                  const AdminMunicipalitiesScreen(),
                ),
              );
            },
          ),

          _MoreTile(
            icon: Icons.location_city_rounded,
            title: 'Manage Projects',
            subtitle: 'Monitor development projects',
            color: Colors.teal,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminProjectsScreen(),
                ),
              );
            },
          ),

          _MoreTile(
            icon: Icons.settings_rounded,
            title: 'Settings',
            subtitle: 'Manage application settings',
            color: Colors.blue,
            onTap: () {},
          ),

          _MoreTile(
            icon: Icons.help_outline_rounded,
            title: 'Help & Support',
            subtitle: 'Get assistance',
            color: Colors.orange,
            onTap: () {},
          ),

          _MoreTile(
            icon: Icons.logout_rounded,
            title: 'Logout',
            subtitle: 'Sign out of your account',
            color: Colors.red,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

// ================= MORE TILE =================

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 15,
        ),
        onTap: onTap,
      ),
    );
  }
}

// ================= PLACEHOLDER PAGES =================

class _SimplePage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String description;

  const _SimplePage({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AdminDashboardScreenState.background,
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: const Color(0xFFE1F3EB),
                child: Icon(
                  icon,
                  size: 42,
                  color: _AdminDashboardScreenState.green,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
