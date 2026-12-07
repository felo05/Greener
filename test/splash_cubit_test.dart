import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/services/force_update_service/i_force_update_service.dart';
import 'package:greener/core/services/storage_service/i_storage_service.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';
import 'package:greener/feature/splash/viewmodel/splash_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/fake_crashlytics.dart';

class _MockForceUpdate extends Mock implements IForceUpdateService {}

class _MockAuthRepo extends Mock implements IAuthenticationRepository {}

class _MockStorage extends Mock implements IStorageService {}

void main() {
  late _MockForceUpdate forceUpdate;
  late _MockAuthRepo auth;
  late _MockStorage storage;

  setUp(() {
    forceUpdate = _MockForceUpdate();
    auth = _MockAuthRepo();
    storage = _MockStorage();
    when(() => forceUpdate.isUpdateRequired()).thenAnswer((_) async => false);
    when(() => storage.isFirstTime()).thenReturn(false);
    when(() => auth.restoreSession()).thenAnswer((_) async => true);
  });

  Future<SplashState> run() async {
    final cubit = SplashCubit(
      forceUpdateService: forceUpdate,
      authRepository: auth,
      storageService: storage,
      crashlytics: FakeCrashlytics(),
    );
    await cubit.start();
    final state = cubit.state;
    await cubit.close();
    return state;
  }

  test('a signed-in user goes to the main screen', () async {
    expect(await run(), const SplashDone(SplashDestination.main));
  });

  test('a signed-out user goes to login', () async {
    when(() => auth.restoreSession()).thenAnswer((_) async => false);
    expect(await run(), const SplashDone(SplashDestination.login));
  });

  test('a first launch shows onboarding, even when signed in', () async {
    when(() => storage.isFirstTime()).thenReturn(true);
    expect(await run(), const SplashDone(SplashDestination.onboarding));
  });

  test('a required update comes before everything else', () async {
    when(() => forceUpdate.isUpdateRequired()).thenAnswer((_) async => true);
    when(() => storage.isFirstTime()).thenReturn(true);
    expect(await run(), const SplashDone(SplashDestination.forceUpdate));
  });

  test('the session is restored even when it is not used', () async {
    when(() => forceUpdate.isUpdateRequired()).thenAnswer((_) async => true);
    await run();
    verify(() => auth.restoreSession()).called(1);
  });

  test('a failed session restore falls back to login', () async {
    when(() => auth.restoreSession()).thenThrow(Exception('offline'));
    expect(await run(), const SplashDone(SplashDestination.login));
  });
}
