import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:greener/core/localization/app_locales.dart';
import 'package:greener/core/services/ai_service/gemini_ai_service.dart';
import 'package:greener/core/services/ai_service/i_ai_service.dart';
import 'package:greener/core/services/api_service/i_api_service.dart';
import 'package:greener/core/services/notification_service/i_notification_service.dart';
import 'package:greener/core/services/notification_service/notification_service.dart';
import 'package:greener/core/utils/failure.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';
import 'package:greener/feature/authentication/repository/authentication_repository_implementation.dart';
import 'package:greener/feature/authentication/session/session_cubit.dart';
import 'package:greener/feature/settings/viewmodel/reminder_times_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/fake_crashlytics.dart';
import 'helpers/firebase_fakes.dart';
import 'helpers/translations.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

class _FakeUserInfo extends Fake implements UserInfo {
  _FakeUserInfo(this.providerId);
  @override
  final String providerId;
}

class _MockGoogle extends Mock implements GoogleSignIn {}

class _MockGoogleAccount extends Mock implements GoogleSignInAccount {}

class _MockNotifications extends Mock implements INotificationService {}

class _MockApi extends Mock implements IApiService {}

class _MockAuthRepo extends Mock implements IAuthenticationRepository {}

class _MockPlugin extends Mock implements FlutterLocalNotificationsPlugin {}

class _FakeAuthCredential extends Fake implements AuthCredential {}

Set<String> _keys(Map<String, dynamic> json, [String prefix = '']) => {
      for (final MapEntry(:key, :value) in json.entries)
        if (value is Map<String, dynamic>)
          ..._keys(value, '$prefix$key.')
        else
          '$prefix$key',
    };

