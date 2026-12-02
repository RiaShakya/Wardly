
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const Color emerald = Color(0xFF087F5B);
const Color darkGreen = Color(0xFF075B43);
const Color pageColor = Color(0xFFF5F8F6);

class AdminProjectsScreen extends StatelessWidget {
  const AdminProjectsScreen({super.key});

  String formatDate(dynamic value) {
    DateTime? date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    }

    if (date == null) return 'Not specified';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  void showProjectDetails(
      BuildContext context,
      Map<String, dynamic> project,
      ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        final progress =
            (project['progress'] as num?)?.toDouble() ?? 0;

        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 25, 22, 30),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: colors.outlineVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                const Icon(
                  Icons.construction_rounded,
                  color: emerald,
                  size: 36,
                ),
                const SizedBox(height: 12),

                Text(
                  project['name'] ?? 'Untitled Project',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 8),

                _detailRow(
                  Icons.category_outlined,
                  'Category',
                  project['category'] ?? 'Not specified',
                ),
                _detailRow(
                  Icons.location_on_outlined,
                  'Location',
                  project['location'] ?? 'Not specified',
                ),
                _detailRow(
                  Icons.location_city_outlined,
                  'Municipality',
                  project['municipality'] ?? 'Not specified',
                ),
                _detailRow(
                  Icons.home_work_outlined,
                  'Ward Number',
                  '${project['wardNumber'] ?? 'Not specified'}',
                ),
                _detailRow(
                  Icons.currency_rupee,
                  'Estimated Budget',
                  'NPR ${project['budget'] ?? 0}',
                ),
                _detailRow(
                  Icons.calendar_today_outlined,
                  'Start Date',
                  formatDate(project['startDate']),
                ),
                _detailRow(
                  Icons.event_outlined,
                  'Completion Date',
                  formatDate(project['endDate']),
                ),
                _detailRow(
                  Icons.flag_outlined,
                  'Status',
                  project['status'] ?? 'Planned',
                ),

                const SizedBox(height: 20),

                Text(
                  'Project Description',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  project['description'] ??
                      'No description available.',
                  style: TextStyle(
                    height: 1.5,
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Project Progress',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      '${progress.toInt()}%',
                      style: const TextStyle(
                        color: emerald,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: (progress / 100).clamp(0.0, 1.0),
                    minHeight: 9,
                    color: emerald,
                    backgroundColor:
                    emerald.withValues(alpha: 0.12),
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: emerald,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                    ),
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

  Widget _detailRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: emerald, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? colors.surface : pageColor,
      appBar: AppBar(
        backgroundColor: isDark ? colors.surface : emerald,
        foregroundColor:
        isDark ? colors.onSurface : Colors.white,
        elevation: 0,
        title: const Text(
          'Development Projects',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('projects')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Unable to load projects. Please check your permissions.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: emerald),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          final projects = docs.map((doc) {
            return {
              ...doc.data(),
              'id': doc.id,
            };
          }).toList();

          final ongoing = projects
              .where((p) => p['status'] == 'Ongoing')
              .length;

          final completed = projects
              .where((p) => p['status'] == 'Completed')
              .length;

          final planned = projects
              .where((p) => p['status'] == 'Planned')
              .length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              18, 20, 18, 30,
            ),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [emerald, darkGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.apartment_rounded,
                      color: Colors.white70,
                      size: 32,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Ward Development Overview',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Projects Across All Wards',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 22,
                      runSpacing: 15,
                      children: [
                        _summary('Total', projects.length),
                        _summary('Ongoing', ongoing),
                        _summary('Completed', completed),
                        _summary('Planned', planned),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              Text(
                'All Development Projects',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 14),

              if (projects.isEmpty)
                Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.business_center_outlined,
                        size: 50,
                        color: emerald,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No projects available yet',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Projects created by approved officers '
                            'will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

              ...projects.map((project) {
                return _projectCard(
                  context,
                  project,
                  isDark,
                  colors,
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _summary(String label, int value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _projectCard(
      BuildContext context,
      Map<String, dynamic> project,
      bool isDark,
      ColorScheme colors,
      ) {
    final progress =
        (project['progress'] as num?)?.toDouble() ?? 0;

    final status = project['status'] ?? 'Planned';

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: colors.surface,
      elevation: isDark ? 0 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: BorderSide(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () => showProjectDetails(context, project),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: emerald.withValues(
                        alpha: isDark ? 0.18 : 0.10,
                      ),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.construction_rounded,
                      color: emerald,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          project['name'] ?? 'Untitled Project',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          project['municipality'] ??
                              'Municipality not specified',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 15,
                    color: emerald,
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Text(
                'Ward ${project['wardNumber'] ?? 'N/A'}'
                    ' • ${project['location'] ?? 'Location not specified'}',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 14),

              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    status,
                    style: const TextStyle(
                      color: emerald,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '${progress.toInt()}% completed',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 9),

              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: (progress / 100).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor:
                  emerald.withValues(alpha: 0.12),
                  color: emerald,
                ),
              ),

              const SizedBox(height: 13),

              Row(
                children: [
                  const Icon(
                    Icons.currency_rupee,
                    size: 16,
                    color: emerald,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'NPR ${project['budget'] ?? 0}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: colors.onSurface,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'View Details',
                    style: TextStyle(
                      color: emerald,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
