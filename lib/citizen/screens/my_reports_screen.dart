
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../shared/models/report_model.dart';
import '../../shared/services/report_service.dart';
import '../../shared/widgets/status_chip.dart';

import 'report_detail_screen.dart';
import 'report_screen.dart';

const Color citizenGreen = Color(0xFF07845B);
const Color citizenInk = Color(0xFF19352A);
const Color citizenCream = Color(0xFFF7F8F3);
const Color citizenMuted = Color(0xFF89968E);

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  late Future<List<ReportModel>> reportsFuture;

  String selectedFilter = 'All';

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
    reportsFuture = ReportService().myReports(
      FirebaseAuth.instance.currentUser?.uid ?? '',
    ).first;
  }

  Future<void> _refreshReports() async {
    setState(() {
      _loadReports();
    });

    await reportsFuture;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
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
        title: const Text(
          'My Reports',
          style: TextStyle(
            color: citizenInk,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh reports',
            onPressed: _refreshReports,
            icon: const Icon(
              Icons.refresh,
              color: citizenInk,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: citizenGreen,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ReportScreen(),
            ),
          );

          if (mounted) {
            _refreshReports();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('New Report'),
      ),
      body: FutureBuilder<List<ReportModel>>(
        future: reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 45,
                      color: citizenMuted,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load reports.',
                      style: TextStyle(
                        color: citizenInk,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: citizenMuted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: _refreshReports,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: citizenGreen,
              ),
            );
          }

          final reports = snapshot.data ?? [];

          final pending = reports
              .where((r) => r.status.toLowerCase() == 'pending')
              .length;

          final inProgress = reports.where((r) {
            final status = r.status.toLowerCase();
            return status == 'in progress' ||
                status == 'in_progress' ||
                status == 'task assigned' ||
                status == 'task completed – awaiting verification';
          }).length;

          final resolved = reports
              .where((r) => r.status.toLowerCase() == 'resolved')
              .length;

          final query = _searchController.text.toLowerCase();

          final filteredReports = reports.where((report) {
            final matchesSearch =
                report.title.toLowerCase().contains(query) ||
                    report.category.toLowerCase().contains(query) ||
                    report.location.toLowerCase().contains(query);

            final normalizedStatus = report.status.toLowerCase();
            final matchesFilter = selectedFilter == 'All' ||
                normalizedStatus == selectedFilter.toLowerCase() ||
                (selectedFilter == 'In Progress' &&
                    (normalizedStatus == 'in_progress' ||
                        normalizedStatus == 'task assigned' ||
                        normalizedStatus ==
                            'task completed – awaiting verification'));

            return matchesSearch && matchesFilter;
          }).toList();

          return RefreshIndicator(
            color: citizenGreen,
            onRefresh: _refreshReports,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                _overviewCard(reports.length),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'Pending',
                        pending,
                        Icons.pending_actions_outlined,
                        const Color(0xFFE69A32),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _summaryCard(
                        'In Progress',
                        inProgress,
                        Icons.autorenew,
                        const Color(0xFF3986C8),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _summaryCard(
                        'Resolved',
                        resolved,
                        Icons.check_circle_outline,
                        citizenGreen,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                const Text(
                  'Find Your Reports',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: citizenInk,
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search reports...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: citizenMuted,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding:
                    const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                Wrap(
                  spacing: 8,
                  children: filters.map((filter) {
                    final selected = selectedFilter == filter;

                    return ChoiceChip(
                      label: Text(filter),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          selectedFilter = filter;
                        });
                      },
                      selectedColor: citizenGreen,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : citizenInk,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'My Report List',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: citizenInk,
                      ),
                    ),
                    Text(
                      '${filteredReports.length} results',
                      style: const TextStyle(
                        color: citizenMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                if (filteredReports.isEmpty)
                  _emptyState(
                    reports.isEmpty
                        ? 'No reports submitted yet.'
                        : 'No matching reports found.',
                    reports.isEmpty
                        ? 'Your submitted reports will appear here.'
                        : 'Try another search or status filter.',
                  )
                else
                  ...filteredReports.map(
                        (report) => Padding(
                      padding: const EdgeInsets.only(bottom: 13),
                      child: _reportCard(context, report),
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF087B55),
            Color(0xFF16A575),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'REPORT OVERVIEW',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$total',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Total reports submitted',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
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
        horizontal: 10,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 10),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: citizenInk,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: citizenMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportCard(BuildContext context, ReportModel report) {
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
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    report.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: citizenInk,
                    ),
                  ),
                ),
                StatusChip(status: report.status),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              report.category,
              style: const TextStyle(
                color: citizenGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 17,
                  color: citizenMuted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    report.location,
                    style: const TextStyle(
                      fontSize: 12,
                      color: citizenInk,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: citizenMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  report.createdAt == null
                      ? 'Date: Processing'
                      : DateFormat('d MMM yyyy')
                      .format(report.createdAt!),
                  style: const TextStyle(
                    fontSize: 12,
                    color: citizenMuted,
                  ),
                ),
                const Spacer(),
                const Text(
                  'View Details',
                  style: TextStyle(
                    color: citizenGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: citizenGreen,
                  size: 19,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.assignment_outlined,
            size: 55,
            color: citizenMuted,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: citizenInk,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: citizenMuted,
            ),
          ),
        ],
      ),
    );
  }
}
