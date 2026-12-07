import 'package:material_ui/material_ui.dart';

import '../../../plant_collection/view/plant_collection_screen.dart';
import '../../viewmodel/my_garden_cubit.dart';

class MyGardenScreen extends StatelessWidget {
  const MyGardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlantCollectionScreen<MyGardenCubit>(
      title: 'My Garden',
      emptyIcon: Icons.eco,
      emptyTitle: 'No plants in your garden yet',
      emptySubtitle: 'Start adding plants to build your garden!',
    );
  }
}
