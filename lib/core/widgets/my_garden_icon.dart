import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../feature/my_garden/viewmodel/my_garden_cubit.dart';
import '../../feature/home/model/plant_model.dart';

class MyGardenIcon extends StatelessWidget {
  const MyGardenIcon({
    super.key,
    required this.plantData,
  });

  final PlantData plantData;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MyGardenCubit, MyGardenState>(
      listener: (context, state) {
        if (state is MyGardenErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        final myGardenCubit = context.read<MyGardenCubit>();
        final isInGarden = myGardenCubit.isInMyGarden(plantData.id ?? 0);

        return IconButton(
          icon: Icon(
            isInGarden ? Icons.eco : Icons.eco_outlined,
            color: Colors.green,
            size: 32,
          ),
          onPressed: () {
            if (plantData.id == null) return;

            isInGarden
                ? myGardenCubit.removeFromMyGarden(plantData)
                : myGardenCubit.addToMyGarden(plantData);
          },
        );
      },
    );
  }
}
