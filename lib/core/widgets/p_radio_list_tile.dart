import 'package:greener/core/constants/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'p_text.dart';

enum PRadioListTileMode {
  defaultMode,
  cardMode,
}

class PRadioListTile<T> extends StatelessWidget {
  /// The value represented by this radio button.
  final T value;

  /// The currently selected value for the group of radio buttons.
  final T? groupValue;

  /// Called when the user selects this radio button.
  final ValueChanged<T?> onChanged;

  /// The primary title text for the radio button.
  final String title;

  /// Optional description text displayed below the title.
  final String? description;

  /// Optional icon displayed to the left of the title.
  final Widget? icon;

  /// Whether this radio button is enabled.
  final bool enabled;

  /// Custom padding around the entire widget.
  final EdgeInsetsGeometry? contentPadding;

  /// Custom styling for the title text.
  final TextStyle? titleStyle;

  /// Custom styling for the description text.
  final TextStyle? descriptionStyle;

  /// Size of the radio button circle.
  final double radioSize;

  /// Space between radio button and content.
  final double radioSpacing;

  /// Space between icon and title (if icon is provided).
  final double iconSpacing;

  /// Space between title and description.
  final double titleDescriptionSpacing;

  final CrossAxisAlignment crossAxisAlignment;

  /// Optional tag widget displayed beside the title.
  final Widget? tag;

  /// Space between title and tag (if tag is provided).
  final double tagSpacing;

  /// Design mode for the radio tile
  final PRadioListTileMode mode;

  /// Border width for the card mode
  final double borderWidth;

  const PRadioListTile({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.title,
    this.description,
    this.icon,
    this.enabled = true,
    this.contentPadding,
    this.titleStyle,
    this.descriptionStyle,
    this.radioSize = 20.0,
    this.radioSpacing = 8.0,
    this.iconSpacing = 8.0,
    this.titleDescriptionSpacing = 4.0,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.tag,
    this.tagSpacing = 8.0,
    this.mode = PRadioListTileMode.defaultMode,
    this.borderWidth = 1.0,
  });

  bool get _isSelected => value == groupValue;

  @override
  Widget build(BuildContext context) {
    if (mode == PRadioListTileMode.cardMode) {
      return _buildCardMode();
    }
    return _buildDefaultMode();
  }

  Widget _buildDefaultMode() {
    return InkWell(
      onTap: enabled ? () => onChanged(value) : null,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 8.h),
        child: Row(
          crossAxisAlignment: crossAxisAlignment,
          children: [
            // Radio Button
            Container(
              margin: EdgeInsets.only(
                  top: 2.h), // Slight adjustment for text alignment
              child: _buildRadioButton(),
            ),

            SizedBox(width: radioSpacing.w),
            if (icon != null) ...[
              icon!,
              SizedBox(width: iconSpacing.w),
            ],
            // Content (Icon + Text)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title Row (Title + Tag)
                  Row(
                    children: [
                      Flexible(
                        child: PText(
                          title: title,
                          size: titleStyle?.fontSize != null
                              ? null
                              : PSize.textSM,
                          fontWeight: titleStyle?.fontWeight ?? FontWeight.w500,
                          fontColor: titleStyle?.color ?? Constants.gray900,
                          maxLines: null,
                        ),
                      ),
                      if (tag != null) ...[
                        SizedBox(width: tagSpacing.w),
                        tag!,
                      ],
                    ],
                  ),
                  if (description != null && description!.isNotEmpty) ...[
                    SizedBox(
                      height: titleDescriptionSpacing.h,
                      width: iconSpacing.w,
                    ),
                    PText(
                      title: description!,
                      size: descriptionStyle?.fontSize != null
                          ? null
                          : PSize.textSM,
                      fontWeight:
                          descriptionStyle?.fontWeight ?? FontWeight.w400,
                      fontColor: descriptionStyle?.color ?? Constants.gray600,
                      maxLines: null, // Allow multiple lines for description
                    ),
                  ],
                  // Description
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardMode() {
    return InkWell(
      onTap: enabled ? () => onChanged(value) : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
            color: Constants.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isSelected ? Constants.brand600 : Constants.gray200,
              width: borderWidth,
            ),
            boxShadow: Constants.shadowOverflow),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon on the left in circular container
            if (icon != null) ...[
              Center(
                child: icon!,
              ),
              SizedBox(width: 12.w),
            ],
            // Text content in the middle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  PText(
                    title: title,
                    size: PSize.textSM,
                    fontWeight: FontWeight.w500,
                    fontColor: Constants.gray700,
                    maxLines: null,
                  ),
                  if (description != null && description!.isNotEmpty) ...[
                    PText(
                      title: description!,
                      size: PSize.textSM,
                      fontWeight: FontWeight.w400,
                      fontColor: Constants.gray600,
                      maxLines: null, // Allow multiple lines for description
                    ),
                  ],
                ],
              ),
            ),
            // Radio button on the right
            SizedBox(width: 8.w),
            Container(
              margin: EdgeInsets.only(top: 2.h),
              child: _buildRadioButton(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioButton() {
    final Color activeColor = enabled ? Constants.brand600 : Constants.gray400;
    final Color inactiveColor = enabled ? Constants.gray300 : Constants.gray200;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: radioSize,
      height: radioSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: _isSelected ? activeColor : inactiveColor,
          width: _isSelected ? 6.0 : 2.0,
        ),
        color: _isSelected ? activeColor : Colors.transparent,
      ),
      child: _isSelected
          ? Container(
              width: radioSize,
              height: radioSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
            )
          : null,
    );
  }
}

// Convenience widget for simple radio buttons without complex customization
class PSimpleRadioTile<T> extends StatelessWidget {
  final T value;
  final T? groupValue;
  final ValueChanged<T?> onChanged;
  final String title;
  final String? description;

  const PSimpleRadioTile({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.title,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    return PRadioListTile<T>(
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      title: title,
      description: description,
    );
  }
}
