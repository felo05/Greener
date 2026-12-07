import 'dart:collection';

/// In-memory cache whose entries expire after [ttl], holding at most
/// [maxEntries]; when full, the least recently used entry is dropped.
class MemoryCache<K, V> {
  MemoryCache({
    required this.ttl,
    required this.maxEntries,
    DateTime Function()? clock,
  })  : assert(maxEntries > 0),
        _now = clock ?? DateTime.now;

  final Duration ttl;
  final int maxEntries;
  final DateTime Function() _now;

  /// Insertion order is use order: a hit moves the entry to the end.
  final LinkedHashMap<K, (V, DateTime)> _entries = LinkedHashMap();

  /// The value for [key], or null if missing or expired.
  V? get(K key) {
    final entry = _entries.remove(key);
    if (entry == null) return null;
    final (value, storedAt) = entry;
    if (_now().difference(storedAt) >= ttl) return null;
    _entries[key] = entry;
    return value;
  }

  void put(K key, V value) {
    _entries.remove(key);
    _entries[key] = (value, _now());
    while (_entries.length > maxEntries) {
      _entries.remove(_entries.keys.first);
    }
  }

  void remove(K key) => _entries.remove(key);

  void clear() => _entries.clear();
}
