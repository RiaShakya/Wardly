
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../firebase_options.dart';
import 'app_settings.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
    ) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  StreamSubscription<RemoteMessage>? _messageSubscription;
  StreamSubscription<String>? _registrationSubscription;

  String? installationId;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    FirebaseMessaging.onBackgroundMessage(
      firebaseMessagingBackgroundHandler,
    );

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const darwinSettings = DarwinInitializationSettings();

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _localNotifications.initialize(
      settings: initializationSettings,
    );

    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    await _createNotificationChannels();

    _registrationSubscription =
        FirebaseMessaging.instance.onRegistered.listen((id) {
          installationId = id;
        });

    await FirebaseMessaging.instance.register();

    _messageSubscription =
        FirebaseMessaging.onMessage.listen(_showForegroundNotification);

    _initialized = true;
  }

  Future<void> _createNotificationChannels() async {
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) return;

    const channels = [
      AndroidNotificationChannel(
        'wardly_sound_vibration',
        'Wardly Notifications',
        description: 'Notifications with sound and vibration',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      ),
      AndroidNotificationChannel(
        'wardly_sound_only',
        'Wardly Notifications - Sound Only',
        description: 'Notifications with sound but without vibration',
        importance: Importance.high,
        playSound: true,
        enableVibration: false,
      ),
      AndroidNotificationChannel(
        'wardly_vibration_only',
        'Wardly Notifications - Vibration Only',
        description: 'Notifications with vibration but without sound',
        importance: Importance.high,
        playSound: false,
        enableVibration: true,
      ),
      AndroidNotificationChannel(
        'wardly_silent',
        'Wardly Silent Notifications',
        description: 'Notifications without sound or vibration',
        importance: Importance.high,
        playSound: false,
        enableVibration: false,
      ),
    ];

    for (final channel in channels) {
      await androidPlugin.createNotificationChannel(channel);
    }
  }

  Future<void> _showForegroundNotification(
      RemoteMessage message,
      ) async {
    final settings = AppSettings.instance;

    if (!settings.notificationsEnabled) return;

    final sound = settings.soundEnabled;
    final vibration = settings.vibrationEnabled;

    String channelId;

    if (sound && vibration) {
      channelId = 'wardly_sound_vibration';
    } else if (sound) {
      channelId = 'wardly_sound_only';
    } else if (vibration) {
      channelId = 'wardly_vibration_only';
    } else {
      channelId = 'wardly_silent';
    }

    final androidDetails = AndroidNotificationDetails(
      channelId,
      'Wardly Notifications',
      channelDescription: 'Wardly officer app notifications',
      importance: Importance.high,
      priority: Priority.high,
      playSound: sound,
      enableVibration: vibration,
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: sound,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        'Wardly Notification';

    final body = message.notification?.body ??
        message.data['body']?.toString() ??
        'You have a new notification.';

    await _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: title,
      body: body,
      notificationDetails: notificationDetails,
    );
  }

  // Display a test notification.
  Future<void> showTestNotification() async {
    final settings = AppSettings.instance;

    if (!settings.notificationsEnabled) return;

    final sound = settings.soundEnabled;
    final vibration = settings.vibrationEnabled;

    String channelId;

    if (sound && vibration) {
      channelId = 'wardly_sound_vibration';
    } else if (sound) {
      channelId = 'wardly_sound_only';
    } else if (vibration) {
      channelId = 'wardly_vibration_only';
    } else {
      channelId = 'wardly_silent';
    }

    final androidDetails = AndroidNotificationDetails(
      channelId,
      'Wardly Notifications',
      channelDescription: 'Wardly test notification',
      importance: Importance.high,
      priority: Priority.high,
      playSound: sound,
      enableVibration: vibration,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      id: 999,
      title: 'Wardly Test Notification',
      body: 'Your notifications are working successfully!',
      notificationDetails: notificationDetails,
    );
  }

  Future<void> dispose() async {
    await _messageSubscription?.cancel();
    await _registrationSubscription?.cancel();

    _messageSubscription = null;
    _registrationSubscription = null;
    _initialized = false;
  }
}
