
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/kcolors.dart';
import 'package:greener/core/widgets/horizontal_products_header.dart';
import 'package:greener/feature/home/model/categories_model.dart';
import 'package:greener/feature/home/widgets/category_card.dart';

import '../../core/widgets/custom_text_field.dart';
import '../search/view/screen/search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whitenColor,
      appBar: AppBar(
        title: Image.asset('assets/images/White logo.png', height: 35.h),
        backgroundColor: baseColor,
      ),
      body: Padding(
        padding: EdgeInsets.all(8.0.r),
        child: Column(
          children: [
            GestureDetector(
              child: const CustomTextField(
                isEnabled: false,
                prefixIcon: CupertinoIcons.search,
                text: "Search",
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => const SearchScreen(),
                  ),
                );
              },
            ),
            SizedBox(height: 10.h),
            const HorizontalProductsHeader(
              text: "Categories",
              withSeeMore: false,
            ),
            SizedBox(height: 5.h),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8.w,
                  mainAxisSpacing: 8.h,
                  childAspectRatio: 0.85, // Added for better aspect ratio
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
