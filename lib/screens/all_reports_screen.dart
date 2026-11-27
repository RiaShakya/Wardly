
import 'package:flutter/material.dart';
import '../services/app_settings.dart';
import 'report_details_screen.dart';

const Color reportGreen = Color(0xFF07845B);
const Color reportInk = Color(0xFF19352A);
const Color reportCream = Color(0xFFF7F8F3);
const Color reportMuted = Color(0xFF89968E);

// Shared translations for this screen and its child widgets.
String reportText(String english) {
  if (AppSettings.instance.selectedLanguage != 'Nepali') {
    return english;
  }

  const translations = {
    'All Reports': 'सबै रिपोर्टहरू',
    'Manage community complaints': 'समुदायका गुनासाहरू व्यवस्थापन गर्नुहोस्',
    'REPORT OVERVIEW': 'रिपोर्टहरूको विवरण',
    'Total complaints received': 'प्राप्त कुल गुनासाहरू',
    'All': 'सबै',
    'Pending': 'बाँकी',
    'In Progress': 'प्रगतिमा',
    'Resolved': 'समाधान भएको',
    'Search complaints...': 'गुनासाहरू खोज्नुहोस्...',
    'Complaint List': 'गुनासाहरूको सूची',
    'results': 'नतिजाहरू',
    'No complaints found': 'कुनै गुनासो भेटिएन',
    'Try another search or status filter.':
    'अर्को शब्द वा स्थिति छनोट गरेर खोज्नुहोस्।',
    'Damaged Road': 'क्षतिग्रस्त सडक',
    'Roads & Infrastructure': 'सडक तथा पूर्वाधार',
    'Water Supply Problem': 'खानेपानी समस्या',
    'Water Supply': 'खानेपानी',
    'Garbage Collection Issue': 'फोहोर संकलन समस्या',
    'Waste Management': 'फोहोर व्यवस्थापन',
    'Streetlight Not Working': 'सडक बत्तीले काम नगरेको',
    'Electricity': 'विद्युत्',
    'Ward area': 'वडा क्षेत्र',
    'View Details': 'विवरण हेर्नुहोस्',
  };

  return translations[english] ?? english;
}

class AllReportsScreen extends StatefulWidget {
  const AllReportsScreen({super.key});

  @override
  State<AllReportsScreen> createState() => _AllReportsScreenState();
}

class _AllReportsScreenState extends State<AllReportsScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedFilter = 'All';

  final List<Map<String, dynamic>> reports = [
    {
      'title': 'Damaged Road',
      'category': 'Roads & Infrastructure',
      'location': 'Ward area',
      'status': 'Pending',
      'date': '24 Nov 2026',
      'icon': Icons.add_road_rounded,
      'color': const Color(0xFFD18A24),
      'light': const Color(0xFFFFF2DE),
    },
    {
      'title': 'Water Supply Problem',
      'category': 'Water Supply',
      'location': 'Ward area',
      'status': 'In Progress',
      'date': '23 Nov 2026',
      'icon': Icons.water_drop_rounded,
      'color': const Color(0xFF477FC0),
      'light': const Color(0xFFEAF2FC),
    },
    {
      'title': 'Garbage Collection Issue',
      'category': 'Waste Management',
      'location': 'Ward area',
      'status': 'Resolved',
      'date': '22 Nov 2026',
      'icon': Icons.delete_outline_rounded,
      'color': reportGreen,
      'light': const Color(0xFFE2F3E9),
    },
    {
      'title': 'Streetlight Not Working',
      'category': 'Electricity',
      'location': 'Ward area',
      'status': 'Pending',
      'date': '21 Nov 2026',
      'icon': Icons.lightbulb_outline_rounded,
      'color': const Color(0xFF8055B1),
      'light': const Color(0xFFF0E9F8),
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredReports {
    return reports.where((report) {
      final query = searchController.text.toLowerCase();

      final matchesSearch =
          report['title'].toString().toLowerCase().contains(query) ||
              report['category'].toString().toLowerCase().contains(query) ||
              report['location'].toString().toLowerCase().contains(query);

      final matchesFilter =
          selectedFilter == 'All' ||
              report['status'] == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int countStatus(String status) {
    return reports.where((report) => report['status'] == status).length;
  }

  Future<void> openReport(Map<String, dynamic> report) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportDetailsScreen(
          title: report['title'],
          category: report['category'],
          location: report['location'],
          status: report['status'],
          date: report['date'],
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        report['status'] = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final visibleReports = filteredReports;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final textColor = colors.onSurface;
        final mutedColor = colors.onSurfaceVariant;
        final cardColor = colors.surface;
        final borderColor = colors.outlineVariant;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                // HEADER
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 15, 20, 12),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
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
                            borderRadius: BorderRadius.circular(14),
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
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                reportText('Manage community complaints'),
                                style: TextStyle(
                                  color: mutedColor,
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

                // SUMMARY BANNER
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(20, 15, 20, 20),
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
                          color: reportGreen.withValues(alpha: 0.17),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                reportText('Total complaints received'),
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
                            color: Colors.white.withValues(alpha: 0.15),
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
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: SummaryCard(
                            title: 'Pending',
                            value: countStatus('Pending').toString(),
                            color: const Color(0xFFD18A24),
                            light: const Color(0xFFFFF2DE),
                            icon: Icons.schedule_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SummaryCard(
                            title: 'In Progress',
                            value: countStatus('In Progress').toString(),
                            color: const Color(0xFF8055B1),
                            light: const Color(0xFFF0E9F8),
                            icon: Icons.autorenew_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SummaryCard(
                            title: 'Resolved',
                            value: countStatus('Resolved').toString(),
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
                    padding: const EdgeInsets.fromLTRB(20, 25, 20, 18),
                    child: TextField(
                      controller: searchController,
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: reportText('Search complaints...'),
                        hintStyle: TextStyle(
                          color: mutedColor,
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: reportGreen,
                        ),
                        suffixIcon: searchController.text.isNotEmpty
                            ? IconButton(
                          onPressed: () {
                            searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                            : null,
                        filled: true,
                        fillColor: cardColor,
                        contentPadding:
                        const EdgeInsets.symmetric(vertical: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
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
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      children: [
                        'All',
                        'Pending',
                        'In Progress',
                        'Resolved',
                      ].map((filter) {
                        final selected = selectedFilter == filter;

                        return Padding(
                          padding: const EdgeInsets.only(right: 9),
                          child: ChoiceChip(
                            label: Text(reportText(filter)),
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
                              color: selected ? reportGreen : borderColor,
                            ),
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : textColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                // COMPLAINT LIST TITLE
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 25, 20, 13),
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
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final report = visibleReports[index];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 13),
                            child: ReportCard(
                              report: report,
                              onTap: () => openReport(report),
                            ),
                          );
                        },
                        childCount: visibleReports.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// SUMMARY CARD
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
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            height: 35,
            width: 35,
            decoration: BoxDecoration(
              color: isDark ? colors.surfaceContainerHighest : light,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 19),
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

// REPORT CARD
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
            border: Border.all(color: colors.outlineVariant),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reportText(report['title']),
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          reportText(report['category']),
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
              const SizedBox(height: 15),
              Divider(height: 1, color: colors.outlineVariant),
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
                      reportText(report['location']),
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
                    report['date'],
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
                        Icon(Icons.circle, color: color, size: 8),
                        const SizedBox(width: 6),
                        Text(
                          reportText(report['status']),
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
                  const SizedBox(width: 5),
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
