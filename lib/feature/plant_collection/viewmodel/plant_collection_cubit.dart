import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/model/plant_model.dart';
import '../repository/i_plant_collection_repository.dart';

part 'plant_collection_state.dart';

/// State of one of the user's plant lists (favorites or garden).
///
/// Provided app-wide, so every screen shows the same list. Adds and removes
/// are optimistic: the list changes at once and is put back if the write
/// fails. Subclassed per list only so each gets its own provider type.
///
/// Observes [signedOut] and forgets the list when the user signs out, so the
/// next user never sees it. Results of requests started before that are
/// dropped.
abstract class PlantCollectionCubit extends Cubit<PlantCollectionState> {
  PlantCollectionCubit(this._repository, {required Stream<void> signedOut})
      : super(const PlantCollectionInitial()) {
    _signedOutSubscription = signedOut.listen((_) => reset());
  }

  final IPlantCollectionRepository _repository;
  late final StreamSubscription<void> _signedOutSubscription;

  /// Bumped by [reset]; a request whose session ended emits nothing.
  int _session = 0;

  List<PlantData> get _plants => switch (state) {
        PlantCollectionLoaded(:final plants) => plants,
        _ => const [],
      };

  bool contains(int? plantId) => state.contains(plantId);

  /// Loads the list. Once loaded, a refresh keeps showing the current list,
  /// and a failed refresh keeps it too.
  Future<void> load() async {
    final current = state;
    emit(current is PlantCollectionLoaded
        // A fresh Loaded, so a second failed refresh is still reported.
        ? PlantCollectionLoaded(current.plants)
        : const PlantCollectionLoading());

    final session = _session;
    final result = await _repository.getPlants();
    if (_isStale(session)) return;
    result.fold(
      (failure) => emit(current is PlantCollectionLoaded
          ? PlantCollectionActionFailed(_plants, failure.message)
          : PlantCollectionError(failure.message)),
      (plants) => emit(PlantCollectionLoaded(plants)),
    );
  }

  Future<void> toggle(PlantData plant) =>
      contains(plant.id) ? remove(plant) : add(plant);

  Future<void> add(PlantData plant) async {
    final id = plant.id;
    if (id == null || contains(id)) return;
    final wasLoaded = state is PlantCollectionLoaded;

    emit(PlantCollectionLoaded([plant, ..._plants]));
    final session = _session;
    final result = await _repository.add(plant);
    if (_isStale(session)) return;
    result.fold(
      (failure) =>
          emit(PlantCollectionActionFailed(_without(id), failure.message)),
      // The stored entry may carry more (e.g. the garden's care schedule).
      (saved) => emit(PlantCollectionLoaded(
          [for (final p in _plants) p.id == id ? saved : p])),
    );
    // Added before the list was loaded: fetch the rest of it.
    if (!wasLoaded && result.isRight()) await load();
  }

  Future<void> remove(PlantData plant) async {
    final id = plant.id;
    if (id == null || !contains(id)) return;
    final index = _plants.indexWhere((p) => p.id == id);
    final removed = _plants[index];

    emit(PlantCollectionLoaded(_without(id)));
    final session = _session;
    final result = await _repository.remove(id);
    if (_isStale(session)) return;
    result.fold(
      (failure) {
        final restored = [..._plants]
          ..insert(index.clamp(0, _plants.length), removed);
        emit(PlantCollectionActionFailed(restored, failure.message));
      },
      (_) {},
    );
  }

  /// Forgets the list. Called on sign-out.
  void reset() {
    _session++;
    if (!isClosed) emit(const PlantCollectionInitial());
  }

  bool _isStale(int session) => isClosed || session != _session;

  @override
  Future<void> close() async {
    await _signedOutSubscription.cancel();
    return super.close();
  }

  List<PlantData> _without(int id) => [
        for (final p in _plants)
          if (p.id != id) p
      ];
}
