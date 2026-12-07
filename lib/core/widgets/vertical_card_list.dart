import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/loading_indicator.dart';
import 'package:greener/core/widgets/plant_card.dart';
import 'package:greener/feature/home/model/plant_model.dart';

/// Plant cards in one column on phones and in rows of 2-4 on wider windows.
///
/// Built as a [ListView] of rows rather than a grid: cards have no fixed
/// height (care lines are optional), so each row sizes to its tallest card.
class VerticalCardList extends StatelessWidget {
  const VerticalCardList({
    super.key,
    this.plants,
    this.scrollController,
    this.isLoadingMore = false,
  });

  final List<PlantData>? plants;
  final ScrollController? scrollController;
  final bool isLoadingMore;

  @override
  Widget build(BuildContext context) {
    final plantList = plants ?? const <PlantData>[];

    return LayoutBuilder(builder: (context, constraints) {
      final columns = PDeviceType.cardColumns(constraints.maxWidth);
      final rowCount = (plantList.length / columns).ceil();
      final itemCount = rowCount + (isLoadingMore ? 1 : 0);

      return ListView.builder(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (index >= rowCount) {
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: LoadingIndicator()),
            );
          }
          if (columns == 1) return PlantCard(plantData: plantList[index]);

          final start = index * columns;
          final end = min(start + columns, plantList.length);
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = start; i < start + columns; i++)
                  Expanded(
                    child: i < end
                        ? PlantCard(plantData: plantList[i])
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          );
        },
      );
    });
  }
}
