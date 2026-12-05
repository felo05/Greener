part of 'vertical_plant_card_list_cubit.dart';

@immutable
sealed class VerticalPlantCardListState {}

final class VerticalPlantCardListInitial extends VerticalPlantCardListState {}

/// First page failed and there is nothing to show.
final class VerticalPlantCardListErrorState extends VerticalPlantCardListState {
  final String errorMessage;

  VerticalPlantCardListErrorState(this.errorMessage);
}

/// First page is loading and there is nothing to show yet.
final class VerticalPlantCardListLoadingState
    extends VerticalPlantCardListState {}

final class VerticalPlantCardListSuccessState
    extends VerticalPlantCardListState {
  VerticalPlantCardListSuccessState(
    this.plants, {
    this.isLoadingMore = false,
    this.hasReachedMax = false,
    this.loadMoreError,
    this.refreshError,
  });

  final PlantModel plants;
  final bool isLoadingMore;
  final bool hasReachedMax;

  /// Set when loading the next page failed; already loaded plants are kept
  /// and the UI offers a retry.
  final String? loadMoreError;

  /// Set when pull-to-refresh failed; the old list is kept. One-shot message.
  final String? refreshError;
}
