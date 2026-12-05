import 'package:json_annotation/json_annotation.dart';

import '../../../core/pagination/page_info.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/json_converters.dart';

part 'plant_model.g.dart';

class PlantModel implements Paginated {
  PlantModel({
    this.data,
    this.total,
    this.pageInfo,
    this.rawItemCount = 0,
  });

  /// Accepts the decoded response body of a species-list request.
  factory PlantModel.fromJson(Object? data) {
    final json = asJson(data);
    final rawData = json?['data'];
    return PlantModel(
      data: (json?.readObjectList('data') ?? const <Json>[])
          // Items without a sunlight list are placeholders on the free API tier.
          .where((item) => item['sunlight'] is List)
          .map(PlantData.fromJson)
          .toList(),
      total: json?.readNum('total'),
      pageInfo: json == null ? null : PageInfo.fromJson(json),
      rawItemCount: rawData is List ? rawData.length : 0,
    );
  }

  List<PlantData>? data;
  num? total;

  @override
  final PageInfo? pageInfo;

  @override
  final int rawItemCount;
}

/// Stored in Firestore `plant` documents via [toJson]; parsed from both the
/// API (where `default_image` is an object) and Firestore (plain URL).
@JsonSerializable(fieldRename: FieldRename.snake, converters: lenientConverters)
class PlantData {
  PlantData(
      {this.id,
      this.commonName,
      this.scientificName,
      this.otherName,
      this.cycle,
      this.watering,
      this.sunlight,
      this.notification,
      this.defaultImage,
      this.inFavorite,
      this.inMyGarden});

  factory PlantData.fromJson(Json json) => _$PlantDataFromJson(json);

  Map<String, dynamic> toJson() => _$PlantDataToJson(this);

  int? id;
  /// Per-user UI state set by the cubits. Never serialized: Firestore `plant`
  /// documents are shared by all users, so these must not be stored there.
  @JsonKey(includeFromJson: false, includeToJson: false)
  bool? inFavorite;
  @JsonKey(includeFromJson: false, includeToJson: false)
  bool? inMyGarden;
  String? commonName;
  @JsonKey(fromJson: readStringListOrEmpty)
  List<String>? scientificName;
  @JsonKey(fromJson: readStringListOrEmpty)
  List<String>? otherName;
  String? cycle;
  String? watering;
  @JsonKey(fromJson: readStringListOrEmpty)
  List<String>? sunlight;
  @JsonKey(fromJson: readImageUrl)
  String? defaultImage;
  @JsonKey(fromJson: readJsonObject)
  Map<String, dynamic>? notification;
}
