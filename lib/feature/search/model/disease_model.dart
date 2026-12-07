import 'package:json_annotation/json_annotation.dart';

import '../../../core/pagination/page_info.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/json_converters.dart';

part 'disease_model.g.dart';

class DiseaseModel implements Paginated {
  List<DiseaseData>? data;

  @override
  final PageInfo? pageInfo;

  DiseaseModel({this.data, this.pageInfo});

  factory DiseaseModel.fromJson(Object? data) {
    final json = asJson(data) ?? const <String, dynamic>{};
    return DiseaseModel(
      data:
          json.readObjectList('data')?.map(DiseaseData.fromJson).toList() ?? [],
      pageInfo: PageInfo.fromJson(json),
    );
  }

  @override
  int get rawItemCount => data?.length ?? 0;
}

@JsonSerializable(
  createToJson: false,
  fieldRename: FieldRename.snake,
  converters: lenientConverters,
)
class DiseaseData {
  String? commonName;
  String? scientificName;
  @JsonKey(fromJson: readStringListOrEmpty)
  List<String>? otherName;
  String? family;
  @JsonKey(name: 'images', fromJson: readFirstImageUrl)
  String? image;
  @JsonKey(name: 'solution', fromJson: _subTitles)
  List<SubTitles>? solutions;
  @JsonKey(name: 'description', fromJson: _subTitles)
  List<SubTitles>? descriptions;
  @JsonKey(name: 'host', fromJson: readStringListOrEmpty)
  List<String>? hosts;

  DiseaseData(
      {this.commonName,
      this.scientificName,
      this.otherName,
      this.family,
      this.image,
      this.solutions,
      this.hosts,
      this.descriptions});

  factory DiseaseData.fromJson(Json json) => _$DiseaseDataFromJson(json);

  static List<SubTitles> _subTitles(Object? json) =>
      readNestedList(json, SubTitles.fromJson) ?? <SubTitles>[];
}

@JsonSerializable(createToJson: false, converters: lenientConverters)
class SubTitles {
  @JsonKey(name: 'subtitle')
  String? title;
  String? description;

  SubTitles({this.title, this.description});

  factory SubTitles.fromJson(Json json) => _$SubTitlesFromJson(json);
}
