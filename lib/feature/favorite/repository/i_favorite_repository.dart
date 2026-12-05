import 'package:dartz/dartz.dart';
import 'package:greener/feature/home/model/plant_model.dart';

import '../../../core/error/failure.dart';

abstract class IFavoriteRepository {
  Future<Either<Failure, Unit>> addFavorite(PlantData plant);
  Future<Either<Failure, Unit>> removeFavorite(PlantData plant);
  Future<Either<Failure, List<PlantData>>> getFavorites();
  Future<List<int>> getFavoriteIds();

  /// Forgets cached data (e.g. on logout).
  void clearCache();
}
