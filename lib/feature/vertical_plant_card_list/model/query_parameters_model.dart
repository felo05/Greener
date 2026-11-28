import 'package:equatable/equatable.dart';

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

  QueryParametersModel copyWith({
    int? indoor,
    int? edible,
    int? poisonous,
    String? watering,
    String? cycle,
    String? q,
    int? page,
  }) {
    return QueryParametersModel(
      indoor: indoor ?? this.indoor,
      edible: edible ?? this.edible,
      poisonous: poisonous ?? this.poisonous,
      watering: watering ?? this.watering,
      cycle: cycle ?? this.cycle,
      q: q ?? this.q,
      page: page ?? this.page,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{}; // Performance: Pre-sized map

    // Only include non-null values - optimized with null checks
    if (indoor != null) data['indoor'] = indoor!;
    if (edible != null) data['edible'] = edible!;
    if (poisonous != null) data['poisonous'] = poisonous!;
    if (watering?.isNotEmpty == true) data['watering'] = watering!;
    if (cycle?.isNotEmpty == true) data['cycle'] = cycle!;
    if (q?.isNotEmpty == true) data['q'] = q!;
    if (page != null) data['page'] = page!;

    return data;
  }

  factory QueryParametersModel.fromJson(Map<String, dynamic> json) {
    return QueryParametersModel(
      indoor: json['indoor'],
      edible: json['edible'],
      poisonous: json['poisonous'],
      watering: json['watering'],
      cycle: json['cycle'],
      q: json['q'],
      page: json['page'],
    );
  }
  @override
  List<Object?> get props => [indoor, edible, poisonous, watering, cycle, q, page];
}
