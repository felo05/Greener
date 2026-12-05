import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../feature/favorite/viewmodel/favorite_cubit.dart';
import '../../feature/home/model/plant_model.dart';

class FavoriteIcon extends StatelessWidget {
  const FavoriteIcon({
    super.key,
    required this.plantData,
  });

  final PlantData plantData;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FavoriteCubit, FavoriteState>(
      listener: (context, state) {
        if (state is FavoriteErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        final favoriteCubit = context.read<FavoriteCubit>();
        final isFavorite = favoriteCubit.isFavorite(plantData.id ?? 0);

        return IconButton(
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: Colors.red,
            size: 32,
          ),
          onPressed: () {
            if (plantData.id == null) return;

            isFavorite
                ? favoriteCubit.removeFromFavorite(plantData)
                : favoriteCubit.addToFavorite(plantData);
          },
        );
      },
    );
  }
}
