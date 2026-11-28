import 'package:equatable/equatable.dart';
import 'package:greener/feature/plant_details/model/plant_guide_model.dart';

class PlantDetailsModel extends Equatable {
  // Production-ready: Make all fields final for immutability
  final int? id;
  final String? commonName;
  final List<String>? scientificName;
  final List<String>? otherName;
  final String? family;
  final List<String>? origin;
  final String? type;
  final String? cycle;
  final List<String>? attracts;
  final Dimensions? dimensions;
  final List<String>? propagation;
  final String? watering;
  final ValueAndUnitClass? depthWaterRequirement;
  final ValueAndUnitClass? volumeWaterRequirement;
  final String? wateringPeriod;
  final ValueAndUnitClass? wateringGeneralBenchmark;
  final List<PlantAnatomy>? plantAnatomy;
  final List<String>? sunlight;
  final List<String>? pruningMonth;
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
  final String? defaultImage;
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

  factory PlantDetailsModel.fromJson(dynamic json) {
    return PlantDetailsModel(
      id: json['id'],
      commonName: json['common_name'],
      scientificName: json['scientific_name'] != null
          ? List<String>.from(json['scientific_name'])
          : null,
      otherName: json['other_name'] != null
          ? List<String>.from(json['other_name'])
          : null,
      family: json['family'],
      origin: json['origin'] != null
          ? List<String>.from(json['origin'])
          : null,
      type: json['type'],
      cycle: json['cycle'],
      attracts: json['attracts'] != null
          ? List<String>.from(json['attracts'])
          : null,
      propagation: json['propagation'] != null
          ? List<String>.from(json['propagation'])
          : null,
      watering: json['watering'],
      depthWaterRequirement: json['depth_water_requirement'] is Map
          ? ValueAndUnitClass.fromJson(json['depth_water_requirement'])
          : null,
      volumeWaterRequirement: json['volume_water_requirement'] is Map
          ? ValueAndUnitClass.fromJson(json['volume_water_requirement'])
          : null,
      wateringPeriod: json['watering_period'],
      wateringGeneralBenchmark: json['watering_general_benchmark'] is Map
          ? ValueAndUnitClass.fromJson(json['watering_general_benchmark'])
          : null,
      plantAnatomy: json['plant_anatomy'] != null
          ? List<PlantAnatomy>.from(
              json['plant_anatomy'].map((x) => PlantAnatomy.fromJson(x)))
          : null,
      sunlight: json['sunlight'] != null
          ? List<String>.from(json['sunlight'])
          : null,
      pruningMonth: json['pruning_month'] != null
          ? List<String>.from(json['pruning_month'])
          : null,
      pruningCount: json['pruning_count'] is Map<String, dynamic>
          ? PruningCount.fromJson(json['pruning_count'])
          : const PruningCount(amount: 0, interval: ''),
      seeds: json['seeds'],
      maintenance: json['maintenance'],
      soil: json['soil'] != null
          ? List<String>.from(json['soil'])
          : null,
      growthRate: json['growth_rate'],
      droughtTolerant: json['drought_tolerant'],
      saltTolerant: json['salt_tolerant'],
      thorny: json['thorny'],
      invasive: json['invasive'],
      tropical: json['tropical'],
      indoor: json['indoor'],
      careLevel: json['care_level'],
      pestSusceptibility: json['pest_susceptibility'] != null
          ? List<String>.from(json['pest_susceptibility'])
          : null,
      dimensions: json['dimensions'] is Map
          ? Dimensions.fromJson(json['dimensions'])
          : null,
      flowers: json['flowers'],
      floweringSeason: json['flowering_season'],
      flowerColor: json['flower_color'],
      cones: json['cones'],
      fruits: json['fruits'],
      edibleFruit: json['edible_fruit'],
      fruitColor: json['fruit_color'] != null
          ? List<String>.from(json['fruit_color'])
          : null,
      harvestSeason: json['harvest_season'],
      leaf: json['leaf'],
      leafColor: json['leaf_color'] != null
          ? List<String>.from(json['leaf_color'])
          : null,
      edibleLeaf: json['edible_leaf'],
      cuisine: json['cuisine'],
      medicinal: json['medicinal'],
      poisonousToHumans: json['poisonous_to_humans'],
      poisonousToPets: json['poisonous_to_pets'],
      description: json['description'],
      defaultImage: json['default_image']?['original_url'],
      careGuides: null,
    );
  }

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

class ValueAndUnitClass {
  const ValueAndUnitClass({
    this.value,
    this.unit,
  });

  factory ValueAndUnitClass.fromJson(dynamic json) {
    return ValueAndUnitClass(
      value: json['value']?.toString(),
      unit: json['unit']?.toString(),
    );
  }

  final String? value;
  final String? unit;
}

class Dimensions {
  const Dimensions({this.type, this.unit, this.minValue, this.maxValue});

  factory Dimensions.fromJson(dynamic json) {
    return Dimensions(
        type: json['type']?.toString(),
        unit: json['unit']?.toString(),
        minValue: json['min_value'],
        maxValue: json['max_value']);
  }

  final String? type;
  final String? unit;
  final num? minValue;
  final num? maxValue;
}

class PlantAnatomy {
  const PlantAnatomy({this.part, this.color});

  factory PlantAnatomy.fromJson(dynamic json) {
    return PlantAnatomy(
      part: json['part']?.toString(),
      color: (json['color'] is List) ? List<String>.from(json['color']) : null,
    );
  }

  final String? part;
  final List<String>? color;
}

class PruningCount {
  const PruningCount({
    this.amount,
    this.interval,
  });

  factory PruningCount.fromJson(dynamic json) {
    return PruningCount(
      amount: json['amount'],
      interval: json['interval']?.toString(),
    );
  }

  final int? amount;
  final String? interval;
}
