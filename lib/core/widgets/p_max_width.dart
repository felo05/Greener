import 'package:flutter/widgets.dart';

/// Centers [child] horizontally and caps its width at [maxWidth].
///
/// On phones the cap is wider than the screen, so this changes nothing; on
/// tablets and in landscape it keeps forms and text from stretching edge to
/// edge.
///
/// Pads the sides instead of loosening constraints, so the child still fills
/// the height and keeps a definite width (forms and scroll views rely on
/// both). Don't put it under an [IntrinsicHeight]: it uses a [LayoutBuilder].
class PMaxWidthBox extends StatelessWidget {
  const PMaxWidthBox({
    super.key,
    required this.maxWidth,
    required this.child,
  });

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final side = constraints.maxWidth.isFinite
          ? ((constraints.maxWidth - maxWidth) / 2).clamp(0.0, double.infinity)
          : 0.0;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: side),
        child: child,
      );
    });
  }
}

/// A scrollable page that is at least as tall as the viewport.
///
/// Lets a layout built with [Expanded]/[Spacer] keep its proportions when
/// there is room, and scroll instead of overflowing when there isn't (phone
/// landscape, open keyboard, large text).
class PFillScrollView extends StatelessWidget {
  const PFillScrollView({
    super.key,
    required this.child,
    this.padding,
    this.physics,
  });

  /// Usually a [Column]; may use [Expanded] and [Spacer].
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final vertical =
            padding?.resolve(Directionality.of(context)).vertical ?? 0;
        return SingleChildScrollView(
          physics: physics,
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  (constraints.maxHeight - vertical).clamp(0, double.infinity),
            ),
            child: IntrinsicHeight(child: child),
          ),
        );
      },
    );
  }
}
