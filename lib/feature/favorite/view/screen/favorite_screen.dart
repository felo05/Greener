import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greener/core/constants/kcolors.dart';
import 'package:greener/feature/favorite/viewmodel/favorite_cubit.dart';

import '../../../../core/widgets/custom_text.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/vertical_card_list.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoriteCubit = BlocProvider.of<FavoriteCubit>(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: baseColor,
        title: const CustomText(
          text: 'Favorite',
          textSize: 24,
          textWeight: FontWeight.bold,
          textColor: whitenColor,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: whitenColor),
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
                      child: CustomText(
                        text: 'No favorite plants yet',
                        textSize: 24,
                        textColor: baseColor,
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
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        CustomText(
                          text: state.message,
                          textSize: 16,
                          textColor: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => favoriteCubit.getFavoritePlants(),
                          child: const Text('Retry'),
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
