// Firestore's reference/snapshot classes are annotated @sealed; implementing
// them in test doubles is intended here.
// ignore_for_file: subtype_of_sealed_class

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:greener/core/services/storage_service/i_storage_service.dart';
import 'package:greener/feature/authentication/model/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Json = Map<String, dynamic>;

/// Minimal in-memory Firestore: `collection(c).doc(id)` with `get`, `set`
/// and `update`. Documents live in [data] as `data['users/uid'] = {...}`.
///
/// Used instead of fake_cloud_firestore, which conflicts with equatable ^3.
/// Anything else the code calls throws UnimplementedError (from [Fake]).
/// Sentinels such as `FieldValue.arrayUnion` are stored as-is, not applied;
/// FieldValue implements `==`, so assert on them through [updates].
class InMemoryFirestore {
  InMemoryFirestore([Map<String, Map<String, dynamic>>? initial]) : data = {...?initial};

  final Map<String, Map<String, dynamic>> data;

  /// Every update() call, for asserting partial writes.
  final List<(String path, Map<String, dynamic> fields)> updates = [];

  late final FirebaseFirestore instance = _FakeFirestore(this);
}

class _FakeFirestore extends Fake implements FirebaseFirestore {
  _FakeFirestore(this._db);
  final InMemoryFirestore _db;

  @override
  CollectionReference<_Json> collection(String collectionPath) =>
      _FakeCollection(_db, collectionPath);
}

class _FakeCollection extends Fake implements CollectionReference<_Json> {
  _FakeCollection(this._db, this._name);
  final InMemoryFirestore _db;
  final String _name;

  @override
  DocumentReference<_Json> doc([String? path]) =>
      _FakeDoc(_db, '$_name/$path');
}

class _FakeDoc extends Fake implements DocumentReference<_Json> {
  _FakeDoc(this._db, this._path);
  final InMemoryFirestore _db;
  final String _path;

  @override
  Future<DocumentSnapshot<_Json>> get([GetOptions? options]) async =>
      _FakeSnapshot(_db.data[_path]);

  @override
  Future<void> set(_Json data, [SetOptions? options]) async {
    _db.data[_path] = {...data};
  }

  @override
  Future<void> update(Map<Object, Object?> data) async {
    final existing = _db.data[_path];
    if (existing == null) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'not-found');
    }
    final fields = data.map((k, v) => MapEntry(k as String, v));
    existing.addAll(fields);
    _db.updates.add((_path, fields));
  }
}

class _FakeSnapshot extends Fake implements DocumentSnapshot<_Json> {
  _FakeSnapshot(this._doc);
  final _Json? _doc;

  @override
  bool get exists => _doc != null;

  @override
  _Json? data() => _doc == null ? null : {..._doc};

  /// Like Firestore, reading a field that isn't there throws a StateError.
  @override
  dynamic get(Object field) {
    final doc = _doc;
    if (doc == null || !doc.containsKey(field)) {
      throw StateError('field "$field" does not exist within the snapshot');
    }
    return doc[field];
  }

  @override
  dynamic operator [](Object field) => get(field);
}

/// [IStorageService] backed by fields, so tests can inspect what was saved.
class InMemoryStorage implements IStorageService {
  InMemoryStorage({this.id, this.user});

  String? id;
  UserModel? user;
  final Map<int, Map<String, dynamic>> notifications = {};

  @override
  Future<void> initialize() async {}

  @override
  UserModel? getUser() => user;
  @override
  Future<void> setUser(UserModel user) async => this.user = user;
  @override
  Future<void> removeUser() async => user = null;

  @override
  String? getId() => id;
  @override
  Future<void> setId(String id) async => this.id = id;
  @override
  Future<void> removeId() async => id = null;

  @override
  bool isFirstTime() => false;
  @override
  Future<void> inFirstTime() async {}

  @override
  List<Map<String, dynamic>> getNotificationData() => [
        for (final e in notifications.entries) {'id': e.key, 'data': e.value}
      ];
  @override
  Future<void> addNotificationData(Map<String, dynamic> data) async {
    final id = data['id'];
    if (id is int) notifications[id] = data;
  }

  @override
  Future<void> removeNotificationData(int id) async =>
      notifications.remove(id);
  @override
  Future<void> clearNotificationData() async => notifications.clear();
}
