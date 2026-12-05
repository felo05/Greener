import 'package:equatable/equatable.dart';
import 'package:greener/feature/plant_details/model/plant_guide_model.dart';
import 'package:json_annotation/json_annotation.dart';

import '../../../core/utils/json.dart';
import '../../../core/utils/json_converters.dart';

part 'plant_details_model.g.dart';

@JsonSerializable(
  createToJson: false,
  fieldRename: FieldRename.snake,
  converters: lenientConverters,
)
class PlantDetailsModel extends Equatable {
  final int? id;
  final String? commonName;
  final List<String>? scientificName;
  final List<String>? otherName;
  final String? family;
  final List<String>? origin;
  final String? type;
  final String? cycle;
  final List<String>? attracts;
  @JsonKey(fromJson: _dimensions)
  final Dimensions? dimensions;
  final List<String>? propagation;
  final String? watering;
  @JsonKey(fromJson: _valueAndUnit)
  final ValueAndUnitClass? depthWaterRequirement;
  @JsonKey(fromJson: _valueAndUnit)
  final ValueAndUnitClass? volumeWaterRequirement;
  final String? wateringPeriod;
  @JsonKey(fromJson: _valueAndUnit)
  final ValueAndUnitClass? wateringGeneralBenchmark;
  @JsonKey(fromJson: _anatomy)
  final List<PlantAnatomy>? plantAnatomy;
  final List<String>? sunlight;
  final List<String>? pruningMonth;
  @JsonKey(fromJson: _pruningCount)
  final PruningCount? pruningCount;
  final bool? seeds;
  final String? maintenance;
  final List<String>? soil;
  final String? growthRate;
  final bool? droughtTolerant;
  final bool? saltTolerant;
  final bool? thorny;
  final bool? invasive;
  final bool? tropical;
  final bool? indoor;
  final String? careLevel;
  final List<String>? pestSusceptibility;
  final bool? flowers;
  final String? floweringSeason;
  final String? flowerColor;
  final bool? cones;
  final bool? fruits;
  final bool? edibleFruit;
  final List<String>? fruitColor;
  final String? harvestSeason;
  final bool? leaf;
  final List<String>? leafColor;
  final bool? edibleLeaf;
  final bool? cuisine;
  final bool? medicinal;
  final bool? poisonousToHumans;
  final bool? poisonousToPets;
  final String? description;
  @JsonKey(fromJson: _defaultImage)
  final String? defaultImage;

  /// Fetched separately by the repository, never part of the details JSON.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final PlantGuideModel? careGuides;

  const PlantDetailsModel({
    this.id,
    this.commonName,
    this.scientificName,
    this.otherName,
    this.family,
    this.origin,
    this.type,
    this.cycle,
    this.attracts,
    this.dimensions,
    this.propagation,
    this.watering,
    this.depthWaterRequirement,
    this.volumeWaterRequirement,
    this.wateringPeriod,
    this.wateringGeneralBenchmark,
    this.plantAnatomy,
    this.sunlight,
    this.pruningMonth,
    this.pruningCount,
    this.seeds,
    this.maintenance,
    this.soil,
    this.growthRate,
    this.droughtTolerant,
    this.saltTolerant,
    this.thorny,
    this.invasive,
    this.tropical,
    this.indoor,
    this.careLevel,
    this.pestSusceptibility,
    this.flowers,
    this.floweringSeason,
    this.flowerColor,
    this.cones,
    this.fruits,
    this.edibleFruit,
    this.fruitColor,
    this.harvestSeason,
    this.leaf,
    this.leafColor,
    this.edibleLeaf,
    this.cuisine,
    this.medicinal,
    this.poisonousToHumans,
    this.poisonousToPets,
    this.description,
    this.defaultImage,
    this.careGuides,
  });

  /// Accepts the decoded response body; anything that isn't a JSON object
  /// yields an empty model. Parsing is generated (see `.g.dart`) and lenient:
  /// premium-only placeholder strings become `null`.
  factory PlantDetailsModel.fromJson(Object? data) =>
      _$PlantDetailsModelFromJson(asJson(data) ?? const <String, dynamic>{});

