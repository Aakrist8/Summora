import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Local notifications: checkpoint unlocks, expedition completion, and an
/// optional daily 20:00 goal reminder (Phase 2).
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static const String _channelId = 'summitrail_milestones';
  static const int _reminderId = 9901;

  static Future<void> init() async {
    if (_initialized) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(settings: const InitializationSettings(android: android, iOS: ios));
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        'SummitTrail milestones',
        description: 'Checkpoint unlocks and expedition completions',
        importance: Importance.high,
      ),
    );
    _initialized = true;
  }

  static Future<bool> requestPermissions() async {
    await init();
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      final granted = await androidImpl.requestNotificationsPermission();
      if (granted != null) return granted;
    }
    final iosImpl = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    final iosGranted = await iosImpl?.requestPermissions(alert: true, badge: true, sound: true);
    return iosGranted ?? true;
  }

  static NotificationDetails _details() {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        'SummitTrail milestones',
        channelDescription: 'Checkpoint unlocks and expedition completions',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  static Future<void> showCheckpoint({required String expeditionName, required String checkpointName, required double km}) async {
    await init();
    await _plugin.show(
      id: (checkpointName.hashCode.abs() % 100000),
      title: 'Checkpoint reached: $checkpointName',
      body: '$expeditionName • ${km.toStringAsFixed(1)} km — open SummitTrail to see your postcard',
      notificationDetails: _details(),
      payload: 'checkpoint:$checkpointName',
    );
  }

  static Future<void> showCompleted({required String expeditionName}) async {
    await init();
    await _plugin.show(
      id: 8801,
      title: 'Expedition complete: $expeditionName',
      body: 'You walked the whole route. Tap to celebrate in SummitTrail.',
      notificationDetails: _details(),
      payload: 'completed:$expeditionName',
    );
  }

  /// Schedules (or reschedules) the daily 20:00 reminder in the device's
  /// local timezone. Uses inexact alarms so no exact-alarm permission is needed.
  static Future<void> scheduleDailyReminder() async {
    await init();
    tzdata.initializeTimeZones();
    String zoneName = 'UTC';
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      zoneName = info.identifier;
    } catch (_) {}
    final location = tz.getLocation(zoneName);
    tz.setLocalLocation(location);
    final now = tz.TZDateTime.now(location);
    var next = tz.TZDateTime(location, now.year, now.month, now.day, 20);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: _reminderId,
      title: 'Your mountain is waiting',
      body: 'A short walk today keeps your expedition moving.',
      scheduledDate: next,
      notificationDetails: _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'daily_reminder',
    );
  }

  static Future<void> cancelDailyReminder() async {
    await _plugin.cancel(id: _reminderId);
  }
}
