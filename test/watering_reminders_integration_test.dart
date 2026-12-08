// Integration test: adding plants to the garden schedules reminders on each
// plant's watering days. Uses the real garden repository, care-schedule cache
// and notification service; only Firestore, storage, the AI and the
// notifications plugin are replaced.

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greener/core/services/ai_service/i_ai_service.dart';
import 'package:greener/core/services/notification_service/i_notification_service.dart';
import 'package:greener/core/services/notification_service/notification_service.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/my_garden/repository/my_garden_repository.dart';
import 'package:greener/feature/plant_collection/repository/plant_care_repository.dart';
import 'package:timezone/timezone.dart' as tz;

import 'helpers/fake_crashlytics.dart';
import 'helpers/firebase_fakes.dart';
import 'helpers/translations.dart';

/// Answers care-schedule requests from a fixed table, by plant name.
class _FakeAi extends Fake implements IAiService {
  _FakeAi(this.schedules);

  final Map<String, Map<String, dynamic>> schedules;

  @override
  Future<Map<String, dynamic>> getPlantCareSchedule(String? plantName) async =>
      Map.of(schedules[plantName]!);
}

typedef _Scheduled = ({
  String? title,
  String? body,
  tz.TZDateTime date,
  DateTimeComponents? repeat,
});

/// Keeps what is scheduled, the way the OS would.
class _RecordingPlugin extends Fake implements FlutterLocalNotificationsPlugin {
  final Map<int, _Scheduled> pending = {};

  @override
  Future<bool?> initialize({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
        onDidReceiveBackgroundNotificationResponse,
  }) async =>
      true;

  @override
  T? resolvePlatformSpecificImplementation<
          T extends FlutterLocalNotificationsPlatform>() =>
      null;

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    pending[id] = (
      title: title,
      body: body,
      date: scheduledDate,
      repeat: matchDateTimeComponents,
    );
  }

  @override
  Future<void> cancel({required int id, String? tag}) async =>
      pending.remove(id);

  /// Plant names listed in the reminder with [id].
  List<String> plantsIn(int id) => [
        for (final line in pending[id]!.body!.split('\n'))
          RegExp(r'Plant: ([^,]+),').firstMatch(line)!.group(1)!,
      ];
}

Map<String, dynamic> _schedule(num value, String unit) => {
      'sunlight_duration': 6,
      'average_watering_period': {'value': value, 'unit': unit},
    };

const _basil = PlantData(id: 1, commonName: 'Basil');
const _fern = PlantData(id: 2, commonName: 'Fern');
const _cactus = PlantData(id: 3, commonName: 'Cactus');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late InMemoryFirestore db;
  late InMemoryStorage storage;
  late _RecordingPlugin plugin;
  late NotificationService notifications;
  late MyGardenRepository garden;

  setUpAll(loadTranslations);

  setUp(() async {
    db = InMemoryFirestore();
    storage = InMemoryStorage(id: 'u1');
    plugin = _RecordingPlugin();
    final crashlytics = FakeCrashlytics();
    notifications = NotificationService(storage, plugin, crashlytics);
    garden = MyGardenRepository(
      storageService: storage,
      firestore: db.instance,
      crashlytics: crashlytics,
      plantCareRepository: PlantCareRepository(
        firestore: db.instance,
        crashlytics: crashlytics,
        aiService: _FakeAi({
          'Basil': _schedule(2, 'times per day'), // morning + evening, daily
          'Fern': _schedule(3, 'times per week'), // Mon, Wed, Sat
          'Cactus': _schedule(0.5, 'times per week'), // Monday only
        }),
      ),
      notificationService: notifications,
    );
    await notifications.initialize();
  });

  // Ids are base + weekday: 1001 = Monday morning, 2007 = Sunday evening.
  int morning(int weekday) => 1000 + weekday;
  int evening(int weekday) => 2000 + weekday;

  test('each weekday lists only the plants due that day', () async {
    for (final plant in [_basil, _fern, _cactus]) {
      expect((await garden.add(plant)).isRight(), isTrue);
    }

    expect(
        plugin.plantsIn(morning(DateTime.monday)), ['Basil', 'Fern', 'Cactus']);
    expect(plugin.plantsIn(morning(DateTime.tuesday)), ['Basil']);
    expect(plugin.plantsIn(morning(DateTime.wednesday)), ['Basil', 'Fern']);
    expect(plugin.plantsIn(morning(DateTime.saturday)), ['Basil', 'Fern']);
    for (var day = DateTime.monday; day <= DateTime.sunday; day++) {
      expect(plugin.plantsIn(evening(day)), ['Basil'],
          reason: 'Basil is watered twice a day');
    }
    expect(plugin.pending, hasLength(14));
  });

  test('reminders repeat weekly at the chosen times', () async {
    await notifications.setReminderTimes(
        const ReminderTimes(morning: 7 * 60 + 30, evening: 21 * 60));
    await garden.add(_fern);

    final now = tz.TZDateTime.now(tz.local);
    expect(plugin.pending.keys, [
      morning(DateTime.monday),
      morning(DateTime.wednesday),
      morning(DateTime.saturday),
    ]);
    for (final MapEntry(key: id, value: reminder) in plugin.pending.entries) {
      expect(reminder.repeat, DateTimeComponents.dayOfWeekAndTime);
      expect(reminder.date.weekday, id - 1000);
      expect((reminder.date.hour, reminder.date.minute), (7, 30));
      expect(reminder.date.isAfter(now), isTrue);
      expect(reminder.date.difference(now),
          lessThanOrEqualTo(const Duration(days: 7)));
      expect(reminder.title, 'Good morning!');
    }
  });

  test('removing a plant takes it out of its days only', () async {
    await garden.add(_basil);
    await garden.add(_cactus);

    await garden.remove(_cactus.id!);

    expect(plugin.plantsIn(morning(DateTime.monday)), ['Basil']);
    expect(storage.notifications.keys, [_basil.id]);

    await garden.remove(_basil.id!);
    expect(plugin.pending, isEmpty);
  });

  test('a new phone gets the same reminders when the garden loads', () async {
    await garden.add(_fern);
    final before = {...plugin.pending};

    // Same account, fresh device: nothing scheduled, nothing stored.
    final newPlugin = _RecordingPlugin();
    final newStorage = InMemoryStorage(id: 'u1');
    final newService =
        NotificationService(newStorage, newPlugin, FakeCrashlytics());
    await newService.initialize();
    final newGarden = MyGardenRepository(
      storageService: newStorage,
      firestore: db.instance,
      crashlytics: FakeCrashlytics(),
      plantCareRepository: PlantCareRepository(
          firestore: db.instance,
          crashlytics: FakeCrashlytics(),
          aiService: _FakeAi({})), // the schedule must come from Firestore
      notificationService: newService,
    );

    expect((await newGarden.getPlants()).isRight(), isTrue);

    expect(newPlugin.pending.keys, before.keys);
    expect(newPlugin.plantsIn(morning(DateTime.monday)), ['Fern']);
  });
}
