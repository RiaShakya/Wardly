
import 'package:flutter/material.dart';

import '../../shared/models/notification_model.dart';
import '../../shared/services/api_service.dart';

class WorkerNotificationsScreen extends StatefulWidget {
  const WorkerNotificationsScreen({super.key});

  @override
  State<WorkerNotificationsScreen> createState() =>
      _WorkerNotificationsScreenState();
}

class _WorkerNotificationsScreenState
    extends State<WorkerNotificationsScreen> {
  static const Color primaryGreen = Color(0xFF07834B);
  static const Color backgroundColor = Color(0xFFF6F8F7);
  static const Color textColor = Color(0xFF202B25);

  List<NotificationModel> notifications = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  // FETCH NOTIFICATIONS FROM SQL SERVER
  Future<void> _loadNotifications() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final result = await ApiService.getNotifications();

      if (!mounted) return;

      setState(() {
        notifications = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  // FORMAT NOTIFICATION DATE
  String _formatTime(DateTime? createdAt) {
    if (createdAt == null) {
      return 'Recently';
    }

    final date = createdAt.toLocal();
    final now = DateTime.now();

    final notificationDate =
    DateTime(date.year, date.month, date.day);

    final today = DateTime(now.year, now.month, now.day);

    final difference = today.difference(notificationDate).inDays;

    if (difference == 0) {
      return 'Today';
    }

    if (difference == 1) {
      return 'Yesterday';
    }

    if (difference < 7) {
      return '$difference days ago';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  // SELECT ICON AND COLOR BASED ON NOTIFICATION TYPE
  IconData _getNotificationIcon(NotificationModel notification) {
    final content =
    '${notification.type ?? ''} ${notification.title}'
        .toLowerCase();

    if (content.contains('assign') ||
        content.contains('task')) {
      return Icons.assignment_outlined;
    }

    if (content.contains('complete') ||
        content.contains('verified') ||
        content.contains('resolved')) {
      return Icons.check_circle_outline;
    }

    return Icons.notifications_active_outlined;
  }

  Color _getNotificationColor(NotificationModel notification) {
    final content =
    '${notification.type ?? ''} ${notification.title}'
        .toLowerCase();

    if (content.contains('assign') ||
        content.contains('task')) {
      return const Color(0xFF3985C8);
    }

    if (content.contains('complete') ||
        content.contains('verified') ||
        content.contains('resolved')) {
      return primaryGreen;
    }

    return const Color(0xFFE2A02D);
  }

  // BUILD NOTIFICATION CARDS
  Widget _buildNotificationCard(
      NotificationModel notification) {
    final color = _getNotificationColor(notification);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              _getNotificationIcon(notification),
              color: color,
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  notification.message,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatTime(notification.createdAt),
                  style: const TextStyle(
                    color: primaryGreen,
                    fontSize: 10,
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
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Notifications',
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
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'STAY UPDATED',
                style: TextStyle(
                  color: primaryGreen,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your notifications',
                style: TextStyle(
                  color: textColor,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Stay informed about your assigned work.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 23),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'RECENT ACTIVITY',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    '${notifications.length} notifications',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // LOADING
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: primaryGreen,
                    ),
                  ),
                )

              // ERROR
              else if (errorMessage != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 25,
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.grey.shade500,
                          size: 35,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: _loadNotifications,
                          child: const Text(
                            'Try Again',
                            style: TextStyle(
                              color: primaryGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )

              // EMPTY NOTIFICATIONS
              else if (notifications.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 35,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.notifications_none,
                            color: Colors.grey.shade400,
                            size: 42,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No notifications yet.',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )

                // ACTUAL SQL NOTIFICATIONS
                else
                  ...notifications.map(
                        (notification) =>
                        _buildNotificationCard(notification),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
