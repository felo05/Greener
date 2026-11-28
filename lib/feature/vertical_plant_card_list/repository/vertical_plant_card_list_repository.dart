import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:greener/core/constants/kapi.dart';
import 'package:greener/core/interface/i_api_service.dart';
import 'package:greener/feature/vertical_plant_card_list/repository/i_vertical_plant_card_list_repository.dart';
import '../../home/model/plant_model.dart';
import '../model/query_parameters_model.dart';

class VerticalPlantCardListRepository extends IVerticalPlantCardListRepository {
  final IApiService _apiService;

  VerticalPlantCardListRepository(this._apiService);

  @override
  Future<Either<String, PlantModel>> getPlantsByCategory(
      QueryParametersModel plantQueryParameters) async {
    try {
      final response = await _apiService.get(
        path: KApi.speciesList,
        queryParameters: plantQueryParameters.toJson(),
      );

      if (response.data == null) {
        return const Left('No data received from server');
      }

      return Right(PlantModel.fromJson(response.data));
    } on DioException catch (e) {
      return Left(e.response?.data['message'] ?? 'An unexpected error occurred');
    } catch (e) {
      return const Left('An unexpected error occurred');
    }
  }
}
