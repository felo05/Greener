/// Pagination metadata returned by the Perenual list endpoints
/// (`current_page`, `last_page`, `per_page`, `total`).
class PageInfo {
  const PageInfo({this.currentPage, this.lastPage, this.perPage, this.total});

  factory PageInfo.fromJson(Map<String, dynamic> json) {
    int? asInt(Object? v) => v is num ? v.toInt() : int.tryParse('$v');
    return PageInfo(
      currentPage: asInt(json['current_page']),
      lastPage: asInt(json['last_page']),
      perPage: asInt(json['per_page']),
      total: asInt(json['total']),
    );
  }

  final int? currentPage;
  final int? lastPage;
  final int? perPage;
  final int? total;

  /// Whether no further page exists.
  ///
  /// Prefers the server's `last_page`. Item counts are only a fallback because
  /// models may filter out invalid items, so a page can hold fewer items than
  /// `per_page` without being the last one.
  bool isLastPage({required int rawItemCount}) {
    if (currentPage != null && lastPage != null) {
      return currentPage! >= lastPage!;
    }
    if (rawItemCount == 0) return true;
    if (perPage != null) return rawItemCount < perPage!;
    return false;
  }
}

/// Implemented by list response models so cubits can paginate generically.
abstract interface class Paginated {
  PageInfo? get pageInfo;

  /// Number of items the server sent, before any client-side filtering.
  int get rawItemCount;
}
