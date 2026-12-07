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

/// [report] is Markdown: disease, cause, prevention and treatment.
final class DiseaseAnalysisDone extends DiseaseAnalysisState {
  const DiseaseAnalysisDone(this.imagePath, this.report);

  final String imagePath;
  final String report;

  @override
  List<Object?> get props => [imagePath, report];
}

final class DiseaseAnalysisFailed extends DiseaseAnalysisState {
  const DiseaseAnalysisFailed(this.imagePath, this.message);

  final String imagePath;
  final String message;

  @override
  List<Object?> get props => [imagePath, message];
}
