import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/utils/failure.dart';
import 'package:greener/core/pagination/page_info.dart';
import 'package:greener/feature/authentication/login/cubit/login_cubit.dart';
import 'package:greener/feature/authentication/model/user_model.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';
import 'package:greener/feature/authentication/reset_password/cubit/reset_password_cubit.dart';
import 'package:greener/feature/favorite/repository/i_favorite_repository.dart';
import 'package:greener/feature/favorite/viewmodel/favorite_cubit.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/my_garden/repository/i_my_garden_repository.dart';
import 'package:greener/feature/my_garden/viewmodel/my_garden_cubit.dart';
import 'package:greener/feature/profile/repository/i_profile_repository.dart';
import 'package:greener/feature/profile/viewmodel/edit_profile_cubit.dart';
import 'package:greener/feature/search/repository/i_search_repository.dart';
import 'package:greener/feature/search/viewmodel/search_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockFavoriteRepo extends Mock implements IFavoriteRepository {}

class _MockGardenRepo extends Mock implements IMyGardenRepository {}

class _MockAuthRepo extends Mock implements IAuthenticationRepository {}

class _MockProfileRepo extends Mock implements IProfileRepository {}

class _MockSearchRepo extends Mock implements ISearchRepository {}

PlantModel _page(List<int> ids, {required int page, required int lastPage}) =>
    PlantModel(
      data: ids.map((id) => PlantData(id: id)).toList(),
      rawItemCount: ids.length,
      pageInfo: PageInfo(currentPage: page, lastPage: lastPage),
    );

void main() {
  setUpAll(() {
    registerFallbackValue(PlantData());
  });

  group('FavoriteCubit', () {
    late _MockFavoriteRepo repo;
    late FavoriteCubit cubit;

    setUp(() {
      repo = _MockFavoriteRepo();
      cubit = FavoriteCubit(repo);
    });
    tearDown(() => cubit.close());

    test('loads favorites and marks them', () async {
      when(() => repo.getFavoriteIds()).thenAnswer((_) async => [1]);
      when(() => repo.getFavorites())
          .thenAnswer((_) async => Right([PlantData(id: 1)]));

      await cubit.getFavoritePlants();

      final state = cubit.state as FavoriteSuccessState;
      expect(state.plants.single.inFavorite, isTrue);
      expect(cubit.isFavorite(1), isTrue);
    });

    test('rolls back an optimistic add when the repository fails', () async {
      when(() => repo.addFavorite(any()))
          .thenAnswer((_) async => const Left(NetworkFailure()));
      final plant = PlantData(id: 7);

      final states = <FavoriteState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.addToFavorite(plant);
      await pumpEventQueue();
      await sub.cancel();

      expect(cubit.isFavorite(7), isFalse);
      expect(plant.inFavorite, isFalse);
      expect(states.map((s) => s.runtimeType), [
        FavoriteSuccessState, // optimistic
        FavoriteErrorState,
        FavoriteSuccessState, // restored
      ]);
    });

    test('reset clears state and the repository cache', () async {
      when(() => repo.addFavorite(any()))
          .thenAnswer((_) async => const Right(unit));
      await cubit.addToFavorite(PlantData(id: 3));

      cubit.reset();

      expect(cubit.isFavorite(3), isFalse);
      expect(cubit.state, isA<FavoriteInitial>());
      verify(() => repo.clearCache()).called(1);
    });
  });

  group('MyGardenCubit', () {
    late _MockGardenRepo repo;
    late MyGardenCubit cubit;

    setUp(() {
      repo = _MockGardenRepo();
      cubit = MyGardenCubit(repo);
    });
    tearDown(() => cubit.close());

    test('keeps the plant after a successful add', () async {
      when(() => repo.addPlant(any())).thenAnswer((_) async => const Right(unit));
      final plant = PlantData(id: 5);

      await cubit.addToMyGarden(plant);

      expect(cubit.isInMyGarden(5), isTrue);
      expect((cubit.state as MyGardenSuccessState).plants, [plant]);
    });

    test('rolls back an optimistic remove when the repository fails', () async {
      when(() => repo.addPlant(any())).thenAnswer((_) async => const Right(unit));
      when(() => repo.removePlant(any()))
          .thenAnswer((_) async => const Left(ServerFailure('boom')));
      final plant = PlantData(id: 5);
      await cubit.addToMyGarden(plant);

      await cubit.removeFromMyGarden(plant);

      expect(cubit.isInMyGarden(5), isTrue);
      expect(plant.inMyGarden, isTrue);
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

    void stubPage(int page, Either<Failure, dynamic> result) {
      when(() => repo.search('rose', 'species', page,
              cancelToken: any(named: 'cancelToken')))
          .thenAnswer((_) async => result);
    }

    test('paginates until last_page', () async {
      stubPage(1, Right(_page([1, 2], page: 1, lastPage: 2)));
      stubPage(2, Right(_page([3], page: 2, lastPage: 2)));

      await cubit.initiateSearch('rose', 'species');
      expect(cubit.hasReachedMax, isFalse);
      await cubit.loadMoreResults();

      final state = cubit.state as SearchSuccessState;
      expect(state.products.map((p) => (p as PlantData).id), [1, 2, 3]);
      expect(state.hasReachedMax, isTrue);
    });

    test('a failed next page keeps results and reports loadMoreError', () async {
      stubPage(1, Right(_page([1], page: 1, lastPage: 3)));
      stubPage(2, const Left(NetworkFailure()));

      await cubit.initiateSearch('rose', 'species');
      await cubit.loadMoreResults();

      final state = cubit.state as SearchSuccessState;
      expect(state.products, hasLength(1));
      expect(state.loadMoreError, isNotNull);
    });

    test('ignores blank queries', () async {
      await cubit.initiateSearch('   ', 'species');
      expect(cubit.state, isA<SearchInitial>());
      verifyNever(() => repo.search(any(), any(), any(),
          cancelToken: any(named: 'cancelToken')));
    });

    test('passes a cancel token and cancels it on close', () async {
      CancelToken? token;
      when(() => repo.search('rose', 'species', 1,
          cancelToken: any(named: 'cancelToken'))).thenAnswer((inv) async {
        token = inv.namedArguments[#cancelToken] as CancelToken?;
        return Right(_page([1], page: 1, lastPage: 1));
      });

      await cubit.initiateSearch('rose', 'species');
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
}
