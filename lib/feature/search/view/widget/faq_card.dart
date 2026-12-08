import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_expandable_text.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:greener/feature/search/model/faq_model.dart';

class FaqCard extends StatelessWidget {
  const FaqCard({super.key, required this.faqData});

  final FaqData faqData;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 4,
      margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        tilePadding: EdgeInsets.all(16.r),
        childrenPadding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 16.h),
        iconColor: Constants.brand600,
        collapsedIconColor: Constants.brand600,
        title: PText(
          title: faqData.question ?? 'faq.no_question'.tr(),
          size: PSize.textMD,
          fontWeight: FontWeight.w600,
          fontColor: Constants.brand600,
        ),
        children: [
          Image.network(
            faqData.image ?? 'https://via.placeholder.com/150',
            height: 150.h,
            width: double.infinity,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                height: 150.h,
                color: Colors.grey[300],
                child: Center(
                  child: CircularProgressIndicator(
                    color: Constants.brand600,
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 150.h,
                color: Colors.grey[300],
                child: Icon(Icons.broken_image, size: 50.w, color: Colors.grey),
              );
            },
          ),
          SizedBox(height: 8.h),
          Align(
            alignment: Alignment.centerLeft,
            child: PExpandableText(
              text: faqData.answer ?? 'faq.no_answer'.tr(),
              maxLines: 6,
              linkColor: Constants.brand600,
              textStyle: getPTextStyle(PSize.textSM,
                  color: Constants.gray800, fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }
}
