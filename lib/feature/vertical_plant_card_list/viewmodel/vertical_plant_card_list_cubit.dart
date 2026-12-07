import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';

import '../../../core/utils/cancelable_requests.dart';
import '../repository/i_vertical_plant_card_list_repository.dart';

part 'vertical_plant_card_list_state.dart';

/// Infinite-scroll list of plants for one query.
///
/// * The end of the list comes from the server's `last_page`.
/// * A failed next page keeps the loaded plants and exposes [loadMorePlants]
///   again for retry.
/// * Plants are de-duplicated by id across pages.
/// * Starting a new query/refresh aborts the HTTP request still in flight.
class VerticalPlantCardListCubit extends Cubit<VerticalPlantCardListState>
    with CancelableRequests<VerticalPlantCardListState> {
  VerticalPlantCardListCubit(this._repository)
      : super(VerticalPlantCardListInitial());

  final IVerticalPlantCardListRepository _repository;

  static const int _firstPage = 1;

  /// Safety net: max consecutive pages that may add no new plants before we
  /// stop auto-advancing (avoids hammering the API on odd responses).
  static const int _maxEmptyPagesInARow = 3;

  QueryParametersModel? _query;
  final List<PlantData> _plants = [];
  final Set<int> _plantIds = {};
  int _currentPage = 0;
  bool _hasReachedMax = false;
  bool _isLoadingMore = false;
  bool _isRefreshing = false;
  String? _loadMoreError;
  int _emptyPagesInARow = 0;

  /// Incremented whenever the list is replaced; stale responses compare
  /// against it and are dropped.
  int _generation = 0;

  bool get hasReachedMax => _hasReachedMax;
  int get totalPlants => _plants.length;
  QueryParametersModel? get currentQueryParameters => _query;

  /// Starts a fresh list for [query] from page 1.
  Future<void> loadPlants(QueryParametersModel query) async {
    _reset(query);
    emit(VerticalPlantCardListLoadingState());
    final generation = _generation;

    final result = await _repository.getPlantsByCategory(
        query.copyWith(page: _firstPage),
        cancelToken: newRequestToken());
    if (_isStale(generation)) return;

    await result.fold(
      (failure) async => emit(VerticalPlantCardListErrorState(failure.message)),
      (page) => _showPage(page),
    );
  }

  /// Shows an already fetched first page (e.g. "Similar plants") and lets the
  /// user continue from page 2 without re-downloading page 1.
  Future<void> showFirstPage(
      QueryParametersModel query, PlantModel firstPage) async {
    _reset(query);
    await _showPage(firstPage);
  }

  Future<void> _showPage(PlantModel firstPage) async {
    final added = _applyPage(firstPage, _firstPage);
    _emitSuccess();
    // Page 1 had only filtered-out items: fetch on until something shows.
    if (added == 0 && !_hasReachedMax) await loadMorePlants();
  }

  /// Loads the next page. Also used as "retry" after a failed page.
  Future<void> loadMorePlants() async {
    if (_query == null ||
        _hasReachedMax ||
        _isLoadingMore ||
        _isRefreshing ||
        state is! VerticalPlantCardListSuccessState) {
      return;
    }

    _isLoadingMore = true;
    _loadMoreError = null;
    _emitSuccess();

    final generation = _generation;
    final nextPage = _currentPage + 1;
    final result = await _repository.getPlantsByCategory(
        _query!.copyWith(page: nextPage),
        cancelToken: newRequestToken());
    if (_isStale(generation)) return;

    _isLoadingMore = false;
    var addedNothing = false;
    result.fold(
      (failure) => _loadMoreError = failure.message,
      (page) => addedNothing = _applyPage(page, nextPage) == 0,
    );
    _emitSuccess();

    // A page whose items were all filtered/duplicates doesn't grow the list,
    // so no scroll event would ever request the next one. Advance directly.
    if (addedNothing && !_hasReachedMax) {
      if (++_emptyPagesInARow < _maxEmptyPagesInARow) {
        await loadMorePlants();
      }
    } else {
      _emptyPagesInARow = 0;
    }
  }

  /// Pull-to-refresh: reloads page 1 but keeps showing the current list until
  /// the new data arrives (or keeps it if the refresh fails).
  Future<void> refreshPlants() async {
    final query = _query;
    if (query == null) return;
    if (_plants.isEmpty) return loadPlants(query);

    final generation = ++_generation;
    _isRefreshing = true;
    _isLoadingMore = false;

    final result = await _repository.getPlantsByCategory(
        query.copyWith(page: _firstPage),
        cancelToken: newRequestToken());
    if (_isStale(generation)) return;
    _isRefreshing = false;

    result.fold(
      (failure) => _emitSuccess(refreshError: failure.message),
      (page) {
        _plants.clear();
        _plantIds.clear();
        _hasReachedMax = false;
        _loadMoreError = null;
        _emptyPagesInARow = 0;
        _applyPage(page, _firstPage);
        _emitSuccess();
      },
    );
  }

  /// Appends new, unique plants and updates paging flags.
  /// Returns how many plants were actually added.
  int _applyPage(PlantModel page, int pageNumber) {
    var added = 0;
    for (final plant in page.data ?? const <PlantData>[]) {
      final id = plant.id;
      if (id != null && !_plantIds.add(id)) continue; // duplicate
      _plants.add(plant);
      added++;
    }
    _currentPage = pageNumber;
    _hasReachedMax =
        page.pageInfo?.isLastPage(rawItemCount: page.rawItemCount) ??
            page.rawItemCount == 0;
    return added;
  }

  void _emitSuccess({String? refreshError}) {
    emit(VerticalPlantCardListSuccessState(
      PlantModel(data: List.unmodifiable(_plants)),
      isLoadingMore: _isLoadingMore,
      hasReachedMax: _hasReachedMax,
      loadMoreError: _loadMoreError,
      refreshError: refreshError,
    ));
  }

  void _reset(QueryParametersModel query) {
    cancelRequests();
    _generation++;
    _query = query;
    _plants.clear();
    _plantIds.clear();
    _currentPage = 0;
    _hasReachedMax = false;
    _isLoadingMore = false;
    _isRefreshing = false;
    _loadMoreError = null;
    _emptyPagesInARow = 0;
  }

  bool _isStale(int generation) => isClosed || generation != _generation;
}
