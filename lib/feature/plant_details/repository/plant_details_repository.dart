import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:greener/core/services/api_service/i_api_service.dart';
import 'package:greener/feature/plant_details/model/plant_details_model.dart';
import 'package:greener/feature/plant_details/repository/i_plant_details_repository.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';

import '../../../core/constants/kapi.dart';
import '../../../core/utils/failure.dart';
import '../../../core/utils/json.dart';
import '../../home/model/plant_model.dart';
import '../model/plant_guide_model.dart';
import '../../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../../core/services/crashlytics_service/report_failure.dart';

class PlantDetailsRepository implements IPlantDetailsRepository {
  final IApiService _apiService;
  final ICrashlyticsService _crashlytics;

  PlantDetailsRepository(this._apiService, this._crashlytics);

  @override
  Future<Either<Failure, PlantDetailsModel>> getPlantDetails(int plantId,
      {CancelToken? cancelToken}) async {
    try {
      final response = await _apiService.get(
        path: '${KApi.species}/${KApi.details}/$plantId',
        cancelToken: cancelToken,
      );

      if (response.data == null) {
        return const Left(ServerFailure('No plant details received'));
      }

      PlantDetailsModel plant = PlantDetailsModel.fromJson(response.data);

      final careGuidesUrl = asJson(response.data)?.readString('care-guides');
      if (careGuidesUrl is String) {
        // Care guides are optional: a failure here must not fail the page.
        plant = plant
            .withCareGuides(await _getCareGuides(careGuidesUrl, cancelToken));
      }

      return Right(plant);
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Could not load plant $plantId details',
          fallbackMessage: 'Failed to load plant details'));
    }
  }

  Future<PlantGuideModel?> _getCareGuides(
      String url, CancelToken? cancelToken) async {
    try {
      final response =
          await _apiService.get(path: url, cancelToken: cancelToken);
      final json = asJson(response.data);
      return json == null ? null : PlantGuideModel.fromJson(json);
    } catch (e, stack) {
      await _crashlytics.recordNonFatal(e, stack,
          reason: 'Could not load care guides, showing details without them');
      return null;
    }
  }

  @override
  Future<Either<Failure, PlantModel>> getSimilarPlant(
      QueryParametersModel plantQueryParameters,
      {CancelToken? cancelToken}) async {
    try {
      final response = await _apiService.get(
        path: KApi.speciesList,
        queryParameters: plantQueryParameters.toJson(),
        cancelToken: cancelToken,
      );
      if (response.data == null) {
        return const Left(ServerFailure('No similar plants found'));
      }

      return Right(PlantModel.fromJson(response.data));
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Could not load similar plants',
          fallbackMessage: 'Failed to load similar plants'));
    }
  }
}
