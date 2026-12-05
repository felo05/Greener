import 'package:json_annotation/json_annotation.dart';

import '../../../core/pagination/page_info.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/json_converters.dart';

part 'faq_model.g.dart';

class FaqModel implements Paginated {
  final List<FaqData>? data;

  @override
  final PageInfo? pageInfo;

  @override
  int get rawItemCount => data?.length ?? 0;

  FaqModel({this.data, this.pageInfo});

  factory FaqModel.fromJson(Object? data) {
    final json = asJson(data) ?? const <String, dynamic>{};
    final faqData =
        json.readObjectList('data')?.map(FaqData.fromJson).toList() ?? [];
    return FaqModel(
      data: faqData,
      pageInfo: PageInfo.fromJson(json),
    );
  }
}

@JsonSerializable(createToJson: false, converters: lenientConverters)
class FaqData {
  final String? question;
  final String? answer;
  @JsonKey(name: 'default_image', fromJson: readImageUrl)
  final String? image;

  FaqData({this.question, this.answer, this.image});

  factory FaqData.fromJson(Json json) => _$FaqDataFromJson(json);
}
