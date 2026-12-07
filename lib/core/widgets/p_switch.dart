import 'package:greener/core/constants/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'p_text.dart';

class PSwitch extends StatefulWidget {
  final dynamic Function(bool value)? onChanged;
  final String? title; // Made optional to support usage without label
  final String? description; // Added description support
  final bool value;
  final double padding;
  final FontWeight fontWeight;
  final PSize? fontSize;
  final bool? paymentIsSaved;
  final Color? titleColor;
  final bool disabled; // Changed to non-nullable with default value
  final double width;
  final double height;
  final double circleSize;
  final double circleLeftPadding;

  /// Keeps the description within 2 lines by scaling it down instead of cutting it.
  final bool fitDescription;

  /// Track colour while on. Defaults to Brand-500; the messenger's toggles use
  /// the design system's Brand-600.
  final Color? activeTrackColor;

  const PSwitch({
    super.key,
    this.disabled = false, // Default to false for non-disabled state
    required this.onChanged,
    this.paymentIsSaved = false,
    this.padding = 0,
    this.width = 44,
    this.height = 24,
    this.circleSize = 20,
    this.title, // Made optional
    this.description, // Added description parameter
    this.fontWeight = FontWeight.w500,
    required this.value,
    this.fontSize,
    this.titleColor,
    this.circleLeftPadding = 22,
    this.fitDescription = false,
    this.activeTrackColor,
  });

  @override
  State<PSwitch> createState() => _PSwitchState();
}

class _PSwitchState extends State<PSwitch> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    if (widget.value) {
      _animationController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(PSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      if (widget.value) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine if the switch is interactive
    final bool isInteractive = !widget.disabled && widget.onChanged != null;

    // Custom toggle switch widget
    final Widget customSwitch = AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return GestureDetector(
          onTap: isInteractive
              ? () {
                  widget.onChanged!(!widget.value);
                }
              : null,
          child: Container(
            width: widget.width, // Switch width
            height: widget.height, // Switch height
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15.r),
              color: widget.disabled
                  ? const Color(0xFFD0D5DD) // Darker disabled color
                  : widget.value
                      ? (widget.activeTrackColor ?? Constants.brand500)
                      : Constants
                          .gray100, // Light gray background for inactive state
            ),
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  left: widget.value ? widget.circleLeftPadding : 4,
                  top: 2,
                  child: Container(
                    width: widget.circleSize,
                    height: widget.circleSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: widget.disabled
                          ? Border.all(
                              color: Constants.gray400,
                              width: 1.0,
                            )
                          : null,
                      boxShadow: [
                        BoxShadow(
                          offset: const Offset(0, 1),
                          blurRadius: 2,
                          spreadRadius: 0,
                          color: Colors.black.withValues(alpha: 0.1),
                        ),
                        BoxShadow(
                          offset: const Offset(0, 1),
                          blurRadius: 3,
                          spreadRadius: 0,
                          color: Colors.black.withValues(alpha: 0.05),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    // If title is null or empty, show only the switch
    if (widget.title == null || widget.title!.isEmpty) {
      return Opacity(
        opacity: widget.disabled ? 0.6 : 1.0,
        child: customSwitch,
      );
    }

    // Show switch with title and optional description
    return Opacity(
      opacity: widget.disabled ? 0.6 : 1.0,
      child: Row(
        children: [
          customSwitch,
          SizedBox(width: 12.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(widget.padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PText(
                    title: widget.title!,
                    size: widget.fontSize ?? PSize.textSM,
                    maxLines: 3,
                    fontColor: widget.titleColor ??
                        Constants.gray900, // Keep same color when disabled
                    fontWeight: widget.fontWeight,
                  ),
                  // Show description if provided
                  if (widget.description != null &&
                      widget.description!.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    if (widget.fitDescription)
                      PFitText(
                        title: widget.description!,
                        size: PSize.small,
                        fontColor: Constants.gray600,
                      )
                    else
                      PText(
                        title: widget.description!,
                        size: PSize.small,
                        maxLines: 2,
                        fontColor:
                            Constants.gray600, // Keep same color when disabled
                        fontWeight: FontWeight.w400,
                      ),
                  ],
                  // Show payment info if applicable (same as old PSwitch)
                  if (widget.paymentIsSaved == true) ...[
                    SizedBox(height: 5.h),
                    PText(
                      title: 'only_one_payment',
                      size: PSize.medium,
                      maxLines: 3,
                      fontColor:
                          Constants.gray600, // Keep same color when disabled
                    ),
                  ],
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
