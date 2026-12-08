import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../plant_collection/view/plant_collection_screen.dart';
import '../../viewmodel/my_garden_cubit.dart';

class MyGardenScreen extends StatelessWidget {
  const MyGardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlantCollectionScreen<MyGardenCubit>(
      title: 'nav.my_garden'.tr(),
      emptyIcon: Icons.eco,
      emptyTitle: 'collections.garden_empty'.tr(),
      emptySubtitle: 'collections.garden_empty_subtitle'.tr(),
    );
  }
}
