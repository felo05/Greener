import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../../core/services/storage_service/i_storage_service.dart';
import '../../../core/utils/failure.dart';
import '../../../core/utils/json.dart';
import '../../home/model/plant_model.dart';
import '../model/plant_collection.dart';
import 'i_plant_collection_repository.dart';
import 'legacy_plant_list_migration.dart';
import '../../../core/services/crashlytics_service/report_failure.dart';

/// Stores one [PlantCollection] in `users/{uid}/{collection.path}/{plantId}`.
///
/// Each entry is the plant itself plus `added_at`, so a list loads with one
/// query and needs no extra reads per plant.
///
/// Used as is for favorites. Collections that need more override the hooks
/// ([prepareEntry], [onAdded], [onRemoved], [onLoaded]): the garden adds a
/// care schedule and keeps the watering reminders in step.
class PlantCollectionRepository implements IPlantCollectionRepository {
  PlantCollectionRepository({
    required this.collection,
    required IStorageService storageService,
    required FirebaseFirestore firestore,
    required ICrashlyticsService crashlytics,
  })  : _storageService = storageService,
        _firestore = firestore,
        _crashlytics = crashlytics,
        _migration = LegacyPlantListMigration(firestore);

  final PlantCollection collection;
  final IStorageService _storageService;
  final FirebaseFirestore _firestore;
  final ICrashlyticsService _crashlytics;
  final LegacyPlantListMigration _migration;

  /// The user whose old-layout data was already checked in this session.
  String? _migratedUid;

  @protected
  ICrashlyticsService get crashlytics => _crashlytics;

  CollectionReference<Json> _entries(String uid) => _firestore
      .collection(FirestorePaths.users)
      .doc(uid)
      .collection(collection.path);

  @override
  Future<Either<Failure, List<PlantData>>> getPlants() async {
    final uid = _storageService.getId();
    if (uid == null) return const Left(AuthFailure('You are not logged in'));

    try {
      await _migrateOnce(uid);
      final snapshot = await _entries(uid)
          .orderBy(FirestorePaths.addedAt, descending: true)
          .get();
      final plants =
          snapshot.docs.map((doc) => PlantData.fromJson(doc.data())).toList();
      await _runHook(() => onLoaded(plants), 'after loading');
      return Right(plants);
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Could not load the ${collection.name} list',
          fallbackMessage: 'Could not load your ${collection.label}'));
    }
  }

  @override
  Future<Either<Failure, PlantData>> add(PlantData plant) async {
    final uid = _storageService.getId();
    if (uid == null) return const Left(AuthFailure('You are not logged in'));
    final id = plant.id;
    if (id == null) {
      return const Left(UnexpectedFailure('This plant has no id'));
    }

    try {
      final entry = await prepareEntry(plant);
      await _entries(uid).doc('$id').set({
        ...entry.toJson(),
        FirestorePaths.addedAt: FieldValue.serverTimestamp(),
      });
      await _runHook(() => onAdded(entry), 'after adding $id');
      return Right(entry);
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Could not add $id to ${collection.name}',
          fallbackMessage: 'Could not add to your ${collection.label}'));
    }
  }

  @override
  Future<Either<Failure, Unit>> remove(int plantId) async {
    final uid = _storageService.getId();
    if (uid == null) return const Left(AuthFailure('You are not logged in'));

    try {
      await _entries(uid).doc('$plantId').delete();
      await _runHook(() => onRemoved(plantId), 'after removing $plantId');
      return const Right(unit);
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Could not remove $plantId from ${collection.name}',
          fallbackMessage: 'Could not remove from your ${collection.label}'));
    }
  }

  /// Hook: the entry to store for [plant]. A failure here fails the add.
  @protected
  Future<PlantData> prepareEntry(PlantData plant) async => plant;

  /// Hook: runs after [entry] was saved.
  @protected
  Future<void> onAdded(PlantData entry) async {}

  /// Hook: runs after the plant was removed.
  @protected
  Future<void> onRemoved(int plantId) async {}

  /// Hook: runs after the list was loaded.
  @protected
  Future<void> onLoaded(List<PlantData> plants) async {}

  /// The data is already saved when a hook runs, so a hook failure is
  /// reported instead of failing the call.
  Future<void> _runHook(Future<void> Function() hook, String when) async {
    try {
      await hook();
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: '${collection.name} hook failed $when');
    }
  }

  /// Old-layout data is moved once per user and session. A failed move is
  /// reported and tried again on the next load.
  Future<void> _migrateOnce(String uid) async {
    if (_migratedUid == uid) return;
    try {
      await _migration.migrate(uid, collection);
      _migratedUid = uid;
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not migrate the old ${collection.name} list');
    }
  }
}
