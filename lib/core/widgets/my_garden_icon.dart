import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../feature/my_garden/viewmodel/my_garden_cubit.dart';
import '../../feature/home/model/plant_model.dart';

/// Leaf that adds [plantData] to, or removes it from, the garden.
///
/// Rebuilds only when this plant's membership changes.
class MyGardenIcon extends StatelessWidget {
  const MyGardenIcon({
    super.key,
    required this.plantData,
  });

  final PlantData plantData;

  @override
  Widget build(BuildContext context) {
    final isInGarden =
        context.select((MyGardenCubit c) => c.state.contains(plantData.id));

    return IconButton(
      tooltip:
          isInGarden ? 'plant.remove_garden'.tr() : 'plant.add_garden'.tr(),
      isSelected: isInGarden,
      icon: Icon(
        isInGarden ? Icons.eco : Icons.eco_outlined,
        color: Colors.green,
        size: 32,
      ),
      onPressed: plantData.id == null
          ? null
          : () => context.read<MyGardenCubit>().toggle(plantData),
    );
  }
}
