import 'package:greener/core/constants/constants.dart';
import 'package:material_ui/material_ui.dart';

class CustomRadio extends StatelessWidget {
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback? onTap;

  const CustomRadio({
    super.key,
    required this.isSelected,
    this.isDisabled = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color borderColor =
        isDisabled ? Constants.gray300 : Constants.brand600;
    final Color fillColor = isDisabled ? Constants.gray300 : Constants.brand600;

    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? fillColor : borderColor,
            width: 2,
          ),
        ),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isSelected ? 12 : 0,
            height: isSelected ? 12 : 0,
            decoration: BoxDecoration(
              color: isSelected ? fillColor : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
