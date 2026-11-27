
import 'package:flutter/material.dart';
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
    'Mark all notifications as read.':
    'सबै सूचनाहरू पढिएको रूपमा चिन्ह लगाइयो।',
    'Notification deleted.': 'सूचना मेटाइयो।',
    'Delete notification': 'सूचना मेटाउनुहोस्',
    'Notification': 'सूचना',
    'No message available.': 'कुनै सन्देश उपलब्ध छैन।',
    'Time unavailable': 'समय उपलब्ध छैन',
    'New Complaint Received': 'नयाँ गुनासो प्राप्त भयो',
    'A new complaint about waste management has been submitted. Please review the complaint details and take the necessary action for your ward.':
    'फोहोर व्यवस्थापनसम्बन्धी नयाँ गुनासो दर्ता भएको छ। कृपया गुनासोको विवरण हेर्नुहोस् र आफ्नो वडाका लागि आवश्यक कदम चाल्नुहोस्।',
    '10 minutes ago': '१० मिनेट अघि',
    'New Complaint': 'नयाँ गुनासो',
    'Complaint Updated': 'गुनासो अपडेट भयो',
    'A complaint in your ward has been marked as In Progress. Please monitor its progress and ensure that the issue is resolved on time.':
    'तपाईंको वडाको एउटा गुनासोलाई प्रगतिमा राखिएको छ। कृपया यसको प्रगति अनुगमन गर्नुहोस् र समयमै समस्या समाधान भएको सुनिश्चित गर्नुहोस्।',
    '1 hour ago': '१ घण्टा अघि',
    'Complaint Update': 'गुनासो अपडेट',
    'Project Reminder': 'परियोजनाको सम्झना',
    'Remember to update the progress of ongoing ward projects. Keeping project information updated helps maintain accurate records.':
    'वडामा सञ्चालन भइरहेका परियोजनाहरूको प्रगति अपडेट गर्न नबिर्सनुहोस्। परियोजनाको जानकारी अद्यावधिक राख्दा सही अभिलेख कायम गर्न मद्दत पुग्छ।',
    'Yesterday': 'हिजो',
    'Notice Published': 'सूचना प्रकाशित भयो',
    'Your community notice has been successfully published and is now available to residents.':
    'तपाईंको सामुदायिक सूचना सफलतापूर्वक प्रकाशित भएको छ र अब बासिन्दाहरूका लागि उपलब्ध छ।',
    'Notice Update': 'सूचना अपडेट',
    'Notification Details': 'सूचनाको विवरण',
    'No message details available.': 'सन्देशको विवरण उपलब्ध छैन।',
    'General': 'सामान्य',
    'Date unavailable': 'मिति उपलब्ध छैन',
    'MESSAGE': 'सन्देश',
    'Back to Notifications': 'सूचनाहरूमा फर्कनुहोस्',
    '26 November 2026': '२६ नोभेम्बर २०२६',
    '25 November 2026': '२५ नोभेम्बर २०२६',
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

  final List<Map<String, dynamic>> notifications = [
    {
      'title': 'New Complaint Received',
      'message':
      'A new complaint about waste management has been submitted. Please review the complaint details and take the necessary action for your ward.',
      'time': '10 minutes ago',
      'date': '26 November 2026',
      'category': 'New Complaint',
      'icon': Icons.report_problem_rounded,
      'color': Colors.orange,
      'isRead': false,
    },
    {
      'title': 'Complaint Updated',
      'message':
      'A complaint in your ward has been marked as In Progress. Please monitor its progress and ensure that the issue is resolved on time.',
      'time': '1 hour ago',
      'date': '26 November 2026',
      'category': 'Complaint Update',
      'icon': Icons.sync_rounded,
      'color': Colors.blue,
      'isRead': false,
    },
    {
      'title': 'Project Reminder',
      'message':
      'Remember to update the progress of ongoing ward projects. Keeping project information updated helps maintain accurate records.',
      'time': 'Yesterday',
      'date': '25 November 2026',
      'category': 'Project Reminder',
      'icon': Icons.construction_rounded,
      'color': green,
      'isRead': true,
    },
    {
      'title': 'Notice Published',
      'message':
      'Your community notice has been successfully published and is now available to residents.',
      'time': 'Yesterday',
      'date': '25 November 2026',
      'category': 'Notice Update',
      'icon': Icons.campaign_rounded,
      'color': Colors.purple,
      'isRead': true,
    },
  ];

  int get unreadCount =>
      notifications.where((item) => item['isRead'] == false).length;

  List<Map<String, dynamic>> get filteredNotifications {
    if (selectedFilter == 'Unread') {
      return notifications
          .where((item) => item['isRead'] == false)
          .toList();
    }
    return notifications;
  }

  Future<void> openNotification(
      Map<String, dynamic> notification,
      ) async {
    setState(() {
      notification['isRead'] = true;
    });

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NotificationDetailsScreen(
          notification: notification,
        ),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  void markAllAsRead() {
    setState(() {
      for (final notification in notifications) {
        notification['isRead'] = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          notificationText('Mark all notifications as read.'),
        ),
      ),
    );
  }

  void deleteNotification(Map<String, dynamic> notification) {
    setState(() {
      notifications.remove(notification);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(notificationText('Notification deleted.')),
      ),
    );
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
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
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
          body: ListView(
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
                Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: colors.outlineVariant,
                    ),
                  ),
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
                        notificationText('You are all caught up!'),
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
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
        );
      },
    );
  }

  Widget _buildFilterChip(String filter) {
    final isSelected = selectedFilter == filter;
    final colors = Theme.of(context).colorScheme;
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return ChoiceChip(
      label: Text(notificationText(filter)),
      selected: isSelected,
      selectedColor: green.withValues(
        alpha: isDark ? 0.25 : 0.15,
      ),
      backgroundColor: colors.surfaceContainerLow,
      labelStyle: TextStyle(
        color: isSelected ? green : colors.onSurfaceVariant,
        fontWeight: FontWeight.bold,
      ),
      side: BorderSide(
        color: isSelected ? green : colors.outlineVariant,
      ),
      onSelected: (_) {
        setState(() {
          selectedFilter = filter;
        });
      },
    );
  }

  Widget _buildNotificationCard(
      Map<String, dynamic> notification,
      ) {
    final colors = Theme.of(context).colorScheme;
    final isDark =
        Theme.of(context).brightness == Brightness.dark;
    final bool isRead = notification['isRead'] == true;

    final Color notificationColor =
    notification['color'] is Color
        ? notification['color'] as Color
        : green;

    final String title =
        notification['title']?.toString() ?? 'Notification';

    final String message =
        notification['message']?.toString() ??
            'No message available.';

    final String time =
        notification['time']?.toString() ?? 'Time unavailable';

    final IconData icon =
    notification['icon'] is IconData
        ? notification['icon'] as IconData
        : Icons.notifications_rounded;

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: notificationColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: notificationColor,
                size: 24,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notificationText(title),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isRead
                          ? FontWeight.w600
                          : FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    notificationText(message),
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
                    notificationText(time),
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Column(
              children: [
                if (!isRead)
                  Container(
                    height: 9,
                    width: 9,
                    decoration: const BoxDecoration(
                      color: green,
                      shape: BoxShape.circle,
                    ),
                  ),
                const SizedBox(height: 8),
                IconButton(
                  onPressed: () =>
                      deleteNotification(notification),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: colors.onSurfaceVariant,
                    size: 21,
                  ),
                  tooltip: notificationText('Delete notification'),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> notification;

  const NotificationDetailsScreen({
    super.key,
    required this.notification,
  });

  static const Color green = Color(0xFF07834B);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;
        final isDark =
            Theme.of(context).brightness == Brightness.dark;

        final String title =
            notification['title']?.toString() ?? 'Notification';

        final String message =
            notification['message']?.toString() ??
                'No message details available.';

        final String category =
            notification['category']?.toString() ?? 'General';

        final String date =
            notification['date']?.toString() ?? 'Date unavailable';

        final String time =
            notification['time']?.toString() ?? 'Time unavailable';

        final Color notificationColor =
        notification['color'] is Color
            ? notification['color'] as Color
            : green;

        final IconData notificationIcon =
        notification['icon'] is IconData
            ? notification['icon'] as IconData
            : Icons.notifications_rounded;

        return Scaffold(
          backgroundColor: colors.surface,
          appBar: AppBar(
            backgroundColor: isDark ? colors.surface : green,
            foregroundColor:
            isDark ? colors.onSurface : Colors.white,
            elevation: 0,
            title: Text(
              notificationText('Notification Details'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 85,
                    width: 85,
                    decoration: BoxDecoration(
                      color: notificationColor.withValues(
                        alpha: 0.12,
                      ),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Icon(
                      notificationIcon,
                      color: notificationColor,
                      size: 42,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: colors.outlineVariant,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: green.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          notificationText(category),
                          style: const TextStyle(
                            color: green,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Text(
                        notificationText(title),
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),

                      const SizedBox(height: 18),
                      Divider(color: colors.outlineVariant),
                      const SizedBox(height: 12),

                      Text(
                        notificationText('MESSAGE'),
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 11,
                          letterSpacing: 1,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        notificationText(message),
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.7,
                          color: colors.onSurfaceVariant,
                        ),
                      ),

                      const SizedBox(height: 25),
                      Divider(color: colors.outlineVariant),
                      const SizedBox(height: 15),

                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 18,
                            color: green,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              notificationText(date),
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 18,
                            color: green,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            notificationText(time),
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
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
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
