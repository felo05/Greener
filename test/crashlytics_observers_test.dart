import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/services/crashlytics_service/crashlytics_bloc_observer.dart';
import 'package:greener/core/services/crashlytics_service/crashlytics_navigator_observer.dart';
import 'package:greener/core/services/crashlytics_service/crashlytics_service.dart';
import 'package:greener/core/services/crashlytics_service/report_failure.dart';
import 'package:greener/core/utils/failure.dart';

import 'helpers/fake_crashlytics.dart';

sealed class _State {}

class _Idle extends _State {}

class _Busy extends _State {}

class _TestCubit extends Cubit<_State> {
  _TestCubit() : super(_Idle());

  void work() => emit(_Busy());
  void fail() => addError(StateError('boom'), StackTrace.empty);
}

void main() {
  late FakeCrashlytics crashlytics;

  setUp(() => crashlytics = FakeCrashlytics());

  group('CrashlyticsBlocObserver', () {
    setUp(() => Bloc.observer = CrashlyticsBlocObserver(crashlytics));
    tearDown(() => Bloc.observer = const _NoopObserver());

    test('logs state changes by type only', () async {
      final cubit = _TestCubit()..work();
      await cubit.close();

      expect(crashlytics.logs, ['_TestCubit: _Idle -> _Busy']);
    });

    test('reports cubit errors with the cubit name', () async {
      final cubit = _TestCubit()..fail();
      await cubit.close();

      expect(crashlytics.errors.single.error, isA<StateError>());
      expect(crashlytics.errors.single.context, {'bloc': '_TestCubit'});
    });
  });

  group('CrashlyticsNavigatorObserver', () {
    testWidgets('tracks the current screen through push and pop',
        (tester) async {
      final key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(MaterialApp(
        navigatorKey: key,
        navigatorObservers: [CrashlyticsNavigatorObserver(crashlytics)],
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: const RouteSettings(name: 'Home'),
          builder: (_) => const SizedBox(),
        ),
      ));
      expect(crashlytics.customKeys['screen'], 'Home');

      key.currentState!.push(MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'PlantDetails'),
        builder: (_) => const SizedBox(),
      ));
      await tester.pumpAndSettle();
      expect(crashlytics.customKeys['screen'], 'PlantDetails');

      key.currentState!.pop();
      await tester.pumpAndSettle();
      expect(crashlytics.customKeys['screen'], 'Home');
      expect(
          crashlytics.logs, contains('Navigation: pop PlantDetails -> Home'));
    });
  });

  group('reporting filter', () {
    test('skips wrong sign-in details, keeps real auth bugs', () {
      expect(
          CrashlyticsService.isReportable(
              FirebaseAuthException(code: 'wrong-password')),
          isFalse);
      expect(
          CrashlyticsService.isReportable(
              FirebaseAuthException(code: 'operation-not-allowed')),
          isTrue);
    });

    test('reportFailure records the error and returns its Failure', () async {
      final failure = await crashlytics.reportFailure(
          StateError('bad json'), StackTrace.empty,
          reason: 'Search failed', fallbackMessage: 'Try again');

      expect(crashlytics.nonFatalReasons, ['Search failed']);
      expect(failure, const UnexpectedFailure('Try again'));
    });
  });
}

class _NoopObserver extends BlocObserver {
  const _NoopObserver();
}
