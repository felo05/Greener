import 'package:equatable/equatable.dart';

import '../../../core/pagination/page_info.dart';
import '../../home/model/plant_model.dart';
import 'disease_model.dart';
import 'faq_model.dart';
import 'search_topic.dart';

/// Search results of one [SearchTopic], typed by topic.
///
/// Sealed, so a `switch` over the results is checked by the compiler: adding
/// a topic shows every place that has to handle it.
sealed class SearchResults<T> extends Equatable {
  const SearchResults(this.items);

  final List<T> items;

  SearchTopic get topic;

  /// A copy holding [items] instead.
  SearchResults<T> withItems(List<T> items);

  /// These results followed by [more], which must be of the same topic.
  SearchResults<T> followedBy(SearchResults<Object?> more) {
    if (more is! SearchResults<T>) {
      throw ArgumentError.value(more, 'more', 'is not a $topic result');
    }
    return withItems([...items, ...more.items]);
  }

  @override
  List<Object?> get props => [items];
}

final class PlantResults extends SearchResults<PlantData> {
  const PlantResults(super.items);

  @override
  SearchTopic get topic => SearchTopic.plants;

  @override
  PlantResults withItems(List<PlantData> items) => PlantResults(items);
}

final class DiseaseResults extends SearchResults<DiseaseData> {
  const DiseaseResults(super.items);

  @override
  SearchTopic get topic => SearchTopic.diseases;

  @override
  DiseaseResults withItems(List<DiseaseData> items) => DiseaseResults(items);
}

final class FaqResults extends SearchResults<FaqData> {
  const FaqResults(super.items);

  @override
  SearchTopic get topic => SearchTopic.faq;

  @override
  FaqResults withItems(List<FaqData> items) => FaqResults(items);
}

/// One page of results and whether more pages exist.
final class SearchPage extends Equatable {
  const SearchPage(this.results, {required this.isLastPage});

  /// Reads the end of the list from the response's paging data.
  factory SearchPage.from(SearchResults<Object?> results, Paginated paging) =>
      SearchPage(
        results,
        isLastPage: paging.pageInfo
                ?.isLastPage(rawItemCount: paging.rawItemCount) ??
            paging.rawItemCount == 0,
      );

  final SearchResults<Object?> results;
  final bool isLastPage;

  @override
  List<Object?> get props => [results, isLastPage];
}
