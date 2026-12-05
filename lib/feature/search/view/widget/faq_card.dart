import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/kcolors.dart';
import 'package:greener/core/widgets/custom_text.dart';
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
        title: CustomText(
          text: faqData.question ?? 'No question available',
          textSize: 16,
          textWeight: FontWeight.w600,
          textColor: baseColor,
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
            child: CustomText(
              text: faqData.answer ?? 'No answer available',
              textSize: 14,
              textAlign: TextAlign.justify,
              textColor: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
