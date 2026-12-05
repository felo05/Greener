// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'faq_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FaqData _$FaqDataFromJson(Map<String, dynamic> json) => FaqData(
      question: const LenientStringConverter().fromJson(json['question']),
      answer: const LenientStringConverter().fromJson(json['answer']),
      image: readImageUrl(json['default_image']),
    );
