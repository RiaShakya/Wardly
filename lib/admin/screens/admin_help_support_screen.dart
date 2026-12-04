
import 'package:flutter/material.dart';

class AdminHelpSupportScreen extends StatelessWidget {
  const AdminHelpSupportScreen({super.key});

  static const Color green = Color(0xFF087F5B);
  static const Color darkGreen = Color(0xFF102E25);
  static const Color background = Color(0xFFF3F7F5);

  final List<Map<String, String>> faqs = const [
    {
      'question': 'How can I manage user accounts?',
      'answer':
      'Open the Users section from the Admin dashboard. You can view registered citizens and workers, and review officer applications.',
    },
    {
      'question': 'How do I approve an officer?',
      'answer':
      'Open Users and select the officer application you want to review. Check the submitted information before approving or rejecting the application.',
    },
    {
      'question': 'How can I monitor citizen reports?',
      'answer':
      'Open the Reports section to view reports submitted by citizens. You can use the municipality and ward filters to narrow down the displayed reports.',
    },
    {
      'question': 'How do I manage report categories?',
      'answer':
      'Open Manage Categories from the More section. You can manage the categories available to citizens when submitting reports.',
    },
    {
      'question': 'How can I manage municipalities?',
      'answer':
      'Open Manage Municipalities from the More section. This section allows administrators to manage municipality information and ward details.',
    },
    {
      'question': 'Can I edit or delete projects?',
      'answer':
      'The Admin Projects section is currently for viewing project information. Adding, editing and deleting projects are not available in this section.',
    },
  ];

  Widget sectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 4,
        bottom: 12,
        top: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget guideItem(
      IconData icon,
      String title,
      String description,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 19),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: green.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: green,
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.black54,
                    height: 1.5,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget guideCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 19, 16, 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE7EEEA),
        ),
      ),
      child: Column(
        children: [
          guideItem(
            Icons.people_alt_outlined,
            'User Management',
            'View citizens and workers, and review officer applications.',
          ),
          guideItem(
            Icons.report_outlined,
            'Report Management',
            'Monitor citizen reports and filter them by municipality and ward.',
          ),
          guideItem(
            Icons.category_outlined,
            'Category Management',
            'Manage the categories used when citizens submit reports.',
          ),
          guideItem(
            Icons.location_city_outlined,
            'Municipality Management',
            'Manage municipality information and their ward details.',
          ),
          guideItem(
            Icons.apartment_outlined,
            'Project Monitoring',
            'View development projects recorded in the Wardly system.',
          ),
        ],
      ),
    );
  }

  Widget faqCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE7EEEA),
        ),
      ),
      child: Column(
        children: faqs.asMap().entries.map((entry) {
          final index = entry.key;
          final faq = entry.value;

          return Column(
            children: [
              ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 5,
                ),
                childrenPadding: const EdgeInsets.fromLTRB(
                  17,
                  0,
                  17,
                  17,
                ),
                iconColor: green,
                collapsedIconColor: Colors.black45,
                leading: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: green.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.help_outline_rounded,
                    color: green,
                    size: 18,
                  ),
                ),
                title: Text(
                  faq['question']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: darkGreen,
                  ),
                ),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      faq['answer']!,
                      style: const TextStyle(
                        color: Colors.black54,
                        height: 1.6,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              if (index != faqs.length - 1)
                const Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: Color(0xFFE7EEEA),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget contactCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE7EEEA),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: green.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.mail_outline_rounded,
              color: green,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need further assistance?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: darkGreen,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Official support contact details have not been configured yet.',
                  style: TextStyle(
                    color: Colors.black54,
                    height: 1.5,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget aboutCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE7EEEA),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.location_city_rounded,
            color: green,
            size: 34,
          ),
          SizedBox(height: 9),
          Text(
            'WARDLY',
            style: TextStyle(
              color: darkGreen,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              fontSize: 17,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Municipal Community Platform',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 15),
          Divider(color: Color(0xFFE7EEEA)),
          SizedBox(height: 8),
          Text(
            'WARDLY  •  ADMINISTRATION',
            style: TextStyle(
              color: green,
              fontSize: 10,
              letterSpacing: 1.4,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // HEADER
          Container(
            padding: EdgeInsets.only(
              left: 18,
              right: 18,
              top: MediaQuery.of(context).padding.top + 15,
              bottom: 25,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  darkGreen,
                  Color(0xFF176B45),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(26),
                bottomRight: Radius.circular(26),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                      tooltip: 'Back',
                    ),
                    const SizedBox(width: 5),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WARDLY',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Help & Support',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 43,
                      height: 43,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(
                          alpha: 0.13,
                        ),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.support_agent_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                const Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Text(
                    'Find guidance and answers to help you '
                        'manage the Wardly administration panel.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // INTRODUCTION
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF087F5B),
                        Color(0xFF075B43),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(19),
                    boxShadow: [
                      BoxShadow(
                        color: darkGreen.withValues(alpha: 0.10),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.support_agent_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                      SizedBox(height: 13),
                      Text(
                        'How can we help?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Find step-by-step guidance for managing '
                            'users, reports, categories, municipalities '
                            'and development projects.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),

                // ADMIN GUIDE
                sectionTitle(
                  'Admin Guide',
                  subtitle: 'Learn about the main administration features',
                ),
                guideCard(),

                // FAQ
                sectionTitle(
                  'Frequently Asked Questions',
                  subtitle: 'Tap a question to view its answer',
                ),
                faqCard(),

                // CONTACT
                sectionTitle(
                  'Contact Support',
                  subtitle: 'Get assistance with Wardly',
                ),
                contactCard(),

                // ABOUT
                sectionTitle('About Wardly'),
                aboutCard(),

                const SizedBox(height: 24),

                const Center(
                  child: Text(
                    'Wardly Administration',
                    style: TextStyle(
                      color: Colors.black45,
                      fontSize: 11,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

                const SizedBox(height: 15),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
