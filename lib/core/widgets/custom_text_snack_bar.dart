import 'package:material_ui/material_ui.dart';
import 'package:greener/core/constants/kcolors.dart';

class CustomTextSnackBar {
  CustomTextSnackBar({
    required BuildContext context,
    required this.message,
    this.isError = true,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? Colors.redAccent : baseColor,
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        behavior: SnackBarBehavior.fixed,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
        margin: EdgeInsets.zero,
      ),
    );
  }

  final String message;
  final bool isError;
}
