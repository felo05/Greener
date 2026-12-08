import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/constants.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/localization/app_locales.dart';
import '../../../core/services/ai_service/i_ai_service.dart';
import '../../../core/utils/p_device_type.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/p_button.dart';
import '../../../core/widgets/p_max_width.dart';
import '../../../core/widgets/p_text.dart';
import '../viewmodel/disease_analysis_cubit.dart';

/// The AI tab: send a plant photo to Gemini to diagnose a disease or to
/// identify the plant.
class AiScreen extends StatefulWidget {
  const AiScreen({super.key, this.aiService});

  /// Defaults to the registered one; tests pass a fake.
  final IAiService? aiService;

  @override
  State<AiScreen> createState() => AiScreenState();
}

class AiScreenState extends State<AiScreen> {
  late final DiseaseAnalysisCubit _cubit =
      DiseaseAnalysisCubit(widget.aiService ?? sl<IAiService>());

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  /// Asks for a camera or gallery photo, then sends it for [task]. Also used
  /// by the "Diagnose a plant" app shortcut.
  Future<void> startPhotoTask(PlantPhotoTask task) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            _sourceTile(sheetContext, Icons.camera, 'ai.take_photo',
                ImageSource.camera),
            _sourceTile(sheetContext, Icons.photo_library, 'ai.choose_gallery',
                ImageSource.gallery),
          ],
        ),
      ),
    );
    if (source == null) return;
    final photo = await ImagePicker().pickImage(source: source);
    if (photo == null || !mounted) return;
    await _cubit.analyze(photo.path,
        task: task, languageCode: context.locale.languageCode);
  }

  Widget _sourceTile(BuildContext sheetContext, IconData icon, String title,
      ImageSource source) {
    return ListTile(
      leading: Icon(icon, color: Constants.gray700),
      title: PText(
        title: title.tr(),
        size: PSize.textMD,
        fontWeight: FontWeight.w500,
        fontColor: Constants.gray800,
      ),
      onTap: () => Navigator.pop(sheetContext, source),
    );
  }

  /// Shows a blocking spinner while the photo is analyzed, then the result.
  void _onAnalysis(BuildContext context, DiseaseAnalysisState state) {
    switch (state) {
      case DiseaseAnalysisInProgress():
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (context) => const LoadingIndicator(),
        );
      case DiseaseAnalysisDone(:final imagePath, :final report, :final task):
        Navigator.pop(context); // the spinner
        _showResultDialog(imagePath, report, task);
      case DiseaseAnalysisFailed(:final imagePath, :final message, :final task):
        Navigator.pop(context);
        _showResultDialog(imagePath, trMessage(message), task);
      case DiseaseAnalysisIdle():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<DiseaseAnalysisCubit, DiseaseAnalysisState>(
        listener: _onAnalysis,
        child: Scaffold(
          backgroundColor: Constants.whiteBackground,
          appBar: CustomAppBar(title: 'ai.title'.tr()),
          body: PMaxWidthBox(
            maxWidth: PMaxWidth.content,
            child: ListView(
              padding: EdgeInsets.all(16.r),
              children: [
                PText(
                  title: 'ai.subtitle'.tr(),
                  size: PSize.textMD,
                  fontWeight: FontWeight.w400,
                  fontColor: Constants.gray500,
                ),
                SizedBox(height: 16.h),
                _AiFeatureCard(
                  icon: Icons.healing,
                  title: 'ai.diagnose_title'.tr(),
                  description: 'ai.diagnose_desc'.tr(),
                  onTap: () => startPhotoTask(PlantPhotoTask.diagnose),
                ),
                SizedBox(height: 12.h),
                _AiFeatureCard(
                  icon: Icons.local_florist,
                  title: 'ai.identify_title'.tr(),
                  description: 'ai.identify_desc'.tr(),
                  onTap: () => startPhotoTask(PlantPhotoTask.identify),
                ),
                SizedBox(height: 24.h),
                Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 16.r, color: Constants.gray500),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: PText(
                        title: 'ai.photo_note'.tr(),
                        size: PSize.textSM,
                        fontWeight: FontWeight.w400,
                        fontColor: Constants.gray500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showResultDialog(String imagePath, String result, PlantPhotoTask task) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 28.h),
          title: PText(
            title: switch (task) {
              PlantPhotoTask.diagnose => 'ai.diagnose_result',
              PlantPhotoTask.identify => 'ai.identify_result',
            }
                .tr(),
            size: PSize.textXL,
            fontWeight: FontWeight.w700,
            fontColor: Constants.brand600,
          ),
          content: SizedBox(
            width: 600.w,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 200.h,
                    child: Image.file(
                      File(imagePath),
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  MarkdownBody(data: result, selectable: true),
                ],
              ),
            ),
          ),
          actions: [
            PButton(
              title: 'common.ok'.tr(),
              style: PStyle.link,
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ],
        );
      },
    );
  }
}

/// One AI feature: icon, title and a line on what it does.
class _AiFeatureCard extends StatelessWidget {
  const _AiFeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16.r);
    return Material(
      color: Constants.white,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: Constants.gray200),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: const BoxDecoration(
                  color: Constants.brand50,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 28.r, color: Constants.brand600),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PText(
                      title: title,
                      size: PSize.textLG,
                      fontWeight: FontWeight.w600,
                      fontColor: Constants.gray800,
                    ),
                    SizedBox(height: 4.h),
                    PText(
                      title: description,
                      size: PSize.textSM,
                      fontWeight: FontWeight.w400,
                      fontColor: Constants.gray500,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Constants.gray500),
            ],
          ),
        ),
      ),
    );
  }
}
