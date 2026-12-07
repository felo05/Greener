import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../home/model/plant_model.dart';
import '../model/plant_collection.dart';

/// Moves a list from the old layout to the current one.
///
/// Old: `users/{uid}.favorite` / `.garden` were int arrays of plant ids, and
/// every list screen read each `plant/{id}` document on its own.
/// New: one document per plant in `users/{uid}/favorites` / `garden`, holding
/// what the list shows, so a list is one query.
///
/// Runs in a single batch: the entries are written and the old field is
/// deleted together, so a failure leaves the old data in place for the next
/// try. Ids without a `plant` document have nothing to show and are dropped.
class LegacyPlantListMigration {
  const LegacyPlantListMigration(this._firestore);

  final FirebaseFirestore _firestore;

  /// Does nothing when the user has no data in the old layout.
  Future<void> migrate(String uid, PlantCollection collection) async {
    final userRef = _firestore.collection(FirestorePaths.users).doc(uid);
    final legacy = (await userRef.get()).data()?[collection.legacyField];
    if (legacy is! List) return;

    final ids = legacy.whereType<int>().toList();
    final plants = await Future.wait(ids.map(
        (id) => _firestore.collection(FirestorePaths.plants).doc('$id').get()));

    final entries = userRef.collection(collection.path);
    final batch = _firestore.batch();
    for (var i = 0; i < ids.length; i++) {
      final plant = plants[i].data();
      if (plant == null) continue;
      // Through PlantData, so only known fields are written (see the rules).
      final entry = PlantData.fromJson({...plant, 'id': ids[i]});
      batch.set(entries.doc('${ids[i]}'), {
        ...entry.toJson(),
        FirestorePaths.addedAt: FieldValue.serverTimestamp(),
      });
    }
    batch.update(userRef, {collection.legacyField: FieldValue.delete()});
    await batch.commit();
  }
}
