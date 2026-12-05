import 'package:json_annotation/json_annotation.dart';

import 'json.dart';

/// Lenient converters for `json_serializable`.
///
/// Generated code normally casts (`json['x'] as bool?`) and throws on a type
/// mismatch. The Perenual free tier sends strings such as
/// "Upgrade Plans To Premium/Supreme" in place of bools, numbers and objects,
/// so these converters return `null` for unexpected types instead.
///
/// Apply them to a class with
/// `@JsonSerializable(converters: lenientConverters)`; nested objects and
/// lists of objects use the `read*` helpers below via `@JsonKey(fromJson:)`.
const List<JsonConverter<Object?, Object?>> lenientConverters = [
  LenientStringConverter(),
  LenientIntConverter(),
  LenientNumConverter(),
  LenientBoolConverter(),
  LenientStringListConverter(),
];

Json _box(Object? value) => {'v': value};

class LenientStringConverter implements JsonConverter<String?, Object?> {
  const LenientStringConverter();
  @override
  String? fromJson(Object? json) => _box(json).readString('v');
  @override
  Object? toJson(String? object) => object;
}

class LenientIntConverter implements JsonConverter<int?, Object?> {
  const LenientIntConverter();
  @override
  int? fromJson(Object? json) => _box(json).readInt('v');
  @override
  Object? toJson(int? object) => object;
}

class LenientNumConverter implements JsonConverter<num?, Object?> {
  const LenientNumConverter();
  @override
  num? fromJson(Object? json) => _box(json).readNum('v');
  @override
  Object? toJson(num? object) => object;
}

class LenientBoolConverter implements JsonConverter<bool?, Object?> {
  const LenientBoolConverter();
  @override
  bool? fromJson(Object? json) => _box(json).readBool('v');
  @override
  Object? toJson(bool? object) => object;
}

class LenientStringListConverter
    implements JsonConverter<List<String>?, Object?> {
  const LenientStringListConverter();
  @override
  List<String>? fromJson(Object? json) => _box(json).readStringList('v');
  @override
  Object? toJson(List<String>? object) => object;
}

/// For `@JsonKey(fromJson: ...)`: string list, or empty when missing/invalid.
List<String> readStringListOrEmpty(Object? json) =>
    _box(json).readStringList('v') ?? <String>[];

/// For `@JsonKey(fromJson: ...)`: `original_url` of an image object, or the
/// value itself when it is already a URL string.
String? readImageUrl(Object? json) => _box(json).readImageUrl('v');

/// For `@JsonKey(fromJson: ...)`: `original_url` of the first image in a list.
String? readFirstImageUrl(Object? json) =>
    _box(json).readObjectList('v')?.firstOrNull?.readString('original_url');

/// For `@JsonKey(fromJson: ...)`: a JSON object, or null when not an object.
Json? readJsonObject(Object? json) => asJson(json);

/// Parses a nested object with [fromJson], or null when [json] isn't one.
T? readNested<T>(Object? json, T Function(Json) fromJson) {
  final obj = asJson(json);
  return obj == null ? null : fromJson(obj);
}

/// Parses a list of nested objects, skipping invalid items; null when [json]
/// isn't a list.
List<T>? readNestedList<T>(Object? json, T Function(Json) fromJson) =>
    _box(json).readObjectList('v')?.map(fromJson).toList();
