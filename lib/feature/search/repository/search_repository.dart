import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/constants/kapi.dart';
import '../../../core/interface/i_api_service.dart';
import '../../home/model/plant_model.dart';
import '../model/disease_model.dart';
import '../model/faq_model.dart';
import 'i_search_repository.dart';

class SearchRepository implements ISearchRepository {
  final IApiService _apiService;

  SearchRepository(this._apiService);

  @override
  Future<Either<String, dynamic>> search(String query, String topic, int page) async {
    try {
      final response = await _apiService.get(
        path: topic,
        queryParameters: {'q': query, 'page': page},
      );


      if (topic == KApi.speciesList) {
        return Right(PlantModel.fromJson(response.data));
      } else if (topic == KApi.disease) {
        return Right(DiseaseModel.fromJson(response.data));
      } else if (topic == KApi.faq) {
        return Right(FaqModel.fromJson(response.data));
      } else {
        return Right(response.data);
      }

    }on DioException catch (e) {
      return Left(e.response?.data['message'] ??"An unexpected error occurred");
    }

    catch (e) {

      return Left(e.toString());
    }
  }

}
