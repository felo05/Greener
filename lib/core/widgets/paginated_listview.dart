import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

class PaginatedListView extends StatefulWidget {
  final List<dynamic> items;
  final Future<void> Function(int page) fetchNextPage;
  final Widget Function(int index) buildWidget;
  final Widget? emptyWidget;
  final int? maxLength;
  final Widget Function(int index)? skeletonBuilder;
  final bool isLoading;
  final bool isScrollEnabled;
  final Widget? headerWidget;
  final Future<void> Function()? onRefresh;
  final bool usePullToRefresh;
  final bool hasMorePages;

  const PaginatedListView(
      {super.key,
      required this.items,
      this.emptyWidget,
      this.maxLength,
      required this.fetchNextPage,
      required this.buildWidget,
      this.skeletonBuilder,
      this.isScrollEnabled = true,
      this.headerWidget,
      this.onRefresh,
      this.usePullToRefresh = true,
      this.isLoading = false,
      this.hasMorePages = true});

  @override
  PaginatedListViewState createState() => PaginatedListViewState();

  // Method to access the state and reset page
  void resetPage(BuildContext context) {
    final state = context.findAncestorStateOfType<PaginatedListViewState>();
    if (state != null) {
      state.resetPage();
    }
  }
}

class PaginatedListViewState extends State<PaginatedListView> {
  late int lastLength;

  final ScrollController _scrollController = ScrollController();

  bool _isFetchingNextPage = false;
  bool _hasReachedEnd = false;
  int currentPage = 1;
  //int _consecutiveEmptyPages = 0;
  int _lengthBeforeFetch = 0;

  /// Resets the current page to 1
  void resetPage() {
    setState(() {
      currentPage = 1;
      _isFetchingNextPage = false;
      _hasReachedEnd = false;
      // _consecutiveEmptyPages = 0;
      _lengthBeforeFetch = 0;
    });
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void didUpdateWidget(PaginatedListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.hasMorePages && oldWidget.hasMorePages) {
      _hasReachedEnd = true;
    }
    // Reset pagination when items are cleared (e.g., after provider invalidation)
    if (widget.items.isEmpty && oldWidget.items.isNotEmpty) {
      resetPage();
    }
    // Check if we need more content when items change and we're not loading.
    // When isScrollEnabled is false, this list is nested in another scroll view (e.g. progress report);
    // the inner list never scrolls so maxScrollExtent stays 0 — do not auto-fetch (parent handles scroll).
    if (widget.isScrollEnabled &&
        widget.items.length != oldWidget.items.length &&
        !widget.isLoading &&
        widget.items.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkIfNeedsMoreContent();
      });
    }
  }

  void _checkIfNeedsMoreContent() {
    if (!mounted) return;
    if (!widget.hasMorePages) return;
    // Nested list: parent ScrollView owns when to load more; inner maxScrollExtent is not meaningful.
    if (!widget.isScrollEnabled) return;
    if (widget.isLoading || _isFetchingNextPage || _hasReachedEnd) return;

    // Check if the scroll controller is attached and the content doesn't fill the screen
    if (_scrollController.hasClients) {
      final position = _scrollController.position;
      // If maxScrollExtent is 0 or very small, it means content doesn't fill the screen
      if (position.maxScrollExtent <= 0) {
        _checkAndFetchNextPage();
      }
    }
  }

  void _checkAndFetchNextPage() {
    if (!widget.hasMorePages) return;
    if (widget.isLoading || _isFetchingNextPage || _hasReachedEnd) return;
    _fetchNextPage();
  }

  Future<void> _fetchNextPage() async {
    if (_isFetchingNextPage) return; // Double check to prevent concurrent calls

    // Store the length before fetching
    _lengthBeforeFetch = widget.items.length;

    setState(() {
      _isFetchingNextPage = true;
    });

    await widget.fetchNextPage(++currentPage);

    // Use addPostFrameCallback to check after the parent has updated
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final lengthAfterFetch = widget.items.length;
      final itemsAdded = lengthAfterFetch - _lengthBeforeFetch;

      // Track consecutive empty pages
      if (itemsAdded == 0) {
        //  _consecutiveEmptyPages++;
        // Mark as end after 2 consecutive empty pages
        // if (_consecutiveEmptyPages >= 2) {
        _hasReachedEnd = true;
        // }
      }
      // else {
      //   _consecutiveEmptyPages = 0; // Reset counter if we got items
      // }

      // Update the last page size for future comparisons

      // Check if we need to fetch more content to fill the screen
      _checkIfNeedsMoreContent();
    });

    setState(() {
      _isFetchingNextPage = false;
    });
  }

  Widget _shimmer(Widget child) => Shimmer.fromColors(
        baseColor: Constants.gray200,
        highlightColor: Constants.gray100,
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    // Show skeleton loader if items are empty and we're loading
    if (widget.items.isEmpty &&
        widget.isLoading &&
        widget.skeletonBuilder != null) {
      final ScrollPhysics skeletonPhysics = widget.isScrollEnabled
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics();
      return _shimmer(
        ListView.builder(
          shrinkWrap: !widget.isScrollEnabled,
          physics: skeletonPhysics,
          itemCount: 11, // Show 5 skeleton items
          itemBuilder: (context, index) {
            return widget.skeletonBuilder!(index);
          },
        ),
      );
    }

    final listViewContent = NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (!widget.isScrollEnabled) return false;
        if (scrollInfo is ScrollEndNotification) {
          // Check if we're near the bottom when scrolling ends
          if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 300) {
            _checkAndFetchNextPage();
          }
        }
        return false;
      },
      child: ListView.builder(
        controller: _scrollController,
        // shrinkWrap must be false when this list is inside Expanded (bounded height) so the viewport
        // lays out correctly; true only when nested in another scroll view (isScrollEnabled: false).
        shrinkWrap: !widget.isScrollEnabled,
        physics: widget.isScrollEnabled
            ? const AlwaysScrollableScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        itemCount: widget.items.length +
            (widget.headerWidget != null ? 1 : 0) +
            (_isFetchingNextPage ? 10 : 0),
        itemBuilder: (context, index) {
          if (widget.headerWidget != null && index == 0) {
            return widget.headerWidget!;
          }
          final itemIndex = widget.headerWidget != null ? index - 1 : index;
          if (itemIndex < widget.items.length) {
            return widget.buildWidget(itemIndex);
          } else if (_isFetchingNextPage) {
            // Show skeleton loaders if skeletonBuilder is provided, otherwise show circular progress
            if (widget.skeletonBuilder != null) {
              return _shimmer(
                  widget.skeletonBuilder!(index - widget.items.length));
            } else {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }
          }
          return const SizedBox.shrink();
        },
      ),
    );

    return widget.items.isEmpty
        ? (widget.emptyWidget ??
            Column(children: [
              widget.headerWidget ?? const SizedBox.shrink(),
              widget.headerWidget != null
                  ? const SizedBox(height: 32)
                  : const SizedBox.shrink(),
              widget.emptyWidget ??
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: PText(
                        title: 'no_data_available',
                        size: PSize.large,
                        fontColor: Constants.gray800,
                      ),
                    ),
                  )
            ]))
        : widget.usePullToRefresh && widget.onRefresh != null
            ? RefreshIndicator(
                onRefresh: () async {
                  resetPage();
                  await widget.onRefresh!();
                },
                child: listViewContent,
              )
            : listViewContent;
  }
}
