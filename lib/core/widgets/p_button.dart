import 'dart:async';

import 'package:greener/core/constants/constants.dart';
import 'package:material_ui/material_ui.dart';

import 'p_image.dart';
import 'p_text.dart';

enum ImageAlignment { left, right }

/// Custom button widget with support for multiple styles and optional left icons
///
/// Icon precedence (left side only):
/// 1. leftIcon (highest priority)
/// 2. leftImage
/// 3. icon (with iconAlignment != ImageAlignment.right)
/// 4. image (with iconAlignment != ImageAlignment.right)
class PButton extends StatefulWidget {
  final GestureTapCallback? onPressed;
  final String title; // Required title for PButton
  final PSize size;
  final PStyle style;
  final List<String>? dropDown;
  final IconData? icon;
  final IconData? leftIcon; // Optional dedicated left icon (takes precedence)
  final PImage? image;
  final PImage? leftImage; // Optional dedicated left image (takes precedence)
  final Color? textColor;
  final Color? borderColor; // Add borderColor parameter
  final bool isFitWidth;
  final bool isDisabled;
  final Color? fillColor;
  final double? height, elevation, width;
  final ImageAlignment iconAlignment;
  final FontWeight? fontWeight;

  /// Starts the button locked, as if it had just been tapped.
  final bool singleTap;
  final PButtonSizeStyle buttonSizeStyle;
  final bool disableSingleTap;
  final bool isLoading;
  final double? borderRadius;
  final bool? addDelay;

  /// Optional background gradient. When set, [fillColor] is ignored unless disabled.
  final Gradient? gradient;

  /// When `false`, no border is drawn. When `true`, a border is drawn for any style.
  /// When `null`, tertiary buttons keep their default border.
  final bool? showBorder;

  /// Border width used when [showBorder] is `true`, or for the default tertiary border.
  final double? borderWidth;

  /// When `false`, no box shadow is drawn. When `null`, the default shadow is used.
  final bool? showShadow;

  /// Custom box shadow list. Used when [showShadow] is not `false`.
  final List<BoxShadow>? boxShadow;

  /// Max lines for the title (null = no limit, allows long text to wrap).
  final int? titleMaxLines;
  final EdgeInsetsDirectional? leftImagePadding;
  const PButton(
      {super.key,
      required this.onPressed,
      required this.title, // Title is now required
      this.size = PSize.textMD,
      this.isFitWidth = false,
      this.isDisabled = false,
      this.style = PStyle.secondary,
      this.icon,
      this.leftIcon, // Optional left icon
      this.dropDown,
      this.textColor,
      this.borderColor, // Add borderColor to constructor
      this.iconAlignment = ImageAlignment.left,
      this.fillColor,
      this.height,
      this.width,
      this.elevation,
      this.addDelay = false,
      this.image,
      this.leftImage, // Optional left image
      this.fontWeight,
      this.singleTap = false,
      this.disableSingleTap = false,
      this.leftImagePadding,
      this.buttonSizeStyle = PButtonSizeStyle.buttonLG,
      this.isLoading = false,
      this.borderRadius = 999,
      this.titleMaxLines = 2,
      this.gradient,
      this.showBorder,
      this.borderWidth,
      this.showShadow,
      this.boxShadow});

