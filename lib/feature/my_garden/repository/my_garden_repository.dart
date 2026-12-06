import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:greener/feature/home/model/plant_model.dart';

import '../../../core/utils/failure.dart';
import '../../../core/services/ai_service/i_ai_service.dart';
import '../../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../../core/services/notification_service/i_notification_service.dart';
import '../../../core/services/storage_service/i_storage_service.dart';
import 'i_my_garden_repository.dart';

class MyGardenRepository implements IMyGardenRepository {
  MyGardenRepository({
    required this.storageService,
    required INotificationService notificationService,
    required FirebaseFirestore fireStore,
    required IAiService aiService,
    required ICrashlyticsService crashlytics,
  })  : _notificationService = notificationService,
        _fireStore = fireStore,
        _aiService = aiService,
        _crashlytics = crashlytics;

  final FirebaseFirestore _fireStore;
  final IAiService _aiService;
  final ICrashlyticsService _crashlytics;
  final INotificationService _notificationService;
  final IStorageService storageService;
  Set<int>? _myGardenIds;
  Set<PlantData>? _myGardenPlants;

  void _addPlantInFirebase(PlantData plant) {
    _fireStore
        .collection('plant')
        .doc(plant.id!.toString())
        .set(plant.toJson());
  }

  Future<bool> _checkPlantInFirebase(PlantData plant) async {
    try {
      return (await _fireStore
              .collection('plant')
              .doc(plant.id!.toString())
              .get())
          .exists;
    } catch (e, stack) {
      // If we can't check, assume it doesn't exist to be safe
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not check plant ${plant.id} in Firestore');
      return false;
    }
  }

  @override
  Future<Either<Failure, Unit>> addPlant(PlantData plant) async {
    try {
      _myGardenIds ??= <int>{};
      _myGardenIds!.add(plant.id!);

      if (!(await _checkPlantInFirebase(plant))) {
        plant.notification =
            await _aiService.getPlantCareSchedule(plant.commonName);
        _addPlantInFirebase(plant);
      }

      await _fireStore.collection('users').doc(storageService.getId()).update({
        "garden": FieldValue.arrayUnion([plant.id!])
      });

      // Handle notifications
      if (plant.notification != null) {
        final data = Map<String, dynamic>.from(plant.notification!);
        data["id"] = plant.id;
        data["common_name"] = plant.commonName;
        await _notificationService.addPlantReminder(data);
      }

      // Update cache instead of invalidating
      _myGardenPlants?.add(plant);
      return const Right(unit);
    } catch (e) {
      _myGardenIds?.remove(plant.id!);
      return Left(
          mapExceptionToFailure(e, fallbackMessage: 'Failed to add to garden'));
    }
  }

  @override
  Future<Either<Failure, Unit>> removePlant(PlantData plant) async {
    try {
      _myGardenIds?.remove(plant.id!);

      await _fireStore.collection('users').doc(storageService.getId()).update({
        "garden": FieldValue.arrayRemove([plant.id!])
      });

      // Handle notifications
      await _notificationService.removePlantReminder(plant.id!);

      // Update cache instead of invalidating
      _myGardenPlants?.removeWhere((p) => p.id == plant.id);
      return const Right(unit);
    } catch (e) {
      _myGardenIds?.add(plant.id!);
      return Left(mapExceptionToFailure(e,
          fallbackMessage: 'Failed to remove from garden'));
    }
  }

  @override
  Future<List<int>> getMyGardenIds() async {
    if (_myGardenIds == null) {
      return _loadMyGardenIds();
    }
    return _myGardenIds!.toList();
  }

  Future<List<int>> _loadMyGardenIds() async {
    try {
      final doc = await _fireStore
          .collection('users')
          .doc(storageService.getId())
          .get();
      final ids = (doc["garden"] as List<dynamic>? ?? [])
          .map((e) => e as int)
          .toList();
      _myGardenIds = ids.toSet();
      return ids;
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not load garden ids');
      _myGardenIds = <int>{};
      return [];
    }
  }

  Future<Either<Failure, List<PlantData>>> _loadPlants() async {
    try {
      if (_myGardenIds == null) {
        await _loadMyGardenIds();
      }

      if (_myGardenIds!.isEmpty) {
        _myGardenPlants = <PlantData>{};
        return right([]);
      }

      final futures = _myGardenIds!.map((id) {
        return _fireStore.collection("plant").doc(id.toString()).get();
      }).toList();

      final plants = (await Future.wait(futures))
          .where((snapshot) => snapshot.exists)
          .map((snapshot) => PlantData.fromJson(snapshot.data()!))
          .toList();

      _myGardenPlants = plants.toSet();
      return right(plants);
    } catch (e) {
      return left(mapExceptionToFailure(e,
          fallbackMessage: 'Failed to load garden plants'));
    }
  }

  @override
  Future<Either<Failure, List<PlantData>>> getPlants() async {
    if (_myGardenPlants == null) {
      return _loadPlants();
    }
    return right(_myGardenPlants!.toList());
  }

  @override
  void clearCache() {
    _myGardenIds = null;
    _myGardenPlants = null;
  }
}