Map<String, dynamic> _translations(String code) =>
    jsonDecode(File('assets/translations/$code.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeAuthCredential());
    registerFallbackValue(ReminderTimes.defaults);
    loadTranslations();
  });

  group('translations', () {
    test('Arabic has exactly the English keys', () {
      final english = _keys(_translations('en'));
      final arabic = _keys(_translations('ar'));

      expect(arabic.difference(english), isEmpty, reason: 'extra in ar');
      expect(english.difference(arabic), isEmpty, reason: 'missing in ar');
    });

    test('every errors.* key the code uses exists', () {
      final english = _keys(_translations('en'));
      final used = <String>{};
      for (final file in Directory('lib').listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        used.addAll(RegExp(r"'(errors\.[a-z_.]+)'")
            .allMatches(file.readAsStringSync())
            .map((m) => m.group(1)!));
      }
      // Built from the collection name at runtime.
      for (final action in ['load', 'add', 'remove']) {
        for (final list in ['favorites', 'garden']) {
          used.add('errors.${action}_$list');
        }
      }
      used.removeWhere((key) => key.endsWith('_')); // the template itself

      expect(used.difference(english), isEmpty);
    });

    test('trMessage translates keys and keeps server text', () {
      expect(
          trMessage('errors.network'), 'Please check your internet connection');
      expect(trMessage('Quota exceeded.'), 'Quota exceeded.');
    });

    test('known Firebase Auth codes get a translated message', () {
      final failure = mapExceptionToFailure(
          FirebaseAuthException(code: 'wrong-password', message: 'raw'));
      expect(failure.message, 'errors.auth.wrong-password');

      final other = mapExceptionToFailure(
          FirebaseAuthException(code: 'something-new', message: 'raw'));
      expect(other.message, 'raw');
    });
  });

  test('the disease prompt asks for the app language', () {
    expect(GeminiAiService.diseasePrompt('ar'), contains('Arabic'));
    expect(GeminiAiService.diseasePrompt('en'), contains('English'));
  });

  group('plant chat', () {
    test('the instruction keeps to plants and names the off-topic marker', () {
      final instruction = GeminiAiService.chatInstruction('ar');
      expect(instruction, contains('Only help with plants'));
      expect(instruction, contains(GeminiAiService.offTopicMarker));
      expect(instruction, contains('Arabic'));
      expect(GeminiAiService.chatInstruction('en'), contains('English'));
    });

    test('the off-topic marker becomes an off-topic reply', () {
      expect(GeminiAiService.parseChatReply('OFF_TOPIC'),
          const PlantChatReply.offTopic());
      expect(GeminiAiService.parseChatReply(' **OFF_TOPIC**.\n'),
          const PlantChatReply.offTopic());
    });

    test('a real answer is kept, even if it mentions the marker', () {
      expect(GeminiAiService.parseChatReply('  Water twice a week. '),
          const PlantChatReply('Water twice a week.'));
      final long = 'Plants need light. ' * 3 + 'OFF_TOPIC';
      expect(GeminiAiService.parseChatReply(long).offTopic, isFalse);
    });
  });

  test('the identify prompt asks for names and care in the app language', () {
    final prompt = GeminiAiService.identifyPrompt('ar');
    expect(prompt, contains('scientific name'));
    expect(prompt, contains('care guide'));
    expect(prompt, contains('Arabic'));
    expect(GeminiAiService.identifyPrompt('en'), contains('English'));
  });

  group('reminder times', () {
    test('NotificationService defaults to 8:00 and 20:00, then saves',
        () async {
      final storage = InMemoryStorage();
      final service =
          NotificationService(storage, _MockPlugin(), FakeCrashlytics());
      expect(service.reminderTimes, ReminderTimes.defaults);

      // Not initialized: saves without touching the plugin.
      await service
          .setReminderTimes(const ReminderTimes(morning: 450, evening: 1290));

      expect(storage.reminderTimes, (450, 1290));
      expect(service.reminderTimes,
          const ReminderTimes(morning: 450, evening: 1290));
    });

    test('ReminderTimesCubit changes one time and keeps the other', () async {
      final notifications = _MockNotifications();
      when(() => notifications.reminderTimes)
          .thenReturn(ReminderTimes.defaults);
      when(() => notifications.setReminderTimes(any()))
          .thenAnswer((_) async {});
      final cubit = ReminderTimesCubit(notifications);

      await cubit.setMorning(7 * 60 + 30);
      await cubit.setMorning(7 * 60 + 30); // same: not saved again

      expect(cubit.state, const ReminderTimes(morning: 450, evening: 1200));
      verify(() => notifications.setReminderTimes(
          const ReminderTimes(morning: 450, evening: 1200))).called(1);
      await cubit.close();
    });
  });

  group('SessionCubit.deleteAccount', () {
    late _MockAuthRepo repo;
    late SessionCubit cubit;

    setUp(() {
      repo = _MockAuthRepo();
      cubit = SessionCubit(
        authRepository: repo,
        notificationService: _MockNotifications(),
        crashlytics: FakeCrashlytics(),
      );
    });
    tearDown(() => cubit.close());

    test('ends the session once the account is gone', () async {
      when(() => repo.deleteAccount(password: 'pw'))
          .thenAnswer((_) async => const Right(unit));

      expect(await cubit.deleteAccount(password: 'pw'), isNull);
      expect(cubit.state, isA<SessionSignedOut>());
    });

    test('returns the failure and keeps the session', () async {
      when(() => repo.deleteAccount(password: any(named: 'password')))
          .thenAnswer((_) async => const Left(AuthFailure('nope')));

      expect(await cubit.deleteAccount(), isA<AuthFailure>());
      expect(cubit.state, isNot(isA<SessionSignedOut>()));
    });
  });

  group('AuthenticationRepository.deleteAccount', () {
    late _MockAuth auth;
    late _MockUser user;
    late _MockGoogle google;
    late _MockApi api;
    late _MockNotifications notifications;
    late InMemoryStorage storage;
    late InMemoryFirestore db;
    late FakeCrashlytics crashlytics;
    late AuthenticationRepository repo;

    const image = 'https://firebasestorage.googleapis.com/x';

    void signedInWith(String provider) {
      when(() => user.providerData).thenReturn([_FakeUserInfo(provider)]);
    }

    setUp(() {
      auth = _MockAuth();
      user = _MockUser();
      google = _MockGoogle();
      api = _MockApi();
      notifications = _MockNotifications();
      crashlytics = FakeCrashlytics();
      storage = InMemoryStorage(id: 'u1')..searchHistory = ['rose'];
      db = InMemoryFirestore({
        'users/u1': {'name': 'Ann', 'image': image},
        'users/u1/favorites/1': {'id': 1},
        'users/u1/garden/2': {'id': 2},
        'users/u2': {'name': 'Someone else'},
      });
      when(() => auth.currentUser).thenReturn(user);
      when(() => user.uid).thenReturn('u1');
      when(() => user.email).thenReturn('a@b.c');
      when(() => user.reauthenticateWithCredential(any()))
          .thenAnswer((_) async => _FakeCredential());
      when(() => user.delete()).thenAnswer((_) async {});
      when(() => google.initialize(
            clientId: any(named: 'clientId'),
            serverClientId: any(named: 'serverClientId'),
          )).thenAnswer((_) async {});
      when(() => google.signOut()).thenAnswer((_) async {});
      when(() => api.deleteProfileImage(
          userId: any(named: 'userId'),
          imageUrl: any(named: 'imageUrl'))).thenAnswer((_) async {});
      when(() => notifications.clearAll()).thenAnswer((_) async {});
      repo = AuthenticationRepository(
        storageService: storage,
        notificationService: notifications,
        firebaseAuth: auth,
        fireStore: db.instance,
        apiService: api,
        googleSignIn: google,
        crashlytics: crashlytics,
      );
    });

    test('a password account: confirms, then deletes everything of the user',
        () async {
      signedInWith('password');
      expect(repo.deleteNeedsPassword, isTrue);

      final result = await repo.deleteAccount(password: 'pw');

      expect(result.isRight(), isTrue);
      expect(db.data.keys, ['users/u2']);
      verify(() => user.reauthenticateWithCredential(any())).called(1);
      verify(() => user.delete()).called(1);
      verify(() => api.deleteProfileImage(userId: 'u1', imageUrl: image))
          .called(1);
      verify(() => notifications.clearAll()).called(1);
      expect(storage.id, isNull);
      expect(storage.searchHistory, isEmpty);
    });

    test('a missing password deletes nothing', () async {
      signedInWith('password');

      final result = await repo.deleteAccount();

      expect(
          result.fold((f) => f.message, (_) => null), 'errors.wrong_password');
      expect(db.data, hasLength(4));
      verifyNever(() => user.delete());
    });

    test('a wrong password deletes nothing', () async {
      signedInWith('password');
      when(() => user.reauthenticateWithCredential(any()))
          .thenThrow(FirebaseAuthException(code: 'wrong-password'));

      final result = await repo.deleteAccount(password: 'bad');

      expect(result.fold((f) => f.message, (_) => null),
          'errors.auth.wrong-password');
      expect(db.data, hasLength(4));
      verifyNever(() => user.delete());
    });

    test('a Google account confirms by signing in to Google again', () async {
      signedInWith('google.com');
      final account = _MockGoogleAccount();
      when(() => account.authentication)
          .thenReturn(const GoogleSignInAuthentication(idToken: 'id'));
      when(() => google.authenticate()).thenAnswer((_) async => account);
      expect(repo.deleteNeedsPassword, isFalse);

      final result = await repo.deleteAccount();

      expect(result.isRight(), isTrue);
      verify(() => user.reauthenticateWithCredential(any())).called(1);
      verify(() => user.delete()).called(1);
    });

    test('cancelling the Google sign-in deletes nothing', () async {
      signedInWith('google.com');
      when(() => google.authenticate()).thenThrow(const GoogleSignInException(
          code: GoogleSignInExceptionCode.canceled));

      final result = await repo.deleteAccount();

      expect(result.fold((f) => f, (_) => null), isA<CancelledFailure>());
      expect(db.data, hasLength(4));
      verifyNever(() => user.delete());
    });

    test('a failed photo deletion is reported but not fatal', () async {
      signedInWith('password');
      when(() => api.deleteProfileImage(
          userId: any(named: 'userId'),
          imageUrl: any(named: 'imageUrl'))).thenThrow(Exception('storage'));

      final result = await repo.deleteAccount(password: 'pw');

      expect(result.isRight(), isTrue);
      expect(crashlytics.nonFatalReasons,
          ['Could not delete the profile picture']);
    });
  });
}

class _FakeCredential extends Fake implements UserCredential {}
