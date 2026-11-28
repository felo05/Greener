import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:greener/core/interface/i_api_service.dart';
import 'package:greener/feature/plant_details/model/plant_details_model.dart';
import 'package:greener/feature/plant_details/repository/i_plant_details_repository.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';

import '../../../core/constants/kapi.dart';
import '../../home/model/plant_model.dart';
import '../model/plant_guide_model.dart';

class PlantDetailsRepository implements IPlantDetailsRepository {
  final IApiService _apiService;

  PlantDetailsRepository(this._apiService);

  @override
  Future<Either<String, PlantDetailsModel>> getPlantDetails(int plantId) async {
    try {
      final response = await _apiService
          .get(path: '${KApi.species}/${KApi.details}/$plantId')
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () => throw DioException(
              requestOptions: RequestOptions(
                path: '${KApi.species}/${KApi.details}/$plantId',
              ),
              type: DioExceptionType.connectionTimeout,
              message: 'Request timeout - please check your connection',
            ),
          );

      if (response.data == null) {
        return const Left('No plant details received');
      }

      PlantDetailsModel plant = PlantDetailsModel.fromJson(response.data);

      if (response.data['care-guides'] != null) {
        try {
          final careGuides = await PlantGuideModel.fetchPlantGuide(
            response.data['care-guides'],
          ).timeout(const Duration(seconds: 10));
          plant = plant.withCareGuides(careGuides);
        } catch (e) {
          plant = plant.withCareGuides(null);
        }
      }

      return Right(plant);
    } on DioException catch (e) {
      return Left(
          e.response?.data['message'] ?? 'Failed to load plant details');
    } catch (e) {
      return Left('Failed to load plant details: ${e.toString()}');
    }
  }

  @override
  Future<Either<String, PlantModel>> getSimilarPlant(
      QueryParametersModel plantQueryParameters) async {
    try {
      final response = await _apiService.get(
        path: KApi.speciesList,
        queryParameters: plantQueryParameters.toJson(),
      );
      if (response.data == null) {
        return const Left('No similar plants found');
      }

      return Right(PlantModel.fromJson(response.data));
    } on DioException catch (e) {
      return Left(
          e.response?.data['message'] ?? 'Failed to load similar plants');
    } catch (e) {
      return Left('Failed to load similar plants: ${e.toString()}');
    }
  }
}
