import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/error/failure.dart';
import 'package:greener/core/interface/i_api_service.dart';
import 'package:greener/core/services/notification_service.dart';
import 'package:greener/feature/plant_details/repository/plant_details_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements IApiService {}

Response<dynamic> _ok(Object? data) =>
    Response<dynamic>(data: data, requestOptions: RequestOptions());

void main() {
  setUpAll(() {
    // KApi reads endpoint paths from .env.
    dotenv.loadFromString(envString: '''
PERENUAL_SPECIES_ENDPOINT=species
PERENUAL_DETAILS_ENDPOINT=details
PERENUAL_SPECIES_LIST_ENDPOINT=species-list
''');
  });

  group('mapExceptionToFailure', () {
    test('maps Dio timeouts and connection errors to NetworkFailure', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionError,
      ]) {
        final e = DioException(requestOptions: RequestOptions(), type: type);
        expect(mapExceptionToFailure(e), isA<NetworkFailure>());
      }
    });

    test('reads the server message and tolerates non-JSON bodies', () {
      DioException bad(Object? body) => DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
                requestOptions: RequestOptions(), statusCode: 429, data: body),
          );

      final fromJson = mapExceptionToFailure(bad({'message': 'Rate limited'}));
      expect(fromJson, isA<ServerFailure>());
      expect(fromJson.message, 'Rate limited');
      expect((fromJson as ServerFailure).statusCode, 429);

      // An HTML error page used to throw inside the catch block.
      final fromHtml = mapExceptionToFailure(bad('<html>${'x' * 300}</html>'),
          fallbackMessage: 'Server error');
      expect(fromHtml.message, 'Server error');
    });

    test('cancelled requests and timeouts', () {
      final cancelled = DioException(
          requestOptions: RequestOptions(), type: DioExceptionType.cancel);
      expect(mapExceptionToFailure(cancelled), isA<CancelledFailure>());
      expect(mapExceptionToFailure(TimeoutException('t')), isA<NetworkFailure>());
      expect(mapExceptionToFailure(StateError('x')), isA<UnexpectedFailure>());
    });
  });

  test('NotificationService.buildReminderBody formats one line per plant', () {
    final body = NotificationService.buildReminderBody([
      {
        'id': 1,
        'common_name': 'Rose',
        'sunlight_duration': 6,
        'average_watering_period': {'value': 2, 'unit': 'times per week'},
      },
      {'id': 2}, // incomplete data must not throw
    ]);

    expect(
      body.split('\n'),
      [
        'Plant: Rose, Sunlight: 6 hours/day, Watering: 2 times per week',
        'Plant: Unknown, Sunlight: ? hours/day, Watering: unknown',
      ],
    );
  });

  group('PlantDetailsRepository', () {
    late _MockApi api;
    late PlantDetailsRepository repo;

    setUp(() {
      api = _MockApi();
      repo = PlantDetailsRepository(api);
    });

    void stubGet(String pathContains, Future<Response<dynamic>> Function() fn) {
      when(() => api.get(
            path: any(named: 'path', that: contains(pathContains)),
            queryParameters: any(named: 'queryParameters'),
            cancelToken: any(named: 'cancelToken'),
          )).thenAnswer((_) => fn());
    }

    test('a failing care-guide request does not fail the details', () async {
      stubGet('/details/', () async =>
          _ok({'id': 9, 'common_name': 'Fern', 'care-guides': 'https://g/9'}));
      stubGet('https://g/', () async => throw DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionError));

      final result = await repo.getPlantDetails(9);

      final plant = result.getOrElse(() => throw StateError('expected Right'));
      expect(plant.commonName, 'Fern');
      expect(plant.careGuides, isNull);
    });

    test('maps network errors to a Failure instead of throwing', () async {
      stubGet('/details/', () async => throw DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.receiveTimeout));

      final result = await repo.getPlantDetails(9);

      expect(result.isLeft(), isTrue);
      result.leftMap((f) => expect(f, isA<NetworkFailure>()));
    });
  });
}
