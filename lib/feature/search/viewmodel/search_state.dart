part of 'search_cubit.dart';

@immutable
sealed class SearchState {}

final class SearchInitial extends SearchState {}

final class SearchErrorState extends SearchState {
  SearchErrorState(this.error);

  final String error;
}

final class SearchLoadingState extends SearchState {}

final class SearchSuccessState extends SearchState {
  SearchSuccessState(this.products, this.hasReachedMax, {this.isLoadingMore = false});

  final List<dynamic> products;
  final bool hasReachedMax;
  final bool isLoadingMore;
}
