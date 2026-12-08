import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/utils/failure.dart';
import 'package:greener/core/services/ai_service/i_ai_service.dart';
import 'package:greener/core/services/notification_service/i_notification_service.dart';
import 'package:greener/feature/authentication/login/cubit/login_cubit.dart';
import 'package:greener/feature/authentication/session/session_cubit.dart';
import 'package:greener/feature/authentication/model/user_model.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';
import 'package:greener/feature/authentication/reset_password/cubit/reset_password_cubit.dart';
import 'package:greener/feature/favorite/viewmodel/favorite_cubit.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/plant_collection/repository/i_plant_collection_repository.dart';
import 'package:greener/feature/plant_collection/viewmodel/plant_collection_cubit.dart';
import 'package:greener/feature/profile/repository/i_profile_repository.dart';
import 'package:greener/feature/profile/viewmodel/edit_profile_cubit.dart';
import 'package:greener/feature/search/repository/i_search_repository.dart';
import 'package:greener/feature/search/model/faq_model.dart';
import 'package:greener/feature/search/model/search_results.dart';
import 'package:greener/feature/search/model/search_topic.dart';
import 'package:greener/feature/ai/viewmodel/disease_analysis_cubit.dart';
import 'package:greener/feature/search/viewmodel/search_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/fake_crashlytics.dart';

class _MockCollectionRepo extends Mock implements IPlantCollectionRepository {}

class _MockAuthRepo extends Mock implements IAuthenticationRepository {}

class _MockProfileRepo extends Mock implements IProfileRepository {}

class _MockSearchRepo extends Mock implements ISearchRepository {}

class _MockNotifications extends Mock implements INotificationService {}

class _MockAi extends Mock implements IAiService {}

SearchPage _page(List<int> ids, {required bool last}) => SearchPage(
      PlantResults([for (final id in ids) PlantData(id: id)]),
      isLastPage: last,
    );

