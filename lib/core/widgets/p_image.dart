import 'dart:math' as math;

import 'package:greener/core/constants/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';

class PImage extends StatelessWidget {
  final String imageName;
  final String? label;
  final Color? color;
  final double? height, width;
  final BoxFit fit;
  final bool assetImage, matchTextDirection;
  final bool flipRTL;
  final bool mirror;
  final Widget? placeHolder;
  final SvgErrorWidgetBuilder? errorBuilder;
  const PImage(this.imageName,
      {super.key,
      this.color,
      this.height,
      this.width,
      this.fit = BoxFit.cover,
      this.label,
      this.assetImage = false,
      this.matchTextDirection = false,
      this.flipRTL = false,
      this.mirror = false,
      this.placeHolder,
      this.errorBuilder});

  @override
  Widget build(BuildContext context) {
    if (imageName.isEmpty) {
      return const SizedBox.shrink();
    }
    Widget imageWidget = assetImage == false
        ? SvgPicture.asset(
            "assets/imgs_png/$imageName.svg",
            matchTextDirection: matchTextDirection,
            colorFilter: color == null
                ? null
                : ColorFilter.mode(color!, BlendMode.srcIn),
            fit: fit,
            height: height,
            width: width,
            semanticsLabel: label,
            placeholderBuilder:
                placeHolder != null ? (context) => placeHolder! : null,
            errorBuilder: errorBuilder,
          )
        : Image.asset(
            "assets/imgs_png/$imageName.png",
            color: color,
            fit: fit,
            height: height,
            width: width,
          );

    if (flipRTL && Directionality.of(context) == TextDirection.rtl) {
      imageWidget = Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationY(math.pi),
        child: imageWidget,
      );
    }

    if (mirror) {
      imageWidget = Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationX(math.pi),
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  /// Returns the image centred in a square [Container].
  Widget square({
    double size = 40,
    double imageSize = 24,
    Color? backgroundColor,
    double borderRadius = 8.0,
    bool enableShadows = true,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
  }) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      padding: padding,
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? Constants.white,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: enableShadows ? Constants.shadowXS : null,
      ),
      child: PImage(
        imageName,
        height: imageSize,
        width: imageSize,
        color: color,
        fit: fit,
        assetImage: assetImage,
        matchTextDirection: matchTextDirection,
        flipRTL: flipRTL,
        mirror: mirror,
        placeHolder: placeHolder,
        label: label,
      ),
    );
  }
}
