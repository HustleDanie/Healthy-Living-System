import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter/material.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone
    tz.initializeTimeZones();
    // Use device's local timezone
    final locationName = tz.local.name;
    tz.setLocalLocation(tz.getLocation(locationName));

    // Android initialization settings
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Combined initialization settings
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Initialize the plugin
    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions for Android 13+
    if (await _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>() != null) {
      await _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()!
          .requestNotificationsPermission();
    }

    _initialized = true;
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - can navigate to specific screen
    debugPrint('Notification tapped: ${response.payload}');
  }

  Future<void> scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required String time, // Format: "HH:mm"
  }) async {
    if (!_initialized) await initialize();

    // Parse time string (e.g., "22:00")
    final timeParts = time.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    // Create time for today at the specified hour and minute
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // If the time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    // Android notification details
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'health_reminders',
      'Health Reminders',
      channelDescription: 'Reminders to log your sleep, fitness, and nutrition',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    // iOS notification details
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    // Combined notification details
    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Schedule the notification
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily at this time
    );
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Setup inactivity-based reminders
  Future<void> setupInactivityReminders({
    required bool sleepEnabled,
    required bool fitnessEnabled,
    required bool nutritionEnabled,
  }) async {
    // Cancel all existing reminders
    await cancelAllNotifications();

    // Store reminder preferences (will be checked periodically)
    // The actual notifications will be triggered by app lifecycle events
    // This is handled in main.dart via AppLifecycleObserver
  }

  // Check and send inactivity reminders
  Future<void> checkInactivityReminders({
    required bool sleepEnabled,
    required bool fitnessEnabled,
    required bool nutritionEnabled,
    required DateTime lastAppUsage,
  }) async {
    if (!_initialized) await initialize();

    final now = DateTime.now();
    final hoursSinceLastUse = now.difference(lastAppUsage).inHours;
    
    // Remind after 6 hours of inactivity
    const inactivityThresholdHours = 6;

    if (hoursSinceLastUse >= inactivityThresholdHours) {
      // Send reminders for enabled categories
      if (sleepEnabled) {
        await _showInactivityNotification(
          id: 1,
          title: 'Time to Log Your Sleep! 😴',
          body: 'You haven\'t logged your sleep in a while. Don\'t forget to track it!',
        );
      }

      if (fitnessEnabled) {
        await _showInactivityNotification(
          id: 2,
          title: 'Workout Time! 💪',
          body: 'You haven\'t logged a workout in a while. Keep up the good work!',
        );
      }

      if (nutritionEnabled) {
        await _showInactivityNotification(
          id: 3,
          title: 'Log Your Meals! 🍎',
          body: 'You haven\'t logged your meals in a while. Don\'t forget to track your nutrition!',
        );
      }
    }
  }

  Future<void> _showInactivityNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    // Android notification details
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'health_reminders',
      'Health Reminders',
      channelDescription: 'Reminders to log your sleep, fitness, and nutrition',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    // iOS notification details
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    // Combined notification details
    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Show notification immediately
    await _notifications.show(
      id,
      title,
      body,
      notificationDetails,
    );
  }
}

