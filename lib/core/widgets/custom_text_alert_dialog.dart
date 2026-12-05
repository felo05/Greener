import 'package:material_ui/material_ui.dart';
import 'package:greener/core/widgets/custom_text.dart';

class CustomTextAlertDialog {
  final BuildContext context;
  final String title;
  final String content;
  final String buttonText;
  final void Function()? onPressed;

  CustomTextAlertDialog(
    this.context, {
    required this.title,
    required this.content,
    required this.buttonText,
    this.onPressed,
  }) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: CustomText(text: title),
          content: CustomText(text: content),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const CustomText(text: "Close"),
            ),
            onPressed != null
                ? TextButton(
                    onPressed: onPressed,
                    child: CustomText(text: buttonText),
                  )
                : const SizedBox.shrink(),
          ],
        );
      },
    );
  }
}
