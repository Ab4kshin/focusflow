import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;

/// Handles sound, haptics and local notifications for timer sessions.
///
/// - Schedules a notification (with sound) for the exact moment a session ends,
///   so the user is alerted even if the app is backgrounded or the screen is
///   locked.
/// - Shows an ongoing notification with the remaining time, acting as a
///   lightweight lock-screen timer indicator.
/// - Plays in-app haptic feedback when a session completes while in foreground.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // Notification IDs.
  static const int _completionId = 101; // session finished alert

  static const String _channelId = 'focusflow_timer';
  static const String _channelName = 'Timer';
  static const String _channelDescription =
      'Focus session timer notifications';

  /// Initializes the plugin and timezone data. Safe to call multiple times.
  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(initSettings);
    await _requestPermissions();

    _initialized = true;
  }

  Future<void> _requestPermissions() async {
    // iOS permissions.
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    // Android 13+ runtime permission.
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Schedules a "session complete" notification for [endTime]. The
  /// notification fires (with sound) even if the app is backgrounded or the
  /// device is locked. [title] and [body] are the message shown when the
  /// session finishes (tailored to the session type by the caller).
  Future<void> startSessionNotifications({
    required DateTime endTime,
    required String title,
    required String body,
    required bool soundEnabled,
  }) async {
    if (!_initialized) await init();

    await _scheduleCompletion(endTime, title, body, soundEnabled);
  }

  Future<void> _scheduleCompletion(
    DateTime endTime,
    String title,
    String body,
    bool soundEnabled,
  ) async {
    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: soundEnabled,
      enableVibration: true,
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: soundEnabled,
    );

    final scheduledDate = tz.TZDateTime.from(endTime, tz.local);

    // If the end time is in the past (or now), show immediately instead.
    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
      await _plugin.show(
        _completionId,
        title,
        body,
        NotificationDetails(android: androidDetails, iOS: iosDetails),
      );
      return;
    }

    await _plugin.zonedSchedule(
      _completionId,
      title,
      body,
      scheduledDate,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancels the scheduled completion notification (called on pause/stop).
  Future<void> cancelTimerNotifications() async {
    await _plugin.cancel(_completionId);
  }

  /// In-app haptic feedback when the timer finishes in the foreground.
  Future<void> playSessionComplete({
    required bool vibrationEnabled,
  }) async {
    if (vibrationEnabled) {
      await _vibrate();
    }
  }

  Future<void> _vibrate() async {
    try {
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 150));
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 150));
      await HapticFeedback.mediumImpact();
    } catch (_) {
      // Non-critical.
    }
  }

  void dispose() {
    // Nothing to dispose - kept for provider lifecycle symmetry.
  }
}
