import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/cache/memory_cache.dart';
import '../../../core/utils/failure.dart';
import '../../home/model/plant_model.dart';
import '../../vertical_plant_card_list/model/query_parameters_model.dart';
import '../model/plant_details_model.dart';
import 'i_plant_details_repository.dart';

/// Adds an in-memory cache in front of another [IPlantDetailsRepository]
/// (Decorator pattern): opening a plant again, or going back to it from a
/// similar plant, doesn't spend another request of the limited Perenual quota.
///
/// Only successful results are cached; failures always reach the wrapped
/// repository again on the next call.
class CachedPlantDetailsRepository implements IPlantDetailsRepository {
  CachedPlantDetailsRepository(
    this._inner, {
    MemoryCache<int, PlantDetailsModel>? detailsCache,
    MemoryCache<QueryParametersModel, PlantModel>? similarCache,
  })  : _details = detailsCache ?? MemoryCache(ttl: _ttl, maxEntries: 50),
        _similar = similarCache ?? MemoryCache(ttl: _ttl, maxEntries: 50);

  /// Plant data rarely changes; this mainly bounds memory over a long session.
  static const Duration _ttl = Duration(hours: 1);

  final IPlantDetailsRepository _inner;
  final MemoryCache<int, PlantDetailsModel> _details;
  final MemoryCache<QueryParametersModel, PlantModel> _similar;

  @override
  Future<Either<Failure, PlantDetailsModel>> getPlantDetails(int plantId,
      {CancelToken? cancelToken}) async {
    final cached = _details.get(plantId);
    if (cached != null) return Right(cached);

    final result =
        await _inner.getPlantDetails(plantId, cancelToken: cancelToken);
    result.fold((_) {}, (details) => _details.put(plantId, details));
    return result;
  }

  @override
  Future<Either<Failure, PlantModel>> getSimilarPlant(
      QueryParametersModel plantQueryParameters,
      {CancelToken? cancelToken}) async {
    // QueryParametersModel compares by value, so equal queries share a key.
    final cached = _similar.get(plantQueryParameters);
    if (cached != null) return Right(cached);

    final result = await _inner.getSimilarPlant(plantQueryParameters,
        cancelToken: cancelToken);
    result.fold((_) {}, (plants) => _similar.put(plantQueryParameters, plants));
    return result;
  }
}
