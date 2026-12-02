
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'admin_report_details_screen.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String selectedStatus = 'All';
  String searchQuery = '';

  final List<String> statuses = [
    'All',
    'Pending',
    'In Progress',
    'Resolved',
  ];

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return Colors.green;
      case 'in progress':
        return Colors.orange;
      case 'pending':
      default:
        return Colors.red;
    }
  }

  String formatDate(dynamic timestamp) {
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }
    return 'Date unavailable';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        title: const Text(
          'Report Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF087F5B),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reports')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Unable to load reports. Please check your internet connection and Firestore permissions.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF087F5B),
              ),
            );
          }

          final reports = snapshot.data?.docs ?? [];

          final pendingCount = reports.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return (data['status'] ?? 'Pending') == 'Pending';
          }).length;

          final inProgressCount = reports.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return (data['status'] ?? '') == 'In Progress';
          }).length;

          final resolvedCount = reports.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return (data['status'] ?? '') == 'Resolved';
          }).length;

          final filteredReports = reports.where((doc) {
            final data = doc.data() as Map<String, dynamic>;

            final status = (data['status'] ?? 'Pending').toString();
            final title = (data['title'] ?? '').toString().toLowerCase();
            final category =
            (data['category'] ?? '').toString().toLowerCase();
            final location =
            (data['location'] ?? '').toString().toLowerCase();

            final matchesStatus =
                selectedStatus == 'All' || status == selectedStatus;

            final matchesSearch = title.contains(searchQuery) ||
                category.contains(searchQuery) ||
                location.contains(searchQuery);

            return matchesStatus && matchesSearch;
          }).toList();

          return Column(
            children: [
              // Summary cards
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _SummaryCard(
                      title: 'Total',
                      count: reports.length,
                      color: const Color(0xFF087F5B),
                    ),
                    const SizedBox(width: 8),
                    _SummaryCard(
                      title: 'Pending',
                      count: pendingCount,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 8),
                    _SummaryCard(
                      title: 'In Progress',
                      count: inProgressCount,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    _SummaryCard(
                      title: 'Resolved',
                      count: resolvedCount,
                      color: Colors.green,
                    ),
                  ],
                ),
              ),

              // Search field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.toLowerCase().trim();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search title, category or location...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Status filters
              SizedBox(
                height: 42,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: statuses.length,
                  separatorBuilder: (_, __) =>
                  const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final status = statuses[index];
                    final isSelected = selectedStatus == status;

                    return ChoiceChip(
                      label: Text(status),
                      selected: isSelected,
                      selectedColor: const Color(0xFF087F5B),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() {
                          selectedStatus = status;
                        });
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              // Reports heading
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    const Text(
                      'All Reports',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${filteredReports.length} found',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Reports list
              Expanded(
                child: filteredReports.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.assignment_outlined,
                        size: 55,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No reports found',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Try changing your search or filter.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredReports.length,
                  itemBuilder: (context, index) {
                    final doc = filteredReports[index];
                    final data =
                    doc.data() as Map<String, dynamic>;

                    final title =
                    (data['title'] ?? 'Untitled Report').toString();
                    final category =
                    (data['category'] ?? 'Uncategorized').toString();
                    final location =
                    (data['location'] ?? 'Location unavailable')
                        .toString();
                    final description =
                    (data['description'] ?? '').toString();
                    final status =
                    (data['status'] ?? 'Pending').toString();
                    final imageUrl =
                    (data['imageUrl'] ?? '').toString();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 13),
                      color: Colors.white,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () {
                          _showReportDetails(
                            context,
                            data,
                            doc.id,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              // Report thumbnail
                              ClipRRect(
                                borderRadius:
                                BorderRadius.circular(10),
                                child: imageUrl.isNotEmpty
                                    ? Image.network(
                                  imageUrl,
                                  width: 85,
                                  height: 90,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (_, __, ___) =>
                                      _thumbnailPlaceholder(),
                                )
                                    : _thumbnailPlaceholder(),
                              ),

                              const SizedBox(width: 13),

                              // Report information
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            title,
                                            maxLines: 2,
                                            overflow:
                                            TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight:
                                              FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Container(
                                          padding:
                                          const EdgeInsets
                                              .symmetric(
                                            horizontal: 8,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusColor(status)
                                                .withOpacity(0.12),
                                            borderRadius:
                                            BorderRadius.circular(
                                                20),
                                          ),
                                          child: Text(
                                            status,
                                            style: TextStyle(
                                              color:
                                              statusColor(status),
                                              fontSize: 10,
                                              fontWeight:
                                              FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 7),

                                    Text(
                                      category,
                                      style: const TextStyle(
                                        color: Color(0xFF087F5B),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),

                                    const SizedBox(height: 7),

                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on_outlined,
                                          size: 14,
                                          color: Colors.grey,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            location,
                                            maxLines: 1,
                                            overflow:
                                            TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    if (description.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        description,
                                        maxLines: 1,
                                        overflow:
                                        TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.black54,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],

                                    const SizedBox(height: 7),

                                    Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today_outlined,
                                          size: 12,
                                          color: Colors.grey.shade500,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          formatDate(data['createdAt']),
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                        ),
                                        const Spacer(),
                                        const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 12,
                                          color: Color(0xFF087F5B),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _thumbnailPlaceholder() {
    return Container(
      width: 85,
      height: 90,
      color: const Color(0xFFE8F5EF),
      child: const Icon(
        Icons.image_outlined,
        size: 32,
        color: Color(0xFF087F5B),
      ),
    );
  }

  void _showReportDetails(
      BuildContext context,
      Map<String, dynamic> data,
      String reportId,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminReportDetailsScreen(
          report: data,
          reportId: reportId,
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 13,
          horizontal: 4,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.black54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
