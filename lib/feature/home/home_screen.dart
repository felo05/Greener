import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/custom_app_bar.dart';
import 'package:greener/core/widgets/horizontal_products_header.dart';
import 'package:greener/core/widgets/p_image.dart';
import 'package:greener/core/widgets/p_textfield.dart';
import 'package:greener/feature/home/model/categories_model.dart';
import 'package:greener/feature/home/widgets/category_card.dart';

import '../search/view/screen/search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constants.whiteBackground,
      appBar: CustomAppBar(
        titleWidget: Image.asset('assets/images/Green logo.png', height: 35.h),
      ),
      body: Padding(
        padding: EdgeInsets.all(8.0.r),
        child: Column(
          children: [
            // A search field look-alike: tapping anywhere on it opens Search.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    settings: const RouteSettings(name: 'Search'),
                    builder: (context) => const SearchScreen(),
                  ),
                );
              },
              child: IgnorePointer(
                child: PTextField(
                  hintText: 'common.search'.tr(),
                  hideColor: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(14),
                    child:
                        PImage('common.search'.tr(), color: Constants.gray500),
                  ),
                ),
              ),
            ),
            SizedBox(height: 10.h),
            HorizontalProductsHeader(
              text: 'home.categories'.tr(),
              withSeeMore: false,
            ),
            SizedBox(height: 5.h),
            Expanded(
              child: GridView.builder(
                // Two columns on phones, more as the window widens, instead of
                // two huge tiles on a tablet.
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  crossAxisSpacing: 8.w,
                  mainAxisSpacing: 8.h,
                  childAspectRatio: 0.85,
                ),
                itemBuilder: (context, index) {
                  return CategoryCard(
                    category: CategoriesModel.categoriesInHome[index],
                  );
                },
                itemCount: CategoriesModel.categoriesInHome.length,
              ),
            )
          ],
        ),
      ),
    );
  }
}
