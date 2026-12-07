import 'package:dartz/dartz.dart';

import '../../../core/utils/failure.dart';
import '../../home/model/plant_model.dart';

/// The signed-in user's favorites or garden.
abstract interface class IPlantCollectionRepository {
  /// The user's plants, most recently added first.
  Future<Either<Failure, List<PlantData>>> getPlants();

  /// Saves [plant] (keyed by its id) and returns the entry as stored, which
  /// may carry more than was passed in (e.g. a garden plant's care schedule).
  Future<Either<Failure, PlantData>> add(PlantData plant);

  Future<Either<Failure, Unit>> remove(int plantId);
}
