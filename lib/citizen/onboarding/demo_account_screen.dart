
import 'package:flutter/material.dart';

import '../../shared/theme.dart';
import '../auth/login_screen.dart';


class DemoAccountScreen extends StatelessWidget {
  const DemoAccountScreen({super.key});

  static const accounts = [
    {
      'name': 'Citizen',
      'email': 'aarav@example.com',
      'icon': Icons.person_outline,
      'color': Color(0xFF087A50),
    },
    {
      'name': 'Ward Officer',
      'email': 'officer@wardly.gov.np',
      'icon': Icons.assignment_outlined,
      'color': Color(0xFF3985C8),
    },
    {
      'name': 'Field Worker',
      'email': 'worker@wardly.gov.np',
      'icon': Icons.engineering_outlined,
      'color': Color(0xFFE2A02D),
    },
    {
      'name': 'System Administrator',
      'email': 'admin@wardly.gov.np',
      'icon': Icons.admin_panel_settings_outlined,
      'color': Color(0xFF8B70C8),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
                  ),
                  const Spacer(),
                  const Text(
                    'WARDLY',
                    style: TextStyle(
                      color: kPrimary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  const Text(
                    'PROTOTYPE ACCESS',
                    style: TextStyle(
                      color: kPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.3,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Choose a demo account',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'In the live application, roles are assigned securely by an administrator. These sample accounts are provided only to explore the prototype.',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 22),

                  ...accounts.map((account) {
                    final color = account['color'] as Color;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LoginScreen(
                                initialEmail:
                                account['email'] as String,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: Colors.grey.shade200,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                color.withOpacity(0.1),
                                child: Icon(
                                  account['icon'] as IconData,
                                  color: color,
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      account['name'] as String,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      account['email'] as String,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F5F1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Demonstration data only. Real authentication is still required.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
