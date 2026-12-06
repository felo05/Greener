import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/utils/failure.dart';
import 'package:greener/core/services/ai_service/i_ai_service.dart';
import 'package:greener/core/services/notification_service/i_notification_service.dart';
import 'package:greener/feature/favorite/repository/favorite_repository.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/my_garden/repository/my_garden_repository.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/fake_crashlytics.dart';
import 'helpers/firebase_fakes.dart';

class _MockAi extends Mock implements IAiService {}

class _MockNotifications extends Mock implements INotificationService {}

T _right<T>(Either<Failure, T> result) =>
    result.fold((f) => throw StateError('Expected Right, got $f'), (r) => r);

Failure _left<T>(Either<Failure, T> result) =>
    result.fold((f) => f, (r) => throw StateError('Expected Left, got $r'));

const _schedule = {
  'sunlight_duration': 6,
  'average_watering_period': {'value': 2, 'unit': 'times per week'},
};

Map<String, dynamic> _plantDoc(int id, String name) =>
    PlantData(id: id, commonName: name).toJson();

void main() {
  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  late InMemoryFirestore db;
  late InMemoryStorage storage;
  late _MockAi ai;

  setUp(() {
    db = InMemoryFirestore({
      'users/u1': {'favorite': <int>[], 'garden': <int>[]},
    });
    storage = InMemoryStorage(id: 'u1');
    ai = _MockAi();
    when(() => ai.getPlantCareSchedule(any()))
        .thenAnswer((_) async => Map<String, dynamic>.from(_schedule));
  });

  group('FavoriteRepository', () {
    late FavoriteRepository repo;

    setUp(() {
      repo = FavoriteRepository(
          storageService: storage,
          fireStore: db.instance,
          aiService: ai,
          crashlytics: FakeCrashlytics());
    });

    test('a plant new to Firestore gets a care schedule and is stored',
        () async {
      final result =
          await repo.addFavorite(PlantData(id: 7, commonName: 'Rose'));

      expect(result.isRight(), isTrue);
      verify(() => ai.getPlantCareSchedule('Rose')).called(1);
      expect(db.data['plant/7']?['common_name'], 'Rose');
      expect(db.data['plant/7']?['notification'], _schedule);
      expect(db.updates.single.$1, 'users/u1');
      expect(db.updates.single.$2,
          {'favorite': FieldValue.arrayUnion([7])});
      expect(await repo.getFavoriteIds(), [7]);
    });

    test('a plant already in Firestore is not sent to the AI again', () async {
      db.data['plant/7'] = _plantDoc(7, 'Rose');

      await repo.addFavorite(PlantData(id: 7, commonName: 'Rose'));

      verifyNever(() => ai.getPlantCareSchedule(any()));
    });

    test('a failed add is rolled back from the cached ids', () async {
      db.data.remove('users/u1'); // update() now throws not-found

      final result = await repo.addFavorite(PlantData(id: 7));

      expect(_left(result), isA<Failure>());
      expect(await repo.getFavoriteIds(), isEmpty);
    });

    test('remove sends arrayRemove and updates the cached plants', () async {
      db.data['users/u1'] = {
        'favorite': [1, 2]
      };
      db.data['plant/1'] = _plantDoc(1, 'Fern');
      db.data['plant/2'] = _plantDoc(2, 'Mint');
      await repo.getFavorites(); // fill the cache

      final result = await repo.removeFavorite(PlantData(id: 1));

      expect(result.isRight(), isTrue);
      expect(db.updates.single.$2,
          {'favorite': FieldValue.arrayRemove([1])});
      expect(await repo.getFavoriteIds(), [2]);
      expect(_right(await repo.getFavorites()).map((p) => p.id), [2]);
    });

    test('a failed remove puts the id back', () async {
      db.data['users/u1'] = {
        'favorite': [1]
      };
      await repo.getFavoriteIds();
      db.data.remove('users/u1');

      final result = await repo.removeFavorite(PlantData(id: 1));

      expect(result.isLeft(), isTrue);
      expect(await repo.getFavoriteIds(), [1]);
    });

    test('getFavorites skips ids without a plant document and caches',
        () async {
      db.data['users/u1'] = {
        'favorite': [1, 99]
      };
      db.data['plant/1'] = _plantDoc(1, 'Fern');

      final first = _right(await repo.getFavorites());
      expect(first.map((p) => p.commonName), ['Fern']);

      db.data['plant/99'] = _plantDoc(99, 'Late'); // not seen: cached
      expect(_right(await repo.getFavorites()).length, 1);

      repo.clearCache();
      expect(_right(await repo.getFavorites()).length, 2);
    });

    test('a user document without the field means no favorites', () async {
      db.data['users/u1'] = {};

      expect(await repo.getFavoriteIds(), isEmpty);
      expect(_right(await repo.getFavorites()), isEmpty);
    });
  });

  group('MyGardenRepository', () {
    late _MockNotifications notifications;
    late MyGardenRepository repo;

    setUp(() {
      notifications = _MockNotifications();
      when(() => notifications.addPlantReminder(any()))
          .thenAnswer((_) async {});
      when(() => notifications.removePlantReminder(any()))
          .thenAnswer((_) async {});
      repo = MyGardenRepository(
        storageService: storage,
        notificationService: notifications,
        fireStore: db.instance,
        aiService: ai,
        crashlytics: FakeCrashlytics(),
      );
    });

    test('adding schedules a reminder with the plant id and name', () async {
      final result = await repo.addPlant(PlantData(id: 3, commonName: 'Basil'));

      expect(result.isRight(), isTrue);
      expect(db.updates.single.$2, {'garden': FieldValue.arrayUnion([3])});
      final reminder = verify(() => notifications.addPlantReminder(captureAny()))
          .captured
          .single as Map<String, dynamic>;
      expect(reminder, {..._schedule, 'id': 3, 'common_name': 'Basil'});
      expect(await repo.getMyGardenIds(), [3]);
    });

    test('uses the stored schedule for a plant already in Firestore',
        () async {
      db.data['plant/3'] = _plantDoc(3, 'Basil');

      await repo.addPlant(PlantData(id: 3, commonName: 'Basil'));

      verifyNever(() => ai.getPlantCareSchedule(any()));
      // The passed-in plant has no schedule, so there is nothing to remind.
      verifyNever(() => notifications.addPlantReminder(any()));
    });

    test('a Firestore failure rolls back and schedules nothing', () async {
      db.data.remove('users/u1');

      final result = await repo.addPlant(PlantData(id: 3, commonName: 'Basil'));

      expect(result.isLeft(), isTrue);
      expect(await repo.getMyGardenIds(), isEmpty);
      verifyNever(() => notifications.addPlantReminder(any()));
    });

    test('removing cancels the reminder and updates the cache', () async {
      db.data['users/u1'] = {
        'garden': [3, 4]
      };
      db.data['plant/3'] = _plantDoc(3, 'Basil');
      db.data['plant/4'] = _plantDoc(4, 'Sage');
      await repo.getPlants();

      final result = await repo.removePlant(PlantData(id: 3));

      expect(result.isRight(), isTrue);
      expect(db.updates.single.$2, {'garden': FieldValue.arrayRemove([3])});
      verify(() => notifications.removePlantReminder(3)).called(1);
      expect(_right(await repo.getPlants()).map((p) => p.id), [4]);
    });

    test('a failed remove keeps the reminder and the id', () async {
      db.data['users/u1'] = {
        'garden': [3]
      };
      await repo.getMyGardenIds();
      db.data.remove('users/u1');

      final result = await repo.removePlant(PlantData(id: 3));

      expect(result.isLeft(), isTrue);
      verifyNever(() => notifications.removePlantReminder(any()));
      expect(await repo.getMyGardenIds(), [3]);
    });

    test('clearCache forces a reload from Firestore', () async {
      db.data['users/u1'] = {
        'garden': [3]
      };
      expect(await repo.getMyGardenIds(), [3]);

      db.data['users/u1'] = {
        'garden': [3, 4]
      };
      expect(await repo.getMyGardenIds(), [3]);

      repo.clearCache();
      expect(await repo.getMyGardenIds(), [3, 4]);
    });
  });
}
