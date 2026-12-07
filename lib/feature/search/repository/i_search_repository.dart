import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/utils/failure.dart';
import '../model/search_results.dart';
import '../model/search_topic.dart';

abstract interface class ISearchRepository {
  /// Page [page] (from 1) of the [topic] results for [query]. The results'
  /// type follows the topic, e.g. [PlantResults] for [SearchTopic.plants].
  Future<Either<Failure, SearchPage>> search(
      String query, SearchTopic topic, int page,
      {CancelToken? cancelToken});
}
