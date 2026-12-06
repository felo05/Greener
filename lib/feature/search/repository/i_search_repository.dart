import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/utils/failure.dart';

abstract class ISearchRepository {
  Future<Either<Failure, dynamic>> search(String query, String topic, int page,
      {CancelToken? cancelToken});
}
