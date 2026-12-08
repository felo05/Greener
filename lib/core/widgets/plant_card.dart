import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_text.dart';

import '../../feature/home/model/plant_model.dart';
import '../../feature/plant_details/view/screen/plant_details_screen.dart';
import 'custom_network_image.dart';
import 'favorite_icon.dart';
import 'my_garden_icon.dart';

class PlantCard extends StatefulWidget {
  const PlantCard({
    super.key,
    required this.plantData,
  });

  final PlantData plantData;

  @override
  State<PlantCard> createState() => _PlantCardState();
}

class _PlantCardState extends State<PlantCard> {
  /// Unique to this card, not the plant: the same plant can be on screen
  /// twice (two home rows, a similar plant of itself), and two Heroes with
  /// one tag on a route is an error. Kept in State so the tag survives
  /// rebuilds and the image can fly back on pop.
  final Object _heroTag = Object();

  PlantData get plantData => widget.plantData;

  @override
  Widget build(BuildContext context) {
    final name = plantData.commonName ?? 'plant.unknown'.tr();
    // container: the heart and leaf inside stay separate buttons.
    return Semantics(
      container: true,
      button: true,
      label: name,
      hint: 'plant.opens_details'.tr(),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              settings: const RouteSettings(name: 'PlantDetails'),
              builder: (context) =>
                  PlantDetailsScreen(plantData: plantData, heroTag: _heroTag),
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
                      Hero(
                        tag: _heroTag,
                        child: CustomNetworkImage(
                          image: plantData.defaultImage ??
                              'https://via.placeholder.com/150',
                          fit: BoxFit.cover,
                        ),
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
                      title: name,
                      size: PSize.textLG,
                      fontWeight: FontWeight.w700,
                      fontColor: Constants.blueGrey,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 3.h),
                    PText(
                      title: plantData.scientificName?.join(', ') ??
                          'plant.no_scientific_name'.tr(),
                      size: PSize.textSM,
                      fontWeight: FontWeight.w400,
                      fontStyle: FontStyle.italic,
                      fontColor: Constants.brand400,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 5.h),
                    for (final line in [
                      if (plantData.cycle != null)
                        'plant.cycle'.tr(args: [plantData.cycle!]),
                      if (plantData.watering != null)
                        'plant.watering'.tr(args: [plantData.watering!]),
                      if (plantData.sunlight?.isNotEmpty ?? false)
                        'plant.sunlight'
                            .tr(args: [plantData.sunlight!.join(', ')]),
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
      ),
    );
  }
}
