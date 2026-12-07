import 'package:equatable/equatable.dart';

import '../../../core/utils/json.dart';

class QueryParametersModel extends Equatable {
  final int? indoor;
  final int? edible;
  final int? poisonous;
  final String? watering;
  final String? cycle;
  final String? q;
  final int? page;

  const QueryParametersModel({
    this.indoor,
    this.edible,
    this.poisonous,
    this.watering,
    this.cycle,
    this.q,
    this.page,
  });

  /// Marks a [copyWith] argument as "not passed", so `null` can mean "clear".
  static const Object _unset = Object();

  /// Returns a copy with the given fields replaced.
  ///
  /// Omitted fields keep their value; passing `null` explicitly clears the
  /// field, e.g. `copyWith(indoor: null)` removes the indoor filter.
  QueryParametersModel copyWith({
    Object? indoor = _unset,
    Object? edible = _unset,
    Object? poisonous = _unset,
    Object? watering = _unset,
    Object? cycle = _unset,
    Object? q = _unset,
    Object? page = _unset,
  }) {
    T? pick<T>(Object? value, T? current) =>
        identical(value, _unset) ? current : value as T?;

    return QueryParametersModel(
      indoor: pick<int>(indoor, this.indoor),
      edible: pick<int>(edible, this.edible),
      poisonous: pick<int>(poisonous, this.poisonous),
      watering: pick<String>(watering, this.watering),
      cycle: pick<String>(cycle, this.cycle),
      q: pick<String>(q, this.q),
      page: pick<int>(page, this.page),
    );
  }

  Map<String, dynamic> toJson() {
    // Only non-null / non-empty values become query parameters.
    return <String, dynamic>{
      if (indoor != null) 'indoor': indoor,
      if (edible != null) 'edible': edible,
      if (poisonous != null) 'poisonous': poisonous,
      if (watering?.isNotEmpty ?? false) 'watering': watering,
      if (cycle?.isNotEmpty ?? false) 'cycle': cycle,
      if (q?.isNotEmpty ?? false) 'q': q,
      if (page != null) 'page': page,
    };
  }

  factory QueryParametersModel.fromJson(Map<String, dynamic> json) {
    return QueryParametersModel(
      indoor: json.readInt('indoor'),
      edible: json.readInt('edible'),
      poisonous: json.readInt('poisonous'),
      watering: json.readString('watering'),
      cycle: json.readString('cycle'),
      q: json.readString('q'),
      page: json.readInt('page'),
    );
  }
  @override
  List<Object?> get props =>
      [indoor, edible, poisonous, watering, cycle, q, page];
}
