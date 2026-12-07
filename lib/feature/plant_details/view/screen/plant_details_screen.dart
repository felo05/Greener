import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/p_max_width.dart';
import 'package:greener/core/widgets/custom_app_bar.dart';
import 'package:greener/core/widgets/p_button.dart';
import 'package:greener/core/widgets/p_expandable_text.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:greener/core/widgets/toasters_util.dart';
import 'package:greener/core/widgets/favorite_icon.dart';
import 'package:greener/core/widgets/horizontal_products_header.dart';
import 'package:greener/core/widgets/loading_indicator.dart';
import 'package:greener/core/widgets/plant_card.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/my_garden/viewmodel/my_garden_cubit.dart';
import 'package:greener/feature/plant_details/repository/i_plant_details_repository.dart';
import 'package:greener/feature/plant_details/viewmodel/plant_details/plant_details_cubit.dart';
import 'package:greener/feature/plant_details/model/plant_details_model.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/custom_network_image.dart';
import '../../../../core/widgets/my_garden_icon.dart';
import '../../../vertical_plant_card_list/view/screen/vertical_plant_card_list_screen.dart';
import '../../viewmodel/similar_plants/similar_plants_cubit.dart';

class PlantDetailsScreen extends StatelessWidget {
  const PlantDetailsScreen({super.key, required this.plantData});

  final PlantData plantData;

  /// Common name, else first alternative name, else a generic title.
  /// (`otherName?[0]` used to throw on an empty list.)
  String get _title =>
      plantData.commonName ??
      plantData.otherName?.firstOrNull ??
      'Plant Details';

  /// API booleans are often null (e.g. premium-only fields); treat as "No".
  static String _yesNo(bool? value) => value == true ? "Yes" : "No";

