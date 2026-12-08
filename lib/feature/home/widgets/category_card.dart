import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:greener/feature/home/model/categories_model.dart';
import 'package:greener/feature/vertical_plant_card_list/view/screen/vertical_plant_card_list_screen.dart';

import '../../../core/widgets/custom_network_image.dart';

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
      child: Semantics(
        button: true,
        hint: 'categories.shows'.tr(args: [category.name.tr()]),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  settings: const RouteSettings(name: 'PlantList'),
                  builder: (context) => VerticalPlantCardListScreen(
                    title: category.name.tr(),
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
                      padding:
                          EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      child: Center(
                        child: PText(
                          title: category.name.tr(),
                          size: PSize.textSM,
                          fontWeight: FontWeight.w700,
                          fontColor: Constants.brand600,
                          alignText: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
