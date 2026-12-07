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
import 'package:greener/core/widgets/p_image.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:greener/core/widgets/p_textfield.dart';
import 'package:greener/core/widgets/plant_card.dart';
import 'package:greener/feature/search/repository/i_search_repository.dart';
import 'package:greener/feature/search/view/widget/disease_card.dart';
import 'package:greener/feature/search/view/widget/faq_card.dart';
import 'package:greener/feature/search/view/widget/search_radio_buttons.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/services/ai_service/i_ai_service.dart';
import '../../../../core/pagination/scroll_pagination.dart';
import '../../model/search_results.dart';
import '../../viewmodel/disease_analysis_cubit.dart';
import '../../viewmodel/search_cubit.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SearchCubit(sl<ISearchRepository>())),
        BlocProvider(create: (_) => DiseaseAnalysisCubit(sl<IAiService>())),
      ],
      child: const _SearchScreenContent(),
    );
  }
}

class _SearchScreenContent extends StatefulWidget {
  const _SearchScreenContent();

  @override
  State<_SearchScreenContent> createState() => _SearchScreenContentState();
}

class _SearchScreenContentState extends State<_SearchScreenContent> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late SearchCubit _cubit;
  Timer? _debounceTimer;

  static const Duration _debounceDelay = Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();
    _cubit = context.read<SearchCubit>();
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchTextChanged);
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
        _cubit.clearSearch();
      }
    });
  }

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
        _showResultDialog(imagePath, message);
      case DiseaseAnalysisIdle():
        break;
    }
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: Constants.whiteBackground,
      appBar: const CustomAppBar(
        isBackButton: true,
        title: "Search",
      ),
      body: PMaxWidthBox(
        maxWidth: PMaxWidth.content,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Column(
            children: [
              const SearchRadioButtons(),
              PTextField(
                hintText: "Search",
                hideColor: true,
                textInputAction: TextInputAction.search,
                controller: _searchController,
                prefixIcon: const Padding(
                  padding: EdgeInsets.all(14),
                  child: PImage("Search", color: Constants.gray500),
                ),
                // Rebuilds with the text so the clear button shows only when useful.
                suffixIcon: ListenableBuilder(
                  listenable: _searchController,
                  builder: (context, _) => _searchController.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          icon: const PImage("Close",
                              width: 18, height: 18, color: Constants.gray500),
                          onPressed: () {
                            _searchController.clear();
                            _cubit.clearSearch();
                          },
                        ),
                ),
                onSubmitted: (value) {
                  _debounceTimer?.cancel();
                  if (value.trim().isNotEmpty) {
                    _cubit.initiateSearch(value.trim());
                  }
                },
              ),
              Expanded(
                child: BlocConsumer<SearchCubit, SearchState>(
                  // Results shorter than the screen can't be scrolled, so check
                  // for the next page once the new items are laid out.
                  listener: (context, state) {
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64.r, color: Constants.error400),
          SizedBox(height: 16.h),
          PText(
            title: state.error,
            size: PSize.textMD,
            fontWeight: FontWeight.w400,
            fontColor: Constants.error600,
            alignText: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          PButton(
            title: 'Retry',
            leftIcon: Icons.refresh,
            style: PStyle.primary,
            onPressed: () {
              final query = _cubit.currentQuery;
              if (query != null) _cubit.initiateSearch(query);
            },
          ),
        ],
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
        _buildPaginationFooter(state),
      ],
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 64.r, color: Constants.gray400),
          SizedBox(height: 16.h),
          const PText(
            title: "Search for plants, diseases, or FAQs",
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64.r, color: Constants.gray400),
          SizedBox(height: 16.h),
          const PText(
            title: "No results found",
            size: PSize.textLG,
            fontWeight: FontWeight.w400,
            fontColor: Constants.gray500,
            alignText: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          const PText(
            title: "Try a different search term",
            size: PSize.textSM,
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

  Widget _buildImagePickerButton() {
    return PButton(
      title: "Detect plant disease using camera",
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
            const Expanded(
              child: PText(
                title: "Couldn't load more results",
                size: PSize.textSM,
                fontWeight: FontWeight.w400,
                fontColor: Constants.gray700,
              ),
            ),
            PButton(
              title: 'Retry',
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
            title: "All results loaded (${state.results.items.length} items)",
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
              title: const PText(
                title: 'Take a Photo',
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
              title: const PText(
                title: 'Choose from Gallery',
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
    context.read<DiseaseAnalysisCubit>().analyze(pickedFile.path);
  }

  void _showResultDialog(String imagePath, String result) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 28.h),
          title: const PText(
            title: 'Analysis Result',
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
              title: 'OK',
              style: PStyle.link,
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ],
        );
      },
    );
  }
}
