import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'i_notification_service.dart';
import '../crashlytics_service/i_crashlytics_service.dart';
import '../storage_service/i_storage_service.dart';

/// Schedules the 8 AM / 8 PM plant-care reminders.
///
/// Replaces the old static `NotificationHelper`; obtain it through
/// `sl<INotificationService>()` or constructor injection.
class NotificationService implements INotificationService {
  NotificationService(this._storageService, this._plugin, this._crashlytics);

  final IStorageService _storageService;
  final FlutterLocalNotificationsPlugin _plugin;
  final ICrashlyticsService _crashlytics;

  /// Reminder data per plant id. Always initialized, so it can never be read
  /// before [initialize] (the old `static late` field could).
  final Map<int, Map<String, dynamic>> _reminders = {};
  bool _initialized = false;

  /// Two notifications that repeat every day at the same local time until
  /// cancelled (no 30-day horizon any more).
  static const int _morningId = 1000;
  static const int _eveningId = 2000;
  static const int _morningHour = 8;
  static const int _eveningHour = 20;

  /// Older builds scheduled one-off notifications with ids base+0..29;
  /// cancel those too so upgraded installs don't get duplicates.
  static const int _legacyScheduledDays = 30;
  static const String _channelId = 'channel_id';
  static const String _channelName = 'channel_name';
  static const String _channelDescription = 'Channel for daily notifications';

  @override
  bool get hasReminders => _reminders.isNotEmpty;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    _loadRemindersFromStorage();
    await _configureLocalTimeZone();

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      ),
    );
    await _plugin.initialize(settings: settings);
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
        ));
    _initialized = true;
  }

  /// `tz.local` defaults to UTC; without this, "8 AM" fired at 08:00 UTC.
  Future<void> _configureLocalTimeZone() async {
    tz.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not resolve local time zone, using UTC');
    }
  }

  /// Storage returns `{'id': key, 'data': value}` entries; keep only the value.
  void _loadRemindersFromStorage() {
    _reminders.clear();
    for (final entry in _storageService.getNotificationData()) {
      final id = entry['id'];
      final data = entry['data'];
      if (id is int && data is Map) {
        _reminders[id] = Map<String, dynamic>.from(data);
      }
    }
  }

  @override
  Future<void> requestPermissions() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  @override
  Future<void> addPlantReminder(Map<String, dynamic> data) =>
      addPlantReminders([data]);

  @override
  Future<void> addPlantReminders(
      Iterable<Map<String, dynamic>> reminders) async {
    var added = false;
    for (final data in reminders) {
      final id = data['id'];
      if (id is! int) continue; // Hive would throw on a null key
      _reminders[id] = data;
      await _storageService.addNotificationData(data);
      added = true;
    }
    // Before initialize() the data is only stored; initialize() loads it and
    // MainScreen starts the schedule.
    if (added && _initialized) await startDailyNotifications();
  }

  @override
  Future<void> removePlantReminder(int plantId) async {
    _reminders.remove(plantId);
    await _storageService.removeNotificationData(plantId);
    if (_reminders.isEmpty) {
      await cancelDailyNotifications();
    } else {
      await startDailyNotifications();
    }
  }

  @override
  Future<void> startDailyNotifications() async {
    if (!_initialized) return; // plugin not ready yet
    await cancelDailyNotifications();
    if (_reminders.isEmpty) return;
    await _scheduleDaily();
  }

  @override
  Future<void> cancelDailyNotifications() async {
    if (!_initialized) return;
    // Includes the current repeating ids (offset 0) and legacy one-offs.
    for (int i = 0; i < _legacyScheduledDays; i++) {
      await _plugin.cancel(id: _morningId + i);
      await _plugin.cancel(id: _eveningId + i);
    }
  }

  @override
  Future<void> clearAll() async {
    await cancelDailyNotifications();
    _reminders.clear();
    await _storageService.clearNotificationData();
  }

  String _buildBody() => buildReminderBody(_reminders.values);

  /// One line per plant, e.g.
  /// `Plant: Rose, Sunlight: 6 hours/day, Watering: 2 times per week`.
  @visibleForTesting
  static String buildReminderBody(Iterable<Map<String, dynamic>> reminders) {
    return reminders.map((data) {
      final watering = data['average_watering_period'];
      final wateringText = watering is Map
          ? '${watering['value']} ${watering['unit']}'
          : 'unknown';
      return 'Plant: ${data['common_name'] ?? 'Unknown'}, '
          'Sunlight: ${data['sunlight_duration'] ?? '?'} hours/day, '
          'Watering: $wateringText';
    }).join('\n');
  }

  Future<void> _scheduleDaily() async {
    final body = _buildBody();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        // Show every plant line, not just the first one.
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _plugin.zonedSchedule(
      id: _morningId,
      title: 'Good Morning!',
      body: body,
      scheduledDate: _nextInstanceOf(_morningHour),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // repeat daily
    );
    await _plugin.zonedSchedule(
      id: _eveningId,
      title: 'Good Evening!',
      body: body,
      scheduledDate: _nextInstanceOf(_eveningHour),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // repeat daily
    );
  }

  /// Next local occurrence of [hour]:00 (today if still ahead, else tomorrow).
  tz.TZDateTime _nextInstanceOf(int hour) {
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
    if (!date.isAfter(now)) date = date.add(const Duration(days: 1));
    return date;
  }
}
