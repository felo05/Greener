import '../../../core/constants/kapi.dart';

/// What the search looks through. Each topic has its own Perenual endpoint
/// and its own result type (see `SearchResults`).
enum SearchTopic {
  plants(label: 'search.topic_plants', path: KApi.speciesList),
  diseases(label: 'search.topic_diseases', path: KApi.disease),
  faq(label: 'search.topic_faq', path: KApi.faq);

  const SearchTopic({required this.label, required this.path});

  /// Translation key of the topic's name.
  final String label;

  /// Perenual endpoint, relative to [KApi.perenualBaseUrl].
  final String path;
}
