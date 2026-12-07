import '../../plant_collection/viewmodel/plant_collection_cubit.dart';

/// The user's favorite plants, provided app-wide.
class FavoriteCubit extends PlantCollectionCubit {
  FavoriteCubit(super.repository, {required super.signedOut});
}
