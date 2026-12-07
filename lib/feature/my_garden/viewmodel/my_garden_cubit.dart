import '../../plant_collection/viewmodel/plant_collection_cubit.dart';

/// The user's garden, provided app-wide.
class MyGardenCubit extends PlantCollectionCubit {
  MyGardenCubit(super.repository, {required super.signedOut});
}
