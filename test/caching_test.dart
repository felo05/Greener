import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/cache/memory_cache.dart';
import 'package:greener/core/utils/failure.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/plant_details/model/plant_details_model.dart';
import 'package:greener/feature/plant_details/repository/cached_plant_details_repository.dart';
import 'package:greener/feature/plant_details/repository/i_plant_details_repository.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockDetailsRepo extends Mock implements IPlantDetailsRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const QueryParametersModel()));

  group('MemoryCache', () {
    late DateTime now;
    late MemoryCache<String, int> cache;

    setUp(() {
      now = DateTime(2026);
      cache = MemoryCache(
          ttl: const Duration(minutes: 10), maxEntries: 2, clock: () => now);
    });

    test('returns what was put, until it expires', () {
      cache.put('a', 1);
      expect(cache.get('a'), 1);

      now = now.add(const Duration(minutes: 10));
      expect(cache.get('a'), isNull);
    });

    test('when full, drops the least recently used entry', () {
      cache
        ..put('a', 1)
        ..put('b', 2);
      cache.get('a'); // a is now the most recent
      cache.put('c', 3);

      expect(cache.get('b'), isNull);
      expect(cache.get('a'), 1);
      expect(cache.get('c'), 3);
    });
  });

  group('CachedPlantDetailsRepository', () {
    late _MockDetailsRepo inner;
    late CachedPlantDetailsRepository repo;
    const details = PlantDetailsModel(id: 7);

    setUp(() {
      inner = _MockDetailsRepo();
      repo = CachedPlantDetailsRepository(inner);
    });

    test('asks the wrapped repository once per plant', () async {
      when(() =>
              inner.getPlantDetails(7, cancelToken: any(named: 'cancelToken')))
          .thenAnswer((_) async => Right(details));

      await repo.getPlantDetails(7);
      final second = await repo.getPlantDetails(7);

      expect(second, const Right<Failure, PlantDetailsModel>(details));
      verify(() =>
              inner.getPlantDetails(7, cancelToken: any(named: 'cancelToken')))
          .called(1);
    });

    test('does not cache failures', () async {
      when(() =>
              inner.getPlantDetails(7, cancelToken: any(named: 'cancelToken')))
          .thenAnswer((_) async => const Left(NetworkFailure()));

      await repo.getPlantDetails(7);
      await repo.getPlantDetails(7);

      verify(() =>
              inner.getPlantDetails(7, cancelToken: any(named: 'cancelToken')))
          .called(2);
    });

    test('passes the cancel token through', () async {
      final token = CancelToken();
      when(() => inner.getPlantDetails(7, cancelToken: token))
          .thenAnswer((_) async => Right(details));

      await repo.getPlantDetails(7, cancelToken: token);

      verify(() => inner.getPlantDetails(7, cancelToken: token)).called(1);
    });

    test('equal similar-plant queries share one request', () async {
      final plants = PlantModel(data: const [PlantData(id: 1)]);
      when(() => inner.getSimilarPlant(any(),
              cancelToken: any(named: 'cancelToken')))
          .thenAnswer((_) async => Right(plants));

      await repo
          .getSimilarPlant(const QueryParametersModel(cycle: 'Perennial'));
      await repo
          .getSimilarPlant(const QueryParametersModel(cycle: 'Perennial'));
      await repo.getSimilarPlant(const QueryParametersModel(cycle: 'Annual'));

      verify(() => inner.getSimilarPlant(any(),
          cancelToken: any(named: 'cancelToken'))).called(2);
    });
  });
}
