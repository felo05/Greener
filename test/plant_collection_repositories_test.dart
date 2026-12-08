import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/services/ai_service/i_ai_service.dart';
import 'package:greener/core/services/notification_service/i_notification_service.dart';
import 'package:greener/core/utils/failure.dart';
import 'package:greener/feature/favorite/repository/favorite_repository.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/my_garden/repository/my_garden_repository.dart';
import 'package:greener/feature/plant_collection/repository/plant_care_repository.dart';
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

Map<String, dynamic> _plantDoc(int id, String name,
        {Map<String, dynamic>? schedule}) =>
    PlantData(id: id, commonName: name, notification: schedule).toJson();

void main() {
  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(<Map<String, dynamic>>[]);
  });

  late InMemoryFirestore db;
  late InMemoryStorage storage;
  late FakeCrashlytics crashlytics;
  late _MockAi ai;

  setUp(() {
    db = InMemoryFirestore({
      'users/u1': {'name': 'Ann'},
    });
    storage = InMemoryStorage(id: 'u1');
    crashlytics = FakeCrashlytics();
    ai = _MockAi();
    when(() => ai.getPlantCareSchedule(any()))
        .thenAnswer((_) async => Map<String, dynamic>.from(_schedule));
  });

  group('FavoriteRepository', () {
    late FavoriteRepository repo;

    setUp(() {
      repo = FavoriteRepository(
          storageService: storage,
          firestore: db.instance,
          crashlytics: crashlytics);
    });

    test('add stores the plant with added_at under the user', () async {
      final saved =
          _right(await repo.add(const PlantData(id: 7, commonName: 'Rose')));

      expect(saved, const PlantData(id: 7, commonName: 'Rose'));
      final entry = db.data['users/u1/favorites/7']!;
      expect(entry['common_name'], 'Rose');
      expect(entry['added_at'], isA<Timestamp>());
      // Favorites don't need a care schedule.
      verifyNever(() => ai.getPlantCareSchedule(any()));
      expect(db.data.containsKey('plant/7'), isFalse);
    });

    test('getPlants lists the newest first, in one query', () async {
      await repo.add(const PlantData(id: 1, commonName: 'Fern'));
      await repo.add(const PlantData(id: 2, commonName: 'Mint'));

      final plants = _right(await repo.getPlants());

      expect(plants.map((p) => p.commonName), ['Mint', 'Fern']);
    });

    test('remove deletes the entry', () async {
      await repo.add(const PlantData(id: 1));

      expect(_right(await repo.remove(1)), unit);
      expect(db.data.containsKey('users/u1/favorites/1'), isFalse);
    });

    test('a refused write is returned as a failure', () async {
      db.deniedPrefixes.add('users/u1/favorites');

      final result = await repo.add(const PlantData(id: 7));

      expect(_left(result), isA<ServerFailure>());
    });

    test('needs a signed-in user', () async {
      storage.id = null;

      expect(_left(await repo.getPlants()), isA<AuthFailure>());
      expect(_left(await repo.add(const PlantData(id: 1))), isA<AuthFailure>());
    });

    group('old layout', () {
      test('moves the id array into entries and deletes it', () async {
        db.data['users/u1'] = {
          'name': 'Ann',
          'favorite': [1, 99],
        };
        db.data['plant/1'] = _plantDoc(1, 'Fern');

        final plants = _right(await repo.getPlants());

        // 99 has no plant document, so there is nothing to show for it.
        expect(plants.map((p) => p.id), [1]);
        expect(db.data['users/u1/favorites/1']?['common_name'], 'Fern');
        expect(db.data['users/u1'], {'name': 'Ann'});
      });

      test('a refused move keeps the old data and tries again', () async {
        db.data['users/u1'] = {
          'favorite': [1],
        };
        db.data['plant/1'] = _plantDoc(1, 'Fern');
        db.deniedPrefixes.add('users/u1');

        expect(_right(await repo.getPlants()), isEmpty);
        expect(db.data['users/u1']?['favorite'], [1]);
        expect(crashlytics.nonFatalReasons,
            ['Could not migrate the old favorites list']);

        db.deniedPrefixes.clear();
        expect(_right(await repo.getPlants()).map((p) => p.id), [1]);
      });
    });
  });

  group('MyGardenRepository', () {
    late _MockNotifications notifications;
    late MyGardenRepository repo;

    setUp(() {
      notifications = _MockNotifications();
      when(() => notifications.addPlantReminder(any()))
          .thenAnswer((_) async {});
      when(() => notifications.addPlantReminders(any()))
          .thenAnswer((_) async {});
      when(() => notifications.removePlantReminder(any()))
          .thenAnswer((_) async {});
      repo = MyGardenRepository(
        storageService: storage,
        firestore: db.instance,
        crashlytics: crashlytics,
        plantCareRepository: PlantCareRepository(
            firestore: db.instance, aiService: ai, crashlytics: crashlytics),
        notificationService: notifications,
      );
    });

    test('a new plant gets a schedule, cached for everyone, and a reminder',
        () async {
      final saved =
          _right(await repo.add(const PlantData(id: 3, commonName: 'Basil')));

      expect(saved.notification, _schedule);
      expect(db.data['plant/3']?['notification'], _schedule);
      expect(db.data['users/u1/garden/3']?['notification'], _schedule);
      final reminder =
          verify(() => notifications.addPlantReminder(captureAny()))
              .captured
              .single as Map<String, dynamic>;
      expect(reminder, {..._schedule, 'id': 3, 'common_name': 'Basil'});
    });

    test('uses the cached schedule instead of asking the AI again', () async {
      db.data['plant/3'] = _plantDoc(3, 'Basil', schedule: {'cached': true});

      final saved =
          _right(await repo.add(const PlantData(id: 3, commonName: 'Basil')));

      verifyNever(() => ai.getPlantCareSchedule(any()));
      expect(saved.notification, {'cached': true});
    });

    test('a reminder failure does not fail the add', () async {
      when(() => notifications.addPlantReminder(any()))
          .thenThrow(StateError('plugin not ready'));

      final result = await repo.add(const PlantData(id: 3));

      expect(result.isRight(), isTrue);
      expect(db.data.containsKey('users/u1/garden/3'), isTrue);
      expect(
          crashlytics.nonFatalReasons, ['garden hook failed after adding 3']);
    });

    test('a refused write schedules nothing', () async {
      db.deniedPrefixes.add('users/u1/garden');

      final result = await repo.add(const PlantData(id: 3));

      expect(result.isLeft(), isTrue);
      verifyNever(() => notifications.addPlantReminder(any()));
    });

    test('removing cancels the reminder', () async {
      await repo.add(const PlantData(id: 3));

      await repo.remove(3);

      expect(db.data.containsKey('users/u1/garden/3'), isFalse);
      verify(() => notifications.removePlantReminder(3)).called(1);
    });

    test('a failed remove keeps the reminder', () async {
      await repo.add(const PlantData(id: 3));
      db.deniedPrefixes.add('users/u1/garden');

      expect((await repo.remove(3)).isLeft(), isTrue);
      verifyNever(() => notifications.removePlantReminder(any()));
    });

    test('loading restores the reminders on this device', () async {
      await repo.add(const PlantData(id: 3, commonName: 'Basil'));
      clearInteractions(notifications);

      await repo.getPlants();

      final reminders =
          verify(() => notifications.addPlantReminders(captureAny()))
              .captured
              .single as List<Map<String, dynamic>>;
      expect(reminders, [
        {..._schedule, 'id': 3, 'common_name': 'Basil'},
      ]);
    });

    test('moves the old garden array, keeping each schedule', () async {
      db.data['users/u1'] = {
        'garden': [5],
      };
      db.data['plant/5'] = _plantDoc(5, 'Rose', schedule: _schedule);

      final plants = _right(await repo.getPlants());

      expect(plants.single.notification, _schedule);
      expect(db.data['users/u1'], isEmpty);
    });
  });

  group('PlantCareRepository', () {
    late PlantCareRepository repo;

    setUp(() {
      repo = PlantCareRepository(
          firestore: db.instance, aiService: ai, crashlytics: crashlytics);
    });

    test('still returns the schedule when the rules refuse the cache write',
        () async {
      // e.g. another user created plant/3 a moment earlier.
      db.deniedPrefixes.add('plant/');

      final schedule = await repo.scheduleFor(const PlantData(id: 3));

      expect(schedule, _schedule);
      expect(crashlytics.nonFatalReasons,
          ['Could not cache the care schedule of plant 3']);
    });

    test('does not try to fix a document that has no schedule', () async {
      db.data['plant/3'] = _plantDoc(3, 'Basil');

      final schedule = await repo.scheduleFor(const PlantData(id: 3));

      expect(schedule, _schedule);
      expect(db.data['plant/3']?['notification'], isNull);
    });
  });
}
