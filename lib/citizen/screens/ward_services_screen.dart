
import 'package:flutter/material.dart';

import '../../shared/theme.dart';

class WardService {
  final String name;
  final IconData icon;
  final String description;

  const WardService(this.name, this.icon, this.description);
}

class WardServicesScreen extends StatelessWidget {
  const WardServicesScreen({super.key});

  static const List<WardService> services = [
    WardService(
      'Birth Registration',
      Icons.child_care,
      'Register a birth at the ward office. Bring the hospital record and parents’ citizenship copies.',
    ),
    WardService(
      'Marriage Registration',
      Icons.favorite_outline,
      'Register a marriage. Bring citizenship copies of both partners and witnesses.',
    ),
    WardService(
      'Recommendation Letter',
      Icons.description_outlined,
      'Request an official recommendation letter from the ward chairperson.',
    ),
    WardService(
      'Relationship Certificate',
      Icons.family_restroom,
      'Obtain a certificate proving family relationships. Bring the required citizenship copies.',
    ),
    WardService(
      'Migration Certificate',
      Icons.swap_horiz,
      'Apply for documentation when moving residence between wards or municipalities.',
    ),
    WardService(
      'Tax & Fee Payment',
      Icons.payments_outlined,
      'Pay property, business and other applicable local fees at the ward office.',
    ),
  ];

  void showDetails(BuildContext context, WardService service) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  service.icon,
                  color: kPrimary,
                  size: 40,
                ),
                const SizedBox(height: 15),
                Text(
                  service.name,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  service.description,
                  style: const TextStyle(height: 1.5),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Visit: Ward No. 8 Office, Mahalaxmi Municipality',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: kPrimary,
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ward Services'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: services.length,
        separatorBuilder: (_, __) =>
        const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final service = services[index];

          return InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: () => showDetails(context, service),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: cardDecoration(),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      service.icon,
                      color: kPrimary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      service.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
