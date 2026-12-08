import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../plant_collection/view/plant_collection_screen.dart';
import '../../viewmodel/favorite_cubit.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlantCollectionScreen<FavoriteCubit>(
      title: 'nav.favorite'.tr(),
      emptyTitle: 'collections.favorites_empty'.tr(),
    );
  }
}
