import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/constants.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/p_circular_button.dart';
import '../../../core/widgets/p_error_view.dart';
import '../../../core/widgets/p_max_width.dart';
import '../../../core/widgets/p_text.dart';
import '../../../core/widgets/vertical_card_list.dart';
import '../viewmodel/plant_collection_cubit.dart';

/// A tab listing one of the user's plant lists, read from the app-wide [C].
///
/// The list is loaded by `MainScreen`; failed adds and removes are shown as a
/// toast once, app-wide, by `MyApp`.
class PlantCollectionScreen<C extends PlantCollectionCubit>
    extends StatelessWidget {
  const PlantCollectionScreen({
    super.key,
    required this.title,
    required this.emptyTitle,
    this.emptySubtitle,
    this.emptyIcon,
  });

  final String title;
  final String emptyTitle;
  final String? emptySubtitle;
  final IconData? emptyIcon;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<C>();
    return Scaffold(
      appBar: CustomAppBar(
        title: title.tr(),
        actions: [
          PCircularButton(
            size: PButtonSizeStyle.buttonMD,
            style: PStyle.tertiary,
            imageName: 'refresh',
            semanticLabel: 'common.refresh'.tr(),
            imageColor: Constants.gray700,
            onPressed: cubit.load,
          ),
        ],
      ),
      body: BlocBuilder<C, PlantCollectionState>(
        builder: (context, state) => switch (state) {
          PlantCollectionInitial() ||
          PlantCollectionLoading() =>
            const LoadingIndicator(),
          PlantCollectionError(:final message) => _refreshable(
              cubit, PErrorView(message: message, onRetry: cubit.load)),
          PlantCollectionLoaded(:final plants) when plants.isEmpty =>
            _refreshable(cubit, _emptyMessage()),
          PlantCollectionLoaded(:final plants) => RefreshIndicator(
              onRefresh: cubit.load,
              child: VerticalCardList(plants: plants),
            ),
        },
      ),
    );
  }

  static Widget _refreshable(PlantCollectionCubit cubit, Widget child) =>
      RefreshIndicator(
        onRefresh: cubit.load,
        child: PFillScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(child: child),
        ),
      );

  Widget _emptyMessage() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (emptyIcon != null) ...[
            Icon(emptyIcon, size: 64, color: Constants.brand600),
            const SizedBox(height: 16),
          ],
          PText(
            title: emptyTitle.tr(),
            size: PSize.displayXS,
            fontWeight: FontWeight.w500,
            fontColor: Constants.brand600,
            alignText: TextAlign.center,
          ),
          if (emptySubtitle != null) ...[
            const SizedBox(height: 8),
            PText(
              title: emptySubtitle!.tr(),
              size: PSize.textMD,
              fontWeight: FontWeight.w400,
              fontColor: Constants.gray500,
              alignText: TextAlign.center,
            ),
          ],
        ],
      );
}
