import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';

import '../repository/i_vertical_plant_card_list_repository.dart';

part 'vertical_plant_card_list_state.dart';

class VerticalPlantCardListCubit extends Cubit<VerticalPlantCardListState> {
  VerticalPlantCardListCubit(this._repository)
      : super(VerticalPlantCardListInitial());

  final IVerticalPlantCardListRepository _repository;

  Completer<void>? _currentRequest;

  QueryParametersModel? _currentQueryParameters;
  final List<PlantData> _plants = [];
  bool _hasReachedMax = false;
  bool _isLoadingMore = false;

  static const int _initialPage = 1;
  static const int _pageSize = 20;

  bool get isLoading => _isLoadingMore;
  bool get hasReachedMax => _hasReachedMax;
  QueryParametersModel? get currentQueryParameters => _currentQueryParameters;
  int get totalPlants => _plants.length;

  Future<void> loadPlants(QueryParametersModel queryParameters) async {
    _cancelCurrentRequest();

    final isNewQuery = _currentQueryParameters == null ||
        !_isSameQuery(_currentQueryParameters!, queryParameters);

    if (isNewQuery) {
      _resetPaginationState();
      _currentQueryParameters = queryParameters.copyWith(page: _initialPage);
      emit(VerticalPlantCardListLoadingState());
    } else {
      if (_hasReachedMax || _isLoadingMore) return;
      _currentQueryParameters = queryParameters;
      _isLoadingMore = true;
      emit(VerticalPlantCardListSuccessState(
        PlantModel(data: List.from(_plants)),
        isLoadingMore: true,
      ));
    }

    await _performRequest();
  }

  Future<void> loadMorePlants() async {
    if (_currentQueryParameters == null ||
        _hasReachedMax ||
        _isLoadingMore ||
        _currentRequest != null) {
      return;
    }

    final nextPage = (_currentQueryParameters!.page ?? _initialPage) + 1;
    await loadPlants(_currentQueryParameters!.copyWith(page: nextPage));
  }

  Future<void> refreshPlants() async {
    if (_currentQueryParameters == null) return;

    _cancelCurrentRequest();
    _resetPaginationState();
    emit(VerticalPlantCardListLoadingState());

    _currentQueryParameters = _currentQueryParameters!.copyWith(page: _initialPage);

    await _performRefreshRequest();
  }



  Future<void> _performRequest() async {
    if (_currentQueryParameters == null) return;

    final completer = Completer<void>();
    _currentRequest = completer;

    try {
      final result = await _repository.getPlantsByCategory(_currentQueryParameters!);

      if (_currentRequest != completer) return;

      result.fold(
        (failure) => _handleFailure(failure),
        (data) => _handleSuccess(data),
      );
    } catch (e) {
      if (_currentRequest == completer) {
        _handleFailure('An unexpected error occurred: $e');
      }
    } finally {
      if (_currentRequest == completer) {
        _currentRequest = null;
        completer.complete();
      }
    }
  }

  Future<void> _performRefreshRequest() async {
    if (_currentQueryParameters == null) return;

    final completer = Completer<void>();
    _currentRequest = completer;

    try {
      final result = await _repository.getPlantsByCategory(_currentQueryParameters!);

      if (_currentRequest != completer) return;

      result.fold(
        (failure) => _handleFailure(failure),
        (data) => _handleSuccess(data),
      );
    } catch (e) {
      if (_currentRequest == completer) {
        _handleFailure('An unexpected error occurred: $e');
      }
    } finally {
      if (_currentRequest == completer) {
        _currentRequest = null;
        completer.complete();
      }
    }
  }

  void _handleFailure(String errorMessage) {
    _isLoadingMore = false;
    emit(VerticalPlantCardListErrorState(errorMessage));
  }

  void _handleSuccess(PlantModel data) {
    _isLoadingMore = false;

    final newPlants = data.data ?? [];

    if (newPlants.isEmpty || newPlants.length < _pageSize) {
      _hasReachedMax = true;
    }

    if (newPlants.isNotEmpty) {
      _plants.addAll(newPlants);
    }

    emit(VerticalPlantCardListSuccessState(
      PlantModel(data: List.from(_plants)),
    ));
  }

  void _cancelCurrentRequest() {
    if (_currentRequest != null && !_currentRequest!.isCompleted) {
      _currentRequest = null;
    }
  }

  void _resetPaginationState() {
    _plants.clear();
    _hasReachedMax = false;
    _isLoadingMore = false;
  }

  bool _isSameQuery(QueryParametersModel current, QueryParametersModel new_) {
    if (current.q != new_.q) return false;
    if (current.indoor != new_.indoor) return false;
    if (current.edible != new_.edible) return false;
    if (current.poisonous != new_.poisonous) return false;
    if (current.watering != new_.watering) return false;
    return current.cycle == new_.cycle;
  }

  @override
  Future<void> close() {
    _cancelCurrentRequest();
    return super.close();
  }
}
