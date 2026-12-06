
import 'package:flutter/material.dart';

import '../../shared/models/notification_model.dart';
import '../../shared/services/api_service.dart';

class CitizenNotificationsScreen extends StatefulWidget {
  const CitizenNotificationsScreen({super.key});

  static const Color primaryGreen = Color(0xFF07834B);
  static const Color darkGreen = Color(0xFF075B38);

  @override
  State<CitizenNotificationsScreen> createState() =>
      _CitizenNotificationsScreenState();
}

class _CitizenNotificationsScreenState
    extends State<CitizenNotificationsScreen> {
  List<NotificationModel> notifications = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    try {
      final result = await ApiService.getNotifications();

      if (!mounted) return;

      setState(() {
        notifications = result;
        isLoading = false;
        errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = error.toString();
      });
    }
  }

  int get unreadCount =>
      notifications.where((notification) => !notification.isRead).length;

  Future<void> markAsRead(NotificationModel notification) async {
    if (notification.isRead) return;

    try {
      await ApiService.markNotificationAsRead(
        notification.notificationId,
      );

      await loadNotifications();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await ApiService.markAllNotificationsAsRead();
      await loadNotifications();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All notifications marked as read.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  String timeAgo(DateTime? timestamp) {
    if (timestamp == null) return 'Just now';

    final difference =
    DateTime.now().difference(timestamp.toLocal());

    if (difference.inMinutes < 1) return 'Just now';

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    final date = timestamp.toLocal();
    return '${date.day}/${date.month}/${date.year}';
  }

  IconData getIcon(String? type) {
    switch (type) {
      case 'REPORT_SUBMITTED':
        return Icons.report_problem_outlined;
      case 'REPORT_STATUS_UPDATED':
        return Icons.sync_rounded;
      case 'TASK_ASSIGNED':
        return Icons.assignment_ind_outlined;
      case 'TASK_COMPLETED':
        return Icons.task_alt_rounded;
      case 'NOTICE_PUBLISHED':
        return Icons.campaign_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color getColor(String? type) {
    switch (type) {
      case 'REPORT_SUBMITTED':
        return Colors.deepPurple;
      case 'REPORT_STATUS_UPDATED':
        return Colors.blue;
      case 'TASK_ASSIGNED':
        return Colors.orange;
      case 'TASK_COMPLETED':
        return Colors.green;
      case 'NOTICE_PUBLISHED':
        return Colors.deepOrange;
      default:
        return CitizenNotificationsScreen.primaryGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = CitizenNotificationsScreen.primaryGreen;
    const darkGreen = CitizenNotificationsScreen.darkGreen;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: darkGreen,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: markAllAsRead,
              child: const Text(
                'Mark all read',
                style: TextStyle(
                  color: primaryGreen,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: primaryGreen,
        ),
      )
          : errorMessage != null
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Unable to load notifications.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loadNotifications,
              child: const Text('Retry'),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: loadNotifications,
        color: primaryGreen,
        child: notifications.isEmpty
            ? ListView(
          children: [
            const SizedBox(height: 130),
            Center(
              child: Column(
                children: [
                  Container(
                    height: 90,
                    width: 90,
                    decoration: BoxDecoration(
                      color: primaryGreen.withValues(
                        alpha: 0.08,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      size: 45,
                      color: primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'No notifications yet',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Updates about your reports will appear here.',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                18, 18, 18, 12,
              ),
              child: Row(
                children: [
                  const Text(
                    'Recent Updates',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                  const Spacer(),
                  if (unreadCount > 0)
                    Container(
                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: primaryGreen.withValues(
                          alpha: 0.1,
                        ),
                        borderRadius:
                        BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$unreadCount unread',
                        style: const TextStyle(
                          color: primaryGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  16, 0, 16, 20,
                ),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification =
                  notifications[index];

                  final isRead = notification.isRead;
                  final color =
                  getColor(notification.type);

                  return InkWell(
                    onTap: () =>
                        markAsRead(notification),
                    borderRadius:
                    BorderRadius.circular(16),
                    child: Container(
                      margin: const EdgeInsets.only(
                        bottom: 12,
                      ),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: isRead
                            ? Colors.white
                            : const Color(0xFFF0F8F3),
                        borderRadius:
                        BorderRadius.circular(16),
                        border: Border.all(
                          color: isRead
                              ? Colors.grey.shade200
                              : primaryGreen.withValues(
                            alpha: 0.2,
                          ),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 45,
                            width: 45,
                            decoration: BoxDecoration(
                              color: color.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius:
                              BorderRadius.circular(13),
                            ),
                            child: Icon(
                              getIcon(notification.type),
                              color: color,
                              size: 23,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notification.title,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: isRead
                                              ? FontWeight.w600
                                              : FontWeight.bold,
                                          color: darkGreen,
                                        ),
                                      ),
                                    ),
                                    if (!isRead)
                                      Container(
                                        height: 8,
                                        width: 8,
                                        decoration:
                                        const BoxDecoration(
                                          color: primaryGreen,
                                          shape:
                                          BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  notification.message,
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.4,
                                    color:
                                    Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 9),
                                Text(
                                  timeAgo(
                                    notification.createdAt,
                                  ),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color:
                                    Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
