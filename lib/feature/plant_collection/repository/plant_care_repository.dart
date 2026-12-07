import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/services/ai_service/i_ai_service.dart';
import '../../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../../core/utils/json_converters.dart';
import '../../home/model/plant_model.dart';
import 'i_plant_care_repository.dart';

/// Asks the AI for a plant's care schedule once, then serves it to every user
/// from the shared `plant/{id}` document.
///
/// `firestore.rules` allow creating that document but never changing it, so
/// one user can't overwrite the schedule others get. If two users add the same
/// new plant at once, the second write is refused; that user still gets the
/// schedule the AI just gave them.
class PlantCareRepository implements IPlantCareRepository {
  PlantCareRepository({
    required FirebaseFirestore firestore,
    required IAiService aiService,
    required ICrashlyticsService crashlytics,
  })  : _firestore = firestore,
        _aiService = aiService,
        _crashlytics = crashlytics;

  final FirebaseFirestore _firestore;
  final IAiService _aiService;
  final ICrashlyticsService _crashlytics;

  @override
  Future<Map<String, dynamic>> scheduleFor(PlantData plant) async {
    final ref = _firestore.collection(FirestorePaths.plants).doc('${plant.id}');

    var exists = false;
    try {
      final snapshot = await ref.get();
      exists = snapshot.exists;
      final cached = readJsonObject(snapshot.data()?['notification']);
      if (cached != null) return cached;
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not read the care schedule of plant ${plant.id}');
    }

    final schedule = await _aiService.getPlantCareSchedule(plant.commonName);
    // A document without a schedule can't be fixed: the rules refuse updates.
    if (!exists) {
      try {
        await ref.set(plant.withNotification(schedule).toJson());
      } catch (e, stack) {
        await _crashlytics.recordNonFatal(e, stack,
            reason: 'Could not cache the care schedule of plant ${plant.id}');
      }
    }
    return schedule;
  }
}
