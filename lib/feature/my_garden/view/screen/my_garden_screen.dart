import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greener/core/widgets/custom_text.dart';
import 'package:greener/core/widgets/loading_indicator.dart';
import 'package:greener/core/widgets/vertical_card_list.dart';
import 'package:greener/feature/my_garden/viewmodel/my_garden_cubit.dart';

import '../../../../core/constants/kcolors.dart';

class MyGardenScreen extends StatelessWidget {
  const MyGardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final myGardenCubit = BlocProvider.of<MyGardenCubit>(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: baseColor,
        title: const CustomText(
          text: 'My Garden',
          textSize: 24,
          textWeight: FontWeight.bold,
          textColor: whitenColor,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: whitenColor),
            onPressed: () => myGardenCubit.getMyGardenPlants(),
          ),
        ],
      ),
      body: BlocConsumer<MyGardenCubit, MyGardenState>(
        listener: (context, state) {
          if (state is MyGardenErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                action: SnackBarAction(
                  label: 'Retry',
                  textColor: Colors.white,
                  onPressed: () => myGardenCubit.getMyGardenPlants(),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is MyGardenInitial) {
            myGardenCubit.getMyGardenPlants();
            return const LoadingIndicator();
          }
          if (state is MyGardenLoadingState) {
            return const LoadingIndicator();
          }
          if (state is MyGardenSuccessState) {
            if (state.plants.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => myGardenCubit.getMyGardenPlants(),
                child: const SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: 500,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.eco,
                            size: 64,
                            color: baseColor,
                          ),
                          SizedBox(height: 16),
                          CustomText(
                            text: 'No plants in your garden yet',
                            textSize: 24,
                            textColor: baseColor,
                          ),
                          SizedBox(height: 8),
                          CustomText(
                            text: 'Start adding plants to build your garden!',
                            textSize: 16,
                            textColor: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => myGardenCubit.getMyGardenPlants(),
              child: VerticalCardList(
                plants: state.plants,
              ),
            );
          }
          if (state is MyGardenErrorState) {
            return RefreshIndicator(
              onRefresh: () => myGardenCubit.getMyGardenPlants(),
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
                          onPressed: () => myGardenCubit.getMyGardenPlants(),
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
