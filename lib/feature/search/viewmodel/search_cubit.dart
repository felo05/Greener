import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/i_search_repository.dart';

part 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._searchRepository) : super(SearchInitial());

  final ISearchRepository _searchRepository;

  Completer<void>? _currentRequest;

  String? _currentQuery;
  String? _currentTopic;
  int _currentPage = 0;
  final List<dynamic> _items = [];
  bool _hasReachedMax = false;
  bool _isLoadingMore = false;

  static const int _initialPage = 1;
  static const int _pageSize = 20;

  bool get isLoadingMore => _isLoadingMore;
  bool get hasReachedMax => _hasReachedMax;
  String? get currentQuery => _currentQuery;
  String? get currentTopic => _currentTopic;
  int get totalItems => _items.length;

  Future<void> initiateSearch(String query, String topic) async {
    if (query.trim().isEmpty) return;

    _cancelCurrentRequest();

    _resetPaginationState();
    _currentQuery = query.trim();
    _currentTopic = topic;
    _currentPage = _initialPage;

    emit(SearchLoadingState());
    await _performSearch();
  }

  Future<void> loadMoreResults() async {
    if (_isLoadingMore ||
        _hasReachedMax ||
        _currentQuery == null ||
        _currentTopic == null ||
        _currentRequest != null) {
      return;
    }

    _currentPage++;
    _isLoadingMore = true;

    emit(SearchSuccessState(_items, _hasReachedMax, isLoadingMore: true));

    await _performSearch();
  }

  Future<void> changeSearchTopic(String newTopic) async {
    if (_currentQuery == null || newTopic == _currentTopic) return;

    _cancelCurrentRequest();

    _resetPaginationState();
    _currentTopic = newTopic;
    _currentPage = _initialPage;

    emit(SearchLoadingState());
    await _performSearch();
  }

  void clearSearch() {
    _cancelCurrentRequest();
    _resetPaginationState();
    _currentQuery = null;
    _currentTopic = null;
    emit(SearchInitial());
  }

  Future<void> _performSearch() async {
    if (_currentQuery == null || _currentTopic == null) return;

    final completer = Completer<void>();
    _currentRequest = completer;

    try {
      final result = await _searchRepository.search(
        _currentQuery!,
        _currentTopic!,
        _currentPage,
      );

      if (_currentRequest != completer) return;

      result.fold(
        (failure) => _handleSearchFailure(failure),
        (data) => _handleSearchSuccess(data),
      );
    } catch (e) {
      if (_currentRequest == completer) {
        _handleSearchFailure('An unexpected error occurred');
      }
    } finally {
      // Best practice: Clean up request reference
      if (_currentRequest == completer) {
        _currentRequest = null;
        completer.complete();
      }
    }
  }

  void _handleSearchFailure(String errorMessage) {
    _isLoadingMore = false;
    emit(SearchErrorState(errorMessage));
  }

  void _handleSearchSuccess(dynamic data) {
    _isLoadingMore = false;

    List<dynamic> newData = [];

    if (data != null && data.data != null && data.data is List) {
      newData = List<dynamic>.from(data.data);
    }

    if (newData.isEmpty || newData.length < _pageSize) {
      _hasReachedMax = true;
    }

    if (newData.isNotEmpty) {
      _items.addAll(newData);
    }

    emit(SearchSuccessState(_items, _hasReachedMax));
  }

  void _cancelCurrentRequest() {
    if (_currentRequest != null && !_currentRequest!.isCompleted) {
      _currentRequest = null;
    }
  }

  void _resetPaginationState() {
    _items.clear();
    _hasReachedMax = false;
    _isLoadingMore = false;
    _currentPage = 0;
  }

  @override
  Future<void> close() {
    _cancelCurrentRequest();
    return super.close();
  }
}
