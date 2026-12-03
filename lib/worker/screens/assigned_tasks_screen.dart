
import 'package:flutter/material.dart';

import 'task_details_screen.dart';

class WorkerAssignedTasksScreen extends StatefulWidget {
  const WorkerAssignedTasksScreen({super.key});

  @override
  State<WorkerAssignedTasksScreen> createState() =>
      _WorkerAssignedTasksScreenState();
}

class _WorkerAssignedTasksScreenState
    extends State<WorkerAssignedTasksScreen> {
  static const Color primaryGreen = Color(0xFF07834B);
  static const Color darkGreen = Color(0xFF075B38);
  static const Color backgroundColor = Color(0xFFF6F8F7);
  static const Color textColor = Color(0xFF202B25);

  String selectedFilter = 'All';

  final List<Map<String, String>> tasks = [
    {
      'title': 'Street Cleaning',
      'category': 'Sanitation',
      'location': 'Ward 1, Main Road',
      'status': 'Pending',
      'description':
      'Clean the roadside area and remove collected waste.',
    },
    {
      'title': 'Streetlight Repair',
      'category': 'Maintenance',
      'location': 'Ward 1, Community Road',
      'status': 'In Progress',
      'description':
      'Inspect and repair the damaged streetlight.',
    },
    {
      'title': 'Drainage Cleaning',
      'category': 'Drainage',
      'location': 'Ward 1, Local Area',
      'status': 'Completed',
      'description':
      'Clean the blocked drainage system.',
    },
  ];

  List<Map<String, String>> get filteredTasks {
    if (selectedFilter == 'All') return tasks;

    return tasks
        .where((task) => task['status'] == selectedFilter)
        .toList();
  }

  void _openTaskDetails(Map<String, String> task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WorkerTaskDetailsScreen(
          title: task['title'] ?? '',
          category: task['category'] ?? '',
          location: task['location'] ?? '',
          status: task['status'] ?? 'Pending',
          description: task['description'] ?? '',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedTasks = filteredTasks;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        title: const Text(
          'My Assigned Tasks',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: textColor),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TASK MANAGEMENT',
                style: TextStyle(
                  color: primaryGreen,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your assigned work',
                style: TextStyle(
                  color: textColor,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'View and manage community tasks assigned to you.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),

              // Task filters
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('All'),
                    _buildFilterChip('Pending'),
                    _buildFilterChip('In Progress'),
                    _buildFilterChip('Completed'),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TASK LIST',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    '${displayedTasks.length} tasks',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              if (displayedTasks.isEmpty)
                _buildEmptyState()
              else
                ...displayedTasks.map(
                      (task) => _buildTaskCard(task),
                ),

              const SizedBox(height: 20),

              // Reminder
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4EE),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: darkGreen,
                      size: 21,
                    ),
                    SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        'Remember to update your task status after completing your assigned work.',
                        style: TextStyle(
                          color: darkGreen,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final bool isSelected = selectedFilter == label;

    return Padding(
      padding: const EdgeInsets.only(right: 9),
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = label;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isSelected ? primaryGreen : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? primaryGreen
                  : Colors.grey.shade300,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? Colors.white
                  : Colors.grey.shade700,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(Map<String, String> task) {
    final status = task['status'] ?? 'Pending';

    Color statusColor;

    if (status == 'Completed') {
      statusColor = primaryGreen;
    } else if (status == 'In Progress') {
      statusColor = const Color(0xFF3985C8);
    } else {
      statusColor = const Color(0xFFE2A02D);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () => _openTaskDetails(task),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        task['title'] ?? '',
                        style: const TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  task['description'] ?? '',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Icon(
                      Icons.category_outlined,
                      color: Colors.grey.shade500,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      task['category'] ?? '',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.location_on_outlined,
                      color: Colors.grey.shade500,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        task['location'] ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 45,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 13),
          const Text(
            'No tasks found',
            style: TextStyle(
              color: textColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'There are no tasks under this status.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
