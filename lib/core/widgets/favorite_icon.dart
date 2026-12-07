import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../feature/favorite/viewmodel/favorite_cubit.dart';
import '../../feature/home/model/plant_model.dart';

/// Heart that adds [plantData] to, or removes it from, the favorites.
///
/// Rebuilds only when this plant's membership changes.
class FavoriteIcon extends StatelessWidget {
  const FavoriteIcon({
    super.key,
    required this.plantData,
  });

  final PlantData plantData;

  @override
  Widget build(BuildContext context) {
    final isFavorite =
        context.select((FavoriteCubit c) => c.state.contains(plantData.id));

    return IconButton(
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: Colors.red,
        size: 32,
      ),
      onPressed: plantData.id == null
          ? null
          : () => context.read<FavoriteCubit>().toggle(plantData),
    );
  }
}
