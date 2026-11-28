import 'package:dartz/dartz.dart';

import '../../home/model/plant_model.dart';

abstract class IMyGardenRepository {
  Future<void> addPlant(PlantData plant);
  Future<void> removePlant(PlantData plant);
  Future<Either<String, List<PlantData>>> getPlants();
  Future<List<int>> getMyGardenIds();
}
