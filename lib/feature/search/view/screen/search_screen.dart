import 'package:greener/core/localization/app_locales.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:async';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/p_max_width.dart';
import 'package:greener/core/widgets/custom_app_bar.dart';
import 'package:greener/core/widgets/loading_indicator.dart';
import 'package:greener/core/widgets/p_button.dart';
import 'package:greener/core/widgets/p_error_view.dart';
import 'package:greener/core/widgets/p_image.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:greener/core/widgets/p_textfield.dart';
import 'package:greener/core/widgets/plant_card.dart';
import 'package:greener/core/widgets/toasters_util.dart';
import 'package:greener/feature/search/repository/i_search_repository.dart';
import 'package:greener/feature/search/view/widget/disease_card.dart';
import 'package:greener/feature/search/view/widget/faq_card.dart';
import 'package:greener/feature/search/view/widget/search_radio_buttons.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/services/ai_service/i_ai_service.dart';
import '../../../../core/services/storage_service/i_storage_service.dart';
import '../../../../core/pagination/scroll_pagination.dart';
import '../../model/search_results.dart';
import '../../viewmodel/disease_analysis_cubit.dart';
import '../../viewmodel/search_cubit.dart';
import '../../viewmodel/search_history_cubit.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.openDiagnosis = false});

  /// Opens the camera / gallery picker for a disease diagnosis right away
  /// (the "Diagnose a plant" app shortcut).
  final bool openDiagnosis;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SearchCubit(sl<ISearchRepository>())),
        BlocProvider(create: (_) => DiseaseAnalysisCubit(sl<IAiService>())),
        BlocProvider(create: (_) => SearchHistoryCubit(sl<IStorageService>())),
      ],
      child: _SearchScreenContent(openDiagnosis: openDiagnosis),
    );
  }
}

class _SearchScreenContent extends StatefulWidget {
  const _SearchScreenContent({required this.openDiagnosis});

  final bool openDiagnosis;

  @override
  State<_SearchScreenContent> createState() => _SearchScreenContentState();
}

