import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/ai_service/i_ai_service.dart';

part 'disease_analysis_state.dart';

/// Sends a photo of a sick plant to the AI and holds the diagnosis.
class DiseaseAnalysisCubit extends Cubit<DiseaseAnalysisState> {
  DiseaseAnalysisCubit(this._aiService) : super(const DiseaseAnalysisIdle());

  final IAiService _aiService;

  /// Analyzes the image at [imagePath]. Ignored while one is in progress.
  Future<void> analyze(String imagePath) async {
    if (state is DiseaseAnalysisInProgress) return;
    emit(const DiseaseAnalysisInProgress());

    final DiseaseAnalysisState next;
    try {
      final image = await File(imagePath).readAsBytes();
      final result = await _aiService.analyzePlantDisease(image);
      next = result.fold(
        (failure) => DiseaseAnalysisFailed(imagePath, failure.message),
        (report) => DiseaseAnalysisDone(imagePath, report),
      );
    } on FileSystemException {
      if (!isClosed) {
        emit(DiseaseAnalysisFailed(imagePath, 'Could not read the photo'));
      }
      return;
    }
    if (!isClosed) emit(next);
  }
}
