
import 'package:flutter/material.dart';

import '../../shared/services/api_service.dart';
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

  late Future<Map<String, dynamic>> _officerFuture;
  late Future<List<dynamic>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _refreshDashboard();
  }

  void _refreshDashboard() {
    _officerFuture = ApiService.getMyProfile();
    _reportsFuture = ApiService.getOfficerReports();
  }

  Future<void> _reloadDashboard() async {
    setState(_refreshDashboard);
    await Future.wait([
      _officerFuture,
      _reportsFuture,
    ]);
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
      'Assign and manage workers':
      'कर्मचारी नियुक्त तथा व्यवस्थापन गर्नुहोस्',
      'Recent Complaints': 'हालैका गुनासाहरू',
      'See all': 'सबै हेर्नुहोस्',
      'WARDLY • SMART WARD MANAGEMENT':
      'वार्डली • स्मार्ट वडा व्यवस्थापन',
      'Home': 'गृहपृष्ठ',
      'Reports': 'रिपोर्टहरू',
      'More': 'थप',
      'Unable to load assigned ward information.':
      'तोकिएको वडाको जानकारी लोड गर्न सकिएन।',
      'Please contact the administrator.':
      'कृपया प्रशासकलाई सम्पर्क गर्नुहोस्।',
      'Unable to load complaints.': 'गुनासाहरू लोड गर्न सकिएन।',
      'No complaints received yet.': 'अहिलेसम्म कुनै गुनासो प्राप्त भएको छैन।',
      'No title': 'शीर्षक छैन',
    };

    return translations[english] ?? english;
  }

  // Handles SQL response keys without depending on their letter casing.
  dynamic _value(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      if (data.containsKey(key) && data[key] != null) {
        return data[key];
      }

      final actualKey = data.keys.cast<String?>().firstWhere(
            (k) => k != null && k.toLowerCase() == key.toLowerCase(),
        orElse: () => null,
      );

      if (actualKey != null && data[actualKey] != null) {
        return data[actualKey];
      }
    }
    return null;
  }

  String _reportStatus(Map<String, dynamic> report) {
    return (_value(report, ['Status', 'status']) ?? 'Pending')
        .toString()
        .trim();
  }

  String _reportTitle(Map<String, dynamic> report) {
    return (_value(report, [
      'Title',
      'ReportTitle',
      'IssueTitle',
      'Description',
      'description',
    ]) ??
        t('No title'))
        .toString();
  }

  String _reportCategory(Map<String, dynamic> report) {
    return (_value(report, ['Category', 'category']) ?? 'General')
        .toString();
  }

  String _reportId(Map<String, dynamic> report) {
    return (_value(report, [
      'ReportID',
      'ReportId',
      'Id',
      'id',
    ]) ??
        '')
        .toString();
  }

  int _countStatus(List<dynamic> reports, String status) {
    return reports.where((item) {
      if (item is! Map) return false;

      final current = _reportStatus(
        Map<String, dynamic>.from(item),
      ).toLowerCase();

      return current == status.toLowerCase();
    }).length;
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFFFA726);
      case 'in progress':
        return const Color(0xFF3985D6);
      case 'resolved':
      case 'verified':
        return green;
      case 'rejected':
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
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
          _refreshDashboard();
        }
      });
    } else {
      setState(() => selectedIndex = 0);
    }
  }

  Widget _buildAssignedWardCard(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _officerFuture,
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

        final response = snapshot.data;
        final user = response?['user'];

        if (snapshot.hasError || user is! Map) {
          return _errorCard(
            context,
            t('Unable to load assigned ward information.'),
                () {
              setState(() {
                _officerFuture = ApiService.getMyProfile();
              });
            },
          );
        }

        final officer = Map<String, dynamic>.from(user);

        final municipality =
            _value(officer, ['Municipality'])?.toString() ??
                'Not assigned';

        final wardNumber =
            _value(officer, ['WardNumber'])?.toString() ??
                'Not assigned';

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

  Widget _errorCard(
      BuildContext context,
      String message,
      VoidCallback onRetry,
      ) {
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
              message,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          IconButton(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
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
      int value,
      IconData icon,
      Color iconColor,
      Color iconBackground,
      ) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final mutedColor =
        theme.textTheme.bodySmall?.color ??
            theme.colorScheme.onSurfaceVariant;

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
            value.toString(),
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
        theme.textTheme.bodySmall?.color ??
            theme.colorScheme.onSurfaceVariant;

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

  Widget _complaintCard(Map<String, dynamic> report) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final mutedColor =
        theme.textTheme.bodySmall?.color ??
            theme.colorScheme.onSurfaceVariant;

    final title = _reportTitle(report);
    final category = _reportCategory(report);
    final id = _reportId(report);
    final status = _reportStatus(report);
    final statusColor = _statusColor(status);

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
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$category${id.isNotEmpty ? ' • $id' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
            child: RefreshIndicator(
              onRefresh: _reloadDashboard,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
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

                    // Live complaint statistics
                    FutureBuilder<List<dynamic>>(
                      future: _reportsFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              color: green,
                              borderRadius: BorderRadius.circular(23),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            ),
                          );
                        }

                        if (snapshot.hasError || !snapshot.hasData) {
                          return _errorCard(
                            context,
                            t('Unable to load complaints.'),
                                () {
                              setState(() {
                                _reportsFuture =
                                    ApiService.getOfficerReports();
                              });
                            },
                          );
                        }

                        final reports = snapshot.data!;
                        final total = reports.length;

                        return Container(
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
                              Text(
                                total.toString(),
                                style: const TextStyle(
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
                              Container(
                                height: 1,
                                color: Colors.white24,
                              ),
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
                        );
                      },
                    ),

                    const SizedBox(height: 26),

                    _sectionTitle(t('Complaint Overview'), textColor),
                    const SizedBox(height: 14),

                    FutureBuilder<List<dynamic>>(
                      future: _reportsFuture,
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const SizedBox(
                            height: 90,
                            child: Center(
                              child: CircularProgressIndicator(color: green),
                            ),
                          );
                        }

                        final reports = snapshot.data!;

                        return Row(
                          children: [
                            Expanded(
                              child: _statCard(
                                'Pending',
                                _countStatus(reports, 'Pending'),
                                Icons.pending_actions_rounded,
                                const Color(0xFFFFA726),
                                const Color(0xFFFFF5E7),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _statCard(
                                'In Progress',
                                _countStatus(reports, 'In Progress'),
                                Icons.autorenew_rounded,
                                const Color(0xFF3985D6),
                                const Color(0xFFEAF3FF),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _statCard(
                                'Resolved',
                                _countStatus(reports, 'Resolved'),
                                Icons.check_circle_outline_rounded,
                                green,
                                const Color(0xFFE7F5EC),
                              ),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 27),

                    // Quick Actions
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
                        const Expanded(child: SizedBox()),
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

                    FutureBuilder<List<dynamic>>(
                      future: _reportsFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: CircularProgressIndicator(color: green),
                            ),
                          );
                        }

                        if (snapshot.hasError || !snapshot.hasData) {
                          return Text(
                            t('Unable to load complaints.'),
                            style: TextStyle(color: mutedColor),
                          );
                        }

                        final reports = snapshot.data!;

                        if (reports.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: Text(
                                t('No complaints received yet.'),
                                style: TextStyle(color: mutedColor),
                              ),
                            ),
                          );
                        }

                        final recent = reports.take(3).toList();

                        return Column(
                          children: recent.map((item) {
                            if (item is! Map) {
                              return const SizedBox.shrink();
                            }

                            return _complaintCard(
                              Map<String, dynamic>.from(item),
                            );
                          }).toList(),
                        );
                      },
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
          ),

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
}

