import 'package:dartz/dartz.dart';
import 'package:greener/feature/home/model/plant_model.dart';

import '../model/query_parameters_model.dart';

abstract class IVerticalPlantCardListRepository {
  Future<Either<String, PlantModel>> getPlantsByCategory(
      final QueryParametersModel plantQueryParameters);
}
