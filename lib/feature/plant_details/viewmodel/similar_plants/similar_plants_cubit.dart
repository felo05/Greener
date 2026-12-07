import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';

import '../../../../core/utils/cancelable_requests.dart';
import '../../../home/model/plant_model.dart';
import '../../repository/i_plant_details_repository.dart';

part 'similar_plants_state.dart';

class SimilarPlantsCubit extends Cubit<SimilarPlantsState>
    with CancelableRequests<SimilarPlantsState> {
  SimilarPlantsCubit(this._plantDetailsRepository)
      : super(SimilarPlantsInitial());

  final IPlantDetailsRepository _plantDetailsRepository;
  QueryParametersModel? _currentQueryParameters;

  /// Loads plants matching [plantQueryParameters], aborting any request still
  /// running.
  Future<void> getRelatedPlants(
      QueryParametersModel plantQueryParameters) async {
    final token = newRequestToken();
    _currentQueryParameters = plantQueryParameters;
    emit(SimilarPlantsLoadingState());

    final result = await _plantDetailsRepository
        .getSimilarPlant(plantQueryParameters, cancelToken: token);
    if (isClosed || token.isCancelled) return;

    result.fold(
      (failure) => emit(SimilarPlantsErrorState(failure.message)),
      (data) => emit(SimilarPlantsSuccessState(data)),
    );
  }

  Future<void> retry() async {
    final query = _currentQueryParameters;
    if (query != null) await getRelatedPlants(query);
  }
}
