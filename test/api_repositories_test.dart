import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/constants/kapi.dart';
import 'package:greener/core/utils/failure.dart';
import 'package:greener/core/services/api_service/i_api_service.dart';
import 'package:greener/feature/search/model/search_results.dart';
import 'package:greener/feature/search/model/search_topic.dart';
import 'package:greener/feature/search/repository/search_repository.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';
import 'package:greener/feature/vertical_plant_card_list/repository/vertical_plant_card_list_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'helpers/fake_crashlytics.dart';

class _MockApi extends Mock implements IApiService {}

Response<dynamic> _ok(Object? data) =>
    Response<dynamic>(data: data, requestOptions: RequestOptions());

DioException _timeout() => DioException(
    requestOptions: RequestOptions(), type: DioExceptionType.receiveTimeout);

void main() {
  late _MockApi api;

  setUp(() => api = _MockApi());

  void stubGet(Future<Response<dynamic>> Function() answer) {
    when(() => api.get(
          path: any(named: 'path'),
          queryParameters: any(named: 'queryParameters'),
          cancelToken: any(named: 'cancelToken'),
        )).thenAnswer((_) => answer());
  }

  group('SearchRepository', () {
    late SearchRepository repo;

    setUp(() => repo = SearchRepository(api, FakeCrashlytics()));

    test('sends the query, page and cancel token to the topic path', () async {
      stubGet(() async => _ok({'data': <Object>[]}));
      final token = CancelToken();

      await repo.search('rose', SearchTopic.faq, 3, cancelToken: token);

      verify(() => api.get(
            path: KApi.faq,
            queryParameters: {'q': 'rose', 'page': 3},
            cancelToken: token,
          )).called(1);
    });

    test('each topic gets its own typed results', () async {
      stubGet(() async => _ok({
            'data': [
              {
                'id': 1,
                'common_name': 'Rose',
                'sunlight': ['full sun'],
                'question': 'Q?',
              }
            ],
            'current_page': 1,
            'last_page': 2,
          }));

      Future<SearchResults<Object?>> resultsFor(SearchTopic topic) async =>
          (await repo.search('r', topic, 1))
              .getOrElse(() => fail('expected Right'))
              .results;

      final plants = await resultsFor(SearchTopic.plants);
      final diseases = await resultsFor(SearchTopic.diseases);
      final faqs = await resultsFor(SearchTopic.faq);

      expect((plants as PlantResults).items.single.commonName, 'Rose');
      expect((diseases as DiseaseResults).items.single.commonName, 'Rose');
      expect((faqs as FaqResults).items.single.question, 'Q?');
    });

    test('reads the end of the list from last_page', () async {
      stubGet(() async =>
          _ok({'data': <Object>[], 'current_page': 2, 'last_page': 2}));

      final page = (await repo.search('r', SearchTopic.faq, 2))
          .getOrElse(() => fail('expected Right'));

      expect(page.isLastPage, isTrue);
    });

    test('maps request errors to a Failure', () async {
      stubGet(() async => throw _timeout());

      final result = await repo.search('r', SearchTopic.faq, 1);

      result.fold((f) => expect(f, isA<NetworkFailure>()),
          (_) => fail('expected Left'));
    });
  });

  group('VerticalPlantCardListRepository', () {
    late VerticalPlantCardListRepository repo;

    setUp(() => repo = VerticalPlantCardListRepository(api, FakeCrashlytics()));

    test('requests the species list with the query parameters', () async {
      stubGet(() async => _ok({
            'data': [
              {'id': 1, 'sunlight': <String>[]}
            ],
            'last_page': 4,
          }));
      final query = QueryParametersModel(page: 2);

      final result = await repo.getPlantsByCategory(query);

      verify(() => api.get(
            path: KApi.speciesList,
            queryParameters: query.toJson(),
            cancelToken: null,
          )).called(1);
      final model = result.getOrElse(() => fail('expected Right'));
      expect(model.data!.single.id, 1);
      expect(model.pageInfo?.lastPage, 4);
    });

    test('an empty body is a ServerFailure', () async {
      stubGet(() async => _ok(null));

      final result = await repo.getPlantsByCategory(QueryParametersModel());

      result.fold(
          (f) => expect(f, isA<ServerFailure>()), (_) => fail('expected Left'));
    });

    test('maps request errors to a Failure', () async {
      stubGet(() async => throw _timeout());

      final result = await repo.getPlantsByCategory(QueryParametersModel());

      expect(result.isLeft(), isTrue);
    });
  });
}
