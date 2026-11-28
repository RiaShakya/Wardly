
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
      appBar: AppBar(
        title: const Text('Report Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (report.imageUrl != null &&
              report.imageUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(
                report.imageUrl!,
                height: 210,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                const SizedBox(
                  height: 100,
                  child: Center(
                    child: Text('Image unavailable'),
                  ),
                ),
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
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    StatusChip(status: report.status),
                  ],
                ),

                const Divider(height: 28),

                detailRow(
                  Icons.category_outlined,
                  'Category',
                  report.category,
                ),

                detailRow(
                  Icons.location_on_outlined,
                  'Location',
                  report.location,
                ),

                detailRow(
                  Icons.calendar_today_outlined,
                  'Submitted',
                  report.createdAt == null
                      ? 'Processing'
                      : DateFormat('d MMM yyyy, h:mm a')
                      .format(report.createdAt!),
                ),

                detailRow(
                  Icons.tag,
                  'Report ID',
                  report.id,
                ),

                const Divider(height: 25),

                const Text(
                  'Description',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  report.description,
                  style: const TextStyle(height: 1.5),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          buildTimeline(),
        ],
      ),
    );
  }

  Widget detailRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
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
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget buildTimeline() {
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
              final completed = current >= 0 && index <= current;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      completed
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: completed ? Colors.green : Colors.grey,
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
