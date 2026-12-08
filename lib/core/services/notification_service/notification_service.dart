import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'i_notification_service.dart';
import '../crashlytics_service/i_crashlytics_service.dart';
import '../storage_service/i_storage_service.dart';

/// Schedules watering reminders that follow each plant's watering period.
///
/// A plant watered n times a week gets n evenly spread weekdays (at least
/// one, at most every day). Each weekday has one notification, at the morning
/// time, listing the plants due that day; it repeats every week. Plants
/// watered twice a day or more are also listed in a daily evening reminder.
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

  /// Weekly notifications use `base + weekday` (Monday = 1 .. Sunday = 7).
  /// Older builds used `base` for a daily reminder.
  static const int _morningId = 1000;
  static const int _eveningId = 2000;

  /// Used when a plant's watering period is missing or unreadable; matches
  /// the AI service's default schedule.
  static const int _defaultWateringsPerWeek = 2;

  /// Plants watered at least this often also get the evening reminder.
  static const int _twiceDailyPerWeek = 14;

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
    if (added && _initialized) await scheduleReminders();
  }

  @override
  Future<void> removePlantReminder(int plantId) async {
    _reminders.remove(plantId);
    await _storageService.removeNotificationData(plantId);
    if (_reminders.isEmpty) {
      await cancelReminders();
    } else {
      await scheduleReminders();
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
    await scheduleReminders();
  }

  @override
  Future<void> scheduleReminders() async {
    if (!_initialized) return; // plugin not ready yet
    await cancelReminders();
    if (_reminders.isEmpty) return;
    await _scheduleWeekly();
  }

  @override
  Future<void> cancelReminders() async {
    if (!_initialized) return;
    // Covers the weekday ids (base + 1..7), the old daily ids (base) and the
    // legacy one-offs (base + 0..29).
    for (int i = 0; i < _legacyScheduledDays; i++) {
      await _plugin.cancel(id: _morningId + i);
      await _plugin.cancel(id: _eveningId + i);
    }
  }

  @override
  Future<void> clearAll() async {
    await cancelReminders();
    _reminders.clear();
    await _storageService.clearNotificationData();
  }

  /// In the app's language (scheduling again after a language change
  /// updates it).
  String _buildBody(Iterable<Map<String, dynamic>> reminders) =>
      buildReminderBody(
        reminders,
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

  /// How many times a week the plant in [data] needs water, from its
  /// `average_watering_period` (`times per day` or `times per week`).
  @visibleForTesting
  static double wateringsPerWeek(Map<String, dynamic> data) {
    final period = data['average_watering_period'];
    if (period is Map) {
      final value = period['value'];
      if (value is num && value > 0) {
        switch (period['unit']) {
          case 'times per day':
            return value * 7.0;
          case 'times per week':
            return value.toDouble();
        }
      }
    }
    return _defaultWateringsPerWeek.toDouble();
  }

  /// [perWeek] waterings spread evenly over the week, as weekdays
  /// (Monday = 1). Less than weekly still gets one day; more than daily gets
  /// every day.
  @visibleForTesting
  static List<int> wateringDays(double perWeek) {
    final n = perWeek.round().clamp(1, DateTime.daysPerWeek);
    return [
      for (var i = 0; i < n; i++) (i * DateTime.daysPerWeek / n).round() + 1,
    ];
  }

  /// The plants to list in each weekday's morning and evening reminder.
  /// Weekdays without plants are left out.
  @visibleForTesting
  static ({
    Map<int, List<Map<String, dynamic>>> morning,
    Map<int, List<Map<String, dynamic>>> evening,
  }) planReminders(Iterable<Map<String, dynamic>> reminders) {
    final morning = <int, List<Map<String, dynamic>>>{};
    final evening = <int, List<Map<String, dynamic>>>{};
    for (final data in reminders) {
      final perWeek = wateringsPerWeek(data);
      for (final day in wateringDays(perWeek)) {
        morning.putIfAbsent(day, () => []).add(data);
      }
      if (perWeek >= _twiceDailyPerWeek) {
        for (var day = DateTime.monday; day <= DateTime.sunday; day++) {
          evening.putIfAbsent(day, () => []).add(data);
        }
      }
    }
    return (morning: morning, evening: evening);
  }

  Future<void> _scheduleWeekly() async {
    final times = reminderTimes;
    final plan = planReminders(_reminders.values);
    for (final (baseId, minutes, byDay) in [
      (_morningId, times.morning, plan.morning),
      (_eveningId, times.evening, plan.evening),
    ]) {
      for (final MapEntry(key: weekday, value: plants) in byDay.entries) {
        final body = _buildBody(plants);
        await _plugin.zonedSchedule(
          id: baseId + weekday,
          title: _titleFor(minutes),
          body: body,
          scheduledDate: _nextInstanceOf(minutes, weekday),
          notificationDetails: _details(body),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          // Repeats every week on this weekday.
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }
    }
  }

  static NotificationDetails _details(String body) => NotificationDetails(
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

  /// Next local occurrence of [minutes] after midnight on [weekday]
  /// (Monday = 1): today if it is that day and the time is still ahead.
  tz.TZDateTime _nextInstanceOf(int minutes, int weekday) {
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
    while (date.weekday != weekday || !date.isAfter(now)) {
      date = tz.TZDateTime(tz.local, date.year, date.month, date.day + 1,
          minutes ~/ 60, minutes % 60);
    }
    return date;
  }
}
