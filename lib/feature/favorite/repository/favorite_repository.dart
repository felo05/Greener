import '../../plant_collection/model/plant_collection.dart';
import '../../plant_collection/repository/plant_collection_repository.dart';

/// The user's favorite plants: a [PlantCollectionRepository] with no extra
/// behaviour.
class FavoriteRepository extends PlantCollectionRepository {
  FavoriteRepository({
    required super.storageService,
    required super.firestore,
    required super.crashlytics,
  }) : super(collection: PlantCollection.favorites);
}
