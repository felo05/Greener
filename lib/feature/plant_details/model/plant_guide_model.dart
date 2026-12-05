import 'package:json_annotation/json_annotation.dart';

import '../../../core/utils/json.dart';
import '../../../core/utils/json_converters.dart';

part 'plant_guide_model.g.dart';

class PlantGuideModel {
  PlantGuideModel({this.data});

  /// Uses the `section` list of the first guide in `data`.
  factory PlantGuideModel.fromJson(Json json) {
    final sections =
        json.readObjectList('data')?.firstOrNull?.readObjectList('section');
    return PlantGuideModel(
      data: sections == null ? null : PlantGuideSections.fromJson(sections),
    );
  }

  PlantGuideSections? data;
}

class PlantGuideSections {
  PlantGuideSections({this.section});

  factory PlantGuideSections.fromJson(List<Json> json) {
    return PlantGuideSections(
        section: json.map(PlantGuideDetails.fromJson).toList());
  }

  List<PlantGuideDetails>? section;
}

@JsonSerializable(createToJson: false, converters: lenientConverters)
class PlantGuideDetails {
  PlantGuideDetails({this.type, this.description});

  factory PlantGuideDetails.fromJson(Json json) =>
      _$PlantGuideDetailsFromJson(json);

  String? type;
  String? description;
}
