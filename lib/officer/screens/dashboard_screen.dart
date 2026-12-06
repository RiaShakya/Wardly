
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/app_settings.dart';
import 'all_reports_screen.dart';
import 'notices_screen.dart';
import 'projects_screen.dart';
import 'more_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'officer_workers_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const Color green = Color(0xFF087F5B);
  static const Color darkGreen = Color(0xFF102E25);
  static const Color pageColor = Color(0xFFF3F7F5);

  int selectedIndex = 0;

  Future<DocumentSnapshot<Map<String, dynamic>>>? _officerFuture;

  @override
  void initState() {
    super.initState();
    _officerFuture = _getOfficerData();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _getOfficerData() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('No logged-in officer found.');
    }

    return FirebaseFirestore.instance
        .collection('officers')
        .doc(user.uid)
        .get();
  }

  String t(String english) {
    if (AppSettings.instance.selectedLanguage != 'Nepali') {
      return english;
    }

    const translations = {
      'WARD OFFICER PORTAL': 'वडा अधिकारी पोर्टल',
      'YOUR ASSIGNED WARD': 'तपाईंलाई तोकिएको वडा',
      'Ward': 'वडा',
      'Notifications': 'सूचनाहरू',
      'Good Morning! 👋': 'शुभ प्रभात! 👋',
      'Here is what is happening in your ward today.':
      'आज तपाईंको वडामा भइरहेका गतिविधिहरू यहाँ छन्।',
      'TOTAL COMPLAINTS': 'कुल गुनासाहरू',
      'Complaints received so far': 'हालसम्म प्राप्त गुनासाहरू',
      'Keep working towards a better ward':
      'राम्रो वडा बनाउन निरन्तर काम गर्नुहोस्',
      'Complaint Overview': 'गुनासाहरूको विवरण',
      'Pending': 'बाँकी',
      'In Progress': 'प्रगतिमा',
      'Resolved': 'समाधान भएको',
      'Quick Actions': 'छिटो कार्यहरू',
      'View all': 'सबै हेर्नुहोस्',
      'All Reports': 'सबै रिपोर्टहरू',
      'Manage complaints': 'गुनासाहरू व्यवस्थापन गर्नुहोस्',
      'Notices': 'सूचनाहरू',
      'Publish updates': 'सूचना प्रकाशित गर्नुहोस्',
      'Projects': 'परियोजनाहरू',
      'Ward development': 'वडा विकास',
      'Analytics': 'विश्लेषण',
      'View performance': 'कार्यसम्पादन हेर्नुहोस्',
      'My Workers': 'मेरा कर्मचारीहरू',
      'Assign and manage workers': 'कर्मचारी नियुक्त तथा व्यवस्थापन गर्नुहोस्',
      'Recent Complaints': 'हालैका गुनासाहरू',
      'See all': 'सबै हेर्नुहोस्',
      'Damaged Road': 'क्षतिग्रस्त सडक',
      'Roads & Infrastructure': 'सडक तथा पूर्वाधार',
      'Water Supply Problem': 'खानेपानी समस्या',
      'Water Supply': 'खानेपानी',
      'Garbage Collection Issue': 'फोहोर संकलन समस्या',
      'Waste Management': 'फोहोर व्यवस्थापन',
      'WARDLY • SMART WARD MANAGEMENT':
      'वार्डली • स्मार्ट वडा व्यवस्थापन',
      'Home': 'गृहपृष्ठ',
      'Reports': 'रिपोर्टहरू',
      'More': 'थप',
      'Unable to load assigned ward information.':
      'तोकिएको वडाको जानकारी लोड गर्न सकिएन।',
      'Please contact the administrator.':
      'कृपया प्रशासकलाई सम्पर्क गर्नुहोस्।',
    };

    return translations[english] ?? english;
  }

  void openScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  void openPage(int index) {
    Widget? page;

    if (index == 1) {
      page = AllReportsScreen();
    } else if (index == 2) {
      page = const NoticesScreen();
    } else if (index == 3) {
      page = const ProjectsScreen();
    } else if (index == 4) {
      page = const MoreScreen();
    }

    if (page != null) {
      setState(() => selectedIndex = index);

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => page!),
      ).then((_) {
        if (mounted) {
          setState(() => selectedIndex = 0);
        }
      });
    } else {
      setState(() => selectedIndex = 0);
    }
  }

  Widget _buildAssignedWardCard(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: _officerFuture ??= _getOfficerData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 105,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: green.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const CircularProgressIndicator(color: green),
          );
        }

        if (snapshot.hasError ||
            !snapshot.hasData ||
            !snapshot.data!.exists) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.red),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${t('Unable to load assigned ward information.')}\n'
                        '${t('Please contact the administrator.')}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _officerFuture = _getOfficerData();
                    });
                  },
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          );
        }

        final data = snapshot.data!.data();

        if (data == null) {
          return const SizedBox.shrink();
        }

        final municipality =
            data['municipality']?.toString() ?? 'Not assigned';
        final wardNumber =
            data['wardNumber']?.toString() ?? 'Not assigned';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [darkGreen, green],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(21),
            boxShadow: [
              BoxShadow(
                color: green.withValues(alpha: 0.20),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 51,
                width: 51,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.location_city_rounded,
                  color: Colors.white,
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('YOUR ASSIGNED WARD'),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${t('Ward')} $wardNumber',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      municipality,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.verified_rounded,
                color: Color(0xFFB9F6CA),
                size: 25,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        final textColor = colors.onSurface;
        final mutedColor =
            theme.textTheme.bodySmall?.color ?? colors.onSurfaceVariant;

        return Scaffold(
          backgroundColor:
          isDark ? theme.scaffoldBackgroundColor : pageColor,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        height: 47,
                        width: 47,
                        decoration: BoxDecoration(
                          color: green,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.location_city_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'WARDLY',
                              style: TextStyle(
                                color: isDark ? colors.primary : darkGreen,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              t('WARD OFFICER PORTAL'),
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 9,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: t('Notifications'),
                        onPressed: () {
                          openScreen(NotificationsScreen());
                        },
                        icon: Icon(
                          Icons.notifications_none_rounded,
                          color: isDark ? colors.primary : darkGreen,
                          size: 26,
                        ),
                      ),
                      InkWell(
                        onTap: () => openScreen(ProfileScreen()),
                        borderRadius: BorderRadius.circular(30),
                        child: CircleAvatar(
                          backgroundColor: isDark
                              ? colors.surfaceContainerHighest
                              : const Color(0xFFE0F1E7),
                          child: Icon(
                            Icons.person_rounded,
                            color: isDark ? colors.primary : green,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 23),

                  // Assigned ward
                  _buildAssignedWardCard(context),

                  const SizedBox(height: 25),

                  Text(
                    t('Good Morning! 👋'),
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t('Here is what is happening in your ward today.'),
                    style: TextStyle(fontSize: 13, color: mutedColor),
                  ),

                  const SizedBox(height: 23),

                  // Total complaints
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
                          color: green.withValues(alpha: 0.20),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.analytics_outlined,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              t('TOTAL COMPLAINTS'),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 13),
                        const Text(
                          '120',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 43,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          t('Complaints received so far'),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Container(height: 1, color: Colors.white24),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            const Icon(
                              Icons.trending_up_rounded,
                              color: Color(0xFFB9F6CA),
                              size: 19,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                t('Keep working towards a better ward'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),

                  _sectionTitle(t('Complaint Overview'), textColor),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _statCard(
                          'Pending',
                          '35',
                          Icons.pending_actions_rounded,
                          const Color(0xFFFFA726),
                          const Color(0xFFFFF5E7),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statCard(
                          'In Progress',
                          '45',
                          Icons.autorenew_rounded,
                          const Color(0xFF3985D6),
                          const Color(0xFFEAF3FF),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statCard(
                          'Resolved',
                          '40',
                          Icons.check_circle_outline_rounded,
                          green,
                          const Color(0xFFE7F5EC),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 27),

                  // Quick Actions heading
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _sectionTitle(t('Quick Actions'), textColor),
                      TextButton(
                        onPressed: () => openPage(1),
                        child: Text(
                          t('View all'),
                          style: const TextStyle(color: green),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // All Reports and Notices
                  Row(
                    children: [
                      Expanded(
                        child: _actionCard(
                          'All Reports',
                          'Manage complaints',
                          Icons.assignment_rounded,
                          const Color(0xFFE8F5EC),
                          green,
                              () => openPage(1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _actionCard(
                          'Notices',
                          'Publish updates',
                          Icons.campaign_rounded,
                          const Color(0xFFFFF2E2),
                          const Color(0xFFE89A27),
                              () => openPage(2),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Projects and Analytics


                  Row(
                    children: [
                      Expanded(
                        child: _actionCard(
                          'Projects',
                          'Ward development',
                          Icons.apartment_rounded,
                          const Color(0xFFEAF1FF),
                          const Color(0xFF477BD1),
                              () => openPage(3),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _actionCard(
                          'Analytics',
                          'View performance',
                          Icons.bar_chart_rounded,
                          const Color(0xFFF2EBFF),
                          const Color(0xFF8A5BC4),
                              () => openScreen(const AnalyticsScreen()),
                        ),
                      ),
                    ],
                  ),

                  // NEW: My Workers
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _actionCard(
                          'My Workers',
                          'Assign and manage workers',
                          Icons.groups_rounded,
                          const Color(0xFFE8F5EC),
                          green,
                              () => openScreen(
                            const OfficerWorkersScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: SizedBox(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 27),

                  // Recent Complaints
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _sectionTitle(t('Recent Complaints'), textColor),
                      TextButton(
                        onPressed: () => openPage(1),
                        child: Text(
                          t('See all'),
                          style: const TextStyle(color: green),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  _complaintCard(
                    'Damaged Road',
                    'Roads & Infrastructure',
                    'WRD-001',
                    'Pending',
                    const Color(0xFFFFA726),
                  ),
                  _complaintCard(
                    'Water Supply Problem',
                    'Water Supply',
                    'WRD-002',
                    'In Progress',
                    const Color(0xFF3985D6),
                  ),
                  _complaintCard(
                    'Garbage Collection Issue',
                    'Waste Management',
                    'WRD-003',
                    'Resolved',
                    green,
                  ),

                  const SizedBox(height: 18),

                  Center(
                    child: Text(
                      t('WARDLY • SMART WARD MANAGEMENT'),
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 10,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Navigation
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: selectedIndex,
            onTap: openPage,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: green,
            unselectedItemColor: mutedColor,
            backgroundColor: theme.colorScheme.surface,
            selectedFontSize: 11,
            unselectedFontSize: 10,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_rounded),
                label: t('Home'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.assignment_rounded),
                label: t('Reports'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.campaign_rounded),
                label: t('Notices'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.apartment_rounded),
                label: t('Projects'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.more_horiz_rounded),
                label: t('More'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: color,
      ),
    );
  }

  Widget _statCard(
      String title,
      String value,
      IconData icon,
      Color iconColor,
      Color iconBackground,
      ) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final mutedColor =
        theme.textTheme.bodySmall?.color ?? theme.colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 7),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.15 : 0.035,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            t(title),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: mutedColor),
          ),
        ],
      ),
    );
  }

  Widget _actionCard(
      String title,
      String subtitle,
      IconData icon,
      Color iconBackground,
      Color iconColor,
      VoidCallback onTap,
      ) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final mutedColor =
        theme.textTheme.bodySmall?.color ?? theme.colorScheme.onSurfaceVariant;

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: theme.dividerColor.withValues(alpha: 0.08),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: iconColor, size: 23),
              ),
              const SizedBox(height: 13),
              Text(
                t(title),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                t(subtitle),
                style: TextStyle(fontSize: 10, color: mutedColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _complaintCard(
      String title,
      String category,
      String id,
      String status,
      Color statusColor,
      ) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final mutedColor =
        theme.textTheme.bodySmall?.color ?? theme.colorScheme.onSurfaceVariant;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.15 : 0.03,
            ),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.dark
                  ? theme.colorScheme.surfaceContainerHighest
                  : const Color(0xFFE8F5EC),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.report_problem_outlined,
              color: green,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(title),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${t(category)} • $id',
                  style: TextStyle(fontSize: 10, color: mutedColor),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              t(status),
              style: TextStyle(
                color: statusColor,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// ANALYTICS SCREEN
// --------------------------------------------------

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  static const Color green = Color(0xFF087F5B);

  String t(String english) {
    if (AppSettings.instance.selectedLanguage != 'Nepali') {
      return english;
    }

    const translations = {
      'Analytics': 'विश्लेषण',
      'Complaint Performance': 'गुनासोको कार्यसम्पादन',
      'Overview of complaints in your ward':
      'तपाईंको वडाका गुनासाहरूको विवरण',
      'Total Complaints': 'कुल गुनासाहरू',
      'Complaint Status Breakdown': 'गुनासोको अवस्थाको विवरण',
      'Pending': 'बाँकी',
      'In Progress': 'प्रगतिमा',
      'Resolved': 'समाधान भएको',
      'Resolution Rate': 'समाधान दर',
      'of complaints resolved': 'गुनासाहरू समाधान भएका छन्',
      'Category Overview': 'श्रेणीगत विवरण',
      'Roads & Infrastructure': 'सडक तथा पूर्वाधार',
      'Water Supply': 'खानेपानी',
      'Waste Management': 'फोहोर व्यवस्थापन',
      'Demo statistics': 'नमुना तथ्याङ्क',
      'These figures are sample data and will be connected to live complaints later.':
      'यी नमुना तथ्याङ्क हुन्। पछि वास्तविक गुनासाहरूसँग जोडिनेछन्।',
    };

    return translations[english] ?? english;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final textColor = theme.colorScheme.onSurface;
        final mutedColor =
            theme.textTheme.bodySmall?.color ?? theme.colorScheme.onSurfaceVariant;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            title: Text(t('Analytics')),
            backgroundColor: theme.scaffoldBackgroundColor,
            foregroundColor: textColor,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('Complaint Performance'),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  t('Overview of complaints in your ward'),
                  style: TextStyle(color: mutedColor, fontSize: 13),
                ),
                const SizedBox(height: 22),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [green, Color(0xFF102E25)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('Total Complaints'),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '120',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                Text(
                  t('Complaint Status Breakdown'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 16),

                _progressItem(
                  context,
                  t('Pending'),
                  35,
                  120,
                  const Color(0xFFFFA726),
                ),
                _progressItem(
                  context,
                  t('In Progress'),
                  45,
                  120,
                  const Color(0xFF3985D6),
                ),
                _progressItem(
                  context,
                  t('Resolved'),
                  40,
                  120,
                  green,
                ),

                const SizedBox(height: 25),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(17),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.15 : 0.04,
                        ),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: green,
                        size: 38,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('Resolution Rate'),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t('of complaints resolved'),
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Text(
                        '33.3%',
                        style: TextStyle(
                          color: green,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                Text(
                  t('Category Overview'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 12),

                _categoryItem(
                  context,
                  Icons.add_road_rounded,
                  t('Roads & Infrastructure'),
                  '42',
                ),
                _categoryItem(
                  context,
                  Icons.water_drop_outlined,
                  t('Water Supply'),
                  '36',
                ),
                _categoryItem(
                  context,
                  Icons.delete_outline_rounded,
                  t('Waste Management'),
                  '42',
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? theme.colorScheme.surfaceContainerHighest
                        : const Color(0xFFE8F5EC),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: green,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('Demo statistics'),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t('These figures are sample data and will be connected to live complaints later.'),
                              style: TextStyle(
                                fontSize: 12,
                                color: mutedColor,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _progressItem(
      BuildContext context,
      String title,
      int count,
      int total,
      Color color,
      ) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final percentage = count / total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 19),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
              Text(
                '$count (${(percentage * 100).toStringAsFixed(1)}%)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 10,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryItem(
      BuildContext context,
      IconData icon,
      String title,
      String count,
      ) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: green, size: 23),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            count,
            style: const TextStyle(
              color: green,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
