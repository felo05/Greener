import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../home/model/plant_model.dart';
import '../repository/i_my_garden_repository.dart';
part 'my_garden_state.dart';

class MyGardenCubit extends Cubit<MyGardenState> {
  MyGardenCubit(this._myGardenRepository) : super(MyGardenInitial());

  final IMyGardenRepository _myGardenRepository;
  Set<int> _myGardenIds = {};
  List<PlantData> _myGardenPlants = [];

  Future<void> getMyGardenPlants() async {
    emit(MyGardenLoadingState());
    try {
      _myGardenIds = (await _myGardenRepository.getMyGardenIds()).toSet();
      final result = await _myGardenRepository.getPlants();
      result.fold((failure) {
        emit(MyGardenErrorState(failure.message));
      }, (data) {
        _myGardenPlants = data;
        for (var plant in data) {
          plant.inMyGarden = _myGardenIds.contains(plant.id);
        }
        emit(MyGardenSuccessState(data));
      });
    } catch (e) {
      emit(MyGardenErrorState('Failed to load garden plants: ${e.toString()}'));
    }
  }

  Future<void> addToMyGarden(PlantData plant) async {
    if (_myGardenIds.contains(plant.id)) return; // Already in garden

    // Optimistic update
    _myGardenIds.add(plant.id!);
    plant.inMyGarden = true;
    _myGardenPlants.add(plant);
    emit(MyGardenSuccessState(List.from(_myGardenPlants)));

    final result = await _myGardenRepository.addPlant(plant);
    result.fold((failure) {
      // Rollback on error
      _myGardenIds.remove(plant.id!);
      plant.inMyGarden = false;
      _myGardenPlants.removeWhere((p) => p.id == plant.id);
      emit(MyGardenErrorState(failure.message));
      // Restore previous state
      emit(MyGardenSuccessState(List.from(_myGardenPlants)));
    }, (_) {});
  }

  Future<void> removeFromMyGarden(PlantData plant) async {
    if (!_myGardenIds.contains(plant.id)) return; // Not in garden

    // Optimistic update
    _myGardenIds.remove(plant.id!);
    plant.inMyGarden = false;
    _myGardenPlants.removeWhere((p) => p.id == plant.id);
    emit(MyGardenSuccessState(List.from(_myGardenPlants)));

    final result = await _myGardenRepository.removePlant(plant);
    result.fold((failure) {
      // Rollback on error
      _myGardenIds.add(plant.id!);
      plant.inMyGarden = true;
      _myGardenPlants.add(plant);
      emit(MyGardenErrorState(failure.message));
      // Restore previous state
      emit(MyGardenSuccessState(List.from(_myGardenPlants)));
    }, (_) {});
  }

  bool isInMyGarden(int plantId) => _myGardenIds.contains(plantId);

  /// Clears all state for the current user (call on logout).
  void reset() {
    _myGardenRepository.clearCache();
    _myGardenIds = {};
    _myGardenPlants = [];
    emit(MyGardenInitial());
  }

  void updatePlantGardenStatus(PlantData plant) {
    plant.inMyGarden = _myGardenIds.contains(plant.id);
  }
}
