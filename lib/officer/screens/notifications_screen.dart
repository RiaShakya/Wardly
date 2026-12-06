
import 'package:flutter/material.dart';

import '../../shared/models/notification_model.dart';
import '../../shared/services/api_service.dart';
import '../services/app_settings.dart';

String notificationText(String english) {
  if (AppSettings.instance.selectedLanguage != 'Nepali') {
    return english;
  }

  const translations = {
    'Notifications': 'सूचनाहरू',
    'Mark all read': 'सबै पढिएको चिन्ह लगाउनुहोस्',
    'Stay Informed': 'जानकारी राख्नुहोस्',
    'Keep track of your ward activities and updates.':
    'आफ्नो वडाका गतिविधि र अपडेटहरूको जानकारी राख्नुहोस्।',
    'unread notifications': 'नपढिएका सूचनाहरू',
    'RECENT ACTIVITY': 'हालैका गतिविधिहरू',
    'total': 'जम्मा',
    'All': 'सबै',
    'Unread': 'नपढिएका',
    'No notifications': 'कुनै सूचना छैन',
    'You are all caught up!': 'तपाईंले सबै सूचनाहरू हेर्नुभयो!',
    'Notification Details': 'सूचनाको विवरण',
    'MESSAGE': 'सन्देश',
    'Back to Notifications': 'सूचनाहरूमा फर्कनुहोस्',
    'General': 'सामान्य',
    'Unable to load notifications.': 'सूचनाहरू लोड गर्न सकिएन।',
    'Unable to update notifications.': 'सूचनाहरू अपडेट गर्न सकिएन।',
    'Just now': 'भर्खरै',
  };

  return translations[english] ?? english;
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const Color green = Color(0xFF07834B);
  static const Color darkGreen = Color(0xFF075B38);

  String selectedFilter = 'All';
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
      notifications.where((item) => !item.isRead).length;

  List<NotificationModel> get filteredNotifications {
    if (selectedFilter == 'Unread') {
      return notifications.where((item) => !item.isRead).toList();
    }
    return notifications;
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

  Future<void> openNotification(
      NotificationModel notification,
      ) async {
    if (!notification.isRead) {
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

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NotificationDetailsScreen(
          notification: notification,
        ),
      ),
    );

    if (mounted) {
      loadNotifications();
    }
  }

  String timeAgo(DateTime? date) {
    if (date == null) return 'Time unavailable';

    final difference = DateTime.now().difference(date.toLocal());

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    }
    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  IconData getIcon(String? type) {
    switch (type) {
      case 'REPORT_SUBMITTED':
        return Icons.report_problem_rounded;
      case 'REPORT_STATUS_UPDATED':
        return Icons.sync_rounded;
      case 'TASK_ASSIGNED':
        return Icons.assignment_ind_rounded;
      case 'TASK_COMPLETED':
        return Icons.task_alt_rounded;
      case 'NOTICE_PUBLISHED':
        return Icons.campaign_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color getColor(String? type) {
    switch (type) {
      case 'REPORT_SUBMITTED':
        return Colors.orange;
      case 'REPORT_STATUS_UPDATED':
        return Colors.blue;
      case 'TASK_ASSIGNED':
        return Colors.purple;
      case 'TASK_COMPLETED':
        return Colors.green;
      case 'NOTICE_PUBLISHED':
        return Colors.deepOrange;
      default:
        return green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;
        final isDark =
            Theme.of(context).brightness == Brightness.dark;

        return Scaffold(
          backgroundColor: colors.surface,
          appBar: AppBar(
            backgroundColor: isDark ? colors.surface : green,
            foregroundColor:
            isDark ? colors.onSurface : Colors.white,
            elevation: 0,
            title: Text(
              notificationText('Notifications'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              if (unreadCount > 0)
                TextButton(
                  onPressed: markAllAsRead,
                  child: Text(
                    notificationText('Mark all read'),
                    style: TextStyle(
                      color: isDark ? green : Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          body: isLoading
              ? const Center(
            child: CircularProgressIndicator(color: green),
          )
              : errorMessage != null
              ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(notificationText(
                  'Unable to load notifications.',
                )),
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
            color: green,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [green, darkGreen],
                    ),
                    borderRadius: BorderRadius.all(
                      Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_rounded,
                        size: 38,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              notificationText('Stay Informed'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              notificationText(
                                'Keep track of your ward activities and updates.',
                              ),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '$unreadCount ${notificationText('unread notifications')}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      notificationText('RECENT ACTIVITY'),
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 1,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${notifications.length} ${notificationText('total')}',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    _buildFilterChip('All'),
                    const SizedBox(width: 10),
                    _buildFilterChip('Unread'),
                  ],
                ),
                const SizedBox(height: 18),
                if (filteredNotifications.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      children: [
                        Icon(
                          Icons.notifications_off_rounded,
                          size: 48,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          notificationText('No notifications'),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          notificationText(
                            'You are all caught up!',
                          ),
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ...filteredNotifications.map(
                  _buildNotificationCard,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String filter) {
    final isSelected = selectedFilter == filter;
    final colors = Theme.of(context).colorScheme;

    return ChoiceChip(
      label: Text(notificationText(filter)),
      selected: isSelected,
      selectedColor: green.withValues(alpha: 0.15),
      backgroundColor: colors.surfaceContainerLow,
      labelStyle: TextStyle(
        color: isSelected ? green : colors.onSurfaceVariant,
        fontWeight: FontWeight.bold,
      ),
      side: BorderSide(
        color: isSelected ? green : colors.outlineVariant,
      ),
      onSelected: (_) {
        setState(() => selectedFilter = filter);
      },
    );
  }

  Widget _buildNotificationCard(NotificationModel notification) {
    final colors = Theme.of(context).colorScheme;
    final isDark =
        Theme.of(context).brightness == Brightness.dark;
    final color = getColor(notification.type);
    final isRead = notification.isRead;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => openNotification(notification),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isRead
              ? colors.surfaceContainerLow
              : isDark
              ? const Color(0xFF183D2C)
              : const Color(0xFFEAF5EF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isRead
                ? colors.outlineVariant
                : green.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(getIcon(notification.type), color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notificationText(notification.title),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                      isRead ? FontWeight.w600 : FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    notificationText(notification.message),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    timeAgo(notification.createdAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (!isRead) ...[
              const SizedBox(width: 8),
              const Icon(Icons.circle, color: green, size: 9),
            ],
          ],
        ),
      ),
    );
  }
}

class NotificationDetailsScreen extends StatelessWidget {
  final NotificationModel notification;

  const NotificationDetailsScreen({
    super.key,
    required this.notification,
  });

  static const Color green = Color(0xFF07834B);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final date = notification.createdAt?.toLocal();

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(notificationText('Notification Details')),
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Icon(
                Icons.notifications_active_rounded,
                size: 65,
                color: green,
              ),
            ),
            const SizedBox(height: 25),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notificationText(notification.type ?? 'General'),
                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    notificationText(notification.title),
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 12),
                  Text(
                    notificationText('MESSAGE'),
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    notificationText(notification.message),
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.7,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    date == null
                        ? 'Date unavailable'
                        : '${date.day}/${date.month}/${date.year}  ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (notification.relatedId != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Related ID: ${notification.relatedId}',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded),
                label: Text(
                  notificationText('Back to Notifications'),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
