
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../shared/models/report_model.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/status_chip.dart';

class ReportDetailsScreen extends StatelessWidget {
  final ReportModel report;

  const ReportDetailsScreen({
    super.key,
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text('Report Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (report.imageUrl != null &&
              report.imageUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                report.imageUrl!,
                height: 210,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, error, stackTrace) {
                  return const SizedBox(
                    height: 100,
                    child: Center(
                      child: Text('Image unavailable'),
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        report.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    StatusChip(status: report.status),
                  ],
                ),

                const Divider(height: 28),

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
                  Icons.tag,
                  'Report ID',
                  report.id,
                ),

                const Divider(height: 25),

                const Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  report.description,
                  style: const TextStyle(height: 1.6),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          _buildTimeline(),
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
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kPrimary, size: 20),
          const SizedBox(width: 10),
          SizedBox(
            width: 85,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(value),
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

    final current = steps.indexOf(report.status);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Report Status Tracker',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 18),

          if (report.status == 'Rejected')
            const Row(
              children: [
                Icon(Icons.cancel, color: Colors.red),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'This report was rejected by the ward office.',
                  ),
                ),
              ],
            )
          else
            ...List.generate(steps.length, (index) {
              final completed =
                  current >= 0 && index <= current;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Icon(
                      completed
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: completed
                          ? Colors.green
                          : Colors.grey,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      steps[index],
                      style: TextStyle(
                        fontWeight: index == current
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
