/// Type-safe, lenient readers for decoded JSON.
///
/// The analyzer runs with `strict-casts`, so models must not pass `dynamic`
/// values around. These readers return `null` (or an empty list) when a field
/// is missing *or has an unexpected type* — e.g. the Perenual free tier sends
/// strings like "Upgrade Plans To Premium…" where a bool/number is expected,
/// which previously crashed with a type error.
library;

typedef Json = Map<String, dynamic>;

/// Returns [value] as a JSON object, or null if it isn't one.
Json? asJson(Object? value) {
  if (value is Json) return value;
  if (value is Map) return value.map((k, v) => MapEntry('$k', v));
  return null;
}

extension JsonReader on Json {
  String? readString(String key) {
    final v = this[key];
    if (v is String) return v;
    if (v is num || v is bool) return '$v';
    return null;
  }

  int? readInt(String key) {
    final v = this[key];
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  num? readNum(String key) {
    final v = this[key];
    if (v is num) return v;
    if (v is String) return num.tryParse(v);
    return null;
  }

  bool? readBool(String key) {
    final v = this[key];
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v == 'true') return true;
    if (v == 'false') return false;
    return null;
  }

  /// List of strings; non-string items are converted with `toString()`,
  /// nulls dropped. Null when the field is not a list.
  List<String>? readStringList(String key) {
    final v = this[key];
    if (v is! List) return null;
    return [
      for (final item in v)
        if (item != null) item is String ? item : '$item',
    ];
  }

  Json? readObject(String key) => asJson(this[key]);

  /// List of JSON objects; non-object items are skipped. Null when the field
  /// is not a list.
  List<Json>? readObjectList(String key) {
    final v = this[key];
    if (v is! List) return null;
    return v.map(asJson).whereType<Json>().toList();
  }

  /// `original_url` of an image field that may be an object or a plain URL.
  String? readImageUrl(String key) {
    final v = this[key];
    if (v is String) return v;
    return asJson(v)?.readString('original_url');
  }
}
