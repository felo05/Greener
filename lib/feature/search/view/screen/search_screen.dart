import 'dart:async';
import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/kcolors.dart';
import 'package:greener/core/widgets/back_appbar.dart';
import 'package:greener/core/widgets/custom_text.dart';
import 'package:greener/core/widgets/custom_text_field.dart';
import 'package:greener/core/widgets/plant_card.dart';
import 'package:greener/feature/search/repository/i_search_repository.dart';
import 'package:greener/feature/search/view/widget/disease_card.dart';
import 'package:greener/feature/search/view/widget/faq_card.dart';
import 'package:greener/feature/search/view/widget/search_radio_buttons.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/kapi.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/services/ai_service/i_ai_service.dart';
import '../../../../core/pagination/scroll_pagination.dart';
import '../../../home/model/plant_model.dart';
import '../../model/disease_model.dart';
import '../../model/faq_model.dart';
import '../../viewmodel/search_cubit.dart';
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchCubit(sl<ISearchRepository>()),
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
        final currentTopic = SearchRadioButtonsState.selectedValue;
        _cubit.initiateSearch(query, currentTopic);
      } else {
        _cubit.clearSearch();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whitenColor,
      appBar: const BackAppBar(
        title: "Search",
        backgroundColor: baseColor,
        textColor: Color(0xFFF5F5F5),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          children: [
            const SearchRadioButtons(),
            CustomTextField(
              prefixIcon: CupertinoIcons.search,
              text: "Search",
              clearIcon: true,
              controller: _searchController,
              onClear: () {
                _searchController.clear();
                _cubit.clearSearch();
              },
              onSubmit: (value) {
                _debounceTimer?.cancel();
                if (value.trim().isNotEmpty) {
                  final currentTopic = SearchRadioButtonsState.selectedValue;
                  _cubit.initiateSearch(value.trim(), currentTopic);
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
    return const Center(
      child: CircularProgressIndicator(color: baseColor),
    );
  }

  Widget _buildErrorState(SearchErrorState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64.r, color: Colors.red[300]),
          SizedBox(height: 16.h),
          CustomText(
            text: state.error,
            textSize: 16,
            textColor: Colors.red,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          ElevatedButton.icon(
            onPressed: () {
              if (_cubit.currentQuery?.isNotEmpty == true) {
                _cubit.initiateSearch(_cubit.currentQuery!, _cubit.currentTopic!);
              }
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(backgroundColor: baseColor),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessState(SearchSuccessState state) {
    if (state.products.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: state.products.length + (state.isLoadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == state.products.length) {
                return _buildPaginationLoader();
              }

              final item = state.products[index];
              return _buildResultCard(_cubit.currentTopic!, item, index);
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
          Icon(Icons.search, size: 64.r, color: Colors.grey[400]),
          SizedBox(height: 16.h),
          const CustomText(
            text: "Search for plants, diseases, or FAQs",
            textSize: 18,
            textAlign: TextAlign.center,
            textColor: Colors.grey,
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
          Icon(Icons.search_off, size: 64.r, color: Colors.grey[400]),
          SizedBox(height: 16.h),
          const CustomText(
            text: "No results found",
            textSize: 18,
            textAlign: TextAlign.center,
            textColor: Colors.grey,
          ),
          SizedBox(height: 8.h),
          const CustomText(
            text: "Try a different search term",
            textSize: 14,
            textAlign: TextAlign.center,
            textColor: Colors.grey,
          ),
          SizedBox(height: 24.h),
          _buildImagePickerButton(),
        ],
      ),
    );
  }

  Widget _buildImagePickerButton() {
    return TextButton.icon(
      onPressed: () => _pickImage(context),
      icon: const Icon(Icons.camera_alt, color: baseColor),
      label: const CustomText(
        text: "Detect plant disease using camera",
        textSize: 16,
        textWeight: FontWeight.w600,
        textColor: baseColor,
      ),
    );
  }

  Widget _buildPaginationLoader() {
    return Padding(
      padding: EdgeInsets.all(16.r),
      child: const Center(
        child: CircularProgressIndicator(color: baseColor),
      ),
    );
  }

  Widget _buildResultCard(String searchType, dynamic item, int index) {
    return KeyedSubtree(
      key: ValueKey('${searchType}_$index'),
      child:
        KApi.speciesList==searchType?   PlantCard(plantData: item as PlantData):
        KApi.disease==searchType?  DiseaseCard(diseaseData: item as DiseaseData):
        KApi.faq ==searchType? FaqCard(faqData: item as FaqData):
         const SizedBox.shrink(),

    );
  }

  Widget _buildPaginationFooter(SearchSuccessState state) {
    if (state.loadMoreError != null) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.r, vertical: 8.r),
        child: Row(
          children: [
            Icon(Icons.error_outline, size: 18.r, color: Colors.red[300]),
            SizedBox(width: 8.w),
            Expanded(
              child: CustomText(
                text: "Couldn't load more results",
                textSize: 13,
                textColor: Colors.grey[700]!,
              ),
            ),
            TextButton(
              onPressed: _cubit.loadMoreResults,
              child: const Text('Retry', style: TextStyle(color: baseColor)),
            ),
          ],
        ),
      );
    }

    if (!state.hasReachedMax || state.products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.all(16.r),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline, size: 16.r, color: Colors.grey[600]),
          SizedBox(width: 8.w),
          CustomText(
            text: "All results loaded (${state.products.length} items)",
            textSize: 12,
            textColor: Colors.grey[600]!,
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
              leading: const Icon(Icons.camera),
              title: const Text('Take a Photo'),
              onTap: () async {
                pickedFile = await picker.pickImage(source: ImageSource.camera);
                if (pickedFile != null) {
                  if (context.mounted) Navigator.pop(context);
                  await _processImage(pickedFile);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                pickedFile = await picker.pickImage(source: ImageSource.gallery);
                if (pickedFile != null) {
                  if (context.mounted) Navigator.pop(context);
                  await _processImage(pickedFile);
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _processImage(XFile? pickedFile) async {
    if (pickedFile == null || !mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final analysis = await sl<IAiService>()
          .analyzePlantDisease(await pickedFile.readAsBytes());
      final result = analysis.fold((failure) => failure.message, (text) => text);
      if (mounted) {
        Navigator.pop(context);
        _showResultDialog(pickedFile, result);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        _showResultDialog(pickedFile, "Error analyzing image: $e");
      }
    }
  }

  void _showResultDialog(XFile? imageFile, String result) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 28.h),
          title: const CustomText(
            text: 'Analysis Result',
            textSize: 22,
            textWeight: FontWeight.bold,
            textAlign: TextAlign.justify,
            textColor: baseColor,
          ),
          content: SizedBox(
            width: 600.w,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (imageFile != null) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 200.h,
                      child: Image.file(
                        File(imageFile.path),
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                    SizedBox(height: 16.h),
                  ],
                  MarkdownBody(
                    data: result,
                    selectable: true,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
