// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plant_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlantData _$PlantDataFromJson(Map<String, dynamic> json) => PlantData(
      id: const LenientIntConverter().fromJson(json['id']),
      commonName: const LenientStringConverter().fromJson(json['common_name']),
      scientificName: readStringListOrEmpty(json['scientific_name']),
      otherName: readStringListOrEmpty(json['other_name']),
      cycle: const LenientStringConverter().fromJson(json['cycle']),
      watering: const LenientStringConverter().fromJson(json['watering']),
      sunlight: readStringListOrEmpty(json['sunlight']),
      notification: readJsonObject(json['notification']),
      defaultImage: readImageUrl(json['default_image']),
    );

Map<String, dynamic> _$PlantDataToJson(PlantData instance) => <String, dynamic>{
      'id': const LenientIntConverter().toJson(instance.id),
      'common_name': const LenientStringConverter().toJson(instance.commonName),
      'scientific_name':
          const LenientStringListConverter().toJson(instance.scientificName),
      'other_name':
          const LenientStringListConverter().toJson(instance.otherName),
      'cycle': const LenientStringConverter().toJson(instance.cycle),
      'watering': const LenientStringConverter().toJson(instance.watering),
      'sunlight': const LenientStringListConverter().toJson(instance.sunlight),
      'default_image':
          const LenientStringConverter().toJson(instance.defaultImage),
      'notification': instance.notification,
    };
