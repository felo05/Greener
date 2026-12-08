import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:greener/core/utils/failure.dart';
import 'package:greener/core/services/notification_service/i_notification_service.dart';
import 'package:greener/core/services/api_service/i_api_service.dart';
import 'package:greener/feature/authentication/model/user_model.dart';
import 'package:greener/feature/authentication/repository/authentication_repository_implementation.dart';
import 'package:greener/feature/profile/repository/profile_repository.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/fake_crashlytics.dart';
import 'helpers/firebase_fakes.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _FakeUser extends Fake implements User {
  _FakeUser(this.uid, [this.displayName]);
  @override
  final String uid;
  @override
  final String? displayName;
}

class _FakeUserInfo extends Fake implements AdditionalUserInfo {
  _FakeUserInfo(this.isNewUser);
  @override
  final bool isNewUser;
}

class _FakeCredential extends Fake implements UserCredential {
  _FakeCredential(this.user, this.additionalUserInfo);
  @override
  final User? user;
  @override
  final AdditionalUserInfo? additionalUserInfo;
}

class _MockGoogle extends Mock implements GoogleSignIn {}

class _MockGoogleAccount extends Mock implements GoogleSignInAccount {}

class _MockNotifications extends Mock implements INotificationService {}

class _MockApi extends Mock implements IApiService {}

class _FakeAuthCredential extends Fake implements AuthCredential {}

T _right<T>(Either<Failure, T> result) =>
    result.fold((f) => throw StateError('Expected Right, got $f'), (r) => r);

Failure _left<T>(Either<Failure, T> result) =>
    result.fold((f) => f, (r) => throw StateError('Expected Left, got $r'));