  Gradient? _resolveGradient() {
    if (isDisabled) return null;
    if (gradient != null) return gradient;
    if (style == PStyle.secondaryError) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 1.0],
        colors: [
          Color(0xFFD92D20),
          Color(0xFFA32218),
        ],
      );
    }
    return null;
  }

  Color? _resolveBackgroundColor(Gradient? activeGradient) {
    if (activeGradient != null) return null;
    if (style == PStyle.link && !isDisabled) return null;
    return fillColor ?? (isDisabled ? Constants.gray300 : _baseButtonColor());
  }

  Color _baseButtonColor() {
    return style == PStyle.primary || style == PStyle.secondary
        ? Constants.brand600
        : Constants.white;
  }

  Border? _resolveBorder() {
    if (showBorder == false) return null;
    if (showBorder == true) {
      return Border.all(
        width: borderWidth ?? 1,
        color: borderColor ??
            (style == PStyle.tertiary
                ? Constants.gray300
                : Constants.brandButtonBorderColor),
      );
    }
    // Default (showBorder == null): only tertiary keeps its gray border.
    if (style == PStyle.tertiary) {
      return Border.all(
        width: borderWidth ?? 1,
        color: borderColor ?? Constants.gray300,
      );
    }
    return null;
  }

  List<BoxShadow> _resolveShadow() {
    if (isDisabled || style == PStyle.link || showShadow == false) return [];
    if (boxShadow != null) return boxShadow!;
    return const [
      BoxShadow(
        color: Color(0x0D101828),
        blurRadius: 2,
        offset: Offset(0, 1),
      ),
      BoxShadow(
        color: Color(0x0A101828),
        blurRadius: 1,
        offset: Offset(0, 0),
        spreadRadius: 0,
      ),
    ];
  }

  @override
  State<PButton> createState() => _PButtonState();

  Widget _build(BuildContext context,
      {required bool locked, required VoidCallback onTap}) {
    final activeGradient = _resolveGradient();

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: activeGradient,
        color: _resolveBackgroundColor(activeGradient),
        borderRadius: style == PStyle.link
            ? null
            : BorderRadius.circular(borderRadius ?? 9999),
        border: _resolveBorder(),
        boxShadow: _resolveShadow(),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed != null && !isDisabled && !locked && !isLoading
              ? onTap
              : null,
          borderRadius: style == PStyle.link
              ? null
              : BorderRadius.circular(borderRadius ?? 9999),
          child: Container(
            padding: style == PStyle.link
                ? EdgeInsets.zero
                : getButtonPadding(
                    buttonSizeStyle), // Standard padding for text buttons
            constraints: isFitWidth
                ? BoxConstraints(
                    minHeight: height ?? 0, minWidth: double.infinity)
                : BoxConstraints(
                    minHeight: height ?? 0,
                    minWidth: width ?? 0,
                    maxWidth: width ?? double.infinity,
                    maxHeight: height ?? double.infinity,
                  ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading) ...[
                  SizedBox(
                    height: (height ?? 44) - 16,
                    child: Center(
                      child: SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              style == PStyle.tertiary
                                  ? Constants.brand600
                                  : Constants.white),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      leftIcon != null
                          ? Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 4,
                              ), // spacing: 8
                              child: Icon(
                                leftIcon!,
                                color: isDisabled
                                    ? Constants.gray600
                                    : (style == PStyle.tertiary ||
                                            style == PStyle.link)
                                        ? textColor
                                        : Constants.white,
                                size: 20,
                              ),
                            )
                          : leftImage != null
                              ? Padding(
                                  padding: leftImagePadding ??
                                      const EdgeInsetsDirectional.only(end: 4),
                                  child: leftImage!,
                                )
                              : icon != null &&
                                      iconAlignment != ImageAlignment.right
                                  ? Padding(
                                      padding: const EdgeInsets.only(
                                          right: 4), // spacing: 8
                                      child: Icon(
                                        icon!,
                                        color: isDisabled
                                            ? Constants.gray600
                                            : (style == PStyle.tertiary ||
                                                    style == PStyle.link)
                                                ? textColor
                                                : Constants.white,
                                        size: 20,
                                      ),
                                    )
                                  : image != null &&
                                          iconAlignment != ImageAlignment.right
                                      ? Padding(
                                          padding:
                                              const EdgeInsets.only(right: 4),
                                          child: image!,
                                        )
                                      : const SizedBox.shrink(),
                      Flexible(
                        child: titleMaxLines == 1
                            ? FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.center,
                                child: PText(
                                  title: title,
                                  size: getButtonTextSize(buttonSizeStyle),
                                  fontColor: isDisabled
                                      ? Constants.gray600
                                      : textColor ??
                                          (style == PStyle.tertiary ||
                                                  style == PStyle.link
                                              ? Constants.brand600
                                              : Constants.white),
                                  maxLines: 1,
                                  lineHeight: style == PStyle.link ? 1 : null,
                                  fontWeight: fontWeight ?? FontWeight.w600,
                                ),
                              )
                            : PText(
                                title: title,
                                size: getButtonTextSize(buttonSizeStyle),
                                fontColor: isDisabled
                                    ? Constants.gray600
                                    : textColor ??
                                        (style == PStyle.tertiary ||
                                                style == PStyle.link
                                            ? Constants.brand600
                                            : Constants.white),
                                maxLines: titleMaxLines,
                                lineHeight: style == PStyle.link ? 1 : null,
                                fontWeight: fontWeight ?? FontWeight.w600,
                              ),
                      ),
                      icon != null && iconAlignment == ImageAlignment.right
                          ? Padding(
                              padding:
                                  const EdgeInsets.only(left: 4), // spacing: 8
                              child: Icon(
                                icon,
                                color: isDisabled
                                    ? Constants.gray600
                                    : (style == PStyle.tertiary ||
                                            style == PStyle.link)
                                        ? textColor
                                        : Constants.white,
                                size: 20,
                              ),
                            )
                          : image != null &&
                                  iconAlignment == ImageAlignment.right
                              ? Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: image!,
                                )
                              : const SizedBox.shrink(),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PButtonState extends State<PButton> {
  late bool _locked = widget.singleTap;
  Timer? _unlockTimer;

  void _onTap() {
    final onPressed = widget.onPressed;
    if (onPressed == null) return;
    if (widget.disableSingleTap && widget.addDelay != true) {
      onPressed();
      return;
    }
    if (_locked) return;
    onPressed();
    setState(() => _locked = true);
    _unlockTimer =
        Timer(Duration(seconds: widget.addDelay == true ? 10 : 3), () {
      if (mounted) setState(() => _locked = false);
    });
  }

  @override
  void dispose() {
    _unlockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget._build(context, locked: _locked, onTap: _onTap);
}
