import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/pagination/page_info.dart';
import '../../../core/utils/cancelable_requests.dart';
import '../repository/i_search_repository.dart';

part 'search_state.dart';

/// Paginated search over plants, diseases or FAQs.
///
/// Same rules as the plant list: end of list from `last_page`, failed pages
/// keep loaded results, stale responses (after a new query/topic) are ignored.
class SearchCubit extends Cubit<SearchState>
    with CancelableRequests<SearchState> {
  SearchCubit(this._searchRepository) : super(SearchInitial());

  final ISearchRepository _searchRepository;

  static const int _firstPage = 1;

  String? _currentQuery;
  String? _currentTopic;
  int _currentPage = 0;
  final List<dynamic> _items = [];
  bool _hasReachedMax = false;
  bool _isLoadingMore = false;
  String? _loadMoreError;
  int _generation = 0;

  bool get isLoadingMore => _isLoadingMore;
  bool get hasReachedMax => _hasReachedMax;
  String? get currentQuery => _currentQuery;
  String? get currentTopic => _currentTopic;
  int get totalItems => _items.length;

  Future<void> initiateSearch(String query, String topic) async {
    if (query.trim().isEmpty) return;
    _reset();
    _currentQuery = query.trim();
    _currentTopic = topic;
    await _loadFirstPage();
  }

  Future<void> changeSearchTopic(String newTopic) async {
    if (_currentQuery == null || newTopic == _currentTopic) return;
    final query = _currentQuery;
    _reset();
    _currentQuery = query;
    _currentTopic = newTopic;
    await _loadFirstPage();
  }

  /// Loads the next page. Also used as "retry" after a failed page.
  Future<void> loadMoreResults() async {
    if (_isLoadingMore ||
        _hasReachedMax ||
        _currentQuery == null ||
        _currentTopic == null ||
        state is! SearchSuccessState) {
      return;
    }

    _isLoadingMore = true;
    _loadMoreError = null;
    _emitSuccess();

    final generation = _generation;
    final nextPage = _currentPage + 1;
    final result = await _searchRepository.search(
        _currentQuery!, _currentTopic!, nextPage,
        cancelToken: newRequestToken());
    if (_isStale(generation)) return;

    _isLoadingMore = false;
    result.fold(
      (failure) => _loadMoreError = failure.message,
      (data) => _applyPage(data, nextPage),
    );
    _emitSuccess();
  }

  void clearSearch() {
    _reset();
    _currentQuery = null;
    _currentTopic = null;
    emit(SearchInitial());
  }

  Future<void> _loadFirstPage() async {
    emit(SearchLoadingState());
    final generation = _generation;
    final result = await _searchRepository.search(
        _currentQuery!, _currentTopic!, _firstPage,
        cancelToken: newRequestToken());
    if (_isStale(generation)) return;

    result.fold(
      (failure) => emit(SearchErrorState(failure.message)),
      (data) {
        _applyPage(data, _firstPage);
        _emitSuccess();
      },
    );
  }

  void _applyPage(dynamic data, int pageNumber) {
    final List<dynamic> newItems =
        (data is Paginated && (data as dynamic).data is List)
            ? List<dynamic>.from((data as dynamic).data as List)
            : const [];
    _items.addAll(newItems);
    _currentPage = pageNumber;
    _hasReachedMax = data is Paginated
        ? (data.pageInfo?.isLastPage(rawItemCount: data.rawItemCount) ??
            data.rawItemCount == 0)
        : true; // unknown response type: don't paginate
  }

  void _emitSuccess() {
    emit(SearchSuccessState(
      List.unmodifiable(_items),
      _hasReachedMax,
      isLoadingMore: _isLoadingMore,
      loadMoreError: _loadMoreError,
    ));
  }

  void _reset() {
    cancelRequests();
    _generation++;
    _items.clear();
    _hasReachedMax = false;
    _isLoadingMore = false;
    _loadMoreError = null;
    _currentPage = 0;
  }

  bool _isStale(int generation) => isClosed || generation != _generation;
}
