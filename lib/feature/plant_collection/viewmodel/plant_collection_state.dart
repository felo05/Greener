part of 'plant_collection_cubit.dart';

@immutable
sealed class PlantCollectionState extends Equatable {
  const PlantCollectionState();

  /// Whether the plant with [plantId] is in the collection.
  bool contains(int? plantId) => false;

  @override
  List<Object?> get props => const [];
}

/// Nothing loaded yet (or the user logged out).
final class PlantCollectionInitial extends PlantCollectionState {
  const PlantCollectionInitial();
}

/// First load in progress.
final class PlantCollectionLoading extends PlantCollectionState {
  const PlantCollectionLoading();
}

/// The first load failed and there is nothing to show.
final class PlantCollectionError extends PlantCollectionState {
  const PlantCollectionError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class PlantCollectionLoaded extends PlantCollectionState {
  PlantCollectionLoaded(List<PlantData> plants)
      : plants = List.unmodifiable(plants),
        _ids = {
          for (final plant in plants)
            if (plant.id != null) plant.id!
        };

  /// Most recently added first.
  final List<PlantData> plants;
  final Set<int> _ids;

  @override
  bool contains(int? plantId) => _ids.contains(plantId);

  @override
  List<Object?> get props => [plants];
}

/// An add, remove or refresh failed. [plants] is the list as it is now, after
/// any optimistic change was undone; the UI shows [message] once.
final class PlantCollectionActionFailed extends PlantCollectionLoaded {
  PlantCollectionActionFailed(super.plants, this.message);

  final String message;

  @override
  List<Object?> get props => [plants, message];
}
