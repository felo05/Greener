import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/feature/favorite/viewmodel/favorite_cubit.dart';

import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/p_circular_button.dart';
import '../../../../core/widgets/p_button.dart';
import '../../../../core/widgets/p_text.dart';
import '../../../../core/widgets/vertical_card_list.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoriteCubit = BlocProvider.of<FavoriteCubit>(context);
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Favorite',
        actions: [
          PCircularButton(
            size: PButtonSizeStyle.buttonMD,
            style: PStyle.tertiary,
            imageName: 'refresh',
            imageColor: Constants.gray700,
            onPressed: () => favoriteCubit.getFavoritePlants(),
          ),
        ],
      ),
      body: BlocBuilder<FavoriteCubit, FavoriteState>(
        builder: (context, state) {
          if (state is FavoriteInitial) {
            favoriteCubit.getFavoritePlants();
            return const LoadingIndicator();
          }
          if (state is FavoriteLoadingState) {
            return const LoadingIndicator();
          }
          if (state is FavoriteSuccessState) {
            if (state.plants.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => favoriteCubit.getFavoritePlants(),
                child: const SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: 500,
                    child: Center(
                      child: PText(
                        title: 'No favorite plants yet',
                        size: PSize.displayXS,
                        fontWeight: FontWeight.w500,
                        fontColor: Constants.brand600,
                      ),
                    ),
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => favoriteCubit.getFavoritePlants(),
              child: VerticalCardList(
                plants: state.plants,
              ),
            );
          }
          if (state is FavoriteErrorState) {
            return RefreshIndicator(
              onRefresh: () => favoriteCubit.getFavoritePlants(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: 500,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Constants.error500,
                        ),
                        const SizedBox(height: 16),
                        PText(
                          title: state.message,
                          size: PSize.textMD,
                          fontWeight: FontWeight.w400,
                          fontColor: Constants.error600,
                          alignText: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        PButton(
                          title: 'Retry',
                          style: PStyle.primary,
                          onPressed: () => favoriteCubit.getFavoritePlants(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
