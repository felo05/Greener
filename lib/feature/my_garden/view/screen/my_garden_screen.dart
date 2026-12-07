import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/custom_app_bar.dart';
import 'package:greener/core/widgets/loading_indicator.dart';
import 'package:greener/core/widgets/p_circular_button.dart';
import 'package:greener/core/widgets/p_button.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:greener/core/widgets/toasters_util.dart';
import 'package:greener/core/widgets/vertical_card_list.dart';
import 'package:greener/feature/my_garden/viewmodel/my_garden_cubit.dart';

class MyGardenScreen extends StatelessWidget {
  const MyGardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final myGardenCubit = BlocProvider.of<MyGardenCubit>(context);
    return Scaffold(
      appBar: CustomAppBar(
        title: 'My Garden',
        actions: [
          PCircularButton(
            size: PButtonSizeStyle.buttonMD,
            style: PStyle.tertiary,
            imageName: 'refresh',
            imageColor: Constants.gray700,
            onPressed: () => myGardenCubit.getMyGardenPlants(),
          ),
        ],
      ),
      body: BlocConsumer<MyGardenCubit, MyGardenState>(
        listener: (context, state) {
          if (state is MyGardenErrorState) {
            ToastersUtil.showFailed(msg: state.message);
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
                            color: Constants.brand600,
                          ),
                          SizedBox(height: 16),
                          PText(
                            title: 'No plants in your garden yet',
                            size: PSize.displayXS,
                            fontWeight: FontWeight.w500,
                            fontColor: Constants.brand600,
                            alignText: TextAlign.center,
                          ),
                          SizedBox(height: 8),
                          PText(
                            title: 'Start adding plants to build your garden!',
                            size: PSize.textMD,
                            fontWeight: FontWeight.w400,
                            fontColor: Constants.gray500,
                            alignText: TextAlign.center,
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
                          color: Constants.error500,
                        ),
                        const SizedBox(height: 16),
                        PText(
                          title: state.message,
                          size: PSize.textMD,
                          fontWeight: FontWeight.w400,
                          fontColor: Constants.error600,
                          alignText: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        PButton(
                          title: 'Retry',
                          style: PStyle.primary,
                          onPressed: () => myGardenCubit.getMyGardenPlants(),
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