void main() {
  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(<Object, Object?>{});
    registerFallbackValue(File('fallback'));
    registerFallbackValue(_FakeAuthCredential());
  });

  User user(String uid, {String? name}) => _FakeUser(uid, name);

  UserCredential credential(User? u, {bool isNewUser = false}) =>
      _FakeCredential(u, _FakeUserInfo(isNewUser));

  group('AuthenticationRepository', () {
    late _MockAuth auth;
    late InMemoryFirestore db;
    late InMemoryStorage storage;
    late _MockNotifications notifications;
    late _MockGoogle google;
    late _MockApi api;
    late AuthenticationRepository repo;

    void build({Map<String, Map<String, dynamic>>? docs}) {
      db = InMemoryFirestore(docs);
      repo = AuthenticationRepository(
        storageService: storage,
        notificationService: notifications,
        firebaseAuth: auth,
        fireStore: db.instance,
        apiService: api,
        googleSignIn: google,
        crashlytics: FakeCrashlytics(),
      );
    }

    setUp(() {
      auth = _MockAuth();
      storage = InMemoryStorage();
      notifications = _MockNotifications();
      google = _MockGoogle();
      api = _MockApi();
      when(() => notifications.clearAll()).thenAnswer((_) async {});
      when(() => notifications.addPlantReminders(any()))
          .thenAnswer((_) async {});
      when(() => google.initialize(
            clientId: any(named: 'clientId'),
            serverClientId: any(named: 'serverClientId'),
          )).thenAnswer((_) async {});
      when(() => google.signOut()).thenAnswer((_) async {});
      build();
    });

    group('logInWithEmailAndPassword', () {
      test('saves the user locally', () async {
        build(docs: {
          'users/u1': {'name': 'Ann', 'email': 'a@b.c'},
        });
        final u = user('u1');
        when(() =>
                auth.signInWithEmailAndPassword(email: 'a@b.c', password: 'pw'))
            .thenAnswer((_) async => credential(u));

        final result = await repo.logInWithEmailAndPassword('a@b.c', 'pw');

        expect(result, const Right<Failure, Unit>(unit));
        expect(storage.id, 'u1');
        expect(storage.user?.name, 'Ann');
        // Reminders come back when the garden loads, not at login.
        verifyNever(() => notifications.addPlantReminders(any()));
      });

      test('maps a wrong password to AuthFailure and saves nothing', () async {
        when(() => auth.signInWithEmailAndPassword(
                email: any(named: 'email'), password: any(named: 'password')))
            .thenThrow(FirebaseAuthException(code: 'wrong-password'));

        final result = await repo.logInWithEmailAndPassword('a@b.c', 'bad');

        expect(_left(result), isA<AuthFailure>());
        expect(storage.id, isNull);
      });

      test('fails when the Firestore profile is missing', () async {
        when(() => auth.signInWithEmailAndPassword(
                email: any(named: 'email'), password: any(named: 'password')))
            .thenAnswer((_) async => credential(user('ghost')));

        final result = await repo.logInWithEmailAndPassword('a@b.c', 'pw');

        expect(_left(result).message, 'errors.user_data_not_found');
        expect(storage.id, isNull);
      });
    });

    test('signUp creates one complete user document', () async {
      when(() => auth.createUserWithEmailAndPassword(
          email: 'n@b.c',
          password: 'pw')).thenAnswer((_) async => credential(user('new')));
      when(() => auth.currentUser).thenReturn(user('new'));

      final result = await repo.signUpWithEmailAndPassword(
          password: 'pw', user: UserModel(name: 'Neo', email: 'n@b.c'));

      expect(result.isRight(), isTrue);
      expect(db.data['users/new'], {
        'name': 'Neo',
        'email': 'n@b.c',
        'image': null,
      });
      expect(storage.id, 'new');
      verifyNever(() => api.uploadProfileImage(
          userId: any(named: 'userId'), image: any(named: 'image')));
    });

    test('signUp uploads the photo under the new uid', () async {
      when(() => auth.createUserWithEmailAndPassword(
          email: 'n@b.c',
          password: 'pw')).thenAnswer((_) async => credential(user('new')));
      when(() => auth.currentUser).thenReturn(user('new'));
      final photo = File('photo.jpg');
      when(() => api.uploadProfileImage(userId: 'new', image: photo))
          .thenAnswer((_) async => 'https://storage/new.jpg');

      final result = await repo.signUpWithEmailAndPassword(
          password: 'pw',
          user: UserModel(name: 'Neo', email: 'n@b.c'),
          image: photo);

      expect(result.isRight(), isTrue);
      expect(db.data['users/new']?['image'], 'https://storage/new.jpg');
      expect(storage.user?.image, 'https://storage/new.jpg');
    });

    group('authenticateWithGoogle', () {
      late _MockGoogleAccount account;

      setUp(() {
        account = _MockGoogleAccount();
        when(() => account.email).thenReturn('g@b.c');
        when(() => account.displayName).thenReturn('Gina');
        when(() => account.photoUrl).thenReturn('https://img');
        when(() => account.authentication)
            .thenReturn(const GoogleSignInAuthentication(idToken: 'id-token'));
        when(() => google.authenticate()).thenAnswer((_) async => account);
      });

      test('a new user gets a Firestore profile and is saved locally',
          () async {
        when(() => auth.signInWithCredential(any())).thenAnswer(
            (_) async => credential(user('g1', name: 'Gina'), isNewUser: true));

        final result = await repo.authenticateWithGoogle();

        expect(_right(result), 'Gina');
        expect(db.data['users/g1']?['email'], 'g@b.c');
        expect(storage.user?.image, 'https://img');
      });

      test('a returning user is loaded from Firestore', () async {
        build(docs: {
          'users/g1': {'name': 'Stored name', 'email': 'g@b.c'}
        });
        when(() => auth.signInWithCredential(any()))
            .thenAnswer((_) async => credential(user('g1')));

        await repo.authenticateWithGoogle();

        expect(storage.user?.name, 'Stored name');
        expect(storage.id, 'g1');
      });

      test('cancelling returns CancelledFailure without touching Firebase',
          () async {
        when(() => google.authenticate()).thenThrow(const GoogleSignInException(
            code: GoogleSignInExceptionCode.canceled));

        final result = await repo.authenticateWithGoogle();

        expect(_left(result), isA<CancelledFailure>());
        verifyNever(() => auth.signInWithCredential(any()));
      });

      test('a missing ID token is an AuthFailure', () async {
        when(() => account.authentication)
            .thenReturn(const GoogleSignInAuthentication(idToken: null));

        final result = await repo.authenticateWithGoogle();

        expect(_left(result), isA<AuthFailure>());
      });

      test('initializes Google Sign-In only once', () async {
        when(() => auth.signInWithCredential(any()))
            .thenAnswer((_) async => credential(user('g1'), isNewUser: true));

        await repo.authenticateWithGoogle();
        await repo.authenticateWithGoogle();

        verify(() => google.initialize(
              clientId: any(named: 'clientId'),
              serverClientId: any(named: 'serverClientId'),
            )).called(1);
      });
    });

    test('logout clears local data even when sign-out fails', () async {
      storage
        ..id = 'u1'
        ..user = UserModel(name: 'Ann');
      when(() => auth.signOut())
          .thenThrow(FirebaseAuthException(code: 'network-request-failed'));

      final result = await repo.logout();

      expect(_left(result), isA<NetworkFailure>());
      expect(storage.id, isNull);
      expect(storage.user, isNull);
      verify(() => notifications.clearAll()).called(1);
    });

    test('sendPasswordResetEmail trims the address', () async {
      when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
          .thenAnswer((_) async {});

      await repo.sendPasswordResetEmail('  a@b.c ');

      verify(() => auth.sendPasswordResetEmail(email: 'a@b.c')).called(1);
    });

    test('signedOut emits only when nobody is signed in', () async {
      when(() => auth.authStateChanges()).thenAnswer(
          (_) => Stream.fromIterable([user('u1'), null, user('u2'), null]));

      expect(await repo.signedOut.length, 2);
    });

    group('restoreSession', () {
      test('no Firebase session clears stale local data', () async {
        storage
          ..id = 'old'
          ..user = UserModel(name: 'Stale');
        when(() => auth.authStateChanges())
            .thenAnswer((_) => Stream.value(null));

        expect(await repo.restoreSession(), isFalse);
        expect(storage.id, isNull);
        expect(storage.user, isNull);
      });

      test('syncs the local id and loads the profile when missing', () async {
        build(docs: {
          'users/u1': {'name': 'Ann', 'email': 'a@b.c'}
        });
        when(() => auth.authStateChanges())
            .thenAnswer((_) => Stream.value(user('u1')));

        expect(await repo.restoreSession(), isTrue);
        expect(storage.id, 'u1');
        expect(storage.user?.name, 'Ann');
      });

      test('keeps local data when it already matches', () async {
        storage
          ..id = 'u1'
          ..user = UserModel(name: 'Local');
        when(() => auth.authStateChanges())
            .thenAnswer((_) => Stream.value(user('u1')));

        expect(await repo.restoreSession(), isTrue);
        expect(storage.user?.name, 'Local');
        verifyNever(() => notifications.clearAll());
      });
    });
  });

  group('ProfileRepository', () {
    late InMemoryFirestore db;
    late InMemoryStorage storage;
    late _MockApi api;
    late FakeCrashlytics crashlytics;
    late ProfileRepository repo;

    setUp(() {
      db = InMemoryFirestore({
        'users/u1': {'name': 'Ann', 'email': 'a@b.c', 'image': 'old.jpg'},
      });
      storage = InMemoryStorage(
          id: 'u1',
          user: UserModel(name: 'Ann', email: 'a@b.c', image: 'old.jpg'));
      api = _MockApi();
      crashlytics = FakeCrashlytics();
      when(() => api.deleteProfileImage(
          userId: any(named: 'userId'),
          imageUrl: any(named: 'imageUrl'))).thenAnswer((_) async {});
      repo = ProfileRepository(
          storageService: storage,
          fireStore: db.instance,
          apiService: api,
          crashlytics: crashlytics);
    });

    test('currentUser reads local storage', () {
      expect(repo.currentUser()?.name, 'Ann');
    });

    test('updates only the name, trimmed, in Firestore and locally', () async {
      final result = await repo.updateProfile(newName: '  Anna ');

      final updated = _right(result);
      expect(updated.name, 'Anna');
      expect(updated.image, 'old.jpg');
      expect(db.updates.single.$2, {'name': 'Anna'});
      expect(storage.user?.name, 'Anna');
    });

    test('uploads a new photo for the user and stores its URL', () async {
      final photo = File('photo.jpg');
      when(() => api.uploadProfileImage(userId: 'u1', image: photo))
          .thenAnswer((_) async => 'https://storage/new.jpg');

      final result = await repo.updateProfile(newImage: photo);

      expect(_right(result).image, 'https://storage/new.jpg');
      expect(db.data['users/u1']?['image'], 'https://storage/new.jpg');
      expect(storage.user?.image, 'https://storage/new.jpg');
      // The replaced photo is removed from Storage.
      verify(() => api.deleteProfileImage(userId: 'u1', imageUrl: 'old.jpg'))
          .called(1);
    });

    test('a name-only change keeps the photo', () async {
      await repo.updateProfile(newName: 'Anna');

      verifyNever(() => api.deleteProfileImage(
          userId: any(named: 'userId'), imageUrl: any(named: 'imageUrl')));
    });

    test('a failed save deletes the photo it just uploaded', () async {
      final photo = File('photo.jpg');
      when(() => api.uploadProfileImage(userId: 'u1', image: photo))
          .thenAnswer((_) async => 'https://storage/new.jpg');
      db.deniedPrefixes.add('users/u1');

      final result = await repo.updateProfile(newImage: photo);

      expect(result.isLeft(), isTrue);
      verify(() => api.deleteProfileImage(
          userId: 'u1', imageUrl: 'https://storage/new.jpg')).called(1);
      verifyNever(
          () => api.deleteProfileImage(userId: 'u1', imageUrl: 'old.jpg'));
    });

    test('a failed clean-up does not fail the update', () async {
      final photo = File('photo.jpg');
      when(() => api.uploadProfileImage(userId: 'u1', image: photo))
          .thenAnswer((_) async => 'https://storage/new.jpg');
      when(() => api.deleteProfileImage(
              userId: any(named: 'userId'), imageUrl: any(named: 'imageUrl')))
          .thenThrow(FirebaseException(plugin: 'firebase_storage'));

      final result = await repo.updateProfile(newImage: photo);

      expect(_right(result).image, 'https://storage/new.jpg');
      expect(crashlytics.nonFatalReasons,
          ['Could not delete the old profile picture']);
    });

    test('nothing to change skips the network', () async {
      final result = await repo.updateProfile(newName: '   ');

      expect(_right(result).name, 'Ann');
      expect(db.updates, isEmpty);
    });

    test('requires a logged-in user', () async {
      storage.id = null;

      final result = await repo.updateProfile(newName: 'X');

      expect(_left(result), isA<AuthFailure>());
    });

    test('an upload failure leaves Firestore and local data unchanged',
        () async {
      when(() =>
          api.uploadProfileImage(
              userId: any(named: 'userId'),
              image: any(named: 'image'))).thenThrow(
          FirebaseException(plugin: 'firebase_storage', code: 'unauthorized'));

      final result = await repo.updateProfile(
          newName: 'Anna', newImage: File('photo.jpg'));

      expect(result.isLeft(), isTrue);
      expect(db.updates, isEmpty);
      expect(storage.user?.name, 'Ann');
    });
  });
}