  /// Similar-plant filter value: 1/0 when known, null (= no filter) otherwise.
  static int? _filterFlag(bool? value) =>
      value == null ? null : (value ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final plantId = plantData.id;
    return BlocProvider(
      create: (context) {
        final cubit = PlantDetailsCubit(sl<IPlantDetailsRepository>());
        if (plantId != null) cubit.getPlantDetails(plantId);
        return cubit;
      },
      child: Scaffold(
        backgroundColor: Constants.whiteBackground,
        appBar: CustomAppBar(
          isBackButton: true,
          title: _title,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.r),
          // Readable line length on tablets; the scroll area stays full width.
          child: PMaxWidthBox(
            maxWidth: PMaxWidth.content,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderImage(),
                SizedBox(height: 16.h),
                PText(
                  title: _title,
                  size: PSize.displayXS,
                  fontColor: Constants.brand600,
                  fontWeight: FontWeight.w700,
                ),
                _buildPlantDetailsSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderImage() {
    // 200 on phones, growing with the width up to 360 on tablets.
    return LayoutBuilder(
      builder: (context, constraints) => ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: SizedBox(
          height: (constraints.maxWidth * 0.5).clamp(200.0, 360.0),
          width: double.infinity,
          child: Stack(
            children: [
              CustomNetworkImage(
                image:
                    plantData.defaultImage ?? 'https://via.placeholder.com/150',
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
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlantDetailsSection(BuildContext context) {
    return BlocConsumer<PlantDetailsCubit, PlantDetailsState>(
      listener: (context, state) {
        if (state is PlantDetailsErrorState) {
          ToastersUtil.showFailed(msg: state.message);
        }
      },
      builder: (context, state) {
        if (state is PlantDetailsLoadingState) {
          return Column(
            children: [
              SizedBox(height: 100.h),
              const Center(child: LoadingIndicator()),
            ],
          );
        }
        if (state is PlantDetailsErrorState) {
          return _buildErrorText(state.message);
        }
        if (state is PlantDetailsSuccessState) {
          return _buildPlantDetailsContent(context, state.plantDetailsModel);
        }
        return SizedBox(height: 100.h);
      },
    );
  }

  Widget _buildErrorText(String message) {
    return Padding(
      padding: EdgeInsets.only(top: 75.h),
      child: Center(
        child: PText(
          title: message,
          size: PSize.textMD,
          fontWeight: FontWeight.w400,
          fontColor: Constants.brand600,
          alignText: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildPlantDetailsContent(
      BuildContext context, PlantDetailsModel plantDetails) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (plantDetails.scientificName?.isNotEmpty ?? false)
          PText(
            title: plantDetails.scientificName!.join('\n'),
            size: PSize.textMD,
            fontWeight: FontWeight.w400,
            fontStyle: FontStyle.italic,
            fontColor: Constants.brand400,
          ),
        SizedBox(height: 8.h),
        if (plantDetails.description != null)
          PExpandableText(
            text: plantDetails.description!,
            maxLines: 5,
            linkColor: Constants.brand600,
            textStyle: getPTextStyle(PSize.textMD,
                color: Constants.blueGrey, fontWeight: FontWeight.w400),
          ),
        SizedBox(height: 16.h),
        _buildExpandableSection(
            "General Information", _buildGeneralInfo(plantDetails)),
        _buildExpandableSection("Watering and Sunlight",
            _buildWateringAndSunlightInfo(plantDetails)),
        _buildExpandableSection("Care Guides", _buildCareGuides(plantDetails)),
        if (plantDetails.plantAnatomy != null &&
            plantDetails.plantAnatomy!.isNotEmpty)
          _buildExpandableSection(
              "Plant Anatomy", _buildPlantAnatomySection(plantDetails)),
        _buildExpandableSection(
            "Additional Details", _buildAdditionalDetails(plantDetails)),
        _buildExpandableSection(
            "Other Characteristics", _buildOtherCharacteristics(plantDetails)),
        SizedBox(height: 8.h),
        // Uses the app-wide MyGardenCubit so the garden tab stays in sync.
        ChangeMyGarden(plantData: plantData),
        _buildRelatedPlantsSection(context, plantDetails),
      ],
    );
  }

  Widget _buildRelatedPlantsSection(
      BuildContext context, PlantDetailsModel plantDetails) {
    final plantQueryParameters = QueryParametersModel(
      indoor: _filterFlag(plantDetails.indoor),
      edible: _filterFlag(plantDetails.edibleFruit),
      poisonous: _filterFlag(plantDetails.poisonousToHumans),
      watering: plantDetails.watering,
      cycle: plantDetails.cycle,
    );

    return BlocProvider(
      create: (context) => SimilarPlantsCubit(sl<IPlantDetailsRepository>())
        ..getRelatedPlants(plantQueryParameters),
      child: BlocConsumer<SimilarPlantsCubit, SimilarPlantsState>(
        listener: (context, state) {
          if (state is SimilarPlantsErrorState) {
            ToastersUtil.showFailed(msg: state.message);
          }
        },
        builder: (context, state) {
          if (state is SimilarPlantsLoadingState) {
            return const LoadingIndicator();
          }
          if (state is SimilarPlantsErrorState) {
            return _buildErrorText(state.message);
          }
          if (state is SimilarPlantsSuccessState) {
            return Column(
              children: [
                HorizontalProductsHeader(
                  text: "Similar Plants",
                  onPressedOnSeeMore: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                            builder: (context) => VerticalPlantCardListScreen(
                                  title: "Similar Plants",
                                  plants: state.similarPlants,
                                  plantsQueryParameters: plantQueryParameters,
                                )));
                  },
                ),
                SizedBox(
                  height: 260.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    itemCount: state.similarPlants.data?.length ?? 0,
                    itemBuilder: (context, index) {
                      return SizedBox(
                        width: 225.w,
                        child: PlantCard(
                            plantData: state.similarPlants.data![index]),
                      );
                    },
                  ),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildExpandableSection(String title, Widget content) {
    return ExpansionTile(
      title: PText(
        title: title,
        size: PSize.textLG,
        fontColor: Constants.brand600,
        fontWeight: FontWeight.w700,
      ),
      iconColor: Constants.brand600,
      collapsedIconColor: Constants.brand600,
      children: [
        ConstrainedBox(
            constraints:
                BoxConstraints(minWidth: double.infinity, minHeight: 50.h),
            child: content)
      ],
    );
  }

  Widget _buildGeneralInfo(PlantDetailsModel plantDetails) {
    return _buildInfoColumn([
      _buildInfoRow("Family", plantDetails.family),
      _buildInfoRow("Origin", plantDetails.origin?.join('\n')),
      _buildInfoRow("Type", plantDetails.type),
      _buildInfoRow("Cycle", plantDetails.cycle),
      _buildInfoRow("Tropical", plantDetails.tropical == true ? "Yes" : "No"),
      _buildInfoRow("Maintenance", plantDetails.maintenance),
      (plantDetails.dimensions != null && plantDetails.dimensions!.type != null)
          ? _buildInfoRow(
              plantDetails.dimensions!.type!,
              "Up to ${plantDetails.dimensions!.maxValue} ${plantDetails.dimensions!.unit ?? ''}"
                  .trim())
          : const SizedBox.shrink(),
    ]);
  }

  Widget _buildWateringAndSunlightInfo(PlantDetailsModel plantDetails) {
    return _buildInfoColumn([
      _buildInfoRow("Watering", plantDetails.watering),
      _buildInfoRow("Watering Period", plantDetails.wateringPeriod),
      if (plantDetails.wateringGeneralBenchmark?.value != null)
        _buildInfoRow("Watering General Benchmark",
            "${plantDetails.wateringGeneralBenchmark?.value} ${plantDetails.wateringGeneralBenchmark?.unit}"),
      if (plantDetails.depthWaterRequirement != null)
        _buildInfoRow("Depth Water Requirement",
            "${plantDetails.depthWaterRequirement?.value} ${plantDetails.depthWaterRequirement?.unit}"),
      if (plantDetails.volumeWaterRequirement?.value != null)
        _buildInfoRow("Volume Water Requirement",
            plantDetails.volumeWaterRequirement?.value),
      _buildInfoRow("Sunlight", plantDetails.sunlight?.join('\n')),
      _buildInfoRow("Soil", plantDetails.soil?.join('\n')),
    ]);
  }

  Widget _buildCareGuides(PlantDetailsModel plantDetails) {
    if (plantDetails.careGuides?.data == null) {
      return _buildInfoRow("Care Guides", "No care guides available");
    }
    return _buildInfoColumn([
      _buildInfoRow("Care Level", plantDetails.careLevel),
      _buildInfoRow(
          "Pest Susceptibility", plantDetails.pestSusceptibility?.join('\n')),
      _buildInfoRow("Pruning Month", plantDetails.pruningMonth?.join('\n')),
      if (plantDetails.pruningCount?.amount != null)
        _buildInfoRow("Pruning Count",
            "${plantDetails.pruningCount?.amount} ${plantDetails.pruningCount?.interval}"),
      ...?plantDetails.careGuides!.data!.section?.map((section) =>
          _buildInfoRow(section.type ?? "", section.description ?? "")),
    ]);
  }

  Widget _buildAdditionalDetails(PlantDetailsModel plantDetails) {
    return _buildInfoColumn([
      _buildInfoRow("Growth Rate", plantDetails.growthRate),
      _buildInfoRow("Attracts", "${plantDetails.attracts?.join('\n')}"),
      _buildInfoRow("Propagation", plantDetails.propagation?.join('\n')),
      _buildInfoRow("Fruit", plantDetails.fruits == true ? "Yes" : "No"),
      if (plantDetails.fruits == true)
        _buildInfoRow(
            "Edible Fruit", plantDetails.edibleFruit == true ? "Yes" : "No"),
      _buildInfoRow("Fruit Color", plantDetails.fruitColor?.join('\n')),
      _buildInfoRow("Harvest Season", plantDetails.harvestSeason),
      _buildInfoRow("Cones", plantDetails.cones == true ? "Yes" : "No"),
      _buildInfoRow("Leaf", plantDetails.leaf == true ? "Yes" : "No"),
      if (plantDetails.leaf == true)
        _buildInfoRow(
            "Edible Leaf", plantDetails.edibleLeaf == true ? "Yes" : "No"),
      _buildInfoRow("Leaf Color", plantDetails.leafColor?.join('\n')),
      _buildInfoRow("Flowers", plantDetails.flowers == true ? "Yes" : "No"),
      _buildInfoRow("Flowering Season", plantDetails.floweringSeason),
      _buildInfoRow("Flower Color", plantDetails.flowerColor),
    ]);
  }

  Widget _buildOtherCharacteristics(PlantDetailsModel plantDetails) {
    return _buildInfoColumn([
      _buildInfoRow("Thorny", plantDetails.thorny == true ? "Yes" : "No"),
      _buildInfoRow("Indoor", plantDetails.indoor == true ? "Yes" : "No"),
      _buildInfoRow("Seed", _yesNo(plantDetails.seeds)),
      _buildInfoRow("Medicinal", plantDetails.medicinal == true ? "Yes" : "No"),
      _buildInfoRow(
          "Poisonous To Humans", _yesNo(plantDetails.poisonousToHumans)),
      _buildInfoRow("Poisonous To Pets", _yesNo(plantDetails.poisonousToPets)),
      _buildInfoRow("Cuisine", plantDetails.cuisine == true ? "Yes" : "No"),
      _buildInfoRow("Invasive", plantDetails.invasive == true ? "Yes" : "No"),
      _buildInfoRow("Drought Tolerant",
          plantDetails.droughtTolerant == true ? "Yes" : "No"),
      _buildInfoRow(
          "Salt Tolerant", plantDetails.saltTolerant == true ? "Yes" : "No"),
    ]);
  }

  Widget _buildPlantAnatomySection(PlantDetailsModel plantDetails) {
    return _buildInfoColumn(plantDetails.plantAnatomy!
        .map((anatomyPart) => _buildInfoRow(
            anatomyPart.part ?? "", anatomyPart.color?.join('\n')))
        .toList());
  }

  Widget _buildInfoColumn(List<Widget> children) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }

  Widget _buildInfoRow(String title, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PText(
            title: "$title: ",
            size: PSize.textLG,
            fontColor: Constants.brand600,
            fontWeight: FontWeight.w700,
          ),
          SizedBox(height: 5.h),
          PText(
            title: value,
            size: PSize.textMD,
            fontColor: Constants.blueGrey,
            fontWeight: FontWeight.w500,
            alignText: TextAlign.justify,
          ),
          SizedBox(height: 5.h),
        ],
      ),
    );
  }
}

class ChangeMyGarden extends StatelessWidget {
  const ChangeMyGarden({super.key, required this.plantData});

  final PlantData plantData;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MyGardenCubit, MyGardenState>(
      listener: (context, state) {
        if (state is MyGardenErrorState) {
          ToastersUtil.showFailed(msg: state.message);
        }
      },
      builder: (context, state) {
        final myGardenCubit = context.read<MyGardenCubit>();
        final isInGarden = myGardenCubit.isInMyGarden(plantData.id ?? 0);

        return PButton(
          title: "${isInGarden ? "Remove from" : "Add to"} my Garden",
          style: isInGarden ? PStyle.tertiary : PStyle.primary,
          leftIcon: isInGarden ? Icons.eco_outlined : Icons.eco,
          textColor: isInGarden ? Constants.brand600 : null,
          isFitWidth: true,
          height: 48.h,
          buttonSizeStyle: PButtonSizeStyle.button2XL,
          isDisabled: plantData.id == null,
          disableSingleTap: true,
          onPressed: () {
            isInGarden
                ? myGardenCubit.removeFromMyGarden(plantData)
                : myGardenCubit.addToMyGarden(plantData);
          },
        );
      },
    );
  }
}
