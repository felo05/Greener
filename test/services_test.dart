import 'dart:async';

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/utils/failure.dart';
import 'package:greener/core/services/api_service/i_api_service.dart';
import 'package:greener/core/services/api_service/api_service.dart';
import 'package:greener/core/services/ai_service/gemini_ai_service.dart';
import 'package:greener/core/utils/image_mime_type.dart';
import 'package:greener/core/services/notification_service/notification_service.dart';
import 'package:greener/feature/plant_details/repository/plant_details_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'helpers/fake_crashlytics.dart';

class _MockApi extends Mock implements IApiService {}

Response<dynamic> _ok(Object? data) =>
    Response<dynamic>(data: data, requestOptions: RequestOptions());

void main() {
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
      expect(
          mapExceptionToFailure(TimeoutException('t')), isA<NetworkFailure>());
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

  group('watering days', () {
    Map<String, dynamic> plant(Object? value, Object? unit) => {
          'average_watering_period': {'value': value, 'unit': unit},
        };

    test('reads the watering period, falling back to twice a week', () {
      expect(
          NotificationService.wateringsPerWeek(plant(3, 'times per week')), 3);
      expect(
          NotificationService.wateringsPerWeek(plant(2, 'times per day')), 14);
      expect(
          NotificationService.wateringsPerWeek(plant(0, 'times per week')), 2);
      expect(
          NotificationService.wateringsPerWeek(plant('2', 'times per day')), 2);
      expect(
          NotificationService.wateringsPerWeek(plant(1, 'per fortnight')), 2);
      expect(NotificationService.wateringsPerWeek({}), 2);
    });

    test('spreads waterings evenly over the week', () {
      expect(NotificationService.wateringDays(1), [DateTime.monday]);
      expect(NotificationService.wateringDays(2),
          [DateTime.monday, DateTime.friday]);
      expect(NotificationService.wateringDays(3),
          [DateTime.monday, DateTime.wednesday, DateTime.saturday]);
      expect(NotificationService.wateringDays(7), [1, 2, 3, 4, 5, 6, 7]);
      // Less than weekly still reminds once; more than daily caps at daily.
      expect(NotificationService.wateringDays(0.2), [DateTime.monday]);
      expect(NotificationService.wateringDays(21), [1, 2, 3, 4, 5, 6, 7]);
    });

    test('only plants watered twice a day get the evening reminder', () {
      final plan = NotificationService.planReminders([
        {'id': 1, ...plant(2, 'times per day')},
        {'id': 2, ...plant(1, 'times per day')},
        {'id': 3, ...plant(1, 'times per week')},
      ]);

      expect(plan.morning[DateTime.monday]!.map((p) => p['id']), [1, 2, 3]);
      expect(plan.morning[DateTime.sunday]!.map((p) => p['id']), [1, 2]);
      expect(plan.evening.keys, [1, 2, 3, 4, 5, 6, 7]);
      expect(plan.evening.values.every((p) => p.single['id'] == 1), isTrue);
    });
  });

  group('PlantDetailsRepository', () {
    late _MockApi api;
    late PlantDetailsRepository repo;

    setUp(() {
      api = _MockApi();
      repo = PlantDetailsRepository(api, FakeCrashlytics());
    });

    void stubGet(String pathContains, Future<Response<dynamic>> Function() fn) {
      when(() => api.get(
            path: any(named: 'path', that: contains(pathContains)),
            queryParameters: any(named: 'queryParameters'),
            cancelToken: any(named: 'cancelToken'),
          )).thenAnswer((_) => fn());
    }

    test('a failing care-guide request does not fail the details', () async {
      stubGet(
          '/details/',
          () async => _ok(
              {'id': 9, 'common_name': 'Fern', 'care-guides': 'https://g/9'}));
      stubGet(
          'https://g/',
          () async => throw DioException(
              requestOptions: RequestOptions(),
              type: DioExceptionType.connectionError));

      final result = await repo.getPlantDetails(9);

      final plant = result.getOrElse(() => throw StateError('expected Right'));
      expect(plant.commonName, 'Fern');
      expect(plant.careGuides, isNull);
    });

    test('maps network errors to a Failure instead of throwing', () async {
      stubGet(
          '/details/',
          () async => throw DioException(
              requestOptions: RequestOptions(),
              type: DioExceptionType.receiveTimeout));

      final result = await repo.getPlantDetails(9);

      expect(result.isLeft(), isTrue);
      result.leftMap((f) => expect(f, isA<NetworkFailure>()));
    });
  });

  group('GeminiAiService', () {
    test('parseCareSchedule accepts valid JSON and rejects bad replies', () {
      final ok = GeminiAiService.parseCareSchedule(
          '{"sunlight_duration": 5, "average_watering_period": '
          '{"value": 3, "unit": "times per week"}}');
      expect(ok?['sunlight_duration'], 5);

      expect(GeminiAiService.parseCareSchedule(null), isNull);
      expect(GeminiAiService.parseCareSchedule('no json here'), isNull);
      expect(GeminiAiService.parseCareSchedule('{broken'), isNull);
      expect(GeminiAiService.parseCareSchedule('{"sunlight_duration": "6"}'),
          isNull);
    });

    test('imageMimeType detects common formats from the file signature', () {
      Uint8List b(List<int> bytes) => Uint8List.fromList(bytes);
      expect(imageMimeType(b([0x89, 0x50, 0x4E, 0x47, 0, 0])), 'image/png');
      expect(
          imageMimeType(b([
            0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, //
            0x57, 0x45, 0x42, 0x50,
          ])),
          'image/webp');
      expect(
          imageMimeType(b([
            0, 0, 0, 0x18, 0x66, 0x74, 0x79, 0x70, //
            0x68, 0x65, 0x69, 0x63,
          ])),
          'image/heic');
      expect(imageMimeType(b([0xFF, 0xD8, 0xFF])), 'image/jpeg');
    });
  });

  test('profile pictures go under users/{uid}/ with a matching extension', () {
    // storage.rules only let the owner write under users/{uid}/.
    expect(ApiService.profileImagePath('u1', 42, 'image/png'),
        'users/u1/profile_42.png');
    expect(ApiService.profileImagePath('u1', 42, 'image/jpeg'),
        'users/u1/profile_42.jpeg');
  });

  test('reads the object path from a Storage download URL only', () {
    expect(
        ApiService.storagePathFromDownloadUrl(
            'https://firebasestorage.googleapis.com/v0/b/greener.appspot.com'
            '/o/users%2Fu1%2Fprofile_42.png?alt=media&token=abc'),
        'users/u1/profile_42.png');
    // A Google account photo, or anything else, is not ours to delete.
    expect(
        ApiService.storagePathFromDownloadUrl(
            'https://lh3.googleusercontent.com/a/photo.jpg'),
        isNull);
    expect(ApiService.storagePathFromDownloadUrl('not a url'), isNull);
    expect(
        ApiService.storagePathFromDownloadUrl(
            'https://firebasestorage.googleapis.com/v0/b/bucket'),
        isNull);
  });
}
