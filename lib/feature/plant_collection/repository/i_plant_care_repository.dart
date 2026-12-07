import '../../home/model/plant_model.dart';

/// Care schedules for plants, shared by all users.
abstract interface class IPlantCareRepository {
  /// The care schedule for [plant], shaped like
  /// `IAiService.getPlantCareSchedule`. Never fails: falls back to the AI's
  /// own defaults.
  Future<Map<String, dynamic>> scheduleFor(PlantData plant);
}
