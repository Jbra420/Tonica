import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:tonica/core/progress/daily_reminder.dart';

/// The daily local reminder (RF-11), with `flutter_local_notifications`.
/// Nothing leaves the device: the phone itself shows it at the chosen
/// time, even with the app closed.
///
/// Only on Android and iOS. A browser can only remind while the page is
/// open, so the web version doesn't offer it.
class DailyReminder {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<void>? _initialized;

  static const _id = 1;

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _init() => _initialized ??= _plugin
      .initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          // Ask for permission only when the player turns the reminder on.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      )
      .then((_) {});

  /// Shows the system prompt (Android 13+, iOS). True if allowed.
  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    await _init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final isAllowed =
        await android?.requestNotificationsPermission() ??
        await ios?.requestPermissions(alert: true, sound: true);
    return isAllowed ?? false;
  }

  /// Rings every day at [minutesOfDay] local time, replacing any earlier
  /// reminder.
  ///
  /// The time is scheduled in UTC (no time zone database needed); the app
  /// schedules it again on every launch, so a daylight-saving change or a
  /// trip shifts it for one day at most.
  Future<void> schedule({
    required int minutesOfDay,
    required String title,
    required String body,
    required String channelName,
  }) async {
    if (!isSupported) return;
    await _init();
    final next = nextReminderAt(DateTime.now(), minutesOfDay).toUtc();
    await _plugin.zonedSchedule(
      id: _id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(next, tz.UTC),
      notificationDetails: NotificationDetails(
        // The channel name shows in Android's notification settings.
        android: AndroidNotificationDetails(
          'daily_reminder',
          channelName,
          importance: Importance.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      // A few minutes late is fine for a practice reminder, and it needs
      // no "exact alarm" permission.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      // Repeat every day at the same time.
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancel() async {
    if (!isSupported) return;
    await _init();
    await _plugin.cancel(id: _id);
  }
}
