import 'package:dartz/dartz.dart';

import '../../../core/utils/failure.dart';
import '../../home/model/plant_model.dart';

abstract class IMyGardenRepository {
  Future<Either<Failure, Unit>> addPlant(PlantData plant);
  Future<Either<Failure, Unit>> removePlant(PlantData plant);
  Future<Either<Failure, List<PlantData>>> getPlants();
  Future<List<int>> getMyGardenIds();

  /// Forgets cached data (e.g. on logout).
  void clearCache();
}
