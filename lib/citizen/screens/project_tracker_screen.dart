
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../shared/models/project_model.dart';
import '../../shared/services/project_service.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/status_chip.dart';

class ProjectTrackerScreen extends StatelessWidget {
  const ProjectTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Tracker'),
      ),
      body: StreamBuilder<List<ProjectModel>>(
        stream: ProjectService().getProjects(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load projects.'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final projects = snapshot.data!;

          if (projects.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.construction_outlined,
                    size: 65,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text('No development projects available.'),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: projects.length,
            separatorBuilder: (_, __) =>
            const SizedBox(height: 13),
            itemBuilder: (context, index) {
              final project = projects[index];

              final progress =
              (project.progress / 100).clamp(0.0, 1.0);

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (project.imageUrl != null &&
                        project.imageUrl!.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          project.imageUrl!,
                          width: double.infinity,
                          height: 160,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                          const SizedBox.shrink(),
                        ),
                      ),

                    if (project.imageUrl != null &&
                        project.imageUrl!.isNotEmpty)
                      const SizedBox(height: 13),

                    Text(
                      project.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      project.description,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: kPrimary,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            project.location,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        StatusChip(status: project.status),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Project Progress',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${project.progress.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: kPrimary,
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
                        color: kPrimary,
                      ),
                    ),

                    if (project.startDate != null ||
                        project.endDate != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Start: ${project.startDate == null ? '-' : DateFormat('d MMM yyyy').format(project.startDate!)}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      Text(
                        'Expected completion: ${project.endDate == null ? '-' : DateFormat('d MMM yyyy').format(project.endDate!)}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
