
import 'package:flutter/material.dart';

import '../../shared/models/worker_task_model.dart';
import '../../shared/services/api_service.dart';

import 'assigned_tasks_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import '../widgets/bottom_nav.dart';

class WorkerHomeScreen extends StatefulWidget {
  const WorkerHomeScreen({super.key});

  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  static const Color primaryGreen = Color(0xFF07834B);
  static const Color darkGreen = Color(0xFF075B38);
  static const Color backgroundColor = Color(0xFFF6F8F7);
  static const Color textColor = Color(0xFF202B25);

  late Future<List<WorkerTaskModel>> _tasksFuture;

  @override
  void initState() {
    super.initState();
    _tasksFuture = _loadTasks();
  }

  // Retrieve tasks from SQL Server through the backend.
  Future<List<WorkerTaskModel>> _loadTasks() async {
    final result = await ApiService.getMyWorkerTasks();

    return result.map((item) {
      return WorkerTaskModel.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  // Refresh tasks.
  Future<void> _refreshTasks() async {
    final future = _loadTasks();

    setState(() {
      _tasksFuture = future;
    });

    await future;
  }

  void _openPage(BuildContext context, int index) {
    Widget? page;

    switch (index) {
      case 1:
        page = const WorkerAssignedTasksScreen();
        break;
      case 2:
        page = const WorkerNotificationsScreen();
        break;
      case 3:
        page = const WorkerProfileScreen();
        break;
    }

    if (page != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => page!,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: FutureBuilder<List<WorkerTaskModel>>(
          future: _tasksFuture,
          builder: (context, snapshot) {
            final tasks = snapshot.data ?? [];

            final pendingCount = tasks
                .where((task) => task.isAssigned)
                .length;

            final progressCount = tasks
                .where((task) => task.isInProgress)
                .length;

            final completedCount = tasks
                .where((task) => task.isCompleted)
                .length;

            return RefreshIndicator(
              color: primaryGreen,
              onRefresh: _refreshTasks,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HEADER
                    Row(
                      children: [
                        Container(
                          height: 48,
                          width: 48,
                          decoration: BoxDecoration(
                            color: primaryGreen.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.engineering_outlined,
                            color: primaryGreen,
                            size: 27,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'WARDLY',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: primaryGreen,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'FIELD WORKER PORTAL',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _openPage(context, 2),
                          icon: const Icon(
                            Icons.notifications_none_rounded,
                            color: textColor,
                            size: 27,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // GREETING
                    const Text(
                      'Hello, Field Worker!',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Here is your work summary for today.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 23),

                    // SUMMARY CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(21),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [primaryGreen, darkGreen],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(23),
                        boxShadow: [
                          BoxShadow(
                            color: primaryGreen.withValues(alpha: 0.20),
                            blurRadius: 15,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'MY ASSIGNED WORK',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (snapshot.connectionState ==
                              ConnectionState.waiting)
                            const SizedBox(
                              height: 42,
                              width: 42,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            )
                          else
                            Text(
                              snapshot.hasError ? '--' : '${tasks.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          const Text(
                            'Total assigned tasks',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            height: 1,
                            color: Colors.white24,
                          ),
                          const SizedBox(height: 15),
                          const Row(
                            children: [
                              Icon(
                                Icons.assignment_turned_in_outlined,
                                color: Colors.white,
                                size: 19,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Manage your assigned community tasks',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // TASK OVERVIEW
                    const Text(
                      'TASK OVERVIEW',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 14),

                    if (snapshot.hasError)
                      _buildErrorCard(snapshot.error.toString())
                    else ...[
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              title: 'Pending',
                              count: snapshot.connectionState ==
                                  ConnectionState.waiting
                                  ? '...'
                                  : '$pendingCount',
                              icon: Icons.pending_actions_outlined,
                              color: const Color(0xFFE2A02D),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              title: 'In Progress',
                              count: snapshot.connectionState ==
                                  ConnectionState.waiting
                                  ? '...'
                                  : '$progressCount',
                              icon: Icons.autorenew_rounded,
                              color: const Color(0xFF3985C8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              title: 'Completed',
                              count: snapshot.connectionState ==
                                  ConnectionState.waiting
                                  ? '...'
                                  : '$completedCount',
                              icon: Icons.check_circle_outline,
                              color: primaryGreen,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              title: 'Total Tasks',
                              count: snapshot.connectionState ==
                                  ConnectionState.waiting
                                  ? '...'
                                  : '${tasks.length}',
                              icon: Icons.assignment_outlined,
                              color: const Color(0xFF8B70C8),
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 27),

                    // ASSIGNED TASKS HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'MY ASSIGNED TASKS',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                        TextButton(
                          onPressed: () => _openPage(context, 1),
                          child: const Text(
                            'View All',
                            style: TextStyle(
                              color: primaryGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // TASK LIST
                    if (snapshot.connectionState ==
                        ConnectionState.waiting)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(25),
                          child: CircularProgressIndicator(
                            color: primaryGreen,
                          ),
                        ),
                      )
                    else if (snapshot.hasError)
                      _buildErrorCard(
                        'Unable to load your assigned tasks.',
                      )
                    else if (tasks.isEmpty)
                        _buildEmptyTasks()
                      else
                        ...tasks.take(3).map(
                              (task) => _buildTaskCard(task),
                        ),

                    const SizedBox(height: 25),

                    // WORK REMINDER
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF4EE),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: primaryGreen,
                            size: 22,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Remember to update your task status and upload completion photos after finishing assigned work.',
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

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: WorkerBottomNav(
        currentIndex: 0,
        onTap: (index) => _openPage(context, index),
      ),
    );
  }

  // STATISTICS CARD
  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            count,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // TASK CARD
  Widget _buildTaskCard(WorkerTaskModel task) {
    Color statusColor;

    switch (task.status.toLowerCase()) {
      case 'completed':
        statusColor = primaryGreen;
        break;
      case 'in progress':
        statusColor = const Color(0xFF3985C8);
        break;
      default:
        statusColor = const Color(0xFFE2A02D);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  task.status,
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
          if (task.category != null && task.category!.isNotEmpty)
            Text(
              task.category!,
              style: const TextStyle(
                color: primaryGreen,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          if (task.description != null &&
              task.description!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              task.description!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ],
          if (task.location != null &&
              task.location!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    task.location!,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (task.reportId != null) ...[
            const SizedBox(height: 8),
            Text(
              'Report #${task.reportId}',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // EMPTY TASKS
  Widget _buildEmptyTasks() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 27,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 42,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          const Text(
            'No assigned tasks yet',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tasks assigned to you will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // ERROR CARD
  Widget _buildErrorCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Colors.red,
          fontSize: 12,
        ),
      ),
    );
  }
}
