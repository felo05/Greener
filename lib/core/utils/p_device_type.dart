import 'package:flutter/widgets.dart';

/// Material 3 window size classes, by the window's width.
enum PWindowSize {
  /// Phones in portrait (< 600).
  compact,

  /// Large phones in landscape, small tablets, split screen (600–839).
  medium,

  /// Tablets in landscape, desktops (>= 840).
  expanded;

  static const double mediumMin = 600;
  static const double expandedMin = 840;

  static PWindowSize fromWidth(double width) {
    if (width >= expandedMin) return expanded;
    if (width >= mediumMin) return medium;
    return compact;
  }

  static PWindowSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  bool get isCompact => this == compact;
}

/// Content width caps, so lines and forms stay readable on wide windows.
abstract final class PMaxWidth {
  /// Login, sign-up and other single-column forms.
  static const double form = 480;

  /// Long reading content such as plant details.
  static const double content = 840;
}

class PDeviceType {
  static bool isTablet(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    return shortestSide > 600;
  }

  static bool isLandscape(BuildContext context) {
    return MediaQuery.orientationOf(context) == Orientation.landscape;
  }

  static bool isTabletLandscape(BuildContext context) {
    return isTablet(context) && isLandscape(context);
  }

  /// The UI is designed at 360x640 and sized with ScreenUtil (`.w`, `.h`,
  /// `.r`), which scales linearly with the screen. Left alone that renders
  /// everything at 2-3x on a tablet and squashes heights to ~55% in phone
  /// landscape. This returns the design size to give ScreenUtil so each axis
  /// scales by [minScale]-[maxScale]: phones stay close to the design while
  /// bigger windows get more room instead of bigger widgets.
  static const Size baseDesignSize = Size(360, 640);
  static const double minScale = 0.85;
  static const double maxScale = 1.35;

  static Size designSizeFor(Size screen) {
    if (screen.isEmpty) return baseDesignSize;
    double axis(double screenSide, double designSide) =>
        screenSide / (screenSide / designSide).clamp(minScale, maxScale);
    return Size(
      axis(screen.width, baseDesignSize.width),
      axis(screen.height, baseDesignSize.height),
    );
  }

  /// How many plant cards fit side by side in [width], at least one.
  static int cardColumns(double width, {double minCardWidth = 320}) {
    return (width / minCardWidth).floor().clamp(1, 4);
  }
}
