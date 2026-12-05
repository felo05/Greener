// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plant_details_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlantDetailsModel _$PlantDetailsModelFromJson(Map<String, dynamic> json) =>
    PlantDetailsModel(
      id: const LenientIntConverter().fromJson(json['id']),
      commonName: const LenientStringConverter().fromJson(json['common_name']),
      scientificName:
          const LenientStringListConverter().fromJson(json['scientific_name']),
      otherName:
          const LenientStringListConverter().fromJson(json['other_name']),
      family: const LenientStringConverter().fromJson(json['family']),
      origin: const LenientStringListConverter().fromJson(json['origin']),
      type: const LenientStringConverter().fromJson(json['type']),
      cycle: const LenientStringConverter().fromJson(json['cycle']),
      attracts: const LenientStringListConverter().fromJson(json['attracts']),
      dimensions: PlantDetailsModel._dimensions(json['dimensions']),
      propagation:
          const LenientStringListConverter().fromJson(json['propagation']),
      watering: const LenientStringConverter().fromJson(json['watering']),
      depthWaterRequirement:
          PlantDetailsModel._valueAndUnit(json['depth_water_requirement']),
      volumeWaterRequirement:
          PlantDetailsModel._valueAndUnit(json['volume_water_requirement']),
      wateringPeriod:
          const LenientStringConverter().fromJson(json['watering_period']),
      wateringGeneralBenchmark:
          PlantDetailsModel._valueAndUnit(json['watering_general_benchmark']),
      plantAnatomy: PlantDetailsModel._anatomy(json['plant_anatomy']),
      sunlight: const LenientStringListConverter().fromJson(json['sunlight']),
      pruningMonth:
          const LenientStringListConverter().fromJson(json['pruning_month']),
      pruningCount: PlantDetailsModel._pruningCount(json['pruning_count']),
      seeds: const LenientBoolConverter().fromJson(json['seeds']),
      maintenance: const LenientStringConverter().fromJson(json['maintenance']),
      soil: const LenientStringListConverter().fromJson(json['soil']),
      growthRate: const LenientStringConverter().fromJson(json['growth_rate']),
      droughtTolerant:
          const LenientBoolConverter().fromJson(json['drought_tolerant']),
      saltTolerant:
          const LenientBoolConverter().fromJson(json['salt_tolerant']),
      thorny: const LenientBoolConverter().fromJson(json['thorny']),
      invasive: const LenientBoolConverter().fromJson(json['invasive']),
      tropical: const LenientBoolConverter().fromJson(json['tropical']),
      indoor: const LenientBoolConverter().fromJson(json['indoor']),
      careLevel: const LenientStringConverter().fromJson(json['care_level']),
      pestSusceptibility: const LenientStringListConverter()
          .fromJson(json['pest_susceptibility']),
      flowers: const LenientBoolConverter().fromJson(json['flowers']),
      floweringSeason:
          const LenientStringConverter().fromJson(json['flowering_season']),
      flowerColor:
          const LenientStringConverter().fromJson(json['flower_color']),
      cones: const LenientBoolConverter().fromJson(json['cones']),
      fruits: const LenientBoolConverter().fromJson(json['fruits']),
      edibleFruit: const LenientBoolConverter().fromJson(json['edible_fruit']),
      fruitColor:
          const LenientStringListConverter().fromJson(json['fruit_color']),
      harvestSeason:
          const LenientStringConverter().fromJson(json['harvest_season']),
      leaf: const LenientBoolConverter().fromJson(json['leaf']),
      leafColor:
          const LenientStringListConverter().fromJson(json['leaf_color']),
      edibleLeaf: const LenientBoolConverter().fromJson(json['edible_leaf']),
      cuisine: const LenientBoolConverter().fromJson(json['cuisine']),
      medicinal: const LenientBoolConverter().fromJson(json['medicinal']),
      poisonousToHumans:
          const LenientBoolConverter().fromJson(json['poisonous_to_humans']),
      poisonousToPets:
          const LenientBoolConverter().fromJson(json['poisonous_to_pets']),
      description: const LenientStringConverter().fromJson(json['description']),
      defaultImage: PlantDetailsModel._defaultImage(json['default_image']),
    );

ValueAndUnitClass _$ValueAndUnitClassFromJson(Map<String, dynamic> json) =>
    ValueAndUnitClass(
      value: const LenientStringConverter().fromJson(json['value']),
      unit: const LenientStringConverter().fromJson(json['unit']),
    );

Dimensions _$DimensionsFromJson(Map<String, dynamic> json) => Dimensions(
      type: const LenientStringConverter().fromJson(json['type']),
      unit: const LenientStringConverter().fromJson(json['unit']),
      minValue: const LenientNumConverter().fromJson(json['min_value']),
      maxValue: const LenientNumConverter().fromJson(json['max_value']),
    );

PlantAnatomy _$PlantAnatomyFromJson(Map<String, dynamic> json) => PlantAnatomy(
      part: const LenientStringConverter().fromJson(json['part']),
      color: const LenientStringListConverter().fromJson(json['color']),
    );

PruningCount _$PruningCountFromJson(Map<String, dynamic> json) => PruningCount(
      amount: const LenientIntConverter().fromJson(json['amount']),
      interval: const LenientStringConverter().fromJson(json['interval']),
    );
