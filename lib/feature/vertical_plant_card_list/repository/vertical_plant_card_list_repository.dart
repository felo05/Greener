import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:greener/core/constants/kapi.dart';
import 'package:greener/core/services/api_service/i_api_service.dart';
import 'package:greener/feature/vertical_plant_card_list/repository/i_vertical_plant_card_list_repository.dart';

import '../../../core/utils/failure.dart';
import '../../home/model/plant_model.dart';
import '../model/query_parameters_model.dart';
import '../../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../../core/services/crashlytics_service/report_failure.dart';

class VerticalPlantCardListRepository extends IVerticalPlantCardListRepository {
  final IApiService _apiService;
  final ICrashlyticsService _crashlytics;

  VerticalPlantCardListRepository(this._apiService, this._crashlytics);

  @override
  Future<Either<Failure, PlantModel>> getPlantsByCategory(
      QueryParametersModel plantQueryParameters,
      {CancelToken? cancelToken}) async {
    try {
      final response = await _apiService.get(
        path: KApi.speciesList,
        queryParameters: plantQueryParameters.toJson(),
        cancelToken: cancelToken,
      );

      if (response.data == null) {
        return const Left(ServerFailure('No data received from server'));
      }

      return Right(PlantModel.fromJson(response.data));
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Could not load plants by category'));
    }
  }
}
