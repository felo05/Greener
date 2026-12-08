part of 'disease_analysis_cubit.dart';

@immutable
sealed class DiseaseAnalysisState extends Equatable {
  const DiseaseAnalysisState();

  @override
  List<Object?> get props => const [];
}

final class DiseaseAnalysisIdle extends DiseaseAnalysisState {
  const DiseaseAnalysisIdle();
}

final class DiseaseAnalysisInProgress extends DiseaseAnalysisState {
  const DiseaseAnalysisInProgress();
}

/// [report] is Markdown: a diagnosis, or the plant's name and care guide,
/// depending on [task].
final class DiseaseAnalysisDone extends DiseaseAnalysisState {
  const DiseaseAnalysisDone(this.imagePath, this.report,
      [this.task = PlantPhotoTask.diagnose]);

  final String imagePath;
  final String report;
  final PlantPhotoTask task;

  @override
  List<Object?> get props => [imagePath, report, task];
}

final class DiseaseAnalysisFailed extends DiseaseAnalysisState {
  const DiseaseAnalysisFailed(this.imagePath, this.message,
      [this.task = PlantPhotoTask.diagnose]);

  final String imagePath;
  final String message;
  final PlantPhotoTask task;

  @override
  List<Object?> get props => [imagePath, message, task];
}
