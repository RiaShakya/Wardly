
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../shared/models/project_model.dart';
import '../../shared/services/project_service.dart';
import '../../shared/widgets/status_chip.dart';

const Color projectGreen = Color(0xFF07845B);
const Color projectInk = Color(0xFF19352A);
const Color projectCream = Color(0xFFF7F8F3);
const Color projectMuted = Color(0xFF89968E);

class ProjectTrackerScreen extends StatefulWidget {
  const ProjectTrackerScreen({super.key});

  @override
  State<ProjectTrackerScreen> createState() =>
      _ProjectTrackerScreenState();
}

class _ProjectTrackerScreenState
    extends State<ProjectTrackerScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  String selectedFilter = 'All';

  final List<String> filters = [
    'All',
    'Planned',
    'Ongoing',
    'Completed',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in first.')),
      );
    }

    return Scaffold(
      backgroundColor: projectCream,
      appBar: AppBar(
        backgroundColor: projectCream,
        elevation: 0,
        title: const Text(
          'Project Tracker',
          style: TextStyle(
            color: projectInk,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<List<ProjectModel>>(
        stream: ProjectService().getCitizenProjects(user.uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Unable to load projects. Please try again.',
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: projectGreen,
              ),
            );
          }

          final projects = snapshot.data ?? [];

          final planned = projects
              .where((p) => p.status.toLowerCase() == 'planned')
              .length;

          final ongoing = projects.where((p) {
            final status = p.status.toLowerCase();
            return status == 'ongoing' ||
                status == 'in progress';
          }).length;

          final completed = projects
              .where((p) => p.status.toLowerCase() == 'completed')
              .length;

          final query = _searchController.text.toLowerCase();

          final filteredProjects = projects.where((project) {
            final matchesSearch =
                project.title.toLowerCase().contains(query) ||
                    project.description.toLowerCase().contains(query) ||
                    project.location.toLowerCase().contains(query);

            final status = project.status.toLowerCase();

            final matchesFilter = selectedFilter == 'All' ||
                status == selectedFilter.toLowerCase() ||
                (selectedFilter == 'Ongoing' &&
                    status == 'in progress');

            return matchesSearch && matchesFilter;
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            children: [
              _overviewCard(projects.length),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _summaryCard(
                      'Planned',
                      planned,
                      Icons.event_note_outlined,
                      const Color(0xFFE69A32),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _summaryCard(
                      'Ongoing',
                      ongoing,
                      Icons.construction_outlined,
                      const Color(0xFF3986C8),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _summaryCard(
                      'Completed',
                      completed,
                      Icons.check_circle_outline,
                      projectGreen,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              const Text(
                'Ward Development Projects',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: projectInk,
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search projects...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: projectMuted,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                  const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Wrap(
                spacing: 8,
                children: filters.map((filter) {
                  final selected = selectedFilter == filter;

                  return ChoiceChip(
                    label: Text(filter),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        selectedFilter = filter;
                      });
                    },
                    selectedColor: projectGreen,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected
                          ? Colors.white
                          : projectInk,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide.none,
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Project List',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: projectInk,
                    ),
                  ),
                  Text(
                    '${filteredProjects.length} results',
                    style: const TextStyle(
                      color: projectMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (filteredProjects.isEmpty)
                _emptyState(
                  projects.isEmpty
                      ? 'No development projects available.'
                      : 'No matching projects found.',
                  projects.isEmpty
                      ? 'Ward development updates will appear here.'
                      : 'Try another search or status filter.',
                )
              else
                ...filteredProjects.map(
                      (project) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _projectCard(project),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _overviewCard(int total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF087B55),
            Color(0xFF16A575),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PROJECT OVERVIEW',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$total',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Development projects in your ward',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
      String label,
      int count,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 10),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: projectInk,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: projectMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _projectCard(ProjectModel project) {
    final progress =
    (project.progress / 100).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (project.imageUrl != null &&
              project.imageUrl!.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Image.network(
                project.imageUrl!,
                width: double.infinity,
                height: 165,
                fit: BoxFit.cover,
                errorBuilder: (_, error, stackTrace) {
                  return Container(
                    height: 100,
                    alignment: Alignment.center,
                    color: projectCream,
                    child: const Text('Image unavailable'),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
          ],

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  project.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: projectInk,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(status: project.status),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            project.description,
            style: const TextStyle(
              color: Color(0xFF68766E),
              height: 1.5,
            ),
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: projectGreen,
                size: 17,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  project.location,
                  style: const TextStyle(
                    fontSize: 12,
                    color: projectInk,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Project Progress',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: projectInk,
                ),
              ),
              Text(
                '${project.progress.toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: projectGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: Colors.grey.shade200,
              color: projectGreen,
            ),
          ),

          if (project.startDate != null ||
              project.endDate != null) ...[
            const SizedBox(height: 15),
            const Divider(),
            const SizedBox(height: 8),
            _dateRow('Start Date', project.startDate),
            const SizedBox(height: 7),
            _dateRow(
              'Expected Completion',
              project.endDate,
            ),
          ],
        ],
      ),
    );
  }

  Widget _dateRow(String label, DateTime? date) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: projectMuted,
            fontSize: 12,
          ),
        ),
        Text(
          date == null
              ? '-'
              : DateFormat('d MMM yyyy').format(date),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: projectInk,
          ),
        ),
      ],
    );
  }

  Widget _emptyState(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.construction_outlined,
            size: 55,
            color: projectMuted,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: projectInk,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: projectMuted),
          ),
        ],
      ),
    );
  }
}
