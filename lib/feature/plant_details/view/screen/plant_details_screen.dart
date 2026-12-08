import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/localization/app_locales.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/p_max_width.dart';
import 'package:greener/core/widgets/custom_app_bar.dart';
import 'package:greener/core/widgets/p_button.dart';
import 'package:greener/core/widgets/p_error_view.dart';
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
  const PlantDetailsScreen({super.key, required this.plantData, this.heroTag});

  final PlantData plantData;

  /// Tag of the card image this screen was opened from, which then flies
  /// into the header. Null: no Hero animation.
  final Object? heroTag;

  /// Common name, else first alternative name, else a generic title.
  /// (`otherName?[0]` used to throw on an empty list.)
  String get _title =>
      plantData.commonName ??
      plantData.otherName?.firstOrNull ??
      'plant.details_title'.tr();

  /// API booleans are often null (e.g. premium-only fields); treat as "No".
  static String _yesNo(bool? value) =>
      value == true ? 'common.yes'.tr() : 'common.no'.tr();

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
        // Builder: the refresh needs the cubit provided just above.
        body: Builder(
          builder: (context) => RefreshIndicator(
            color: Constants.brand600,
            // Reloads the details, and with them the similar plants.
            onRefresh: context.read<PlantDetailsCubit>().refresh,
            child: _buildBody(context),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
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
              _withHero(CustomNetworkImage(
                image:
                    plantData.defaultImage ?? 'https://via.placeholder.com/150',
                fit: BoxFit.cover,
                semanticLabel: 'plant.photo_of'.tr(args: [_title]),
              )),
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

  Widget _withHero(Widget image) {
    final tag = heroTag;
    return tag == null ? image : Hero(tag: tag, child: image);
  }

  Widget _buildPlantDetailsSection(BuildContext context) {
    return BlocBuilder<PlantDetailsCubit, PlantDetailsState>(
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
          return Padding(
            padding: EdgeInsets.only(top: 48.h),
            child: PErrorView(
              message: state.message,
              onRetry: context.read<PlantDetailsCubit>().retry,
            ),
          );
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
            'details.general'.tr(), _buildGeneralInfo(plantDetails)),
        _buildExpandableSection('details.watering_sunlight'.tr(),
            _buildWateringAndSunlightInfo(plantDetails)),
        _buildExpandableSection(
            'details.care_guides'.tr(), _buildCareGuides(plantDetails)),
        if (plantDetails.plantAnatomy != null &&
            plantDetails.plantAnatomy!.isNotEmpty)
          _buildExpandableSection(
              'details.anatomy'.tr(), _buildPlantAnatomySection(plantDetails)),
        _buildExpandableSection(
            'details.additional'.tr(), _buildAdditionalDetails(plantDetails)),
        _buildExpandableSection(
            'details.other'.tr(), _buildOtherCharacteristics(plantDetails)),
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
            return _buildErrorText(trMessage(state.message));
          }
          if (state is SimilarPlantsSuccessState) {
            return Column(
              children: [
                HorizontalProductsHeader(
                  text: 'plant.similar'.tr(),
                  onPressedOnSeeMore: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                            settings:
                                const RouteSettings(name: 'SimilarPlants'),
                            builder: (context) => VerticalPlantCardListScreen(
                                  title: 'plant.similar'.tr(),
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
      _buildInfoRow('details.family'.tr(), plantDetails.family),
      _buildInfoRow('details.origin'.tr(), plantDetails.origin?.join('\n')),
      _buildInfoRow('details.type'.tr(), plantDetails.type),
      _buildInfoRow('details.cycle'.tr(), plantDetails.cycle),
      _buildInfoRow('details.tropical'.tr(),
          plantDetails.tropical == true ? 'common.yes'.tr() : 'common.no'.tr()),
      _buildInfoRow('details.maintenance'.tr(), plantDetails.maintenance),
      (plantDetails.dimensions != null && plantDetails.dimensions!.type != null)
          ? _buildInfoRow(
              plantDetails.dimensions!.type!,
              'details.up_to'.tr(args: [
                '${plantDetails.dimensions!.maxValue}',
                plantDetails.dimensions!.unit ?? ''
              ]).trim())
          : const SizedBox.shrink(),
    ]);
  }

  Widget _buildWateringAndSunlightInfo(PlantDetailsModel plantDetails) {
    return _buildInfoColumn([
      _buildInfoRow('details.watering'.tr(), plantDetails.watering),
      _buildInfoRow(
          'details.watering_period'.tr(), plantDetails.wateringPeriod),
      if (plantDetails.wateringGeneralBenchmark?.value != null)
        _buildInfoRow('details.watering_benchmark'.tr(),
            "${plantDetails.wateringGeneralBenchmark?.value} ${plantDetails.wateringGeneralBenchmark?.unit}"),
      if (plantDetails.depthWaterRequirement != null)
        _buildInfoRow('details.depth_water'.tr(),
            "${plantDetails.depthWaterRequirement?.value} ${plantDetails.depthWaterRequirement?.unit}"),
      if (plantDetails.volumeWaterRequirement?.value != null)
        _buildInfoRow('details.volume_water'.tr(),
            plantDetails.volumeWaterRequirement?.value),
      _buildInfoRow('details.sunlight'.tr(), plantDetails.sunlight?.join('\n')),
      _buildInfoRow('details.soil'.tr(), plantDetails.soil?.join('\n')),
    ]);
  }

  Widget _buildCareGuides(PlantDetailsModel plantDetails) {
    if (plantDetails.careGuides?.data == null) {
      return _buildInfoRow(
          'details.care_guides'.tr(), 'details.no_care_guides'.tr());
    }
    return _buildInfoColumn([
      _buildInfoRow('details.care_level'.tr(), plantDetails.careLevel),
      _buildInfoRow('details.pest_susceptibility'.tr(),
          plantDetails.pestSusceptibility?.join('\n')),
      _buildInfoRow(
          'details.pruning_month'.tr(), plantDetails.pruningMonth?.join('\n')),
      if (plantDetails.pruningCount?.amount != null)
        _buildInfoRow('details.pruning_count'.tr(),
            "${plantDetails.pruningCount?.amount} ${plantDetails.pruningCount?.interval}"),
      ...?plantDetails.careGuides!.data!.section?.map((section) =>
          _buildInfoRow(section.type ?? "", section.description ?? "")),
    ]);
  }

  Widget _buildAdditionalDetails(PlantDetailsModel plantDetails) {
    return _buildInfoColumn([
      _buildInfoRow('details.growth_rate'.tr(), plantDetails.growthRate),
      _buildInfoRow(
          'details.attracts'.tr(), "${plantDetails.attracts?.join('\n')}"),
      _buildInfoRow(
          'details.propagation'.tr(), plantDetails.propagation?.join('\n')),
      _buildInfoRow('details.fruit'.tr(),
          plantDetails.fruits == true ? 'common.yes'.tr() : 'common.no'.tr()),
      if (plantDetails.fruits == true)
        _buildInfoRow(
            'details.edible_fruit'.tr(),
            plantDetails.edibleFruit == true
                ? 'common.yes'.tr()
                : 'common.no'.tr()),
      _buildInfoRow(
          'details.fruit_color'.tr(), plantDetails.fruitColor?.join('\n')),
      _buildInfoRow('details.harvest_season'.tr(), plantDetails.harvestSeason),
      _buildInfoRow('details.cones'.tr(),
          plantDetails.cones == true ? 'common.yes'.tr() : 'common.no'.tr()),
      _buildInfoRow('details.leaf'.tr(),
          plantDetails.leaf == true ? 'common.yes'.tr() : 'common.no'.tr()),
      if (plantDetails.leaf == true)
        _buildInfoRow(
            'details.edible_leaf'.tr(),
            plantDetails.edibleLeaf == true
                ? 'common.yes'.tr()
                : 'common.no'.tr()),
      _buildInfoRow(
          'details.leaf_color'.tr(), plantDetails.leafColor?.join('\n')),
      _buildInfoRow('details.flowers'.tr(),
          plantDetails.flowers == true ? 'common.yes'.tr() : 'common.no'.tr()),
      _buildInfoRow(
          'details.flowering_season'.tr(), plantDetails.floweringSeason),
      _buildInfoRow('details.flower_color'.tr(), plantDetails.flowerColor),
    ]);
  }

  Widget _buildOtherCharacteristics(PlantDetailsModel plantDetails) {
    return _buildInfoColumn([
      _buildInfoRow('details.thorny'.tr(),
          plantDetails.thorny == true ? 'common.yes'.tr() : 'common.no'.tr()),
      _buildInfoRow('details.indoor'.tr(),
          plantDetails.indoor == true ? 'common.yes'.tr() : 'common.no'.tr()),
      _buildInfoRow('details.seed'.tr(), _yesNo(plantDetails.seeds)),
      _buildInfoRow(
          'details.medicinal'.tr(),
          plantDetails.medicinal == true
              ? 'common.yes'.tr()
              : 'common.no'.tr()),
      _buildInfoRow('details.poisonous_humans'.tr(),
          _yesNo(plantDetails.poisonousToHumans)),
      _buildInfoRow(
          'details.poisonous_pets'.tr(), _yesNo(plantDetails.poisonousToPets)),
      _buildInfoRow('details.cuisine'.tr(),
          plantDetails.cuisine == true ? 'common.yes'.tr() : 'common.no'.tr()),
      _buildInfoRow('details.invasive'.tr(),
          plantDetails.invasive == true ? 'common.yes'.tr() : 'common.no'.tr()),
      _buildInfoRow(
          'details.drought_tolerant'.tr(),
          plantDetails.droughtTolerant == true
              ? 'common.yes'.tr()
              : 'common.no'.tr()),
      _buildInfoRow(
          'details.salt_tolerant'.tr(),
          plantDetails.saltTolerant == true
              ? 'common.yes'.tr()
              : 'common.no'.tr()),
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
    final isInGarden =
        context.select((MyGardenCubit c) => c.state.contains(plantData.id));

    return PButton(
      title: isInGarden
          ? 'plant.remove_garden_button'.tr()
          : 'plant.add_garden_button'.tr(),
      style: isInGarden ? PStyle.tertiary : PStyle.primary,
      leftIcon: isInGarden ? Icons.eco_outlined : Icons.eco,
      textColor: isInGarden ? Constants.brand600 : null,
      isFitWidth: true,
      height: 48.h,
      buttonSizeStyle: PButtonSizeStyle.button2XL,
      isDisabled: plantData.id == null,
      disableSingleTap: true,
      onPressed: () => context.read<MyGardenCubit>().toggle(plantData),
    );
  }
}
