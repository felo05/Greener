import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_text.dart';

import '../../feature/home/model/plant_model.dart';
import '../../feature/plant_details/view/screen/plant_details_screen.dart';
import 'custom_network_image.dart';
import 'favorite_icon.dart';
import 'my_garden_icon.dart';

class PlantCard extends StatelessWidget {
  const PlantCard({
    super.key,
    required this.plantData,
  });

  final PlantData plantData;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: 'PlantDetails'),
            builder: (context) => PlantDetailsScreen(plantData: plantData),
          ),
        );
      },
      child: Card(
        color: Constants.whiteBackground,
        elevation: 4,
        margin: EdgeInsets.all(8.0.r),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
              child: SizedBox(
                height: 135.h,
                width: double.infinity,
                child: Stack(
                  children: [
                    CustomNetworkImage(
                      image: plantData.defaultImage ??
                          'https://via.placeholder.com/150',
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MyGardenIcon(plantData: plantData),
                          FavoriteIcon(plantData: plantData),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8.0.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PText(
                    title: plantData.commonName ?? 'Unknown Plant',
                    size: PSize.textLG,
                    fontWeight: FontWeight.w700,
                    fontColor: Constants.blueGrey,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 3.h),
                  PText(
                    title: plantData.scientificName?.join(', ') ??
                        'Scientific name not available',
                    size: PSize.textSM,
                    fontWeight: FontWeight.w400,
                    fontStyle: FontStyle.italic,
                    fontColor: Constants.brand400,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 5.h),
                  for (final line in [
                    if (plantData.cycle != null) 'Cycle: ${plantData.cycle}',
                    if (plantData.watering != null)
                      'Watering: ${plantData.watering}',
                    if (plantData.sunlight?.isNotEmpty ?? false)
                      'Sunlight: ${plantData.sunlight!.join(', ')}',
                  ])
                    PText(
                      title: line,
                      size: PSize.textSM,
                      fontWeight: FontWeight.w400,
                      fontColor: Constants.blueGrey,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
