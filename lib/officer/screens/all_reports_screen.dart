
import 'package:flutter/material.dart';

import '../services/app_settings.dart';
import '../../shared/models/report_model.dart';
import '../../shared/services/api_service.dart';
import 'report_details_screen.dart';

const Color reportGreen = Color(0xFF07845B);
const Color reportInk = Color(0xFF19352A);
const Color reportCream = Color(0xFFF7F8F3);
const Color reportMuted = Color(0xFF89968E);

// --------------------------------------------------
// TRANSLATIONS
// --------------------------------------------------

String reportText(String english) {
  if (AppSettings.instance.selectedLanguage != 'Nepali') {
    return english;
  }

  const translations = {
    'All Reports': 'सबै रिपोर्टहरू',
    'Manage community complaints': 'समुदायका रिपोर्टहरू व्यवस्थापन गर्नुहोस्',
    'REPORT OVERVIEW': 'रिपोर्टहरूको विवरण',
    'Total complaints received': 'प्राप्त कुल रिपोर्टहरू',
    'All': 'सबै',
    'Pending': 'बाँकी',
    'In Progress': 'प्रगतिमा',
    'Resolved': 'समाधान भएको',
    'Search complaints...': 'रिपोर्टहरू खोज्नुहोस्...',
    'Complaint List': 'रिपोर्टहरूको सूची',
    'results': 'नतिजाहरू',
    'No complaints found': 'कुनै रिपोर्ट भेटिएन',
    'Try another search or status filter.':
    'अर्को शब्द वा स्थिति छनोट गरेर खोज्नुहोस्।',
    'Ward area': 'वडा क्षेत्र',
    'View Details': 'विवरण हेर्नुहोस्',
    'Unable to load reports': 'रिपोर्टहरू लोड गर्न सकिएन',
    'Please check your connection and try again.':
    'कृपया आफ्नो इन्टरनेट जडान जाँच गरी फेरि प्रयास गर्नुहोस्।',
    'Retry': 'पुनः प्रयास गर्नुहोस्',
    'Loading reports...': 'रिपोर्टहरू लोड हुँदैछन्...',
    'Assigned to': 'नियुक्त गरिएको',
  };

  return translations[english] ?? english;
}

// --------------------------------------------------
// ALL REPORTS SCREEN
// --------------------------------------------------

class AllReportsScreen extends StatefulWidget {
  const AllReportsScreen({super.key});

  @override
  State<AllReportsScreen> createState() => _AllReportsScreenState();
}

class _AllReportsScreenState extends State<AllReportsScreen> {
  final TextEditingController searchController =
  TextEditingController();

  String selectedFilter = 'All';

  late Future<List<ReportModel>> reportsFuture;

  @override
  void initState() {
    super.initState();
    reportsFuture = loadReports();
  }

  // --------------------------------------------------
  // LOAD OFFICER REPORTS FROM SQL SERVER API
  // --------------------------------------------------

