import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greener/feature/home/model/plant_model.dart';

import '../repository/i_favorite_repository.dart';

part 'favorite_state.dart';

class FavoriteCubit extends Cubit<FavoriteState> {
  FavoriteCubit(this._favoriteRepository) : super(FavoriteInitial());

  final IFavoriteRepository _favoriteRepository;
  Set<int> _favoriteIds = {};
  List<PlantData> _favoritePlants = [];

  Future<void> getFavoritePlants() async {
    emit(FavoriteLoadingState());
    try {
      _favoriteIds = (await _favoriteRepository.getFavoriteIds()).toSet();
      final result = await _favoriteRepository.getFavorites();
      result.fold((failure) {
        emit(FavoriteErrorState(failure.message));
      }, (data) {
        _favoritePlants = data;
        for (var plant in data) {
          plant.inFavorite = _favoriteIds.contains(plant.id);
        }
        emit(FavoriteSuccessState(data));
      });
    } catch (e) {
      emit(FavoriteErrorState('Failed to load favorites: ${e.toString()}'));
    }
  }

  Future<void> addToFavorite(PlantData plant) async {
    if (_favoriteIds.contains(plant.id)) return; // Already favorite

    // Optimistic update
    _favoriteIds.add(plant.id!);
    plant.inFavorite = true;
    _favoritePlants.add(plant);
    emit(FavoriteSuccessState(List.from(_favoritePlants)));

    final result = await _favoriteRepository.addFavorite(plant);
    result.fold((failure) {
      // Rollback on error
      _favoriteIds.remove(plant.id!);
      plant.inFavorite = false;
      _favoritePlants.removeWhere((p) => p.id == plant.id);
      emit(FavoriteErrorState(failure.message));
      // Restore previous state
      emit(FavoriteSuccessState(List.from(_favoritePlants)));
    }, (_) {});
  }

  Future<void> removeFromFavorite(PlantData plant) async {
    if (!_favoriteIds.contains(plant.id)) return; // Not in favorites

    // Optimistic update
    _favoriteIds.remove(plant.id!);
    plant.inFavorite = false;
    _favoritePlants.removeWhere((p) => p.id == plant.id);
    emit(FavoriteSuccessState(List.from(_favoritePlants)));

    final result = await _favoriteRepository.removeFavorite(plant);
    result.fold((failure) {
      // Rollback on error
      _favoriteIds.add(plant.id!);
      plant.inFavorite = true;
      _favoritePlants.add(plant);
      emit(FavoriteErrorState(failure.message));
      // Restore previous state
      emit(FavoriteSuccessState(List.from(_favoritePlants)));
    }, (_) {});
  }

  bool isFavorite(int plantId) => _favoriteIds.contains(plantId);

  /// Clears all state for the current user (call on logout).
  void reset() {
    _favoriteRepository.clearCache();
    _favoriteIds = {};
    _favoritePlants = [];
    emit(FavoriteInitial());
  }

  void updatePlantFavoriteStatus(PlantData plant) {
    plant.inFavorite = _favoriteIds.contains(plant.id);
  }
}
