
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminReportDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> report;
  final String reportId;

  const AdminReportDetailsScreen({
    super.key,
    required this.report,
    required this.reportId,
  });

  static const Color darkGreen = Color(0xFF102E25);
  static const Color green = Color(0xFF087F5B);
  static const Color lightGreen = Color(0xFFE8F5EF);
  static const Color pageColor = Color(0xFFF3F7F5);
  static const Color textColor = Color(0xFF202B27);

  String formatDate(dynamic timestamp) {
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }

    return 'Date unavailable';
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return const Color(0xFF087F5B);
      case 'in progress':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFFDC5555);
    }
  }

  Widget imagePlaceholder() {
    return Container(
      color: const Color(0xFF1C4034),
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: 65,
          color: Color(0xFFB8D9C8),
        ),
      ),
    );
  }

  Widget sectionTitle(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = report['title']?.toString() ?? 'Untitled Report';
    final category =
        report['category']?.toString() ?? 'Uncategorized';
    final location =
        report['location']?.toString() ?? 'Not specified';
    final description =
        report['description']?.toString() ??
            'No description provided.';
    final status = report['status']?.toString() ?? 'Pending';
    final imageUrl = report['imageUrl']?.toString() ?? '';
    final municipality =
        report['municipality']?.toString() ?? 'Not specified';
    final municipalityId =
        report['municipalityId']?.toString() ?? 'Not available';
    final wardNumber = report['wardNumber']?.toString() ?? '';

    final statusColor = getStatusColor(status);

    return Scaffold(
      backgroundColor: pageColor,
      body: CustomScrollView(
        slivers: [
          // ================= HEADER =================

          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            backgroundColor: darkGreen,
            foregroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              'Report Details',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  imageUrl.isNotEmpty
                      ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        imagePlaceholder(),
                  )
                      : imagePlaceholder(),

                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x33000000),
                          Color(0xCC102E25),
                        ],
                      ),
                    ),
                  ),

                  Positioned(
                    left: 22,
                    right: 22,
                    bottom: 24,
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: green,
                            borderRadius:
                            BorderRadius.circular(30),
                          ),
                          child: const Text(
                            'WARDLY  •  ADMINISTRATION',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Report Overview',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Review the submitted incident information',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ================= REPORT CONTENT =================

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // STATUS AND CATEGORY

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFE5ECE8),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.10),
                            borderRadius:
                            BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.circle,
                                size: 8,
                                color: statusColor,
                              ),
                              const SizedBox(width: 7),
                              Text(
                                status,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Flexible(
                          child: Text(
                            category,
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              color: green,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // REPORT TITLE

                  const Text(
                    'REPORT TITLE',
                    style: TextStyle(
                      fontSize: 11,
                      color: green,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 25,
                      height: 1.25,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),

                  const SizedBox(height: 26),

                  // INCIDENT AREA

                  sectionTitle(
                    'Incident Area',
                    subtitle:
                    'Municipality and ward where the incident occurred',
                  ),

                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: lightGreen,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: green.withOpacity(0.15),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.location_city_outlined,
                                color: green,
                                size: 23,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'MUNICIPALITY',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: green,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    municipality,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),
                        const Divider(
                          color: Color(0xFFD3E5DB),
                          height: 1,
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.location_on_outlined,
                                color: green,
                                size: 23,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'WARD NUMBER',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: green,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  wardNumber.isNotEmpty
                                      ? 'Ward $wardNumber'
                                      : 'Ward not specified',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        Text(
                          'Municipality ID: $municipalityId',
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // LOCATION AND SUBMISSION DATE

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isNarrow = constraints.maxWidth < 360;

                      final locationCard = _InfoCard(
                        icon: Icons.place_outlined,
                        title: 'Location / Landmark',
                        value: location,
                      );

                      final dateCard = _InfoCard(
                        icon: Icons.calendar_month_outlined,
                        title: 'Submitted',
                        value: formatDate(report['createdAt']),
                      );

                      if (isNarrow) {
                        return Column(
                          children: [
                            locationCard,
                            const SizedBox(height: 12),
                            dateCard,
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Expanded(child: locationCard),
                          const SizedBox(width: 12),
                          Expanded(child: dateCard),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 26),

                  // DESCRIPTION

                  sectionTitle(
                    'Description',
                    subtitle: 'Details provided with this report',
                  ),

                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFE5ECE8),
                      ),
                    ),
                    child: Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.7,
                        color: Color(0xFF45534C),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // REPORT ID

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: darkGreen,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.tag,
                              color: Color(0xFF9DD8B9),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'REPORT IDENTIFICATION',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        SelectableText(
                          reportId,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================= INFORMATION CARD =================

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 125),
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE5ECE8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5EF),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF087F5B),
              size: 21,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: Color(0xFF202B27),
            ),
          ),
        ],
      ),
    );
  }
}
