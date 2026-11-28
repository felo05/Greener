import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';

import '../../../home/model/plant_model.dart';
import '../../repository/i_plant_details_repository.dart';

part 'similar_plants_state.dart';

class SimilarPlantsCubit extends Cubit<SimilarPlantsState> {
  SimilarPlantsCubit(this._plantDetailsRepository) : super(SimilarPlantsInitial());

  final IPlantDetailsRepository _plantDetailsRepository;

  // Production-ready: Request cancellation
  Completer<void>? _currentRequest;
  QueryParametersModel? _currentQueryParameters;

  Future<void> getRelatedPlants(QueryParametersModel plantQueryParameters) async {
    // Production-ready: Cancel any ongoing request
    _cancelCurrentRequest();

    _currentQueryParameters = plantQueryParameters;
    emit(SimilarPlantsLoadingState());

    // Production-ready: Create cancellable request
    final completer = Completer<void>();
    _currentRequest = completer;

    try {
      final result = await _plantDetailsRepository.getSimilarPlant(plantQueryParameters);

      // Production-ready: Check if request was cancelled
      if (_currentRequest != completer) return;

      result.fold(
        (failure) => emit(SimilarPlantsErrorState(
          failure
        )),
        (data) => emit(SimilarPlantsSuccessState(data)),
      );
    } catch (e) {
      // Production-ready: Handle unexpected errors
      if (_currentRequest == completer) {
        emit(SimilarPlantsErrorState('An unexpected error occurred: $e'));
      }
    } finally {
      // Production-ready: Clean up request reference
      if (_currentRequest == completer) {
        _currentRequest = null;
        completer.complete();
      }
    }
  }

  // Production-ready: Retry functionality
  Future<void> retry() async {
    if (_currentQueryParameters != null) {
      await getRelatedPlants(_currentQueryParameters!);
    }
  }

  // Production-ready: Cancel ongoing requests
  void _cancelCurrentRequest() {
    if (_currentRequest != null && !_currentRequest!.isCompleted) {
      _currentRequest = null;
    }
  }

  // Production-ready: Proper cleanup on dispose
  @override
  Future<void> close() {
    _cancelCurrentRequest();
    return super.close();
  }
}
