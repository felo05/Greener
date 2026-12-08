import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'i_notification_service.dart';
import '../crashlytics_service/i_crashlytics_service.dart';
import '../storage_service/i_storage_service.dart';

/// Schedules the two daily plant-care reminders (8 AM and 8 PM unless the
/// user picks other times in Settings).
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
  ReminderTimes get reminderTimes {
    final saved = _storageService.getReminderTimes();
    return saved == null
        ? ReminderTimes.defaults
        : ReminderTimes(morning: saved.$1, evening: saved.$2);
  }

  @override
  Future<void> setReminderTimes(ReminderTimes times) async {
    await _storageService.setReminderTimes((times.morning, times.evening));
    await startDailyNotifications();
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

  /// In the app's language (scheduling again after a language change
  /// updates it).
  String _buildBody() => buildReminderBody(
        _reminders.values,
        line: (name, sunlight, watering) => 'notifications.line'.tr(namedArgs: {
          'name': name ?? 'notifications.unknown'.tr(),
          'sunlight': sunlight,
          'watering': watering ?? 'notifications.unknown'.tr(),
        }),
      );

  /// One line per plant, by default
  /// `Plant: Rose, Sunlight: 6 hours/day, Watering: 2 times per week`.
  @visibleForTesting
  static String buildReminderBody(
    Iterable<Map<String, dynamic>> reminders, {
    String Function(String? name, String sunlight, String? watering)? line,
  }) {
    final format = line ?? _englishLine;
    return reminders.map((data) {
      final watering = data['average_watering_period'];
      return format(
        data['common_name'] as String?,
        '${data['sunlight_duration'] ?? '?'}',
        watering is Map ? '${watering['value']} ${watering['unit']}' : null,
      );
    }).join('\n');
  }

  static String _englishLine(String? name, String sunlight, String? watering) =>
      'Plant: ${name ?? 'Unknown'}, '
      'Sunlight: $sunlight hours/day, '
      'Watering: ${watering ?? 'unknown'}';

  /// Greeting for a reminder at [minutes] after midnight.
  static String _titleFor(int minutes) => switch (minutes ~/ 60) {
        < 12 => 'notifications.good_morning'.tr(),
        < 18 => 'notifications.good_afternoon'.tr(),
        _ => 'notifications.good_evening'.tr(),
      };

  Future<void> _scheduleDaily() async {
    final body = _buildBody();
    final times = reminderTimes;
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
      title: _titleFor(times.morning),
      body: body,
      scheduledDate: _nextInstanceOf(times.morning),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // repeat daily
    );
    await _plugin.zonedSchedule(
      id: _eveningId,
      title: _titleFor(times.evening),
      body: body,
      scheduledDate: _nextInstanceOf(times.evening),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // repeat daily
    );
  }

  /// Next local occurrence of [minutes] after midnight (today if still
  /// ahead, else tomorrow).
  tz.TZDateTime _nextInstanceOf(int minutes) {
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
    if (!date.isAfter(now)) date = date.add(const Duration(days: 1));
    return date;
  }
}
