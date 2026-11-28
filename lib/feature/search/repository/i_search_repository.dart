import 'package:dartz/dartz.dart';


abstract class ISearchRepository {
  Future<Either<String, dynamic>> search(String query, String topic, int page);
}
