part of 'search_cubit.dart';

@immutable
sealed class SearchState {}

final class SearchInitial extends SearchState {}

/// First page failed and there is nothing to show.
final class SearchErrorState extends SearchState {
  SearchErrorState(this.error);

  final String error;
}

final class SearchLoadingState extends SearchState {}

final class SearchSuccessState extends SearchState {
  SearchSuccessState(
    this.results,
    this.hasReachedMax, {
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  /// Every page loaded so far; its type says which topic it is.
  final SearchResults<Object?> results;
  final bool hasReachedMax;
  final bool isLoadingMore;

  /// Set when the next page failed; loaded results are kept and the UI
  /// offers a retry.
  final String? loadMoreError;
}
