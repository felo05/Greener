import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/utils/failure.dart';
import '../../home/model/plant_model.dart';
import '../../vertical_plant_card_list/model/query_parameters_model.dart';
import '../model/plant_details_model.dart';

abstract class IPlantDetailsRepository {
  Future<Either<Failure, PlantDetailsModel>> getPlantDetails(int plantId,
      {CancelToken? cancelToken});

  Future<Either<Failure, PlantModel>> getSimilarPlant(
      QueryParametersModel plantQueryParameters,
      {CancelToken? cancelToken});
}
