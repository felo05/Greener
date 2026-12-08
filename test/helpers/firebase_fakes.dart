// Firestore's reference/snapshot classes are annotated @sealed; implementing
// them in test doubles is intended here.
// ignore_for_file: subtype_of_sealed_class

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:greener/core/services/storage_service/i_storage_service.dart';
import 'package:greener/feature/authentication/model/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Json = Map<String, dynamic>;

/// Minimal in-memory Firestore. Documents live in [data] by full path, e.g.
/// `data['users/u1']` or `data['users/u1/garden/7']`.
///
/// Supports `collection(c).doc(id)` (also nested) with `get`, `set`, `update`
/// and `delete`; `collection.get()` and `orderBy(...).get()` over the direct
/// children; and `batch()`. `FieldValue.serverTimestamp()` becomes an
/// increasing [Timestamp] and `FieldValue.delete()` removes the field; other
/// sentinels are stored as-is (FieldValue implements `==`).
///
/// Used instead of fake_cloud_firestore, which conflicts with equatable ^3.
/// Anything else the code calls throws UnimplementedError (from [Fake]).
class InMemoryFirestore {
  InMemoryFirestore([Map<String, Map<String, dynamic>>? initial])
      : data = {...?initial};

  final Map<String, Map<String, dynamic>> data;

  /// Every update() call, for asserting partial writes.
  final List<(String path, Map<String, dynamic> fields)> updates = [];

  /// Writes to a path starting with one of these fail with
  /// `permission-denied`, like a write the security rules refuse.
  final Set<String> deniedPrefixes = {};

  int _clock = 0;

  late final FirebaseFirestore instance = _FakeFirestore(this);

  void _checkWrite(String path) {
    if (deniedPrefixes.any(path.startsWith)) {
      throw FirebaseException(
          plugin: 'cloud_firestore', code: 'permission-denied');
    }
  }

  _Json _resolve(Map<Object?, Object?> fields) => {
        for (final MapEntry(:key, :value) in fields.entries)
          key as String: value == FieldValue.serverTimestamp()
              ? Timestamp.fromMillisecondsSinceEpoch(++_clock)
              : value,
      };

  void _set(String path, _Json fields) {
    _checkWrite(path);
    data[path] = _resolve(fields);
  }

  void _update(String path, Map<Object, Object?> fields) {
    _checkWrite(path);
    final existing = data[path];
    if (existing == null) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'not-found');
    }
    final resolved = _resolve(fields);
    for (final MapEntry(:key, :value) in resolved.entries) {
      value == FieldValue.delete()
          ? existing.remove(key)
          : existing[key] = value;
    }
    updates.add((path, resolved));
  }

  void _delete(String path) {
    _checkWrite(path);
    data.remove(path);
  }
}

class _FakeFirestore extends Fake implements FirebaseFirestore {
  _FakeFirestore(this._db);
  final InMemoryFirestore _db;

  @override
  CollectionReference<_Json> collection(String collectionPath) =>
      _FakeCollection(_db, collectionPath);

  @override
  WriteBatch batch() => _FakeBatch(_db);
}

class _FakeCollection extends Fake implements CollectionReference<_Json> {
  _FakeCollection(this._db, this._path,
      {String? orderBy, bool descending = false})
      : _orderBy = orderBy,
        _descending = descending;
  final InMemoryFirestore _db;
  final String _path;
  final String? _orderBy;
  final bool _descending;

  @override
  DocumentReference<_Json> doc([String? path]) => _FakeDoc(_db, '$_path/$path');

  @override
  Query<_Json> orderBy(Object field, {bool descending = false}) =>
      _FakeCollection(_db, _path,
          orderBy: field as String, descending: descending);

  @override
  Future<QuerySnapshot<_Json>> get([GetOptions? options]) async {
    final prefix = '$_path/';
    var docs = [
      for (final MapEntry(:key, :value) in _db.data.entries)
        if (key.startsWith(prefix) &&
            !key.substring(prefix.length).contains('/'))
          _FakeQueryDoc(key.substring(prefix.length), {...value},
              reference: _FakeDoc(_db, key)),
    ];
    final field = _orderBy;
    if (field != null) {
      // Like Firestore, documents without the field are left out.
      docs = docs.where((d) => d.data()[field] != null).toList()
        ..sort((a, b) {
          final order = (a.data()[field] as Comparable<Object>)
              .compareTo(b.data()[field] as Object);
          return _descending ? -order : order;
        });
    }
    return _FakeQuerySnapshot(docs);
  }
}

class _FakeDoc extends Fake implements DocumentReference<_Json> {
  _FakeDoc(this._db, this._path);
  final InMemoryFirestore _db;
  final String _path;

  @override
  String get path => _path;

  @override
  CollectionReference<_Json> collection(String collectionPath) =>
      _FakeCollection(_db, '$_path/$collectionPath');

  @override
  Future<DocumentSnapshot<_Json>> get([GetOptions? options]) async =>
      _FakeSnapshot(_db.data[_path]);

  @override
  Future<void> set(_Json data, [SetOptions? options]) async =>
      _db._set(_path, data);

  @override
  Future<void> update(Map<Object, Object?> data) async =>
      _db._update(_path, data);

  @override
  Future<void> delete() async => _db._delete(_path);
}

/// Applies its writes in order on [commit]; nothing happens before that.
/// Paths are checked first, so a denied write leaves every document alone.
class _FakeBatch extends Fake implements WriteBatch {
  _FakeBatch(this._db);
  final InMemoryFirestore _db;
  final List<(String, void Function())> _writes = [];

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) {
    final path = document.path;
    _writes.add((path, () => _db._set(path, data as _Json)));
  }

  @override
  void update<T>(DocumentReference<T> document, T data) {
    final path = document.path;
    _writes.add((
      path,
      () => _db._update(path, Map<Object, Object?>.from(data as Map))
    ));
  }

  @override
  void delete(DocumentReference document) {
    final path = document.path;
    _writes.add((path, () => _db._delete(path)));
  }

  @override
  Future<void> commit() async {
    for (final (path, _) in _writes) {
      _db._checkWrite(path);
    }
    for (final (_, write) in _writes) {
      write();
    }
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

class _FakeQueryDoc extends Fake implements QueryDocumentSnapshot<_Json> {
  _FakeQueryDoc(this.id, this._doc, {required this.reference});

  @override
  final DocumentReference<_Json> reference;

  @override
  final String id;
  final _Json _doc;

  @override
  bool get exists => true;

  @override
  _Json data() => {..._doc};
}

class _FakeQuerySnapshot extends Fake implements QuerySnapshot<_Json> {
  _FakeQuerySnapshot(this.docs);

  @override
  final List<QueryDocumentSnapshot<_Json>> docs;
}

/// [IStorageService] backed by fields, so tests can inspect what was saved.
class InMemoryStorage implements IStorageService {
  InMemoryStorage({this.id, this.user});

  String? id;
  UserModel? user;
  final Map<int, Map<String, dynamic>> notifications = {};
  List<String> searchHistory = [];
  (int, int)? reminderTimes;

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
  (int, int)? getReminderTimes() => reminderTimes;
  @override
  Future<void> setReminderTimes((int, int) minutes) async =>
      reminderTimes = minutes;

  @override
  List<String> getSearchHistory() => List.of(searchHistory);
  @override
  Future<void> setSearchHistory(List<String> queries) async =>
      searchHistory = List.of(queries);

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
  Future<void> removeNotificationData(int id) async => notifications.remove(id);
  @override
  Future<void> clearNotificationData() async => notifications.clear();
}
