
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'admin_users_screen.dart';
import 'admin_projects_screen.dart';
import 'admin_categories_screen.dart';
import 'admin_municipalities_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_settings_screen.dart';
import 'admin_help_support_screen.dart';
import '../../shared/services/auth_services.dart';
import 'admin_workers_screen.dart';
import 'admin_notices_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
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

// ======================================================
// HOME PAGE
// ======================================================

class _HomePage extends StatefulWidget {
  const _HomePage();

  @override
  State<_HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<_HomePage> {
  static const Color green = Color(0xFF087F5B);
  static const Color darkGreen = Color(0xFF064E3B);

  String selectedMunicipalityId = 'all';
  String selectedWard = 'all';

  final FirebaseFirestore db = FirebaseFirestore.instance;

  // ================= AREA FILTER HELPER =================

  bool matchesArea(
      Map<String, dynamic> data, {
        required String municipalityId,
        required String municipalityName,
        required String ward,
      }) {
    if (municipalityId != 'all') {
      final recordMunicipalityId =
          data['municipalityId']?.toString() ?? '';

      final recordMunicipality =
          data['municipality']?.toString() ?? '';

      final matchesMunicipality =
          recordMunicipalityId == municipalityId ||
              recordMunicipality == municipalityName;

      if (!matchesMunicipality) return false;
    }

    if (ward != 'all') {
      final recordWard = data['wardNumber']?.toString() ?? '';

      if (recordWard != ward) return false;
    }

    return true;
  }

  // ================= MAIN DASHBOARD =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F7),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Header(),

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

                    // ================= MUNICIPALITY FILTER =================

                    _buildDashboardData(),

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

                    const _ActivityItem(
                      icon: Icons.person_add_alt_1_rounded,
                      title: 'New user registered',
                      subtitle: 'A new citizen joined Wardly',
                      color: Colors.blue,
                    ),

                    const _ActivityItem(
                      icon: Icons.report_problem_rounded,
                      title: 'New report submitted',
                      subtitle: 'A complaint is waiting for review',
                      color: Colors.orange,
                    ),

                    const _ActivityItem(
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

  // ================= FILTERS AND STATISTICS =================

  Widget _buildDashboardData() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collection('municipalities').orderBy('name').snapshots(),
      builder: (context, municipalitySnapshot) {
        if (municipalitySnapshot.hasError) {
          return Text(
            'Could not load municipalities: ${municipalitySnapshot.error}',
          );
        }

        if (!municipalitySnapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: green),
          );
        }

        final municipalities = municipalitySnapshot.data!.docs;

        final selectedMunicipality = municipalities
            .where((doc) => doc.id == selectedMunicipalityId)
            .firstOrNull;

        final municipalityName =
            selectedMunicipality?.data()['name']?.toString() ?? '';

        final rawWards = selectedMunicipality?.data()['wards'];

        final wards = rawWards is List
            ? rawWards.map((ward) => ward.toString()).toList()
            : <String>[];

        final safeWard = wards.contains(selectedWard)
            ? selectedWard
            : 'all';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // FILTER HEADING
            Row(
              children: [
                const Icon(
                  Icons.filter_list_rounded,
                  color: darkGreen,
                  size: 21,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Filter Dashboard',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      selectedMunicipalityId = 'all';
                      selectedWard = 'all';
                    });
                  },
                  icon: const Icon(Icons.refresh, size: 17),
                  label: const Text('Reset'),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // MUNICIPALITY DROPDOWN
            DropdownButtonFormField<String>(
              initialValue: municipalities.any(
                    (doc) => doc.id == selectedMunicipalityId,
              )
                  ? selectedMunicipalityId
                  : 'all',
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Select Municipality',
                prefixIcon: const Icon(
                  Icons.location_city_rounded,
                  color: green,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              items: [
                const DropdownMenuItem(
                  value: 'all',
                  child: Text('All Municipalities'),
                ),
                ...municipalities.map((doc) {
                  final name =
                      doc.data()['name']?.toString() ?? 'Unnamed';

                  return DropdownMenuItem(
                    value: doc.id,
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }),
              ],
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  selectedMunicipalityId = value;
                  selectedWard = 'all';
                });
              },
            ),

            const SizedBox(height: 12),