  static ValueAndUnitClass? _valueAndUnit(Object? json) =>
      readNested(json, ValueAndUnitClass.fromJson);
  static Dimensions? _dimensions(Object? json) =>
      readNested(json, Dimensions.fromJson);
  static List<PlantAnatomy>? _anatomy(Object? json) =>
      readNestedList(json, PlantAnatomy.fromJson);
  static PruningCount _pruningCount(Object? json) =>
      readNested(json, PruningCount.fromJson) ??
      const PruningCount(amount: 0, interval: '');
  static String? _defaultImage(Object? json) =>
      readJsonObject(json)?.readString('original_url');

  // Production-ready: Method to create new instance with care guides
  PlantDetailsModel withCareGuides(PlantGuideModel? careGuides) {
    return PlantDetailsModel(
      id: id,
      commonName: commonName,
      scientificName: scientificName,
      otherName: otherName,
      family: family,
      origin: origin,
      type: type,
      cycle: cycle,
      attracts: attracts,
      dimensions: dimensions,
      propagation: propagation,
      watering: watering,
      depthWaterRequirement: depthWaterRequirement,
      volumeWaterRequirement: volumeWaterRequirement,
      wateringPeriod: wateringPeriod,
      wateringGeneralBenchmark: wateringGeneralBenchmark,
      plantAnatomy: plantAnatomy,
      sunlight: sunlight,
      pruningMonth: pruningMonth,
      pruningCount: pruningCount,
      seeds: seeds,
      maintenance: maintenance,
      soil: soil,
      growthRate: growthRate,
      droughtTolerant: droughtTolerant,
      saltTolerant: saltTolerant,
      thorny: thorny,
      invasive: invasive,
      tropical: tropical,
      indoor: indoor,
      careLevel: careLevel,
      pestSusceptibility: pestSusceptibility,
      flowers: flowers,
      floweringSeason: floweringSeason,
      flowerColor: flowerColor,
      cones: cones,
      fruits: fruits,
      edibleFruit: edibleFruit,
      fruitColor: fruitColor,
      harvestSeason: harvestSeason,
      leaf: leaf,
      leafColor: leafColor,
      edibleLeaf: edibleLeaf,
      cuisine: cuisine,
      medicinal: medicinal,
      poisonousToHumans: poisonousToHumans,
      poisonousToPets: poisonousToPets,
      description: description,
      defaultImage: defaultImage,
      careGuides: careGuides,
    );
  }

  @override
  List<Object?> get props => [
        id,
        commonName,
        scientificName,
        otherName,
        family,
        origin,
        type,
        cycle,
        attracts,
        dimensions,
        propagation,
        watering,
        depthWaterRequirement,
        volumeWaterRequirement,
        wateringPeriod,
        wateringGeneralBenchmark,
        plantAnatomy,
        sunlight,
        pruningMonth,
        pruningCount,
        seeds,
        maintenance,
        soil,
        growthRate,
        droughtTolerant,
        saltTolerant,
        thorny,
        invasive,
        tropical,
        indoor,
        careLevel,
        pestSusceptibility,
        flowers,
        floweringSeason,
        flowerColor,
        cones,
        fruits,
        edibleFruit,
        fruitColor,
        harvestSeason,
        leaf,
        leafColor,
        edibleLeaf,
        cuisine,
        medicinal,
        poisonousToHumans,
        poisonousToPets,
        description,
        defaultImage,
        careGuides,
      ];
}

@JsonSerializable(createToJson: false, converters: lenientConverters)
class ValueAndUnitClass {
  const ValueAndUnitClass({
    this.value,
    this.unit,
  });

  factory ValueAndUnitClass.fromJson(Json json) =>
      _$ValueAndUnitClassFromJson(json);

  final String? value;
  final String? unit;
}

@JsonSerializable(
  createToJson: false,
  fieldRename: FieldRename.snake,
  converters: lenientConverters,
)
class Dimensions {
  const Dimensions({this.type, this.unit, this.minValue, this.maxValue});

  factory Dimensions.fromJson(Json json) => _$DimensionsFromJson(json);

  final String? type;
  final String? unit;
  final num? minValue;
  final num? maxValue;
}

@JsonSerializable(createToJson: false, converters: lenientConverters)
class PlantAnatomy {
  const PlantAnatomy({this.part, this.color});

  factory PlantAnatomy.fromJson(Json json) => _$PlantAnatomyFromJson(json);

  final String? part;
  final List<String>? color;
}

@JsonSerializable(createToJson: false, converters: lenientConverters)
class PruningCount {
  const PruningCount({
    this.amount,
    this.interval,
  });

  factory PruningCount.fromJson(Json json) => _$PruningCountFromJson(json);

  final int? amount;
  final String? interval;
}
