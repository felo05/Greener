import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:greener/feature/home/model/plant_model.dart';

import '../../../core/utils/failure.dart';
import '../model/query_parameters_model.dart';

abstract class IVerticalPlantCardListRepository {
  Future<Either<Failure, PlantModel>> getPlantsByCategory(
      QueryParametersModel plantQueryParameters,
      {CancelToken? cancelToken});
}
