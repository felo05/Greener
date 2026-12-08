import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/cancelable_requests.dart';
import '../model/search_results.dart';
import '../model/search_topic.dart';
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

  SearchTopic _topic = SearchTopic.plants;
  String? _currentQuery;
  int _currentPage = 0;
  SearchResults<Object?>? _results;
  bool _hasReachedMax = false;
  bool _isLoadingMore = false;
  String? _loadMoreError;
  int _generation = 0;

  bool get isLoadingMore => _isLoadingMore;
  bool get hasReachedMax => _hasReachedMax;
  String? get currentQuery => _currentQuery;
  SearchTopic get topic => _topic;
  int get totalItems => _results?.items.length ?? 0;

  /// Searches [query] in the current [topic].
  Future<void> initiateSearch(String query) async {
    if (query.trim().isEmpty) return;
    _reset();
    _currentQuery = query.trim();
    await _loadFirstPage();
  }

  /// Switches topic, and searches the current query again if there is one.
  Future<void> selectTopic(SearchTopic topic) async {
    if (topic == _topic) return;
    _topic = topic;
    final query = _currentQuery;
    if (query != null) await initiateSearch(query);
  }

  /// Loads the next page. Also used as "retry" after a failed page.
  Future<void> loadMoreResults() async {
    if (_isLoadingMore ||
        _hasReachedMax ||
        _currentQuery == null ||
        state is! SearchSuccessState) {
      return;
    }

    _isLoadingMore = true;
    _loadMoreError = null;
    _emitSuccess();

    final generation = _generation;
    final nextPage = _currentPage + 1;
    final result = await _searchRepository.search(
        _currentQuery!, _topic, nextPage,
        cancelToken: newRequestToken());
    if (_isStale(generation)) return;

    _isLoadingMore = false;
    result.fold(
      (failure) => _loadMoreError = failure.message,
      (page) => _applyPage(page, nextPage),
    );
    _emitSuccess();
  }

  /// Pull-to-refresh: loads the first page of the current query again.
  ///
  /// Unlike [initiateSearch] there is no loading state: the results on
  /// screen stay until the new ones arrive, and stay if the reload fails.
  /// Returns the failure message, or null on success (or with no query).
  Future<String?> refresh() async {
    final query = _currentQuery;
    if (query == null) return null;
    final hadResults = state is SearchSuccessState;

    // Drops a next page that's still loading; it would follow the old list.
    _generation++;
    final generation = _generation;
    final result = await _searchRepository.search(query, _topic, _firstPage,
        cancelToken: newRequestToken());
    if (_isStale(generation)) return null;

    _isLoadingMore = false;
    return result.fold(
      (failure) {
        if (hadResults) {
          _emitSuccess();
        } else {
          emit(SearchErrorState(failure.message));
        }
        return failure.message;
      },
      (page) {
        _results = null;
        _loadMoreError = null;
        _applyPage(page, _firstPage);
        _emitSuccess();
        return null;
      },
    );
  }

  void clearSearch() {
    _reset();
    _currentQuery = null;
    emit(SearchInitial());
  }

  Future<void> _loadFirstPage() async {
    emit(SearchLoadingState());
    final generation = _generation;
    final result = await _searchRepository.search(
        _currentQuery!, _topic, _firstPage,
        cancelToken: newRequestToken());
    if (_isStale(generation)) return;

    result.fold(
      (failure) => emit(SearchErrorState(failure.message)),
      (page) {
        _applyPage(page, _firstPage);
        _emitSuccess();
      },
    );
  }

  void _applyPage(SearchPage page, int pageNumber) {
    final current = _results;
    _results =
        current == null ? page.results : current.followedBy(page.results);
    _currentPage = pageNumber;
    _hasReachedMax = page.isLastPage;
  }

  void _emitSuccess() {
    emit(SearchSuccessState(
      _results!,
      _hasReachedMax,
      isLoadingMore: _isLoadingMore,
      loadMoreError: _loadMoreError,
    ));
  }

  void _reset() {
    cancelRequests();
    _generation++;
    _results = null;
    _hasReachedMax = false;
    _isLoadingMore = false;
    _loadMoreError = null;
    _currentPage = 0;
  }

  bool _isStale(int generation) => isClosed || generation != _generation;
}
