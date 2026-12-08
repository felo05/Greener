import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/widgets/custom_network_image.dart';
import 'package:greener/feature/search/model/disease_model.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/widgets/p_button.dart';
import '../../../../core/widgets/p_text.dart';

class DiseaseCard extends StatelessWidget {
  const DiseaseCard({super.key, required this.diseaseData});

  final DiseaseData diseaseData;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showDialog<void>(
            context: context,
            builder: (context) {
              return AlertDialog(
                insetPadding: EdgeInsets.all(20.r),
                scrollable: true,
                title: PText(
                  title: diseaseData.commonName ?? 'disease.default_title'.tr(),
                  size: PSize.textXL,
                  fontWeight: FontWeight.w700,
                  fontColor: Constants.gray900,
                ),
                content: SizedBox(
                  width: 300.w.clamp(
                      200.0,
                      MediaQuery.of(context).size.width *
                          0.9), // Responsive width
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildImageSection(diseaseData),
                        _buildBasicInfoSection(diseaseData),
                        _buildDescriptionsSection(diseaseData),
                        _buildSolutionsSection(diseaseData),
                      ],
                    ),
                  ),
                ),
                actions: [
                  PButton(
                    title: 'common.close'.tr(),
                    style: PStyle.link,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              );
            });
      },
      child: Card(
        color: Colors.white,
        elevation: 4,
        margin: const EdgeInsets.all(8.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: SizedBox(
                height: 170,
                width: double.infinity,
                child: Stack(
                  children: [
                    CustomNetworkImage(
                      image: diseaseData.image ??
                          'https://via.placeholder.com/150',
                      fit: BoxFit.cover,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: PText(
                title: diseaseData.commonName ?? '',
                size: PSize.textMD,
                fontWeight: FontWeight.w700,
                fontColor: Constants.gray900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection(DiseaseData diseaseData) {
    if (diseaseData.image == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: CustomNetworkImage(
        image: diseaseData.image!,
        fit: BoxFit.cover,
        height: 150.h,
        width: double.infinity,
      ),
    );
  }

// Basic Info Section
  Widget _buildBasicInfoSection(DiseaseData diseaseData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (diseaseData.commonName != null) ...[
          PText(
            title: 'disease.common_name'.tr(),
            size: PSize.textLG,
            fontWeight: FontWeight.w700,
            fontColor: Constants.gray900,
          ),
          PText(
            title: diseaseData.commonName!,
            size: PSize.textLG,
            fontWeight: FontWeight.w400,
            fontColor: Constants.gray900,
          )
        ],
        if (diseaseData.scientificName != null) ...[
          PText(
            title: 'disease.scientific_name'.tr(),
            size: PSize.textLG,
            fontWeight: FontWeight.w700,
            fontColor: Constants.gray900,
          ),
          PText(
            title: diseaseData.scientificName!,
            size: PSize.textLG,
            fontWeight: FontWeight.w400,
            fontColor: Constants.gray900,
          )
        ],
        if (diseaseData.otherName != null &&
            diseaseData.otherName!.isNotEmpty) ...[
          PText(
            title: 'disease.other_names'.tr(),
            size: PSize.textLG,
            fontWeight: FontWeight.w700,
            fontColor: Constants.gray900,
          ),
          PText(
            title: diseaseData.otherName!.join(".\n"),
            size: PSize.textLG,
            fontWeight: FontWeight.w400,
            fontColor: Constants.gray900,
          )
        ],
        if (diseaseData.family != null) ...[
          PText(
            title: 'disease.family'.tr(),
            size: PSize.textLG,
            fontWeight: FontWeight.w700,
            fontColor: Constants.gray900,
          ),
          PText(
            title: diseaseData.family!,
            size: PSize.textLG,
            fontWeight: FontWeight.w400,
            fontColor: Constants.gray900,
          ),
        ],
        if (diseaseData.hosts != null && diseaseData.hosts!.isNotEmpty) ...[
          PText(
            title: 'disease.hosts'.tr(),
            size: PSize.textLG,
            fontWeight: FontWeight.w700,
            fontColor: Constants.gray900,
          ),
          PText(
            title: diseaseData.hosts!.join(", "),
            size: PSize.textLG,
            fontWeight: FontWeight.w400,
            fontColor: Constants.gray900,
          )
        ],
        if (diseaseData.commonName != null ||
            diseaseData.scientificName != null ||
            diseaseData.otherName?.isNotEmpty == true ||
            diseaseData.family != null ||
            diseaseData.hosts?.isNotEmpty == true)
          SizedBox(height: 10.h), // Spacer after basic info
      ],
    );
  }

// Descriptions Section
  Widget _buildDescriptionsSection(DiseaseData diseaseData) {
    if (diseaseData.descriptions == null || diseaseData.descriptions!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PText(
          title: 'disease.descriptions'.tr(),
          size: PSize.textLG,
          fontWeight: FontWeight.w700,
          fontColor: Constants.gray900,
        ),
        SizedBox(height: 5.h),
        ...diseaseData.descriptions!.map((desc) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText(
                  title: desc.title ?? '',
                  size: PSize.textLG,
                  fontWeight: FontWeight.w600,
                  fontColor: Constants.gray900,
                  alignText: TextAlign.justify,
                ),
                PText(
                  title: desc.description ?? '',
                  size: PSize.textMD,
                  fontWeight: FontWeight.w400,
                  fontColor: Constants.gray900,
                  alignText: TextAlign.justify,
                ),
                SizedBox(height: 8.h),
              ],
            )),
      ],
    );
  }

  Widget _buildSolutionsSection(DiseaseData diseaseData) {
    if (diseaseData.solutions == null || diseaseData.solutions!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PText(
          title: 'disease.solutions'.tr(),
          size: PSize.textLG,
          fontWeight: FontWeight.w700,
          fontColor: Constants.gray900,
        ),
        SizedBox(height: 5.h),
        ...diseaseData.solutions!.map((solution) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText(
                  title: solution.title ?? '',
                  size: PSize.textLG,
                  fontWeight: FontWeight.w600,
                  fontColor: Constants.gray900,
                ),
                PText(
                  title: solution.description ?? '',
                  size: PSize.textMD,
                  fontWeight: FontWeight.w400,
                  fontColor: Constants.gray900,
                ),
                SizedBox(height: 8.h),
              ],
            )),
      ],
    );
  }
}
