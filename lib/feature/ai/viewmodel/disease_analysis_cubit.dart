import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/ai_service/i_ai_service.dart';

part 'disease_analysis_state.dart';

/// Sends a plant photo to the AI, for a disease diagnosis or to identify the
/// plant, and holds the answer.
class DiseaseAnalysisCubit extends Cubit<DiseaseAnalysisState> {
  DiseaseAnalysisCubit(this._aiService) : super(const DiseaseAnalysisIdle());

  final IAiService _aiService;

  /// Analyzes the image at [imagePath] for [task], answering in the language
  /// with [languageCode]. Ignored while one is in progress.
  Future<void> analyze(String imagePath,
      {PlantPhotoTask task = PlantPhotoTask.diagnose,
      String languageCode = 'en'}) async {
    if (state is DiseaseAnalysisInProgress) return;
    emit(const DiseaseAnalysisInProgress());

    final DiseaseAnalysisState next;
    try {
      final image = await File(imagePath).readAsBytes();
      final result = switch (task) {
        PlantPhotoTask.diagnose => await _aiService.analyzePlantDisease(image,
            languageCode: languageCode),
        PlantPhotoTask.identify =>
          await _aiService.identifyPlant(image, languageCode: languageCode),
      };
      next = result.fold(
        (failure) => DiseaseAnalysisFailed(imagePath, failure.message, task),
        (report) => DiseaseAnalysisDone(imagePath, report, task),
      );
    } on FileSystemException {
      if (!isClosed) {
        emit(
            DiseaseAnalysisFailed(imagePath, 'errors.read_photo_failed', task));
      }
      return;
    }
    if (!isClosed) emit(next);
  }
}
