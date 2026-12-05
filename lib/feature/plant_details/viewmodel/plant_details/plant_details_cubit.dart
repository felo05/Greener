import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/cancelable_requests.dart';
import '../../model/plant_details_model.dart';
import '../../repository/i_plant_details_repository.dart';

part 'plant_details_state.dart';

class PlantDetailsCubit extends Cubit<PlantDetailsState>
    with CancelableRequests<PlantDetailsState> {
  PlantDetailsCubit(this._plantDetailsRepository)
      : super(PlantDetailsInitial());

  final IPlantDetailsRepository _plantDetailsRepository;
  int? _currentPlantId;

  /// Loads details for [plantId], aborting any request still running.
  Future<void> getPlantDetails(int plantId) async {
    final token = newRequestToken();
    _currentPlantId = plantId;
    emit(PlantDetailsLoadingState());

    final result = await _plantDetailsRepository.getPlantDetails(plantId,
        cancelToken: token);
    if (isClosed || token.isCancelled) return;

    result.fold(
      (failure) => emit(PlantDetailsErrorState(failure.message)),
      (data) => emit(PlantDetailsSuccessState(data)),
    );
  }

  Future<void> retry() async {
    final id = _currentPlantId;
    if (id != null) await getPlantDetails(id);
  }

  Future<void> refresh() => retry();
}
