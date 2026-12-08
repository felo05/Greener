import 'package:equatable/equatable.dart';

/// When reminders fire, in minutes after local midnight: [morning] on each
/// plant's watering days, [evening] also for plants watered twice a day.
class ReminderTimes extends Equatable {
  const ReminderTimes({required this.morning, required this.evening});

  /// 8:00 and 20:00.
  static const ReminderTimes defaults =
      ReminderTimes(morning: 8 * 60, evening: 20 * 60);

  final int morning;
  final int evening;

  ReminderTimes copyWith({int? morning, int? evening}) => ReminderTimes(
      morning: morning ?? this.morning, evening: evening ?? this.evening);

  @override
  List<Object?> get props => [morning, evening];
}

abstract class INotificationService {
  /// Loads saved reminder data and initializes the plugin. Safe to call twice.
  Future<void> initialize();

  Future<void> requestPermissions();

  /// Whether there is at least one plant to remind the user about.
  bool get hasReminders;

  /// Adds/replaces reminder data for a plant and reschedules notifications.
  /// [data] must contain an int `id` (the plant id).
  Future<void> addPlantReminder(Map<String, dynamic> data);

  /// Bulk version of [addPlantReminder] (e.g. restoring a garden at login);
  /// reschedules once. Entries without an int `id` are skipped.
  Future<void> addPlantReminders(Iterable<Map<String, dynamic>> reminders);

  /// Removes reminder data for a plant and reschedules (or cancels) notifications.
  Future<void> removePlantReminder(int plantId);

  /// When the reminders fire. Saved on the device.
  ReminderTimes get reminderTimes;

  /// Saves new reminder times and reschedules the reminders.
  Future<void> setReminderTimes(ReminderTimes times);

  /// Schedules each plant's reminders on its watering days, replacing what
  /// was scheduled before.
  Future<void> scheduleReminders();

  Future<void> cancelReminders();

  /// Cancels all notifications and forgets all reminder data (used on logout).
  Future<void> clearAll();
}
