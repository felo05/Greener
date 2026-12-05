import 'package:material_ui/material_ui.dart';

import '../constants/kcolors.dart';

class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        color: baseColor,
      ),
    );
  }
}
