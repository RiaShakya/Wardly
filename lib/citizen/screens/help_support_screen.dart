import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text(
            'Frequently Asked Questions',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 15),
          _HelpItem(
            question: 'How can I submit a report?',
            answer:
            'Open Report an Issue, enter the issue details, '
                'provide its location and submit your report.',
          ),
          _HelpItem(
            question: 'How can I track my report?',
            answer:
            'Open My Reports to view the status of reports '
                'you have submitted.',
          ),
          _HelpItem(
            question: 'Where can I find ward announcements?',
            answer:
            'Open Ward Notices to view announcements '
                'published by your ward office.',
          ),
          _HelpItem(
            question: 'How can I contact the ward office?',
            answer:
            'Visit the Ward Services section for information '
                'about available municipal services.',
          ),
        ],
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  final String question;
  final String answer;

  const _HelpItem({
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Text(
            answer,
            style: const TextStyle(height: 1.5),
          ),
        ],
      ),
    );
  }
}