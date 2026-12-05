import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/kcolors.dart';
import 'package:greener/core/widgets/custom_text.dart';
import 'package:greener/core/widgets/vertical_card_list.dart';
import 'package:greener/feature/home/model/plant_model.dart';
import 'package:greener/feature/vertical_plant_card_list/model/query_parameters_model.dart';
import 'package:greener/feature/vertical_plant_card_list/repository/i_vertical_plant_card_list_repository.dart';
import 'package:greener/feature/vertical_plant_card_list/viewmodel/vertical_plant_card_list_cubit.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/pagination/scroll_pagination.dart';
import '../../../../core/widgets/back_appbar.dart';
import '../../../../core/widgets/custom_text_snack_bar.dart';

class VerticalPlantCardListScreen extends StatelessWidget {
  const VerticalPlantCardListScreen({
    super.key,
    required this.title,
    this.plants,
    required this.plantsQueryParameters,
  });

  final String title;

  /// Optional already-loaded first page; pagination continues from page 2.
  final PlantModel? plants;
  final QueryParametersModel plantsQueryParameters;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          VerticalPlantCardListCubit(sl<IVerticalPlantCardListRepository>()),
      child: _VerticalPlantCardListContent(
        title: title,
        plants: plants,
        plantsQueryParameters: plantsQueryParameters,
      ),
    );
  }
}

class _VerticalPlantCardListContent extends StatefulWidget {
  const _VerticalPlantCardListContent({
    required this.title,
    this.plants,
    required this.plantsQueryParameters,
  });

  final String title;
  final PlantModel? plants;
  final QueryParametersModel plantsQueryParameters;

  @override
  State<_VerticalPlantCardListContent> createState() =>
      _VerticalPlantCardListContentState();
}

class _VerticalPlantCardListContentState
    extends State<_VerticalPlantCardListContent> {
  final ScrollController _scrollController = ScrollController();
  late final VerticalPlantCardListCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<VerticalPlantCardListCubit>();

    final firstPage = widget.plants;
    if (firstPage != null) {
      _cubit.showFirstPage(widget.plantsQueryParameters, firstPage);
    } else {
      _cubit.loadPlants(widget.plantsQueryParameters);
    }

    _scrollController.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    final state = _cubit.state;
    if (state is VerticalPlantCardListSuccessState &&
        state.loadMoreError == null &&
        shouldLoadNextPage(_scrollController)) {
      _cubit.loadMorePlants();
    }
  }

  Future<void> _onRefresh() => _cubit.refreshPlants();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BackAppBar(
        title: widget.title,
        backgroundColor: baseColor,
        textColor: whitenColor,
      ),
      body: BlocConsumer<VerticalPlantCardListCubit, VerticalPlantCardListState>(
        listener: (context, state) {
          if (state is VerticalPlantCardListSuccessState) {
            if (state.refreshError != null) {
              CustomTextSnackBar(context: context, message: state.refreshError!);
            }
            // If the page doesn't fill the screen there is nothing to scroll,
            // so check once the new items are laid out.
            WidgetsBinding.instance
                .addPostFrameCallback((_) => mounted ? _maybeLoadMore() : null);
          }
        },
        builder: (context, state) => switch (state) {
          VerticalPlantCardListInitial() ||
          VerticalPlantCardListLoadingState() =>
            _buildLoadingState(),
          VerticalPlantCardListErrorState() => _buildErrorState(state),
          VerticalPlantCardListSuccessState() => _buildSuccessState(state),
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(color: baseColor),
    );
  }

  Widget _buildErrorState(VerticalPlantCardListErrorState state) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: baseColor,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.8,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64.r, color: Colors.red[300]),
                SizedBox(height: 16.h),
                CustomText(
                  text: state.errorMessage,
                  textSize: 16,
                  textColor: Colors.red,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16.h),
                ElevatedButton.icon(
                  onPressed: _onRefresh,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(backgroundColor: baseColor),
                ),
                SizedBox(height: 8.h),
                const CustomText(
                  text: "Pull down to refresh",
                  textSize: 12,
                  textColor: Colors.grey,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessState(VerticalPlantCardListSuccessState state) {
    if (state.plants.data?.isEmpty == true &&
        !state.isLoadingMore &&
        state.loadMoreError == null) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: baseColor,
      child: Column(
        children: [
          Expanded(
            child: VerticalCardList(
              plants: state.plants.data,
              scrollController: _scrollController,
              isLoadingMore: state.isLoadingMore,
            ),
          ),
          _buildPaginationFooter(state),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: baseColor,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.8,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.nature_people, size: 64.r, color: Colors.grey[400]),
                SizedBox(height: 16.h),
                const CustomText(
                  text: "No plants found",
                  textSize: 18,
                  textAlign: TextAlign.center,
                  textColor: Colors.grey,
                ),
                SizedBox(height: 8.h),
                const CustomText(
                  text: "Try adjusting your search criteria",
                  textSize: 14,
                  textAlign: TextAlign.center,
                  textColor: Colors.grey,
                ),
                SizedBox(height: 16.h),
                const CustomText(
                  text: "Pull down to refresh",
                  textSize: 12,
                  textColor: Colors.grey,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaginationFooter(VerticalPlantCardListSuccessState state) {
    if (state.loadMoreError != null) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.r, vertical: 8.r),
        child: Row(
          children: [
            Icon(Icons.error_outline, size: 18.r, color: Colors.red[300]),
            SizedBox(width: 8.w),
            Expanded(
              child: CustomText(
                text: "Couldn't load more plants",
                textSize: 13,
                textColor: Colors.grey[700]!,
              ),
            ),
            TextButton(
              onPressed: _cubit.loadMorePlants,
              child: const Text('Retry', style: TextStyle(color: baseColor)),
            ),
          ],
        ),
      );
    }

    if (!state.hasReachedMax || state.plants.data?.isEmpty == true) {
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
            text: "All plants loaded (${_cubit.totalPlants} items)",
            textSize: 12,
            textColor: Colors.grey[600]!,
          ),
        ],
      ),
    );
  }
}