class _SearchScreenContentState extends State<_SearchScreenContent> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late SearchCubit _cubit;
  late SearchHistoryCubit _history;
  Timer? _debounceTimer;

  static const Duration _debounceDelay = Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();
    _cubit = context.read<SearchCubit>();
    _history = context.read<SearchHistoryCubit>();
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchTextChanged);
    if (widget.openDiagnosis) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pickImage(context);
      });
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final state = _cubit.state;
    if (state is SearchSuccessState &&
        state.loadMoreError == null &&
        shouldLoadNextPage(_scrollController)) {
      _cubit.loadMoreResults();
    }
  }

  void _onSearchTextChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDelay, () {
      final query = _searchController.text.trim();
      if (query.isNotEmpty) {
        _cubit.initiateSearch(query);
      } else {
        _history.endTyping();
        _cubit.clearSearch();
      }
    });
  }

  /// Keyboard "search": runs now, and keeps the query as its own history
  /// entry (later typing won't replace it).
  Future<void> _submit(String value) async {
    _debounceTimer?.cancel();
    final query = value.trim();
    if (query.isEmpty) return;
    await _cubit.initiateSearch(query);
    if (mounted && _hasResults(_cubit.state)) _history.endTyping();
  }

  /// Searches a history entry, which moves it to the top.
  void _searchFromHistory(String query) {
    _history.endTyping();
    _searchController.text = query;
    _searchController.selection = TextSelection.collapsed(offset: query.length);
    _debounceTimer?.cancel(); // set by the text change above
    FocusScope.of(context).unfocus();
    unawaited(_cubit.initiateSearch(query));
  }

  Future<void> _onRefresh() async {
    final error = await _cubit.refresh();
    // Without results the error state shows it; with results, a toast.
    if (error != null && mounted && _cubit.state is SearchSuccessState) {
      unawaited(ToastersUtil.showFailed(msg: error));
    }
  }

  static bool _hasResults(SearchState state) =>
      state is SearchSuccessState && state.results.items.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return BlocListener<DiseaseAnalysisCubit, DiseaseAnalysisState>(
      listener: _onDiseaseAnalysis,
      child: _buildScaffold(context),
    );
  }

  /// Shows a blocking spinner while the photo is analyzed, then the result.
  void _onDiseaseAnalysis(BuildContext context, DiseaseAnalysisState state) {
    switch (state) {
      case DiseaseAnalysisInProgress():
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (context) => const LoadingIndicator(),
        );
      case DiseaseAnalysisDone(:final imagePath, :final report):
        Navigator.pop(context); // the spinner
        _showResultDialog(imagePath, report);
      case DiseaseAnalysisFailed(:final imagePath, :final message):
        Navigator.pop(context);
        _showResultDialog(imagePath, trMessage(message));
      case DiseaseAnalysisIdle():
        break;
    }
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: Constants.whiteBackground,
      appBar: CustomAppBar(
        isBackButton: true,
        title: 'search.title'.tr(),
      ),
      body: PMaxWidthBox(
        maxWidth: PMaxWidth.content,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Column(
            children: [
              const SearchRadioButtons(),
              PTextField(
                hintText: 'search.title'.tr(),
                hideColor: true,
                textInputAction: TextInputAction.search,
                controller: _searchController,
                prefixIcon: Padding(
                  padding: EdgeInsets.all(14),
                  child: PImage('search.title'.tr(), color: Constants.gray500),
                ),
                // Rebuilds with the text so the clear button shows only when useful.
                suffixIcon: ListenableBuilder(
                  listenable: _searchController,
                  builder: (context, _) => _searchController.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: 'search.clear_search'.tr(),
                          icon: const PImage("Close",
                              width: 18, height: 18, color: Constants.gray500),
                          onPressed: () {
                            _debounceTimer?.cancel();
                            _searchController.clear();
                            _history.endTyping();
                            _cubit.clearSearch();
                          },
                        ),
                ),
                onSubmitted: _submit,
              ),
              Expanded(
                child: BlocConsumer<SearchCubit, SearchState>(
                  // Results shorter than the screen can't be scrolled, so check
                  // for the next page once the new items are laid out.
                  listener: (context, state) {
                    final query = _cubit.currentQuery;
                    if (query != null && _hasResults(state)) {
                      _history.save(query);
                    }
                    if (state is SearchSuccessState) {
                      WidgetsBinding.instance.addPostFrameCallback(
                          (_) => mounted ? _onScroll() : null);
                    }
                  },
                  builder: (context, state) => _buildContent(state),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(SearchState state) {
    return switch (state) {
      SearchLoadingState() => _buildLoadingState(),
      SearchErrorState() => _buildErrorState(state),
      SearchSuccessState() => _buildSuccessState(state),
      SearchInitial() => _buildInitialState(),
    };
  }

  Widget _buildLoadingState() {
    return const LoadingIndicator();
  }

  Widget _buildErrorState(SearchErrorState state) {
    return _refreshable(PErrorView(
      message: state.error,
      onRetry: () {
        final query = _cubit.currentQuery;
        if (query != null) _cubit.initiateSearch(query);
      },
    ));
  }

  /// Lets pull-to-refresh work on a screen that has nothing to scroll.
  Widget _refreshable(Widget child) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: Constants.brand600,
      child: PFillScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(child: child),
      ),
    );
  }

  Widget _buildSuccessState(SearchSuccessState state) {
    final results = state.results;
    if (results.items.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            color: Constants.brand600,
            child: ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: results.items.length + (state.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == results.items.length) {
                  return _buildPaginationLoader();
                }
                return KeyedSubtree(
                  key: ValueKey('${results.topic.name}_$index'),
                  child: _buildResultCard(results, index),
                );
              },
            ),
          ),
        ),
        _buildPaginationFooter(state),
      ],
    );
  }

  Widget _buildInitialState() {
    return BlocBuilder<SearchHistoryCubit, List<String>>(
      builder: (context, history) => SingleChildScrollView(
        child: Column(
          children: [
            if (history.isNotEmpty) _buildHistory(history),
            SizedBox(height: history.isEmpty ? 120.h : 32.h),
            _buildSearchHint(),
          ],
        ),
      ),
    );
  }

  Widget _buildHistory(List<String> history) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: PText(
                  title: 'search.recent'.tr(),
                  size: PSize.textMD,
                  fontWeight: FontWeight.w600,
                  fontColor: Constants.gray700,
                ),
              ),
              PButton(
                title: 'common.clear'.tr(),
                style: PStyle.link,
                buttonSizeStyle: PButtonSizeStyle.buttonSM,
                textColor: Constants.brand600,
                onPressed: _history.clear,
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 4.h,
            children: [
              for (final query in history)
                InputChip(
                  label: Text(query),
                  avatar: const Icon(Icons.history,
                      size: 18, color: Constants.gray500),
                  backgroundColor: Constants.white,
                  side: const BorderSide(color: Constants.gray200),
                  onPressed: () => _searchFromHistory(query),
                  onDeleted: () => _history.remove(query),
                  deleteButtonTooltipMessage:
                      'search.remove_entry'.tr(args: [query]),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHint() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 64.r, color: Constants.gray400),
          SizedBox(height: 16.h),
          PText(
            title: 'search.prompt'.tr(),
            size: PSize.textLG,
            fontWeight: FontWeight.w400,
            fontColor: Constants.gray500,
            alignText: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          _buildImagePickerButton(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return _refreshable(Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64.r, color: Constants.gray400),
          SizedBox(height: 16.h),
          PText(
            title: 'search.no_results'.tr(),
            size: PSize.textLG,
            fontWeight: FontWeight.w400,
            fontColor: Constants.gray500,
            alignText: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          PText(
            title: 'search.try_different'.tr(),
            size: PSize.textSM,
            fontWeight: FontWeight.w400,
            fontColor: Constants.gray500,
            alignText: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          _buildImagePickerButton(),
        ],
      ),
    ));
  }

  Widget _buildImagePickerButton() {
    return PButton(
      title: 'search.detect_disease'.tr(),
      style: PStyle.link,
      leftIcon: Icons.camera_alt,
      textColor: Constants.brand600,
      onPressed: () => _pickImage(context),
    );
  }

  Widget _buildPaginationLoader() {
    return Padding(
      padding: EdgeInsets.all(16.r),
      child: const LoadingIndicator(),
    );
  }

  /// Typed per topic; the compiler checks every topic has a card.
  Widget _buildResultCard(SearchResults<Object?> results, int index) {
    return switch (results) {
      PlantResults(:final items) => PlantCard(plantData: items[index]),
      DiseaseResults(:final items) => DiseaseCard(diseaseData: items[index]),
      FaqResults(:final items) => FaqCard(faqData: items[index]),
    };
  }

  Widget _buildPaginationFooter(SearchSuccessState state) {
    if (state.loadMoreError != null) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.r, vertical: 8.r),
        child: Row(
          children: [
            Icon(Icons.error_outline, size: 18.r, color: Constants.error400),
            SizedBox(width: 8.w),
            Expanded(
              child: PText(
                title: 'search.load_more_failed'.tr(),
                size: PSize.textSM,
                fontWeight: FontWeight.w400,
                fontColor: Constants.gray700,
              ),
            ),
            PButton(
              title: 'common.retry'.tr(),
              style: PStyle.link,
              buttonSizeStyle: PButtonSizeStyle.buttonSM,
              onPressed: _cubit.loadMoreResults,
            ),
          ],
        ),
      );
    }

    if (!state.hasReachedMax || state.results.items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.all(16.r),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline,
              size: 16.r, color: Constants.gray600),
          SizedBox(width: 8.w),
          PText(
            title:
                'search.all_loaded'.tr(args: ['${state.results.items.length}']),
            size: PSize.textXS,
            fontWeight: FontWeight.w400,
            fontColor: Constants.gray600,
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(BuildContext context) async {
    final picker = ImagePicker();
    XFile? pickedFile;

    await showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera, color: Constants.gray700),
              title: PText(
                title: 'search.take_photo'.tr(),
                size: PSize.textMD,
                fontWeight: FontWeight.w500,
                fontColor: Constants.gray800,
              ),
              onTap: () async {
                pickedFile = await picker.pickImage(source: ImageSource.camera);
                if (pickedFile != null) {
                  if (context.mounted) Navigator.pop(context);
                  _processImage(pickedFile);
                }
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library, color: Constants.gray700),
              title: PText(
                title: 'search.choose_gallery'.tr(),
                size: PSize.textMD,
                fontWeight: FontWeight.w500,
                fontColor: Constants.gray800,
              ),
              onTap: () async {
                pickedFile =
                    await picker.pickImage(source: ImageSource.gallery);
                if (pickedFile != null) {
                  if (context.mounted) Navigator.pop(context);
                  _processImage(pickedFile);
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _processImage(XFile? pickedFile) {
    if (pickedFile == null || !mounted) return;
    context
        .read<DiseaseAnalysisCubit>()
        .analyze(pickedFile.path, languageCode: context.locale.languageCode);
  }

  void _showResultDialog(String imagePath, String result) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 28.h),
          title: PText(
            title: 'search.analysis_result'.tr(),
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
                  MarkdownBody(
                    data: result,
                    selectable: true,
                  ),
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
