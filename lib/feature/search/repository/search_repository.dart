import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/utils/failure.dart';
import '../../../core/services/api_service/i_api_service.dart';
import '../../home/model/plant_model.dart';
import '../model/disease_model.dart';
import '../model/faq_model.dart';
import '../model/search_results.dart';
import '../model/search_topic.dart';
import 'i_search_repository.dart';
import '../../../core/services/crashlytics_service/i_crashlytics_service.dart';
import '../../../core/services/crashlytics_service/report_failure.dart';

class SearchRepository implements ISearchRepository {
  final IApiService _apiService;
  final ICrashlyticsService _crashlytics;

  SearchRepository(this._apiService, this._crashlytics);

  @override
  Future<Either<Failure, SearchPage>> search(
      String query, SearchTopic topic, int page,
      {CancelToken? cancelToken}) async {
    try {
      final response = await _apiService.get(
        path: topic.path,
        queryParameters: {'q': query, 'page': page},
        cancelToken: cancelToken,
      );
      return Right(_parse(topic, response.data));
    } catch (e, stack) {
      return Left(await _crashlytics.reportFailure(e, stack,
          reason: 'Search failed (${topic.name}, page $page)'));
    }
  }

  /// One parser per topic. The switch is exhaustive, so a new topic doesn't
  /// compile until it has one.
  static SearchPage _parse(SearchTopic topic, Object? json) {
    switch (topic) {
      case SearchTopic.plants:
        final model = PlantModel.fromJson(json);
        return SearchPage.from(PlantResults(model.data ?? const []), model);
      case SearchTopic.diseases:
        final model = DiseaseModel.fromJson(json);
        return SearchPage.from(DiseaseResults(model.data ?? const []), model);
      case SearchTopic.faq:
        final model = FaqModel.fromJson(json);
        return SearchPage.from(FaqResults(model.data ?? const []), model);
    }
  }
}
