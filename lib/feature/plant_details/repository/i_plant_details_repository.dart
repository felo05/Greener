import 'package:dartz/dartz.dart';

import '../../home/model/plant_model.dart';
import '../../vertical_plant_card_list/model/query_parameters_model.dart';
import '../model/plant_details_model.dart';

abstract class IPlantDetailsRepository {
  Future<Either<String, PlantDetailsModel>> getPlantDetails(int plantId);

  Future<Either<String, PlantModel>> getSimilarPlant(
      QueryParametersModel plantQueryParameters);
}
