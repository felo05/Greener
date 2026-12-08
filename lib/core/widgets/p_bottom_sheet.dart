import 'package:easy_localization/easy_localization.dart';
import 'dart:math';

import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_circular_button.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Reusable bottom sheet with a title + close button header and a child widget.
///
/// Usage:
/// ```dart
/// PBottomSheet.show(
///   context: context,
///   title: 'Quick add',
///   child: MyContent(),
/// );
/// ```
class PBottomSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final bool isScrollControlled;

  const PBottomSheet({
    super.key,
    required this.title,
    required this.child,
    this.isScrollControlled = true,
  });

  /// Shows this bottom sheet modally.
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget child,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Constants.blueBGSheet,
      isScrollControlled: isScrollControlled,
      useSafeArea: true,
      builder: (_) => PBottomSheet(
        title: title,
        isScrollControlled: isScrollControlled,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Constants.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: Constants.shadowOverflow,
      ),
      child: AnimatedPadding(
        duration: Duration.zero,
        padding: EdgeInsets.only(
          bottom: max(MediaQuery.of(context).viewInsets.bottom, 8.h),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Gesture handle
              Padding(
                padding: EdgeInsets.only(top: 12.h),
                child: Container(
                  width: 48.w,
                  height: 4.h,
                  decoration: const BoxDecoration(
                    color: Constants.gray300,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                ),
              ),

              // Header: title + close button
              Padding(
                padding: EdgeInsets.only(
                  left: 16.w,
                  right: 16.w,
                  top: 12.h,
                  bottom: 16.h,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: PText(
                        title: title,
                        size: PSize.textLG,
                        fontWeight: FontWeight.w600,
                        fontColor: Constants.gray800,
                      ),
                    ),
                    PCircularButton(
                      onPressed: () => Navigator.pop(context),
                      imageName: 'close-medium',
                      semanticLabel: 'common.close'.tr(),
                      size: PButtonSizeStyle.buttonSM,
                      style: PStyle.tertiary,
                      borderColor: Constants.gray300,
                      imageColor: Constants.gray500,
                      disableShadows: false,
                    ),
                  ],
                ),
              ),

              // Child content
              child,
            ],
          ),
        ),
      ),
    );
  }
}
