import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/storage_service/i_storage_service.dart';

/// Recent search queries, newest first, kept on the device.
///
/// Search runs as the user types, so a query is saved each time a search
/// returns results. Saves made while the user keeps typing replace each
/// other ("r", "ro", "rose" leaves only "rose") until [endTyping]; a query
/// that was already in the history before is never replaced that way.
class SearchHistoryCubit extends Cubit<List<String>> {
  SearchHistoryCubit(this._storage) : super(_storage.getSearchHistory());

  final IStorageService _storage;

  static const int maxEntries = 10;

  /// The entry this typing saved, and whether the typing added it.
  String? _draft;
  bool _draftIsNew = false;

  Future<void> save(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;

    final entries = List.of(state);
    final draft = _draft;
    if (draft != null && _draftIsNew && !_same(draft, q)) {
      entries.removeWhere((e) => _same(e, draft));
    }
    final isNew = !entries.any((e) => _same(e, q));
    if (draft == null || !_same(draft, q)) _draftIsNew = isNew;
    _draft = q;

    entries
      ..removeWhere((e) => _same(e, q))
      ..insert(0, q);
    await _update(entries.take(maxEntries).toList());
  }

  /// Starts a new entry: the next [save] won't replace the last one.
  void endTyping() => _draft = null;

  Future<void> remove(String query) async {
    if (_draft != null && _same(_draft!, query)) _draft = null;
    await _update(state.where((e) => !_same(e, query)).toList());
  }

  Future<void> clear() async {
    _draft = null;
    await _update(const []);
  }

  Future<void> _update(List<String> entries) async {
    if (_equals(entries, state)) return;
    emit(entries);
    await _storage.setSearchHistory(entries);
  }

  static bool _same(String a, String b) => a.toLowerCase() == b.toLowerCase();

  static bool _equals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
