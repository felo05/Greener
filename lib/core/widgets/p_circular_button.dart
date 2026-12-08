import 'dart:math' as math;
import 'package:greener/core/constants/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'p_image.dart';

/// Circular button widget with support for images
class PCircularButton extends StatelessWidget {
  final GestureTapCallback? onPressed;
  final PImage? image;
  final PStyle style;
  final PButtonSizeStyle size;
  final double? height, width, borderWidth;
  final bool isDisabled;
  final Color? borderColor;
  final bool disableShadows;
  final bool disableDelay;
  final Widget? badgeWidget;
  final bool enablePixelRatio;
  final bool flipImage;
  final double? padding;
  final Color? backgroundColor;
  final Color? imageColor;
  final String? imageName;

  /// What the button does, for screen readers (it shows only an icon).
  final String? semanticLabel;

  const PCircularButton({
    super.key,
    required this.onPressed,
    this.image,
    this.style = PStyle.secondary,
    this.size = PButtonSizeStyle.buttonXS,
    this.height,
    this.width,
    this.borderWidth,
    this.isDisabled = false,
    this.borderColor,
    this.disableShadows = true,
    this.disableDelay = true,
    this.padding,
    this.imageName,
    this.semanticLabel,
    this.backgroundColor,
    this.badgeWidget,
    this.imageColor,
    this.flipImage = false,
    this.enablePixelRatio = true,
  });

  @override
  Widget build(BuildContext context) {
    Color buttonColor;

    if (backgroundColor != null) {
      buttonColor = backgroundColor!;
    } else if (isDisabled) {
      buttonColor = Constants.gray300;
    } else if (style == PStyle.primary) {
      buttonColor = Constants.brand600;
    } else if (style == PStyle.tertiary) {
      buttonColor = Constants.white;
    } else {
      buttonColor = Constants.brand600; // secondary
    }

    final buttonWidget = InkWell(
      onTap: onPressed != null && !isDisabled
          ? () {
              onPressed?.call();
            }
          : null,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: width,
        height: height,
        clipBehavior: Clip.antiAlias,
        padding: padding != null
            ? EdgeInsets.all(padding!)
            : getCircularButtonPadding(size),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: /* style == PStyle.secondary && !isDisabled ? null : */
              buttonColor,
          /*  gradient: style == PStyle.secondary && !isDisabled
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 1.0],
                  colors: [
                    Constants.brand800, // #994BFF - brighter purple
                    Constants.brand900, // #7D12E5 - deeper purple
                  ],
                )
              : null, */

          border: style == PStyle.tertiary
              ? Border.fromBorderSide(BorderSide(
                  width: (borderWidth ?? 0.1),
                  strokeAlign: BorderSide.strokeAlignInside,
                  color: borderColor ?? Constants.gray300))
              : null,
          boxShadow: (isDisabled || disableShadows)
              ? []
              : style == PStyle.tertiary
                  ? Constants.shadowXsSkeuomorphic
                  : Constants.shadowLg,
        ),
        child: Center(
          child: imageName != null
              ? flipImage
                  ? Transform.rotate(
                      angle: math.pi,
                      child: Center(
                        child: PImage(imageName!,
                            height:
                                size == PButtonSizeStyle.button2XL ? 24 : 20,
                            width: size == PButtonSizeStyle.button2XL ? 24 : 20,
                            color: imageColor),
                      ),
                    )
                  : PImage(imageName!,
                      height: size == PButtonSizeStyle.button2XL ? 24 : 20,
                      width: size == PButtonSizeStyle.button2XL ? 24 : 20,
                      color: imageColor)
              : image ?? const SizedBox.shrink(),
        ),
      ),
    );

    final labelled = Semantics(
      button: true,
      enabled: onPressed != null && !isDisabled,
      label: semanticLabel,
      child: semanticLabel == null
          ? buttonWidget
          : Tooltip(message: semanticLabel!, child: buttonWidget),
    );

    // Wrap with Badge if badgeWidget is provided
    if (badgeWidget != null) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          labelled,
          Positioned(
            bottom: 0,
            right: 0,
            child: IgnorePointer(child: badgeWidget!),
          ),
        ],
      );
    }

    return labelled;
  }
}

/// Floating circular button that defaults diameter from size if width/height are not provided
class PCircularFabButton extends PCircularButton {
  PCircularFabButton({
    super.key,
    required super.onPressed,
    PImage? image,
    super.style = PStyle.secondary,
    super.size = PButtonSizeStyle.buttonXS,
    double? height,
    double? width,
    super.borderWidth,
    super.isDisabled,
    super.borderColor,
    super.disableShadows,
    super.disableDelay,
    super.padding,
    String? imageName,
    super.backgroundColor,
    super.badgeWidget,
    Color? imageColor,
    super.flipImage,
    super.enablePixelRatio,
  }) : super(
          height: height ?? getCircularButtonDiameter(size).h,
          width: width ?? getCircularButtonDiameter(size).w,
          imageColor: imageColor ?? Constants.white,
          imageName: imageName ?? 'Plus',
        );
}
