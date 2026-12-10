
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../shared/models/report_model.dart';
import '../../shared/services/report_service.dart';
import '../../shared/widgets/status_chip.dart';

import 'report_detail_screen.dart';
import 'report_screen.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  static const Color citizenGreen = Color(0xFF087F5B);
  static const Color citizenInk = Color(0xFF064E3B);
  static const Color citizenCream = Color(0xFFF7FAF8);
  static const Color citizenMuted = Color(0xFF718078);
  static const Color citizenBorder = Color(0xFFE5ECE8);

  final TextEditingController searchController = TextEditingController();

  late Future<List<ReportModel>> reportsFuture;

  String selectedFilter = 'All';
  String searchQuery = '';

  final List<String> filters = [
    'All',
    'Pending',
    'In Progress',
    'Resolved',
  ];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() {
    reportsFuture = ReportService()
        .myReports(FirebaseAuth.instance.currentUser?.uid ?? '')
        .first;
  }

  Future<void> _refreshReports() async {
    setState(() {
      _loadReports();
    });

    await reportsFuture;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: citizenCream,
        body: Center(
          child: Text('Please sign in first.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: citizenCream,
      appBar: AppBar(
        backgroundColor: citizenCream,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'My Reports',
          style: TextStyle(
            color: citizenInk,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _refreshReports,
            icon: const Icon(
              Icons.refresh_rounded,
              color: citizenGreen,
            ),
            tooltip: 'Refresh reports',
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: citizenGreen,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Report',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ReportScreen(),
            ),
          );

          if (mounted) {
            setState(() {
              _loadReports();
            });
          }
        },
      ),
      body: FutureBuilder<List<ReportModel>>(
        future: reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _errorState(snapshot.error.toString());
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: citizenGreen,
              ),
            );
          }

          final reports = snapshot.data ?? [];

          final pendingCount = reports.where((report) {
            return report.status.toLowerCase() == 'pending';
          }).length;

          final inProgressCount = reports.where((report) {
            final status = report.status.toLowerCase();

            return status == 'in progress' ||
                status == 'in_progress' ||
                status == 'task assigned' ||
                status == 'task completed – awaiting verification' ||
                status == 'completed - awaiting verification';
          }).length;

          final resolvedCount = reports.where((report) {
            return report.status.toLowerCase() == 'resolved';
          }).length;

          final filteredReports = reports.where((report) {
            final status = report.status.toLowerCase();

            final matchesSearch =
                report.title.toLowerCase().contains(searchQuery) ||
                    report.category.toLowerCase().contains(searchQuery) ||
                    report.location.toLowerCase().contains(searchQuery);

            bool matchesFilter = selectedFilter == 'All';

            if (selectedFilter == 'Pending') {
              matchesFilter = status == 'pending';
            } else if (selectedFilter == 'In Progress') {
              matchesFilter = status == 'in progress' ||
                  status == 'in_progress' ||
                  status == 'task assigned' ||
                  status == 'task completed – awaiting verification' ||
                  status == 'completed - awaiting verification';
            } else if (selectedFilter == 'Resolved') {
              matchesFilter = status == 'resolved';
            }

            return matchesSearch && matchesFilter;
          }).toList();

          return RefreshIndicator(
            color: citizenGreen,
            onRefresh: _refreshReports,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _overviewCard(reports.length),
                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'Pending',
                        pendingCount,
                        Icons.hourglass_top_rounded,
                        const Color(0xFFE59B32),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _summaryCard(
                        'In Progress',
                        inProgressCount,
                        Icons.autorenew_rounded,
                        const Color(0xFF3988C9),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _summaryCard(
                        'Resolved',
                        resolvedCount,
                        Icons.check_circle_outline_rounded,
                        citizenGreen,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text(
                  'Your Submissions',
                  style: TextStyle(
                    color: citizenInk,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.trim().toLowerCase();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search reports...',
                    hintStyle: const TextStyle(
                      color: citizenMuted,
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: citizenMuted,
                    ),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                      onPressed: () {
                        searchController.clear();
                        setState(() {
                          searchQuery = '';
                        });
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        color: citizenMuted,
                      ),
                    )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: citizenBorder,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: citizenBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: citizenGreen,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: filters.map((filter) {
                      final isSelected = selectedFilter == filter;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              selectedFilter = filter;
                            });
                          },
                          showCheckmark: false,
                          backgroundColor: Colors.white,
                          selectedColor: citizenGreen,
                          side: BorderSide(
                            color: isSelected
                                ? citizenGreen
                                : citizenBorder,
                          ),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : citizenInk,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 18),

                if (filteredReports.isEmpty)
                  _emptyState()
                else
                  ...filteredReports.map(
                        (report) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _reportCard(report),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _overviewCard(int total) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF087F5B),
            Color(0xFF16A575),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: citizenGreen.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'REPORT OVERVIEW',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$total',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Total reports submitted by you',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
      String label,
      int count,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: citizenBorder),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 23),
          const SizedBox(height: 10),
          Text(
            '$count',
            style: const TextStyle(
              color: citizenInk,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: citizenMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportCard(ReportModel report) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReportDetailsScreen(report: report),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: citizenBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    report.title,
                    style: const TextStyle(
                      color: citizenInk,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusChip(status: report.status),
              ],
            ),
            const SizedBox(height: 10),

            Text(
              report.category,
              style: const TextStyle(
                color: citizenGreen,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: citizenMuted,
                  size: 16,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    report.location,
                    style: const TextStyle(
                      color: citizenMuted,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),

            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  color: citizenMuted,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    report.createdAt != null
                        ? DateFormat('dd MMM yyyy')
                        .format(report.createdAt!)
                        : 'Date unavailable',
                    style: const TextStyle(
                      color: citizenMuted,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Text(
                  'View Details',
                  style: TextStyle(
                    color: citizenGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 11,
                  color: citizenGreen,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 38,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: citizenBorder),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: citizenGreen.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.assignment_outlined,
              color: citizenGreen,
              size: 35,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No reports found',
            style: TextStyle(
              color: citizenInk,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            searchQuery.isNotEmpty || selectedFilter != 'All'
                ? 'Try changing your search or filter.'
                : 'You have not submitted any reports yet.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: citizenMuted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: citizenMuted,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to load reports.',
              style: TextStyle(
                color: citizenInk,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: citizenMuted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _loadReports();
                });
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: citizenGreen,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
