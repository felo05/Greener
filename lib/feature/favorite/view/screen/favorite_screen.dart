import 'package:material_ui/material_ui.dart';

import '../../../plant_collection/view/plant_collection_screen.dart';
import '../../viewmodel/favorite_cubit.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlantCollectionScreen<FavoriteCubit>(
      title: 'Favorite',
      emptyTitle: 'No favorite plants yet',
    );
  }
}
