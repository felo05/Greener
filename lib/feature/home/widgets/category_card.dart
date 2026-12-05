import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/kcolors.dart';
import 'package:greener/feature/home/model/categories_model.dart';
import 'package:greener/feature/vertical_plant_card_list/view/screen/vertical_plant_card_list_screen.dart';

import '../../../core/widgets/custom_network_image.dart';
import '../../../core/widgets/custom_text.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.category,
  });

  final CategoriesModel category;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'category_${category.name}',
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => VerticalPlantCardListScreen(
                  title: category.name,
                  plantsQueryParameters: category.queryParameters,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(10.r),
          child: Card(
            color: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  flex: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(10.r),
                    ),
                    child: CustomNetworkImage(
                      image: category.image,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    child: CustomText(
                      text: category.name,
                      textSize: 14,
                      textWeight: FontWeight.bold,
                      textColor: baseColor,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
