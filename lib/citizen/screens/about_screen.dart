import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const Color green = Color(0xFF07834B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Wardly'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const SizedBox(height: 25),
            Container(
              height: 85,
              width: 85,
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(23),
              ),
              child: const Icon(
                Icons.location_city_rounded,
                size: 48,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'WARDLY',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: green,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Smart Ward Management',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Wardly is a ward management platform designed '
                  'to connect citizens with their local ward office. '
                  'It helps citizens submit reports, follow development '
                  'projects and stay informed about ward announcements.',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.7),
            ),
            const Spacer(),
            const Text(
              'Wardly • Citizen Portal',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}