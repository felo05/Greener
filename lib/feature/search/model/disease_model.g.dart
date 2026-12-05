// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'disease_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DiseaseData _$DiseaseDataFromJson(Map<String, dynamic> json) => DiseaseData(
      commonName: const LenientStringConverter().fromJson(json['common_name']),
      scientificName:
          const LenientStringConverter().fromJson(json['scientific_name']),
      otherName: readStringListOrEmpty(json['other_name']),
      family: const LenientStringConverter().fromJson(json['family']),
      image: readFirstImageUrl(json['images']),
      solutions: DiseaseData._subTitles(json['solution']),
      hosts: readStringListOrEmpty(json['host']),
      descriptions: DiseaseData._subTitles(json['description']),
    );

SubTitles _$SubTitlesFromJson(Map<String, dynamic> json) => SubTitles(
      title: const LenientStringConverter().fromJson(json['subtitle']),
      description: const LenientStringConverter().fromJson(json['description']),
    );
