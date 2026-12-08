import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/utils/failure.dart';
import 'package:greener/feature/authentication/model/user_model.dart';
import 'package:greener/feature/authentication/repository/authentication_repository.dart';
import 'package:greener/feature/authentication/signup/cubit/signup_cubit.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/plant_details/model/plant_details_model.dart';
import 'package:greener/feature/plant_details/repository/i_plant_details_repository.dart';
import 'package:greener/feature/plant_details/viewmodel/plant_details/plant_details_cubit.dart';
import 'package:greener/feature/plant_details/viewmodel/similar_plants/similar_plants_cubit.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockDetailsRepo extends Mock implements IPlantDetailsRepository {}

class _MockAuthRepo extends Mock implements IAuthenticationRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const QueryParametersModel());
    registerFallbackValue(UserModel());
  });

  group('PlantDetailsCubit', () {
    late _MockDetailsRepo repo;
    late PlantDetailsCubit cubit;

    setUp(() {
      repo = _MockDetailsRepo();
      cubit = PlantDetailsCubit(repo);
    });
    tearDown(() => cubit.close());

    void stubDetails(
        Future<Either<Failure, PlantDetailsModel>> Function(int id) answer) {
      when(() => repo.getPlantDetails(any(),
              cancelToken: any(named: 'cancelToken')))
          .thenAnswer((inv) => answer(inv.positionalArguments.first as int));
    }

    test('emits loading then success', () async {
      stubDetails((id) async => Right(PlantDetailsModel(id: id)));
      final states = <PlantDetailsState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.getPlantDetails(5);
      await Future<void>.delayed(Duration.zero); // let stream events arrive
      await sub.cancel();

      expect(states, [
        isA<PlantDetailsLoadingState>(),
        isA<PlantDetailsSuccessState>()
            .having((s) => s.plantDetailsModel.id, 'id', 5),
      ]);
    });

    test('emits the failure message', () async {
      stubDetails((_) async => const Left(NetworkFailure('offline')));

      await cubit.getPlantDetails(5);

      expect(
          cubit.state,
          isA<PlantDetailsErrorState>()
              .having((s) => s.message, 'msg', 'offline'));
    });

    test('retry reloads the last plant', () async {
      stubDetails((_) async => const Left(NetworkFailure()));
      await cubit.getPlantDetails(5);

      stubDetails((id) async => Right(PlantDetailsModel(id: id)));
      await cubit.retry();

      verify(() =>
              repo.getPlantDetails(5, cancelToken: any(named: 'cancelToken')))
          .called(2);
      expect(cubit.state, isA<PlantDetailsSuccessState>());
    });

    test('retry before any load does nothing', () async {
      await cubit.retry();

      verifyNever(() =>
          repo.getPlantDetails(any(), cancelToken: any(named: 'cancelToken')));
      expect(cubit.state, isA<PlantDetailsInitial>());
    });

    test('a newer request cancels the older one and its result is dropped',
        () async {
      final slow = Completer<Either<Failure, PlantDetailsModel>>();
      final tokens = <CancelToken>[];
      when(() => repo.getPlantDetails(any(),
          cancelToken: any(named: 'cancelToken'))).thenAnswer((inv) {
        tokens.add(inv.namedArguments[#cancelToken] as CancelToken);
        final id = inv.positionalArguments.first as int;
        return id == 1
            ? slow.future
            : Future.value(Right(PlantDetailsModel(id: id)));
      });

      final first = cubit.getPlantDetails(1);
      await cubit.getPlantDetails(2);
      slow.complete(Right(PlantDetailsModel(id: 1)));
      await first;

      expect(tokens.first.isCancelled, isTrue);
      expect((cubit.state as PlantDetailsSuccessState).plantDetailsModel.id, 2);
    });

    test('closing cancels the request in flight', () async {
      final pending = Completer<Either<Failure, PlantDetailsModel>>();
      late CancelToken token;
      when(() => repo.getPlantDetails(any(),
          cancelToken: any(named: 'cancelToken'))).thenAnswer((inv) {
        token = inv.namedArguments[#cancelToken] as CancelToken;
        return pending.future;
      });

      final load = cubit.getPlantDetails(1);
      await cubit.close();
      pending.complete(Right(PlantDetailsModel(id: 1)));
      await load; // must not throw "emit after close"

      expect(token.isCancelled, isTrue);
    });
  });

  group('SimilarPlantsCubit', () {
    late _MockDetailsRepo repo;
    late SimilarPlantsCubit cubit;

    setUp(() {
      repo = _MockDetailsRepo();
      cubit = SimilarPlantsCubit(repo);
    });
    tearDown(() => cubit.close());

    void stubSimilar(Future<Either<Failure, PlantModel>> Function() answer) {
      when(() => repo.getSimilarPlant(any(),
          cancelToken: any(named: 'cancelToken'))).thenAnswer((_) => answer());
    }

    test('emits loading then the related plants', () async {
      stubSimilar(() async => Right(PlantModel(data: [PlantData(id: 1)])));
      final states = <SimilarPlantsState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.getRelatedPlants(const QueryParametersModel(cycle: 'Annual'));
      await Future<void>.delayed(Duration.zero); // let stream events arrive
      await sub.cancel();

      expect(states, [
        isA<SimilarPlantsLoadingState>(),
        isA<SimilarPlantsSuccessState>()
            .having((s) => s.similarPlants.data!.single.id, 'id', 1),
      ]);
    });

    test('an error can be retried with the same query', () async {
      const query = QueryParametersModel(cycle: 'Annual');
      stubSimilar(() async => const Left(ServerFailure('boom')));
      await cubit.getRelatedPlants(query);
      expect(
          cubit.state,
          isA<SimilarPlantsErrorState>()
              .having((s) => s.message, 'msg', 'boom'));

      stubSimilar(() async => Right(PlantModel(data: [])));
      await cubit.retry();

      verify(() => repo.getSimilarPlant(query,
          cancelToken: any(named: 'cancelToken'))).called(2);
      expect(cubit.state, isA<SimilarPlantsSuccessState>());
    });
  });

  group('SignupCubit', () {
    late _MockAuthRepo repo;
    late SignupCubit cubit;

    setUp(() {
      repo = _MockAuthRepo();
      cubit = SignupCubit(repo);
    });
    tearDown(() => cubit.close());

    test('passes the form data through and emits success', () async {
      when(() => repo.signUpWithEmailAndPassword(
            user: any(named: 'user'),
            password: any(named: 'password'),
            image: any(named: 'image'),
          )).thenAnswer((_) async => const Right(unit));
      final user = UserModel(email: 'a@b.c', name: 'Ann');
      final image = File('avatar.png');
      final states = <SignupState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.signupWithEmailAndPassword(
          user: user, password: 'secret1', image: image);
      await Future<void>.delayed(Duration.zero); // let stream events arrive
      await sub.cancel();

      verify(() => repo.signUpWithEmailAndPassword(
          user: user, password: 'secret1', image: image)).called(1);
      expect(states, [isA<SignupLoadingState>(), isA<SignupSuccessState>()]);
    });

    test('emits the failure message', () async {
      when(() => repo.signUpWithEmailAndPassword(
            user: any(named: 'user'),
            password: any(named: 'password'),
            image: any(named: 'image'),
          )).thenAnswer((_) async => const Left(AuthFailure('Email in use')));

      await cubit.signupWithEmailAndPassword(user: UserModel(), password: 'x');

      expect(
          cubit.state,
          isA<SignupErrorState>()
              .having((s) => s.message, 'msg', 'Email in use'));
    });
  });
}
