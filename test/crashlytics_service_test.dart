import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/services/crashlytics_service/crashlytics_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockCrashlytics extends Mock implements FirebaseCrashlytics {}

void main() {
  late _MockCrashlytics firebase;
  late CrashlyticsService service;

  setUp(() {
    firebase = _MockCrashlytics();
    service = CrashlyticsService(firebase);
    when(() => firebase.setCustomKey(any(), any())).thenAnswer((_) async {});
    when(() => firebase.recordError(any<Object>(), any<StackTrace?>(), fatal: any(named: 'fatal')))
        .thenAnswer((_) async {});
  });

  test('records the error with its context as custom keys', () async {
    final stack = StackTrace.current;
    await service.recordError(StateError('boom'), stack,
        context: {'plant_id': 7, 'screen': 'details', 'tags': ['a'], 'x': null});

    verify(() => firebase.setCustomKey('plant_id', 7)).called(1);
    verify(() => firebase.setCustomKey('screen', 'details')).called(1);
    // Unsupported types are stringified, nulls skipped.
    verify(() => firebase.setCustomKey('tags', '[a]')).called(1);
    verifyNever(() => firebase.setCustomKey('x', any()));
    verify(() => firebase.recordError(any<Object>(that: isA<StateError>()), stack,
        fatal: false)).called(1);
  });

  test('never throws when Crashlytics itself fails', () async {
    when(() => firebase.recordError(any<Object>(), any<StackTrace?>(), fatal: any(named: 'fatal')))
        .thenThrow(Exception('sdk down'));
    when(() => firebase.setUserIdentifier(any())).thenThrow(Exception('sdk down'));
    when(() => firebase.log(any())).thenThrow(Exception('sdk down'));

    await expectLater(service.recordError('e', null), completes);
    await expectLater(service.setUserId('u1'), completes);
    expect(() => service.log('m'), returnsNormally);
  });
}