  Future<List<ReportModel>> loadReports() async {
    final response = await ApiService.getOfficerReports();

    return response.map((item) {
      return ReportModel.fromMap(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  void refreshReports() {
    setState(() {
      reportsFuture = loadReports();
    });
  }

  Future<void> openReport(ReportModel report) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportDetailsScreen(
          reportId: report.id.toString(),
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      refreshReports();
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // NORMALIZE STATUS
  // --------------------------------------------------

  String displayStatus(String status) {
    final normalized = status.toLowerCase().trim();

    if (normalized == 'task assigned' ||
        normalized == 'task completed – awaiting verification' ||
        normalized == 'task completed - awaiting verification') {
      return 'In Progress';
    }

    return status;
  }

  // --------------------------------------------------
  // CATEGORY ICON AND COLORS
  // --------------------------------------------------

  Map<String, dynamic> categoryStyle(String category) {
    final value = category.toLowerCase();

    if (value.contains('road') ||
        value.contains('infrastructure')) {
      return {
        'icon': Icons.add_road_rounded,
        'color': const Color(0xFFD18A24),
        'light': const Color(0xFFFFF2DE),
      };
    }

    if (value.contains('water')) {
      return {
        'icon': Icons.water_drop_rounded,
        'color': const Color(0xFF477FC0),
        'light': const Color(0xFFEAF2FC),
      };
    }

    if (value.contains('waste') ||
        value.contains('garbage') ||
        value.contains('clean')) {
      return {
        'icon': Icons.delete_outline_rounded,
        'color': reportGreen,
        'light': const Color(0xFFE2F3E9),
      };
    }

    if (value.contains('electric') || value.contains('light')) {
      return {
        'icon': Icons.lightbulb_outline_rounded,
        'color': const Color(0xFF8055B1),
        'light': const Color(0xFFF0E9F8),
      };
    }

    return {
      'icon': Icons.assignment_outlined,
      'color': reportGreen,
      'light': const Color(0xFFE2F3E9),
    };
  }

  // --------------------------------------------------
  // FORMAT DATE
  // --------------------------------------------------

  String formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // --------------------------------------------------
  // CONVERT REPORT MODELS
  // --------------------------------------------------

  List<Map<String, dynamic>> convertReports(
      List<ReportModel> items,
      ) {
    return items.map((report) {
      final style = categoryStyle(report.category);

      final location = report.location.isNotEmpty
          ? report.location
          : report.municipality.isNotEmpty
          ? '${report.municipality}, Ward ${report.wardNumber}'
          : 'Ward area';

      return {
        'id': report.id,
        'title': report.title,
        'category': report.category,
        'description': report.description,
        'location': location,
        'municipality': report.municipality,
        'wardNumber': report.wardNumber,
        'status': displayStatus(report.status),
        'actualStatus': report.status,
        'date': formatDate(report.createdAt),
        'icon': style['icon'],
        'color': style['color'],
        'light': style['light'],
        'imageUrl': report.imageUrl,
        'assignedWorkerId': report.assignedWorkerId,
        'assignedWorkerName': report.assignedWorkerName,
        'assignedWorkerEmail': report.assignedWorkerEmail,
      };
    }).toList();
  }

  // --------------------------------------------------
  // SEARCH AND FILTER
  // --------------------------------------------------

  List<Map<String, dynamic>> filteredReports(
      List<Map<String, dynamic>> reports,
      ) {
    final query = searchController.text.toLowerCase().trim();

    return reports.where((report) {
      final matchesSearch =
          report['title'].toString().toLowerCase().contains(query) ||
              report['category'].toString().toLowerCase().contains(query) ||
              report['location'].toString().toLowerCase().contains(query) ||
              (report['assignedWorkerName'] ?? '')
                  .toString()
                  .toLowerCase()
                  .contains(query);

      final matchesFilter = selectedFilter == 'All' ||
          report['status'] == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int countStatus(
      List<Map<String, dynamic>> reports,
      String status,
      ) {
    return reports.where((report) {
      return report['status'] == status;
    }).length;
  }

  // --------------------------------------------------
  // BUILD SCREEN
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final textColor = colors.onSurface;
        final mutedColor = colors.onSurfaceVariant;
        final cardColor = colors.surface;
        final borderColor = colors.outlineVariant;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: FutureBuilder<List<ReportModel>>(
              future: reportsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: reportGreen,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          reportText('Loading reports...'),
                          style: TextStyle(color: mutedColor),
                        ),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            size: 55,
                            color: mutedColor,
                          ),
                          const SizedBox(height: 15),
                          Text(
                            reportText('Unable to load reports'),
                            style: TextStyle(
                              color: textColor,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: mutedColor,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: refreshReports,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: reportGreen,
                              foregroundColor: Colors.white,
                            ),
                            child: Text(reportText('Retry')),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final reports = convertReports(
                  snapshot.data ?? [],
                );

                final visibleReports = filteredReports(reports);

                return CustomScrollView(
                  slivers: [
                    // HEADER
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          12,
                          15,
                          20,
                          12,
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () =>
                                  Navigator.pop(context),
                              icon: Icon(
                                Icons.arrow_back_rounded,
                                color: textColor,
                                size: 25,
                              ),
                            ),
                            Container(
                              height: 44,
                              width: 44,
                              decoration: BoxDecoration(
                                color: reportGreen,
                                borderRadius:
                                BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.assignment_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    reportText('All Reports'),
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    reportText(
                                      'Manage community complaints',
                                    ),
                                    style: TextStyle(
                                      color: mutedColor,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Refresh',
                              onPressed: refreshReports,
                              icon: const Icon(
                                Icons.refresh_rounded,
                                color: reportGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // SUMMARY BANNER
                    SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(
                          20,
                          15,
                          20,
                          20,
                        ),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF087B55),
                              Color(0xFF16A575),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(23),
                          boxShadow: [
                            BoxShadow(
                              color: reportGreen.withValues(
                                alpha: 0.17,
                              ),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    reportText('REPORT OVERVIEW'),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  Text(
                                    '${reports.length}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 35,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    reportText(
                                      'Total complaints received',
                                    ),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 76,
                              width: 76,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(
                                  alpha: 0.15,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.analytics_rounded,
                                color: Colors.white,
                                size: 39,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // STATUS SUMMARY
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: SummaryCard(
                                title: 'Pending',
                                value: countStatus(
                                  reports,
                                  'Pending',
                                ).toString(),
                                color: const Color(0xFFD18A24),
                                light: const Color(0xFFFFF2DE),
                                icon: Icons.schedule_rounded,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SummaryCard(
                                title: 'In Progress',
                                value: countStatus(
                                  reports,
                                  'In Progress',
                                ).toString(),
                                color: const Color(0xFF8055B1),
                                light: const Color(0xFFF0E9F8),
                                icon: Icons.autorenew_rounded,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SummaryCard(
                                title: 'Resolved',
                                value: countStatus(
                                  reports,
                                  'Resolved',
                                ).toString(),
                                color: reportGreen,
                                light: const Color(0xFFE2F3E9),
                                icon: Icons.check_circle_rounded,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // SEARCH FIELD
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          25,
                          20,
                          18,
                        ),
                        child: TextField(
                          controller: searchController,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(color: textColor),
                          decoration: InputDecoration(
                            hintText: reportText(
                              'Search complaints...',
                            ),
                            hintStyle: TextStyle(
                              color: mutedColor,
                              fontSize: 13,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: reportGreen,
                            ),
                            suffixIcon:
                            searchController.text.isNotEmpty
                                ? IconButton(
                              onPressed: () {
                                searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                              ),
                            )
                                : null,
                            filled: true,
                            fillColor: cardColor,
                            contentPadding:
                            const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(17),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(17),
                              borderSide: BorderSide(
                                color: borderColor,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.circular(17),
                              borderSide: const BorderSide(
                                color: reportGreen,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // FILTER CHIPS
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 43,
                        child: ListView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                          ),
                          scrollDirection: Axis.horizontal,
                          children: [
                            'All',
                            'Pending',
                            'In Progress',
                            'Resolved',
                          ].map((filter) {
                            final selected =
                                selectedFilter == filter;

                            return Padding(
                              padding: const EdgeInsets.only(
                                right: 9,
                              ),
                              child: ChoiceChip(
                                label: Text(
                                  reportText(filter),
                                ),
                                selected: selected,
                                showCheckmark: false,
                                onSelected: (_) {
                                  setState(() {
                                    selectedFilter = filter;
                                  });
                                },
                                backgroundColor: cardColor,
                                selectedColor: reportGreen,
                                side: BorderSide(
                                  color: selected
                                      ? reportGreen
                                      : borderColor,
                                ),
                                labelStyle: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : textColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(13),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                    // REPORT LIST TITLE
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          25,
                          20,
                          13,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                reportText('Complaint List'),
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            Text(
                              '${visibleReports.length} ${reportText('results')}',
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // REPORT CARDS
                    if (visibleReports.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 55,
                                color: mutedColor,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                reportText('No complaints found'),
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                reportText(
                                  'Try another search or status filter.',
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: mutedColor,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          0,
                          20,
                          30,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                                (context, index) {
                              final report =
                              visibleReports[index];

                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 13,
                                ),
                                child: ReportCard(
                                  report: report,
                                  onTap: () {
                                    final original = reports.firstWhere(
                                          (item) =>
                                      item['id'].toString() ==
                                          report['id'].toString(),
                                    );

                                    final model = snapshot.data!.firstWhere(
                                          (item) =>
                                      item.id.toString() ==
                                          original['id'].toString(),
                                    );

                                    openReport(model);
                                  },
                                ),
                              );
                            },
                            childCount: visibleReports.length,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// --------------------------------------------------
// SUMMARY CARD
// --------------------------------------------------

class SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final Color light;
  final IconData icon;

  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.color,
    required this.light,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 14,
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 35,
            width: 35,
            decoration: BoxDecoration(
              color: isDark
                  ? colors.surfaceContainerHighest
                  : light,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: color,
              size: 19,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            reportText(title),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// REPORT CARD
// --------------------------------------------------

class ReportCard extends StatelessWidget {
  final Map<String, dynamic> report;
  final VoidCallback onTap;

  const ReportCard({
    super.key,
    required this.report,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final color = report['color'] as Color;
    final light = report['light'] as Color;

    final workerName =
    (report['assignedWorkerName'] ?? '').toString().trim();

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colors.outlineVariant,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: isDark ? 0.15 : 0.025,
                ),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: isDark
                          ? colors.surfaceContainerHighest
                          : light,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      report['icon'] as IconData,
                      color: color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          report['title'].toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          report['category'].toString(),
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),

              // ASSIGNED WORKER
              if (workerName.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.engineering_outlined,
                      color: reportGreen,
                      size: 16,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${reportText('Assigned to')}: ',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        workerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: reportGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 15),
              Divider(
                height: 1,
                color: colors.outlineVariant,
              ),
              const SizedBox(height: 13),

              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      report['location'].toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 12,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    report['date'].toString(),
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 13),

              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? color.withValues(alpha: 0.17)
                          : light,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.circle,
                          color: color,
                          size: 8,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          reportText(
                            report['status'].toString(),
                          ),
                          style: TextStyle(
                            color: color,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    reportText('View Details'),
                    style: const TextStyle(
                      color: reportGreen,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: reportGreen,
                    size: 14,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