// --------------------------------------------------
// ANALYTICS SCREEN - LIVE SQL REPORT DATA
// --------------------------------------------------

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  static const Color green = Color(0xFF087F5B);

  late Future<List<dynamic>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _reportsFuture = ApiService.getOfficerReports();
  }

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
      'Unable to load analytics.': 'विश्लेषण लोड गर्न सकिएन।',
      'No complaint data available.': 'गुनासोको तथ्याङ्क उपलब्ध छैन।',
    };

    return translations[english] ?? english;
  }

  dynamic _value(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      if (data.containsKey(key) && data[key] != null) {
        return data[key];
      }

      final actualKey = data.keys.cast<String?>().firstWhere(
            (k) => k != null && k.toLowerCase() == key.toLowerCase(),
        orElse: () => null,
      );

      if (actualKey != null && data[actualKey] != null) {
        return data[actualKey];
      }
    }

    return null;
  }

  int _count(List<dynamic> reports, String status) {
    return reports.where((item) {
      if (item is! Map) return false;

      final value = (_value(
        Map<String, dynamic>.from(item),
        ['Status'],
      ) ??
          'Pending')
          .toString()
          .toLowerCase();

      return value == status.toLowerCase();
    }).length;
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
    final percentage = total == 0 ? 0.0 : count / total;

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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final textColor = theme.colorScheme.onSurface;
        final mutedColor =
            theme.textTheme.bodySmall?.color ??
                theme.colorScheme.onSurfaceVariant;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            title: Text(t('Analytics')),
            backgroundColor: theme.scaffoldBackgroundColor,
            foregroundColor: textColor,
            elevation: 0,
          ),
          body: FutureBuilder<List<dynamic>>(
            future: _reportsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: green),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          t('Unable to load analytics.'),
                          style: TextStyle(color: mutedColor),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _reportsFuture =
                                  ApiService.getOfficerReports();
                            });
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final reports = snapshot.data!;
              final total = reports.length;
              final pending = _count(reports, 'Pending');
              final inProgress = _count(reports, 'In Progress');
              final resolved = _count(reports, 'Resolved');

              final resolutionRate =
              total == 0 ? 0.0 : (resolved / total) * 100;

              final categories = <String, int>{};

              for (final item in reports) {
                if (item is! Map) continue;

                final report = Map<String, dynamic>.from(item);
                final category =
                (_value(report, ['Category']) ?? 'General').toString();

                categories[category] = (categories[category] ?? 0) + 1;
              }

              return RefreshIndicator(
                onRefresh: () async {
                  setState(() {
                    _reportsFuture = ApiService.getOfficerReports();
                  });
                  await _reportsFuture;
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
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
                            Text(
                              total.toString(),
                              style: const TextStyle(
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
                        pending,
                        total,
                        const Color(0xFFFFA726),
                      ),
                      _progressItem(
                        context,
                        t('In Progress'),
                        inProgress,
                        total,
                        const Color(0xFF3985D6),
                      ),
                      _progressItem(
                        context,
                        t('Resolved'),
                        resolved,
                        total,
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
                            Text(
                              '${resolutionRate.toStringAsFixed(1)}%',
                              style: const TextStyle(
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

                      if (categories.isEmpty)
                        Text(
                          t('No complaint data available.'),
                          style: TextStyle(color: mutedColor),
                        )
                      else
                        ...categories.entries.map((entry) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.category_outlined,
                                  color: green,
                                  size: 23,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Text(
                                  entry.value.toString(),
                                  style: const TextStyle(
                                    color: green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
