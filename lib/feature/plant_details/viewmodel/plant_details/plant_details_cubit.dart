import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../model/plant_details_model.dart';
import '../../repository/i_plant_details_repository.dart';

part 'plant_details_state.dart';

class PlantDetailsCubit extends Cubit<PlantDetailsState> {
  PlantDetailsCubit(this._plantDetailsRepository) : super(PlantDetailsInitial());

  final IPlantDetailsRepository _plantDetailsRepository;

  // Production-ready: Request cancellation
  Completer<void>? _currentRequest;
  int? _currentPlantId;

  Future<void> getPlantDetails(int plantId) async {
    // Production-ready: Cancel any ongoing request
    _cancelCurrentRequest();

    _currentPlantId = plantId;
    emit(PlantDetailsLoadingState());

    // Production-ready: Create cancellable request
    final completer = Completer<void>();
    _currentRequest = completer;

    try {
      final result = await _plantDetailsRepository.getPlantDetails(plantId);

      // Production-ready: Check if request was cancelled
      if (_currentRequest != completer) return;

      result.fold(
        (failure) => emit(PlantDetailsErrorState(
          failure
        )),
        (data) => emit(PlantDetailsSuccessState(data)),
      );
    } catch (e) {
      // Production-ready: Handle unexpected errors
      if (_currentRequest == completer) {
        emit(PlantDetailsErrorState('An unexpected error occurred: $e'));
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
    if (_currentPlantId != null) {
      await getPlantDetails(_currentPlantId!);
    }
  }

  // Production-ready: Refresh functionality
  Future<void> refresh() async {
    if (_currentPlantId != null) {
      await getPlantDetails(_currentPlantId!);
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
