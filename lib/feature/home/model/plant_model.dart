import 'package:equatable/equatable.dart';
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

/// One plant, as parsed from the API (where `default_image` is an object) or
/// from Firestore (plain URL).
///
/// Stored in Firestore through [toJson]: in the shared `plant` documents (which
/// cache the AI care schedule) and in the user's `favorites` / `garden`
/// entries. Immutable, and compared by value, so it can be shared between
/// screens and cubits safely. Whether the user saved a plant is not part of it:
/// ask the cubit (`FavoriteCubit`, `MyGardenCubit`).
@JsonSerializable(fieldRename: FieldRename.snake, converters: lenientConverters)
class PlantData extends Equatable {
  const PlantData(
      {this.id,
      this.commonName,
      this.scientificName,
      this.otherName,
      this.cycle,
      this.watering,
      this.sunlight,
      this.notification,
      this.defaultImage});

  factory PlantData.fromJson(Json json) => _$PlantDataFromJson(json);

  Map<String, dynamic> toJson() => _$PlantDataToJson(this);

  final int? id;
  final String? commonName;
  @JsonKey(fromJson: readStringListOrEmpty)
  final List<String>? scientificName;
  @JsonKey(fromJson: readStringListOrEmpty)
  final List<String>? otherName;
  final String? cycle;
  final String? watering;
  @JsonKey(fromJson: readStringListOrEmpty)
  final List<String>? sunlight;
  @JsonKey(fromJson: readImageUrl)
  final String? defaultImage;

  /// Care schedule (`sunlight_duration`, `average_watering_period`) used for
  /// the watering reminders; set for garden plants.
  @JsonKey(fromJson: readJsonObject)
  final Map<String, dynamic>? notification;

  /// A copy with [notification] as its care schedule.
  PlantData withNotification(Map<String, dynamic>? notification) => PlantData(
        id: id,
        commonName: commonName,
        scientificName: scientificName,
        otherName: otherName,
        cycle: cycle,
        watering: watering,
        sunlight: sunlight,
        notification: notification,
        defaultImage: defaultImage,
      );

  @override
  List<Object?> get props => [
        id,
        commonName,
        scientificName,
        otherName,
        cycle,
        watering,
        sunlight,
        defaultImage,
        notification,
      ];
}
