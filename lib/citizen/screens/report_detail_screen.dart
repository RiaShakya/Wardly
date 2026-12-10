
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../shared/models/report_model.dart';
import '../../shared/widgets/status_chip.dart';

class ReportDetailsScreen extends StatelessWidget {
  final ReportModel report;

  const ReportDetailsScreen({
    super.key,
    required this.report,
  });

  static const Color primaryGreen = Color(0xFF087F5B);
  static const Color darkGreen = Color(0xFF064E3B);
  static const Color background = Color(0xFFF7FAF8);
  static const Color secondaryText = Color(0xFF718078);
  static const Color borderColor = Color(0xFFE5ECE8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: darkGreen),
        title: const Text(
          'Report Details',
          style: TextStyle(
            color: darkGreen,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (report.imageUrl != null &&
              report.imageUrl!.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.network(
                report.imageUrl!,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return Container(
                    height: 220,
                    color: Colors.white,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: primaryGreen,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.broken_image_outlined,
                            color: secondaryText,
                            size: 30,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Image unavailable',
                            style: TextStyle(color: secondaryText),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
          ],

          _buildDetailsCard(),

          const SizedBox(height: 18),

          _buildTimeline(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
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
                    color: darkGreen,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(status: report.status),
            ],
          ),

          const SizedBox(height: 18),

          const Divider(color: borderColor, height: 1),

          const SizedBox(height: 18),

          _detailRow(
            Icons.category_outlined,
            'Category',
            report.category,
          ),

          _detailRow(
            Icons.location_on_outlined,
            'Location',
            report.location,
          ),

          _detailRow(
            Icons.calendar_today_outlined,
            'Submitted',
            report.createdAt == null
                ? 'Processing'
                : DateFormat('d MMM yyyy, h:mm a')
                .format(report.createdAt!),
          ),

          _detailRow(
            Icons.tag_rounded,
            'Report ID',
            report.id,
          ),

          const SizedBox(height: 5),

          const Divider(color: borderColor, height: 1),

          const SizedBox(height: 18),

          const Text(
            'Description',
            style: TextStyle(
              color: darkGreen,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            report.description,
            style: const TextStyle(
              color: secondaryText,
              fontSize: 14,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryGreen.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: primaryGreen,
              size: 19,
            ),
          ),

          const SizedBox(width: 12),

          SizedBox(
            width: 78,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                label,
                style: const TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                value,
                style: const TextStyle(
                  color: darkGreen,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    const steps = [
      'Pending',
      'In Progress',
      'Resolved',
    ];

    final status = report.status.trim().toLowerCase();

    final current = _getCurrentStep(status);

    final isRejected = status == 'rejected';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Report Status Tracker',
            style: TextStyle(
              color: darkGreen,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Track the progress of your submitted report.',
            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 22),

          if (isRejected)
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.cancel_rounded,
                  color: Colors.red,
                  size: 23,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This report was rejected by the ward office.',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            )
          else
            ...List.generate(steps.length, (index) {
              final completed = current >= 0 && index <= current;
              final isCurrent = index == current;

              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Icon(
                          completed
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: completed
                              ? primaryGreen
                              : Colors.grey.shade400,
                          size: 23,
                        ),
                        if (index != steps.length - 1)
                          Container(
                            width: 2,
                            height: 27,
                            color: completed
                                ? primaryGreen.withValues(alpha: 0.35)
                                : borderColor,
                          ),
                      ],
                    ),

                    const SizedBox(width: 13),

                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              steps[index],
                              style: TextStyle(
                                color: completed
                                    ? darkGreen
                                    : secondaryText,
                                fontSize: 14,
                                fontWeight: isCurrent
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                              ),
                            ),

                            if (isCurrent) ...[
                              const SizedBox(height: 4),
                              const Text(
                                'Current status',
                                style: TextStyle(
                                  color: primaryGreen,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

          if (current == -1 && !isRejected)
            const Text(
              'Your report is awaiting an update from the ward office.',
              style: TextStyle(
                color: secondaryText,
                fontSize: 12,
                height: 1.5,
              ),
            ),
        ],
      ),
    );
  }

  int _getCurrentStep(String status) {
    if (status == 'pending') {
      return 0;
    }

    if (status == 'in progress' ||
        status == 'in_progress' ||
        status == 'task assigned' ||
        status == 'completed - awaiting verification' ||
        status == 'task completed – awaiting verification') {
      return 1;
    }

    if (status == 'resolved' || status == 'verified') {
      return 2;
    }

    return -1;
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: borderColor),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.025),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }
}