            // WARD DROPDOWN
            DropdownButtonFormField<String>(
              initialValue: safeWard,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Select Ward',
                prefixIcon: const Icon(
                  Icons.home_work_outlined,
                  color: green,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              items: [
                const DropdownMenuItem(
                  value: 'all',
                  child: Text('All Wards'),
                ),
                ...wards.map((ward) {
                  return DropdownMenuItem(
                    value: ward,
                    child: Text('Ward $ward'),
                  );
                }),
              ],
              onChanged: selectedMunicipalityId == 'all'
                  ? null
                  : (value) {
                if (value == null) return;

                setState(() {
                  selectedWard = value;
                });
              },
            ),

            if (selectedMunicipalityId == 'all')
              Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Text(
                  'Select a municipality to filter by ward.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // LIVE STATISTICS
            _buildStatistics(
              municipalityId: selectedMunicipalityId,
              municipalityName: municipalityName,
              ward: safeWard,
            ),
          ],
        );
      },
    );
  }

  // ================= LIVE STATISTICS =================

  Widget _buildStatistics({
    required String municipalityId,
    required String municipalityName,
    required String ward,
  }) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collection('users').snapshots(),
      builder: (context, usersSnapshot) {
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: db.collection('officers').snapshots(),
          builder: (context, officersSnapshot) {
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: db.collection('reports').snapshots(),
              builder: (context, reportsSnapshot) {
                if (usersSnapshot.hasError ||
                    officersSnapshot.hasError ||
                    reportsSnapshot.hasError) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Unable to load dashboard statistics. Check your Firestore permissions.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                if (!usersSnapshot.hasData ||
                    !officersSnapshot.hasData ||
                    !reportsSnapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: green),
                  );
                }

                // CITIZENS
                final citizens = usersSnapshot.data!.docs.where((doc) {
                  final data = doc.data();

                  return data['role'] == 'citizen' &&
                      matchesArea(
                        data,
                        municipalityId: municipalityId,
                        municipalityName: municipalityName,
                        ward: ward,
                      );
                }).length;

                // OFFICERS
                final officers = officersSnapshot.data!.docs.where((doc) {
                  final data = doc.data();

                  return matchesArea(
                    data,
                    municipalityId: municipalityId,
                    municipalityName: municipalityName,
                    ward: ward,
                  );
                }).length;

                // REPORTS
                final filteredReports =
                reportsSnapshot.data!.docs.where((doc) {
                  return matchesArea(
                    doc.data(),
                    municipalityId: municipalityId,
                    municipalityName: municipalityName,
                    ward: ward,
                  );
                }).toList();

                final totalReports = filteredReports.length;

                final pendingReports = filteredReports.where((doc) {
                  return doc.data()['status'] == 'Pending';
                }).length;

                final resolvedReports = filteredReports.where((doc) {
                  return doc.data()['status'] == 'Resolved';
                }).length;

                return Column(
                  children: [
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 1.4,
                      children: [
                        _StatCard(
                          title: 'Total Citizens',
                          value: citizens.toString(),
                          icon: Icons.people_alt_rounded,
                          color: const Color(0xFF3478F6),
                          lightColor: const Color(0xFFEAF1FF),
                        ),
                        _StatCard(
                          title: 'Total Officers',
                          value: officers.toString(),
                          icon: Icons.badge_rounded,
                          color: const Color(0xFF159B70),
                          lightColor: const Color(0xFFE2F6EF),
                        ),
                        _StatCard(
                          title: 'Total Reports',
                          value: totalReports.toString(),
                          icon: Icons.assignment_rounded,
                          color: const Color(0xFF9B59B6),
                          lightColor: const Color(0xFFF3EAFE),
                        ),
                        _StatCard(
                          title: 'Pending',
                          value: pendingReports.toString(),
                          icon: Icons.pending_actions_rounded,
                          color: const Color(0xFFE89A24),
                          lightColor: const Color(0xFFFFF4DF),
                        ),
                        _StatCard(
                          title: 'Resolved',
                          value: resolvedReports.toString(),
                          icon: Icons.task_alt_rounded,
                          color: const Color(0xFF159B70),
                          lightColor: const Color(0xFFE2F6EF),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Text(
                      municipalityId == 'all'
                          ? 'Showing system-wide statistics'
                          : ward == 'all'
                          ? 'Showing $municipalityName statistics'
                          : 'Showing $municipalityName • Ward $ward',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}

// ======================================================
// HEADER
// ======================================================


class _Header extends StatelessWidget {
  const _Header();

  static const Color darkGreen = Color(0xFF0B211B);
  static const Color cardGreen = Color(0xFF153B2E);
  static const Color emerald = Color(0xFF34D399);
  static const Color softGreen = Color(0xFFA7F3D0);

  String getCurrentDate() {
    final now = DateTime.now();

    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${weekdays[now.weekday - 1]}, '
        '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  Widget _buildOverviewItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 15,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.055),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.09),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 37,
              width: 37,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.13),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 20,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFFAAC6B8),
                fontSize: 10,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0B211B),
            Color(0xFF103A2B),
            Color(0xFF075B43),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Stack(
        children: [
          // DECORATIVE BACKGROUND CIRCLES
          Positioned(
            top: -65,
            right: -45,
            child: Container(
              height: 190,
              width: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.045),
                  width: 25,
                ),
              ),
            ),
          ),

          Positioned(
            top: 95,
            right: 65,
            child: Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: emerald.withOpacity(0.045),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ================= BRAND HEADER =================

                Row(
                  children: [
                    Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF2B8A68),
                            Color(0xFF14543C),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.16),
                        ),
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
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'MUNICIPAL MANAGEMENT PLATFORM',
                            style: TextStyle(
                              color: Color(0xFFA7C9B8),
                              fontSize: 8,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: emerald.withOpacity(0.13),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: emerald.withOpacity(0.25),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.shield_rounded,
                            color: softGreen,
                            size: 13,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'ADMIN',
                            style: TextStyle(
                              color: softGreen,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.09),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // ================= WELCOME SECTION =================

                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.wb_sunny_rounded,
                                color: Color(0xFFFCD38D),
                                size: 15,
                              ),
                              const SizedBox(width: 7),
                              Text(
                                getCurrentDate().toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFF9FE4C2),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 13),

                          const Text(
                            'Good to see you,',
                            style: TextStyle(
                              color: Color(0xFFC4DCCF),
                              fontSize: 15,
                            ),
                          ),

                          const SizedBox(height: 3),

                          const Text(
                            'Admin 👋',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.7,
                            ),
                          ),

                          const SizedBox(height: 9),

                          const Text(
                            'Your municipal platform, all in one place.',
                            style: TextStyle(
                              color: Color(0xFFB7D1C2),
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    Container(
                      height: 76,
                      width: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFB7F7D7),
                            Color(0xFF58C99A),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.45),
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 15,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: Color(0xFF10432F),
                        size: 43,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // ================= PLATFORM OVERVIEW =================

                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: cardGreen,
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.10),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.13),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Platform Overview',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: emerald.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.circle,
                                  color: emerald,
                                  size: 7,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'SYSTEM ONLINE',
                                  style: TextStyle(
                                    color: softGreen,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          _buildOverviewItem(
                            icon: Icons.people_alt_rounded,
                            title: 'Users',
                            subtitle: 'User management',
                            iconColor: const Color(0xFF7DD3FC),
                          ),

                          const SizedBox(width: 9),

                          _buildOverviewItem(
                            icon: Icons.assignment_rounded,
                            title: 'Reports',
                            subtitle: 'Issue monitoring',
                            iconColor: const Color(0xFFC4B5FD),
                          ),

                          const SizedBox(width: 9),

                          _buildOverviewItem(
                            icon: Icons.location_city_rounded,
                            title: 'Wards',
                            subtitle: 'Area management',
                            iconColor: const Color(0xFF6EE7B7),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ================= ADMIN FOOTER =================

                Row(
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      color: Color(0xFF8DDDB5),
                      size: 16,
                    ),

                    const SizedBox(width: 8),

                    const Expanded(
                      child: Text(
                        'Administrator access',
                        style: TextStyle(
                          color: Color(0xFFB7D1C2),
                          fontSize: 11,
                        ),
                      ),
                    ),

                    Text(
                      'WARDLY  •  ADMIN',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.45),
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// ======================================================
// STATISTICS CARD
// ======================================================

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

// ======================================================
// ACTIVITY ITEM
// ======================================================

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


// ======================================================
// MORE PAGE
// ======================================================

class _MorePage extends StatelessWidget {
  const _MorePage();

  static const Color darkGreen = Color(0xFF102E25);
  static const Color green = Color(0xFF087F5B);
  static const Color pageColor = Color(0xFFF3F7F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,
      body: CustomScrollView(
        slivers: [
          // ================= HEADER =================

          SliverAppBar(
            pinned: true,
            expandedHeight: 190,
            backgroundColor: darkGreen,
            foregroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              'More',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF102E25),
                      Color(0xFF176B45),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      22,
                      65,
                      22,
                      20,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius:
                            BorderRadius.circular(30),
                          ),
                          child: const Text(
                            'WARDLY • ADMINISTRATION',
                            style: TextStyle(
                              color: Color(0xFFB8E5CB),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'More Options',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Access additional management tools and support',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ================= MENU OPTIONS =================

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                18,
                24,
                18,
                30,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'OTHER MANAGEMENT',
                    style: TextStyle(
                      color: green,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Manage your system',
                    style: TextStyle(
                      color: Color(0xFF202B27),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Choose an option to continue.',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // WORKER MANAGEMENT

                  _MoreTile(
                    icon: Icons.engineering_rounded,
                    title: 'Worker Management',
                    subtitle: 'Register, approve and manage field workers',
                    color: green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminWorkersScreen(),
                        ),
                      );
                    },
                  ),

                  // CATEGORIES

                  _MoreTile(
                    icon: Icons.category_rounded,
                    title: 'Manage Categories',
                    subtitle: 'Add, edit and organize categories',
                    color: green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                          const AdminCategoriesScreen(),
                        ),
                      );
                    },
                  ),

                  // MUNICIPALITIES

                  _MoreTile(
                    icon: Icons.location_city_rounded,
                    title: 'Manage Municipalities',
                    subtitle:
                    'Manage municipalities and ward numbers',
                    color: green,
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

                  // PROJECTS

                  _MoreTile(
                    icon: Icons.apartment_rounded,
                    title: 'Manage Projects',
                    subtitle: 'Monitor development projects',
                    color: green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                          const AdminProjectsScreen(),
                        ),
                      );
                    },
                  ),

                  // NOTICE MANAGEMENT

                  _MoreTile(
                    icon: Icons.campaign_rounded,
                    title: 'Notice Management',
                    subtitle: 'Create, edit and publish municipal notices',
                    color: green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminNoticesScreen(),
                        ),
                      );
                    },
                  ),

                  // SETTINGS

                  _MoreTile(
                    icon: Icons.settings_rounded,
                    title: 'Settings',
                    subtitle: 'Manage application settings',
                    color: green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                          const AdminSettingsScreen(),
                        ),
                      );
                    },
                  ),

                  // HELP AND SUPPORT

                  _MoreTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Help & Support',
                    subtitle: 'Get assistance',
                    color: green,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                          const AdminHelpSupportScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // LOGOUT

                  _MoreTile(
                    icon: Icons.logout_rounded,
                    title: 'Logout',
                    subtitle: 'Sign out of your Admin account',
                    color: const Color(0xFFD9534F),
                    onTap: () async {
                      final shouldLogout =
                      await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) {
                          return AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(18),
                            ),
                            title: const Text(
                              'Confirm Logout',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: darkGreen,
                              ),
                            ),
                            content: const Text(
                              'Are you sure you want to log out of your Admin account?',
                              style: TextStyle(
                                height: 1.5,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(
                                    dialogContext,
                                    false,
                                  );
                                },
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                  const Color(0xFFD9534F),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.pop(
                                    dialogContext,
                                    true,
                                  );
                                },
                                child: const Text('Logout'),
                              ),
                            ],
                          );
                        },
                      );

                      if (shouldLogout != true) return;

                      try {
                        await AuthService().logout();

                        if (!context.mounted) return;

                        Navigator.of(context).popUntil(
                              (route) => route.isFirst,
                        );
                      } catch (e) {
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Logout failed. Please try again.',
                            ),
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 22),

                  // FOOTER

                  Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.eco_outlined,
                          color: green,
                          size: 25,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'WARDLY',
                          style: TextStyle(
                            color: darkGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Municipal Management System',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// ======================================================
// MORE TILE
// ======================================================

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
