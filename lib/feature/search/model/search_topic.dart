import '../../../core/constants/kapi.dart';

/// What the search looks through. Each topic has its own Perenual endpoint
/// and its own result type (see `SearchResults`).
enum SearchTopic {
  plants(label: 'Plant', path: KApi.speciesList),
  diseases(label: 'Disease', path: KApi.disease),
  faq(label: 'FAQ', path: KApi.faq);

  const SearchTopic({required this.label, required this.path});

  final String label;

  /// Perenual endpoint, relative to [KApi.perenualBaseUrl].
  final String path;
}
