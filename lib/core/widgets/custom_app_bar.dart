import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/p_circular_button.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? leading;
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final bool isBackButton;
  final double? height;
  final dynamic Function()? onBackPressed;
  final bool hasElevation;
  final Color backgroundColor;
  final bool isCenterTitle;
  const CustomAppBar({
    super.key,
    this.leading,
    this.title,
    this.titleWidget,
    this.actions,
    this.isBackButton = false,
    this.height,
    this.onBackPressed,
    this.hasElevation = true,
    this.backgroundColor = Constants.white,
    this.isCenterTitle = true,
  });

  @override
  Size get preferredSize =>
      Size.fromHeight(height ?? 64.h); // height from Figma

  @override
  Widget build(BuildContext context) {
    final isTablet = PDeviceType.isTablet(context);
    // No Material AppBar sets the status bar style here, so match it to the
    // bar: dark icons on a light background, light icons on a dark one.
    final isLightBackground =
        ThemeData.estimateBrightnessForColor(backgroundColor) ==
            Brightness.light;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isLightBackground
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: ColoredBox(
        // Paints behind the status bar too, which SafeArea leaves uncovered.
        color: backgroundColor,
        child: SafeArea(
          child: Container(
            //   height: preferredSize.height,
            padding: EdgeInsetsDirectional.only(
              start: isBackButton
                  ? Constants.getFixedHorizontalPadding(context)
                  : Constants.getFixedLeadingIconHorizontalPadding(context),
              end: isTablet
                  ? Constants.getFixedLeadingIconHorizontalPadding(context)
                  : Constants.getFixedHorizontalPadding(context),
              top: 12.h,
              bottom: 12.h,
            ),
            decoration: BoxDecoration(
              color: backgroundColor,
              border: hasElevation
                  ? const Border(
                      bottom: BorderSide(
                        color: Constants.gray200, // Gray-200
                        width: 1,
                      ),
                    )
                  : null,
            ),
            child: Row(
              children: [
                // Leading
                leading ??
                    (isBackButton
                        ? PCircularButton(
                            size: PButtonSizeStyle.buttonMD,
                            onPressed:
                                onBackPressed ?? () => Navigator.pop(context),
                            imageName: "arrow-left",
                            semanticLabel: 'common.back'.tr(),
                            imageColor: Constants.gray700,
                            flipImage:
                                Directionality.of(context) == TextDirection.rtl,
                            style: PStyle.tertiary,
                          )
                        : const SizedBox(
                            width: 16)), // Reserve space for alignment

                // Title
                Expanded(
                  child: Align(
                    alignment: isCenterTitle
                        ? Alignment.center
                        : AlignmentDirectional.centerStart,
                    child: titleWidget ??
                        (title != null
                            ? Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8.w),
                                child: PText(
                                  title: title!,
                                  size: PSize.textLG,
                                  fontColor: Constants.gray900,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              )
                            : const SizedBox.shrink()),
                  ),
                ),

                // Actions
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: actions ?? [const SizedBox(width: 40)],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
