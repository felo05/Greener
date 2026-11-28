import 'package:dartz/dartz.dart';
import 'package:greener/feature/home/model/plant_model.dart';

abstract class IFavoriteRepository {
  Future<void> addFavorite(PlantData plant);
  Future<void> removeFavorite(PlantData plant);
  Future<Either<String, List<PlantData>>> getFavorites();
  Future<List<int>> getFavoriteIds();
}
