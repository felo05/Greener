import '../../../core/services/notification_service/i_notification_service.dart';
import '../../home/model/plant_model.dart';
import '../../plant_collection/model/plant_collection.dart';
import '../../plant_collection/repository/i_plant_care_repository.dart';
import '../../plant_collection/repository/plant_collection_repository.dart';

/// The user's garden: every plant is stored with its care schedule, and the
/// device's watering reminders follow the list.
class MyGardenRepository extends PlantCollectionRepository {
  MyGardenRepository({
    required super.storageService,
    required super.firestore,
    required super.crashlytics,
    required IPlantCareRepository plantCareRepository,
    required INotificationService notificationService,
  })  : _plantCare = plantCareRepository,
        _notifications = notificationService,
        super(collection: PlantCollection.garden);

  final IPlantCareRepository _plantCare;
  final INotificationService _notifications;

  @override
  Future<PlantData> prepareEntry(PlantData plant) async =>
      plant.notification != null
          ? plant
          : plant.withNotification(await _plantCare.scheduleFor(plant));

  @override
  Future<void> onAdded(PlantData entry) async {
    final reminder = _reminderFor(entry);
    if (reminder != null) await _notifications.addPlantReminder(reminder);
  }

  @override
  Future<void> onRemoved(int plantId) =>
      _notifications.removePlantReminder(plantId);

  /// Brings the reminders on this device in line with the garden, e.g. after
  /// logging in on a new phone. The entries carry the schedule, so this needs
  /// no reads beyond the list itself.
  @override
  Future<void> onLoaded(List<PlantData> plants) async {
    final reminders = plants.map(_reminderFor).nonNulls.toList();
    if (reminders.isNotEmpty) await _notifications.addPlantReminders(reminders);
  }

  /// Reminder data as [INotificationService] expects it: the schedule plus the
  /// plant `id` (storage key) and `common_name` (notification text).
  static Map<String, dynamic>? _reminderFor(PlantData plant) {
    final schedule = plant.notification;
    if (plant.id == null || schedule == null) return null;
    return {...schedule, 'id': plant.id, 'common_name': plant.commonName};
  }
}