void main() {
  setUpAll(() {
    registerFallbackValue(const PlantData());
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(SearchTopic.plants);
  });

  group('PlantCollectionCubit', () {
    late _MockCollectionRepo repo;
    late FavoriteCubit cubit;
    late List<PlantCollectionState> states;
    late StreamController<void> signedOut;

    const fern = PlantData(id: 1, commonName: 'Fern');
    const mint = PlantData(id: 2, commonName: 'Mint');

    Future<void> loadWith(List<PlantData> plants) async {
      when(() => repo.getPlants()).thenAnswer((_) async => Right(plants));
      await cubit.load();
    }

    setUp(() {
      repo = _MockCollectionRepo();
      signedOut = StreamController<void>.broadcast();
      cubit = FavoriteCubit(repo, signedOut: signedOut.stream);
      states = [];
      cubit.stream.listen(states.add);
    });
    tearDown(() async {
      await cubit.close();
      await signedOut.close();
    });

    test('loads the list and answers contains', () async {
      await loadWith([fern]);

      expect(cubit.state, PlantCollectionLoaded(const [fern]));
      expect(cubit.contains(1), isTrue);
      expect(cubit.contains(2), isFalse);
    });

    test('a failed first load is an error state', () async {
      when(() => repo.getPlants())
          .thenAnswer((_) async => const Left(NetworkFailure()));

      await cubit.load();

      expect(cubit.state, isA<PlantCollectionError>());
    });

    test('a failed refresh keeps the list and reports once', () async {
      await loadWith([fern]);
      when(() => repo.getPlants())
          .thenAnswer((_) async => const Left(NetworkFailure('offline')));

      await cubit.load();
      await cubit.load();
      await pumpEventQueue();

      expect(cubit.state, PlantCollectionActionFailed(const [fern], 'offline'));
      expect(states.whereType<PlantCollectionActionFailed>(), hasLength(2));
    });

    test('add is optimistic and keeps the stored entry', () async {
      await loadWith([fern]);
      const stored =
          PlantData(id: 2, commonName: 'Mint', notification: {'x': 1});
      when(() => repo.add(mint)).thenAnswer((_) async => const Right(stored));

      await cubit.add(mint);
      await pumpEventQueue();

      expect(states.reversed.take(2).toList().reversed, [
        PlantCollectionLoaded(const [mint, fern]), // optimistic
        PlantCollectionLoaded(const [stored, fern]),
      ]);
    });

    test('a failed add is undone and reported', () async {
      await loadWith([fern]);
      when(() => repo.add(any()))
          .thenAnswer((_) async => const Left(ServerFailure('boom')));

      await cubit.add(mint);

      expect(cubit.state, PlantCollectionActionFailed(const [fern], 'boom'));
      expect(cubit.contains(2), isFalse);
    });

    test('a failed remove puts the plant back in its place', () async {
      await loadWith([mint, fern]);
      when(() => repo.remove(2))
          .thenAnswer((_) async => const Left(ServerFailure('boom')));

      await cubit.remove(mint);

      expect(
          cubit.state, PlantCollectionActionFailed(const [mint, fern], 'boom'));
    });

    test('toggle adds or removes', () async {
      await loadWith([fern]);
      when(() => repo.remove(1)).thenAnswer((_) async => const Right(unit));

      await cubit.toggle(fern);

      expect(cubit.contains(1), isFalse);
      verifyNever(() => repo.add(any()));
    });

    test('adding before the list loaded fetches the rest of it', () async {
      when(() => repo.add(mint)).thenAnswer((_) async => const Right(mint));
      when(() => repo.getPlants())
          .thenAnswer((_) async => const Right([mint, fern]));

      await cubit.add(mint);

      expect(cubit.state, PlantCollectionLoaded(const [mint, fern]));
    });

    test('forgets the list when the user signs out', () async {
      await loadWith([fern]);

      signedOut.add(null);
      await pumpEventQueue();

      expect(cubit.state, const PlantCollectionInitial());
      expect(cubit.contains(1), isFalse);
    });

    test('drops a load that finishes after the sign-out', () async {
      final pending = Completer<Either<Failure, List<PlantData>>>();
      when(() => repo.getPlants()).thenAnswer((_) => pending.future);

      final load = cubit.load();
      signedOut.add(null);
      await pumpEventQueue();
      pending.complete(const Right([fern]));
      await load;

      expect(cubit.state, const PlantCollectionInitial());
    });

    test('stops observing once closed', () async {
      await cubit.close();

      expect(signedOut.hasListener, isFalse);
    });
  });

  group('SearchCubit', () {
    late _MockSearchRepo repo;
    late SearchCubit cubit;

    setUp(() {
      repo = _MockSearchRepo();
      cubit = SearchCubit(repo);
    });
    tearDown(() => cubit.close());

    void stubPage(int page, Either<Failure, SearchPage> result,
        {SearchTopic topic = SearchTopic.plants}) {
      when(() => repo.search('rose', topic, page,
              cancelToken: any(named: 'cancelToken')))
          .thenAnswer((_) async => result);
    }

    List<int?> plantIds() =>
        ((cubit.state as SearchSuccessState).results as PlantResults)
            .items
            .map((p) => p.id)
            .toList();

    test('paginates until the last page', () async {
      stubPage(1, Right(_page([1, 2], last: false)));
      stubPage(2, Right(_page([3], last: true)));

      await cubit.initiateSearch('rose');
      expect(cubit.hasReachedMax, isFalse);
      await cubit.loadMoreResults();

      expect(plantIds(), [1, 2, 3]);
      expect(cubit.hasReachedMax, isTrue);
    });

    test('a failed next page keeps results and reports loadMoreError',
        () async {
      stubPage(1, Right(_page([1], last: false)));
      stubPage(2, const Left(NetworkFailure()));

      await cubit.initiateSearch('rose');
      await cubit.loadMoreResults();

      expect(plantIds(), [1]);
      expect((cubit.state as SearchSuccessState).loadMoreError, isNotNull);
    });

    test('a new topic searches the query again, with its own result type',
        () async {
      stubPage(1, Right(_page([1], last: true)));
      stubPage(
          1,
          Right(SearchPage(FaqResults([FaqData(question: 'Q?')]),
              isLastPage: true)),
          topic: SearchTopic.faq);
      await cubit.initiateSearch('rose');

      await cubit.selectTopic(SearchTopic.faq);

      expect(cubit.topic, SearchTopic.faq);
      final results = (cubit.state as SearchSuccessState).results;
      expect((results as FaqResults).items.single.question, 'Q?');
    });

    test('picking a topic with no query only remembers it', () async {
      await cubit.selectTopic(SearchTopic.diseases);

      expect(cubit.topic, SearchTopic.diseases);
      expect(cubit.state, isA<SearchInitial>());
      verifyNever(() => repo.search(any(), any(), any(),
          cancelToken: any(named: 'cancelToken')));
    });

    test('ignores blank queries', () async {
      await cubit.initiateSearch('   ');
      expect(cubit.state, isA<SearchInitial>());
      verifyNever(() => repo.search(any(), any(), any(),
          cancelToken: any(named: 'cancelToken')));
    });

    group('refresh', () {
      test('replaces the results with a fresh first page', () async {
        stubPage(1, Right(_page([1], last: false)));
        stubPage(2, Right(_page([2], last: true)));
        await cubit.initiateSearch('rose');
        await cubit.loadMoreResults();
        stubPage(1, Right(_page([5, 6], last: false)));

        final states = <SearchState>[];
        final sub = cubit.stream.listen(states.add);
        final error = await cubit.refresh();
        await sub.cancel();

        expect(error, isNull);
        expect(plantIds(), [5, 6]);
        expect(cubit.hasReachedMax, isFalse);
        expect(states.whereType<SearchLoadingState>(), isEmpty,
            reason: 'results stay on screen while refreshing');
      });

      test('a failure keeps the results and returns the message', () async {
        stubPage(1, Right(_page([1], last: true)));
        await cubit.initiateSearch('rose');
        stubPage(1, const Left(NetworkFailure('offline')));

        final error = await cubit.refresh();

        expect(error, 'offline');
        expect(plantIds(), [1]);
      });

      test('recovers from the error state', () async {
        stubPage(1, const Left(NetworkFailure()));
        await cubit.initiateSearch('rose');
        expect(cubit.state, isA<SearchErrorState>());
        stubPage(1, Right(_page([1], last: true)));

        await cubit.refresh();

        expect(plantIds(), [1]);
      });

      test('does nothing without a query', () async {
        expect(await cubit.refresh(), isNull);
        expect(cubit.state, isA<SearchInitial>());
      });
    });

    test('passes a cancel token and cancels it on close', () async {
      CancelToken? token;
      when(() => repo.search('rose', SearchTopic.plants, 1,
          cancelToken: any(named: 'cancelToken'))).thenAnswer((inv) async {
        token = inv.namedArguments[#cancelToken] as CancelToken?;
        return Right(_page([1], last: true));
      });

      await cubit.initiateSearch('rose');
      await cubit.close();

      expect(token, isNotNull);
      expect(token!.isCancelled, isTrue);
    });
  });

  group('auth cubits', () {
    late _MockAuthRepo repo;
    setUp(() => repo = _MockAuthRepo());

    test('LoginCubit emits loading then error with the failure message',
        () async {
      when(() => repo.logInWithEmailAndPassword('a@b.c', 'pw'))
          .thenAnswer((_) async => const Left(AuthFailure('Wrong password')));
      final cubit = LoginCubit(repo);
      final states = <LoginState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.loginWithEmailAndPassword(email: 'a@b.c', password: 'pw');
      await pumpEventQueue();
      await sub.cancel();

      expect(states.first, isA<LoginLoadingState>());
      expect((states.last as LoginErrorState).message, 'Wrong password');
      await cubit.close();
    });

    test('LoginCubit Google sign-in passes the name on', () async {
      when(() => repo.authenticateWithGoogle())
          .thenAnswer((_) async => const Right('Gina'));
      final cubit = LoginCubit(repo);

      await cubit.signInWithGoogle();

      expect((cubit.state as LoginSuccessState).displayName, 'Gina');
      await cubit.close();
    });

    test('LoginCubit treats a closed Google sheet as no error', () async {
      when(() => repo.authenticateWithGoogle())
          .thenAnswer((_) async => const Left(CancelledFailure()));
      final cubit = LoginCubit(repo);

      await cubit.signInWithGoogle();

      expect(cubit.state, isA<LoginInitial>());
      await cubit.close();
    });

    test('SessionCubit signs out', () async {
      when(() => repo.logout()).thenAnswer((_) async => const Right(unit));
      final cubit = SessionCubit(
        authRepository: repo,
        notificationService: _MockNotifications(),
        crashlytics: FakeCrashlytics(),
      );

      await cubit.logout();

      verify(() => repo.logout()).called(1);
      expect(cubit.state, const SessionSignedOut());
      await cubit.close();
    });

    test('ResetPasswordCubit emits success', () async {
      when(() => repo.sendPasswordResetEmail('a@b.c'))
          .thenAnswer((_) async => const Right(unit));
      final cubit = ResetPasswordCubit(repo);

      await cubit.resetPassword('a@b.c');

      expect(cubit.state, isA<ResetPasswordSuccessState>());
      await cubit.close();
    });
  });

  test('EditProfileCubit returns the updated user', () async {
    final repo = _MockProfileRepo();
    final updated = UserModel(name: 'New', email: 'a@b.c');
    when(() => repo.updateProfile(newName: 'New'))
        .thenAnswer((_) async => Right(updated));
    final cubit = EditProfileCubit(repo);

    await cubit.editProfile(newName: 'New');

    expect((cubit.state as EditProfileSuccess).user, same(updated));
    await cubit.close();
  });

  group('SessionCubit.start', () {
    late _MockNotifications notifications;
    late FakeCrashlytics crashlytics;
    late SessionCubit cubit;

    setUp(() {
      notifications = _MockNotifications();
      crashlytics = FakeCrashlytics();
      when(() => notifications.initialize()).thenAnswer((_) async {});
      when(() => notifications.requestPermissions()).thenAnswer((_) async {});
      when(() => notifications.startDailyNotifications())
          .thenAnswer((_) async {});
      cubit = SessionCubit(
        authRepository: _MockAuthRepo(),
        notificationService: notifications,
        crashlytics: crashlytics,
      );
    });
    tearDown(() => cubit.close());

    test('schedules reminders when there are some', () async {
      when(() => notifications.hasReminders).thenReturn(true);

      await cubit.start();

      expect(cubit.state, const SessionStarted());
      verify(() => notifications.startDailyNotifications()).called(1);
    });

    test('a notification failure is reported, not thrown', () async {
      when(() => notifications.initialize()).thenThrow(StateError('no plugin'));

      await cubit.start();

      expect(crashlytics.nonFatalReasons,
          ['Could not set up the watering reminders']);
    });
  });

  group('DiseaseAnalysisCubit', () {
    late _MockAi ai;
    late DiseaseAnalysisCubit cubit;
    late Directory dir;
    late String photo;

    setUp(() {
      ai = _MockAi();
      cubit = DiseaseAnalysisCubit(ai);
      dir = Directory.systemTemp.createTempSync('greener_test');
      photo = '${dir.path}/leaf.jpg';
      File(photo).writeAsBytesSync([1, 2, 3]);
    });
    tearDown(() async {
      await cubit.close();
      dir.deleteSync(recursive: true);
    });

    test('sends the photo and holds the report', () async {
      when(() => ai.analyzePlantDisease(any(),
              languageCode: any(named: 'languageCode')))
          .thenAnswer((_) async => const Right('# Rust'));

      await cubit.analyze(photo);

      expect(cubit.state, DiseaseAnalysisDone(photo, '# Rust'));
      final sent = verify(() => ai.analyzePlantDisease(captureAny(),
              languageCode: any(named: 'languageCode'))).captured.single
          as Uint8List;
      expect(sent, [1, 2, 3]);
    });

    test('an AI failure becomes a failed state with its message', () async {
      when(() => ai.analyzePlantDisease(any(),
              languageCode: any(named: 'languageCode')))
          .thenAnswer((_) async => const Left(ServerFailure('busy')));

      await cubit.analyze(photo);

      expect(cubit.state, DiseaseAnalysisFailed(photo, 'busy'));
    });

    test('a missing photo fails without calling the AI', () async {
      await cubit.analyze('${dir.path}/missing.jpg');

      expect(cubit.state, isA<DiseaseAnalysisFailed>());
      verifyNever(() => ai.analyzePlantDisease(any(),
          languageCode: any(named: 'languageCode')));
    });

    test('identify asks the AI to identify the plant, not diagnose it',
        () async {
      when(() =>
              ai.identifyPlant(any(), languageCode: any(named: 'languageCode')))
          .thenAnswer((_) async => const Right('# Monstera'));

      await cubit.analyze(photo,
          task: PlantPhotoTask.identify, languageCode: 'ar');

      expect(cubit.state,
          DiseaseAnalysisDone(photo, '# Monstera', PlantPhotoTask.identify));
      verify(() => ai.identifyPlant(any(), languageCode: 'ar')).called(1);
      verifyNever(() => ai.analyzePlantDisease(any(),
          languageCode: any(named: 'languageCode')));
    });

    test('an identify failure keeps its task', () async {
      when(() =>
              ai.identifyPlant(any(), languageCode: any(named: 'languageCode')))
          .thenAnswer((_) async => const Left(ServerFailure('busy')));

      await cubit.analyze(photo, task: PlantPhotoTask.identify);

      expect(cubit.state,
          DiseaseAnalysisFailed(photo, 'busy', PlantPhotoTask.identify));
    });
  });
}
