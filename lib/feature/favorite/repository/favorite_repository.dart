import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:greener/feature/home/model/plant_model.dart';

import '../../../core/utils/failure.dart';
import '../../../core/services/ai_service/i_ai_service.dart';
import '../../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../../core/services/storage_service/i_storage_service.dart';
import 'i_favorite_repository.dart';

class FavoriteRepository implements IFavoriteRepository {
  FavoriteRepository({
    required this.storageService,
    required FirebaseFirestore fireStore,
    required IAiService aiService,
    required ICrashlyticsService crashlytics,
  })  : _fireStore = fireStore,
        _aiService = aiService,
        _crashlytics = crashlytics;

  final FirebaseFirestore _fireStore;
  final IAiService _aiService;
  final ICrashlyticsService _crashlytics;
  final IStorageService storageService;
  Set<int>? _favoriteIds;
  Set<PlantData>? _favoritePlants;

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
  Future<Either<Failure, Unit>> addFavorite(PlantData plant) async {
    try {
      _favoriteIds ??= <int>{};
      _favoriteIds!.add(plant.id!);

      if (!(await _checkPlantInFirebase(plant))) {
        plant.notification =
            await _aiService.getPlantCareSchedule(plant.commonName);
        _addPlantInFirebase(plant);
      }

      await _fireStore.collection('users').doc(storageService.getId()).update({
        "favorite": FieldValue.arrayUnion([plant.id!])
      });

      // Update cache instead of invalidating
      _favoritePlants?.add(plant);
      return const Right(unit);
    } catch (e) {
      _favoriteIds?.remove(plant.id!);
      return Left(
          mapExceptionToFailure(e, fallbackMessage: 'Failed to add to favorites'));
    }
  }

  @override
  Future<Either<Failure, Unit>> removeFavorite(PlantData plant) async {
    try {
      _favoriteIds?.remove(plant.id!);
      await _fireStore.collection('users').doc(storageService.getId()).update({
        "favorite": FieldValue.arrayRemove([plant.id!])
      });

      // Update cache instead of invalidating
      _favoritePlants?.removeWhere((p) => p.id == plant.id);
      return const Right(unit);
    } catch (e) {
      _favoriteIds?.add(plant.id!);
      return Left(mapExceptionToFailure(e,
          fallbackMessage: 'Failed to remove from favorites'));
    }
  }

  @override
  Future<List<int>> getFavoriteIds() async {
    if (_favoriteIds == null) {
      return _loadFavoriteIds();
    }
    return _favoriteIds!.toList();
  }

  Future<List<int>> _loadFavoriteIds() async {
    try {
      final doc = await _fireStore
          .collection('users')
          .doc(storageService.getId())
          .get();
      final ids = (doc["favorite"] as List<dynamic>? ?? [])
          .map((e) => e as int)
          .toList();
      _favoriteIds = ids.toSet();
      return ids;
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not load favorite ids');
      _favoriteIds = <int>{};
      return [];
    }
  }

  Future<Either<Failure, List<PlantData>>> _loadFavorites() async {
    try {
      if (_favoriteIds == null) {
        await _loadFavoriteIds();
      }

      if (_favoriteIds!.isEmpty) {
        _favoritePlants = <PlantData>{};
        return right([]);
      }

      final futures = _favoriteIds!.map((id) {
        return _fireStore.collection("plant").doc(id.toString()).get();
      }).toList();

      final plants = (await Future.wait(futures))
          .where((snapshot) => snapshot.exists)
          .map((snapshot) => PlantData.fromJson(snapshot.data()!))
          .toList();

      _favoritePlants = plants.toSet();
      return right(plants);
    } catch (e) {
      return left(
          mapExceptionToFailure(e, fallbackMessage: 'Failed to load favorites'));
    }
  }

  @override
  Future<Either<Failure, List<PlantData>>> getFavorites() async {
    if (_favoritePlants == null) {
      return _loadFavorites();
    }
    return right(_favoritePlants!.toList());
  }

  @override
  void clearCache() {
    _favoriteIds = null;
    _favoritePlants = null;
  }
}
