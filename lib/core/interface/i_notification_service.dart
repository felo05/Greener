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

  Future<void> startDailyNotifications();

  Future<void> cancelDailyNotifications();

  /// Cancels all notifications and forgets all reminder data (used on logout).
  Future<void> clearAll();
}
