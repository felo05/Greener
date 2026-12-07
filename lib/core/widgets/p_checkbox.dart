import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_image.dart';
import 'package:material_ui/material_ui.dart';

enum CheckboxState { unchecked, checked, indeterminate }

class BaseCheckbox extends StatelessWidget {
  final CheckboxState state;
  final bool isDisabled;
  final bool isRadio;
  final double size;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  const BaseCheckbox(
      {super.key,
      required this.state,
      this.isDisabled = false,
      this.isRadio = false,
      this.size = 20.0,
      this.onTap,
      this.padding =
          const EdgeInsets.only(right: 16, left: 16, top: 8, bottom: 8)});

  @override
  Widget build(BuildContext context) {
    final Color activeColor =
        isDisabled ? Constants.gray50 : Constants.brand600;
    final Color iconColor = isDisabled ? Constants.gray300 : Colors.white;
    final Color bgColor =
        (state == CheckboxState.unchecked) ? Colors.transparent : activeColor;
    Color borderColor;
    final double borderWidth = isRadio ? 1 : 2;

    if (isDisabled) {
      borderColor = Constants.gray300;
    } else if (state == CheckboxState.checked ||
        state == CheckboxState.indeterminate) {
      borderColor = Constants.brand600;
    } else {
      borderColor = Constants.gray300;
    }

    Widget? icon;
    switch (state) {
      case CheckboxState.checked:
        icon = PImage(isRadio ? 'radio_unselected_icon' : 'check',
            color: iconColor, width: size * 0.4, height: size * 0.4);
        break;
      case CheckboxState.indeterminate:
        icon = Icon(Icons.remove, size: size * 0.64, color: iconColor);
        break;
      case CheckboxState.unchecked:
        icon = null;
        break;
    }

    return GestureDetector(
      onTap: isDisabled
          ? null
          : () {
              onTap?.call();
            },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Padding(
              padding: padding,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: isRadio ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: isRadio ? null : BorderRadius.circular(6),
                  border: Border.all(
                    color: borderColor,
                    width: borderWidth,
                  ),
                ),
                child: Center(child: icon),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
