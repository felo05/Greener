import 'dart:developer' show log;
import 'dart:io';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:greener/core/widgets/p_button.dart';
import 'package:greener/core/widgets/p_image.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:greener/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

class DialogUtils {
  /// Shows a confirmation dialog with yes/no options
  static Future<bool?> showConfirmation({
    required BuildContext context,
    required String title,
    required String message,
    String? yesText,
    String? noText,
    String? iconName,
    Color? iconColor,
    bool barrierDismissible = false,
  }) async {
    return showModernConfirmation(
      context: context,
      title: title,
      message: message,
      confirmText: yesText ?? 'yes',
      cancelText: noText ?? 'no',
      icon: iconName,
      iconBgColor: iconColor,
      barrierDismissible: barrierDismissible,
    );
  }

  /// Shows a delete confirmation dialog with delete/cancel options
  static Future<bool?> showDeleteConfirmation(
      {required BuildContext context,
      required String title,
      required String message,
      String? deleteText,
      String? cancelText,
      String? iconName,
      Widget? iconWidget,
      bool barrierDismissible = false,
      bool hasPopNavigation = true,
      VoidCallback? onConfirm,
      VoidCallback? onCancel}) async {
    return showModernConfirmation(
      context: context,
      title: title,
      message: message,
      confirmText: deleteText ?? 'delete',
      cancelText: cancelText ?? 'discard',
      icon: iconName,
      hasPopNavigation: hasPopNavigation,
      iconWidget: iconWidget,
      confirmButtonColor: Constants.error600,
      barrierDismissible: barrierDismissible,
      onConfirm: onConfirm,
      onCancel: onCancel,
    );
  }

  /// Shows an error dialog with an error icon
  static Future<void> showError({
    required BuildContext context,
    required String title,
    required String message,
    String? okText,
    bool barrierDismissible = false,
    VoidCallback? onOkPressed,
  }) async {
    return showModernError(
      context: context,
      title: title,
      message: message,
      okText: okText,
      barrierDismissible: barrierDismissible,
      onOkPressed: onOkPressed,
    );
  }

  /// Shows a modern error dialog with a single OK button using PButtons
  static Future<void> showModernError({
    required BuildContext context,
    required String title,
    required String message,
    String? okText,
    bool barrierDismissible = true,
    VoidCallback? onOkPressed,
  }) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return PopScope(
          canPop: barrierDismissible,
          child: Dialog(
            insetPadding: EdgeInsets.symmetric(
              horizontal: PDeviceType.isTablet(context)
                  ? MediaQuery.of(context).size.width * 0.2
                  : 16.w,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                // Close icon

                // Dialog content
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon at the top
                    const SizedBox(height: 16),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Constants.error50,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Constants.brand200,
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Constants.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: PImage(
                              'Error',
                              color: Constants.white,
                              width: 24,
                              height: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Title
                    PText(
                      title: title,
                      size: PSize.textMD,
                      fontColor: Constants.gray900,
                      fontWeight: FontWeight.w600,
                      alignText: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    // Message
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal:
                              Constants.getFixedHorizontalPadding(context)),
                      child: PText(
                        title: message,
                        size: PSize.textSM,
                        fontColor: Constants.gray600,
                        fontWeight: FontWeight.w400,
                        alignText: TextAlign.center,
                        maxLines: null,
                      ),
                    ),

                    const SizedBox(height: 20),
                    const Divider(
                      color: Constants.gray300,
                      height: 1,
                    ),
                    // Single OK button
                    Padding(
                      padding: EdgeInsets.all(
                          Constants.getFixedHorizontalPadding(context)),
                      child: SizedBox(
                        width: double.infinity,
                        child: PButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            onOkPressed?.call();
                          },
                          title: okText ?? 'ok',
                          size: PSize.textMD,
                          textColor: Constants.white,
                          fillColor: Constants.brand600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Shows a success dialog with a success icon
  static Future<void> showSuccess({
    required BuildContext context,
    required String title,
    required String message,
    String? okText,
    bool barrierDismissible = false,
    VoidCallback? onOkPressed,
  }) async {
    return showModernSuccess(
      context: context,
      title: title,
      message: message,
      okText: okText,
      barrierDismissible: barrierDismissible,
      onOkPressed: onOkPressed,
    );
  }

  /// Shows a modern success dialog with a single OK button using PButtons
  static Future<void> showModernSuccess({
    required BuildContext context,
    required String title,
    required String message,
    String? okText,
    bool barrierDismissible = true,
    VoidCallback? onOkPressed,
  }) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              // Close icon
              Positioned(
                top: 26.h,
                right: 26.w,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.of(context).pop(),
                  child: const PImage(
                    'Close',
                    height: 20,
                    width: 20,
                    color: Constants.gray500,
                  ),
                ),
              ),
              // Dialog content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon at the top
                  const SizedBox(height: 16),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Constants.green50,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Constants.brand200,
                        width: 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Constants.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: PImage(
                            'Success',
                            color: Constants.white,
                            width: 24,
                            height: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title
                  PText(
                    title: title,
                    size: PSize.textMD,
                    fontColor: Constants.gray900,
                    fontWeight: FontWeight.w600,
                    alignText: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  // Message
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal:
                            Constants.getFixedHorizontalPadding(context)),
                    child: PText(
                      title: message,
                      size: PSize.textSM,
                      fontColor: Constants.gray600,
                      fontWeight: FontWeight.w400,
                      alignText: TextAlign.center,
                      maxLines: null,
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Divider(
                    color: Constants.gray300,
                    height: 1,
                  ),
                  // Single OK button
                  Padding(
                    padding: EdgeInsets.all(
                        Constants.getFixedHorizontalPadding(context)),
                    child: SizedBox(
                      width: double.infinity,
                      child: PButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onOkPressed?.call();
                        },
                        title: okText ?? 'ok',
                        size: PSize.textMD,
                        textColor: Constants.white,
                        fillColor: Constants.brand600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Shows a warning dialog with a warning icon
  static Future<void> showWarning({
    required BuildContext context,
    required String title,
    required String message,
    String? okText,
    bool barrierDismissible = false,
    VoidCallback? onOkPressed,
  }) async {
    return showModernWarning(
      context: context,
      title: title,
      message: message,
      okText: okText,
      barrierDismissible: barrierDismissible,
      onOkPressed: onOkPressed,
    );
  }

  /// Shows a modern warning dialog with a single OK button using PButtons
  static Future<void> showModernWarning({
    required BuildContext context,
    required String title,
    required String message,
    String? okText,
    bool barrierDismissible = true,
    VoidCallback? onOkPressed,
  }) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: EdgeInsets.symmetric(
              horizontal: PDeviceType.isTablet(context)
                  ? MediaQuery.of(context).size.width * 0.2
                  : 16.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              // Close icon
              Positioned(
                top: 26.h,
                right: 26.w,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.of(context).pop(),
                  child: const PImage(
                    'Close',
                    height: 20,
                    width: 20,
                    color: Constants.gray500,
                  ),
                ),
              ),
              // Dialog content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon at the top
                  const SizedBox(height: 16),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Constants.yellowN3,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Constants.brand200,
                        width: 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Constants.yellow,
                          shape: BoxShape.circle,
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: PImage(
                            'Info_icon',
                            color: Constants.white,
                            width: 24,
                            height: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title
                  PText(
                    title: title,
                    size: PSize.textMD,
                    fontColor: Constants.gray900,
                    fontWeight: FontWeight.w600,
                    alignText: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  // Message
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal:
                            Constants.getFixedHorizontalPadding(context)),
                    child: PText(
                      title: message,
                      size: PSize.textSM,
                      fontColor: Constants.gray600,
                      fontWeight: FontWeight.w400,
                      alignText: TextAlign.center,
                      maxLines: null,
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Divider(
                    color: Constants.gray300,
                    height: 1,
                  ),
                  // Single OK button
                  Padding(
                    padding: EdgeInsets.all(
                        Constants.getFixedHorizontalPadding(context)),
                    child: SizedBox(
                      width: double.infinity,
                      child: PButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onOkPressed?.call();
                        },
                        title: okText ?? 'ok',
                        size: PSize.textMD,
                        textColor: Constants.white,
                        fillColor: Constants.brand600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Shows a modern confirmation dialog using PButtons (moved from ConfirmationDialog)
  static Future<bool?> showModernConfirmation({
    required BuildContext context,
    required String title,
    required String message,
    String? cancelText,
    String? confirmText,
    VoidCallback? onCancel,
    VoidCallback? onConfirm,
    String? icon,
    Widget? iconWidget,
    Color? iconBgColor,
    Color? iconContainerBgColor,
    Color? iconContainerBorderColor,
    Color? confirmButtonColor,
    bool isDestructive = false,
    bool barrierDismissible = true,
    bool hasPopNavigation = true,
    Widget Function(BuildContext dialogContext)? messageBuilder,
  }) async {
    if (!context.mounted) {
      return false;
    }
    return showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return PopScope(
          canPop: barrierDismissible,
          child: Dialog(
            insetPadding: EdgeInsets.symmetric(
                horizontal: PDeviceType.isTablet(context)
                    ? MediaQuery.of(context).size.width * 0.2
                    : 16.w),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon at the top
                    SizedBox(height: 16.h),
                    if (icon != null) ...[
                      Container(
                          width: 56,
                          height: 56,
                          margin: EdgeInsets.symmetric(
                              horizontal:
                                  Constants.getFixedHorizontalPadding(context)),
                          decoration: BoxDecoration(
                            color: iconContainerBgColor ?? Constants.error50,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: iconContainerBorderColor ??
                                  Constants.brand200,
                              width: 1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: iconBgColor ?? Constants.brand600,
                                shape: BoxShape.circle,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: PImage(
                                  icon,
                                  color: Constants.white,
                                  width: 24,
                                  height: 24,
                                ),
                              ),
                            ),
                          )),
                      SizedBox(height: 8.h),
                    ],
                    if (iconWidget != null && icon == null) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal:
                                Constants.getFixedHorizontalPadding(context)),
                        child: iconWidget,
                      ),
                      SizedBox(height: 8.h),
                    ],
                    // Title

                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal:
                              Constants.getFixedHorizontalPadding(context)),
                      child: PText(
                        title: title,
                        size: PSize.textMD,
                        fontColor: Constants.gray900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    if (message.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal:
                                Constants.getFixedHorizontalPadding(context)),
                        child: PText(
                          title: message,
                          size: PSize.textSM,
                          fontColor: Constants.gray600,
                          fontWeight: FontWeight.w400,
                        ),
                      )
                    ],

                    if (messageBuilder != null) ...[
                      SizedBox(height: 4.h),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal:
                                Constants.getFixedHorizontalPadding(context)),
                        child: messageBuilder(context),
                      ),
                    ],

                    SizedBox(height: 20.h),
                    const Divider(
                      color: Constants.gray400,
                      height: 1,
                    ),
                    // Buttons
                    IntrinsicHeight(
                      child: Padding(
                        padding: EdgeInsets.all(
                            Constants.getFixedHorizontalPadding(context)),
                        child: Row(
                          children: [
                            // Cancel button
                            Expanded(
                              flex: 1,
                              child: PButton(
                                onPressed: () {
                                  if (context.mounted && hasPopNavigation) {
                                    Navigator.of(context).pop(false);
                                  }
                                  onCancel?.call();
                                },
                                title: cancelText ?? 'Cancel',
                                style: PStyle.tertiary,
                                size: PSize.textMD,
                                textColor: Constants.gray700,
                                borderColor: Constants.gray300,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Confirm button
                            Expanded(
                              flex: 1,
                              child: PButton(
                                onPressed: () {
                                  if (context.mounted && hasPopNavigation) {
                                    Navigator.of(context).pop(true);
                                  }
                                  onConfirm?.call();
                                },
                                title: confirmText ?? 'Confirm',
                                size: PSize.textMD,
                                textColor: Constants.white,
                                fillColor:
                                    confirmButtonColor ?? Constants.brand600,
                                fontWeight: FontWeight.w600,
                                titleMaxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  /// Shows a three-option dialog (customizable)
  static Future<String?> showThreeOptionDialog({
    required BuildContext context,
    required String title,
    required String message,
    required String option1Text,
    required String option1Value,
    required String option2Text,
    required String option2Value,
    required String option3Text,
    required String option3Value,
    bool barrierDismissible = true,
  }) async {
    return showDialog<String>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              // Close icon
              Positioned(
                top: 26.h,
                right: 26.w,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.of(context).pop(),
                  child: const PImage(
                    'Close',
                    height: 20,
                    width: 20,
                    color: Constants.gray500,
                  ),
                ),
              ),
              // Dialog content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 16.h),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.6,
                    child: Center(
                      child: PText(
                        title: title,
                        size: PSize.textMD,
                        fontColor: Constants.gray900,
                        fontWeight: FontWeight.w600,
                        alignText: TextAlign.center,
                      ),
                    ),
                  ),

                  if (message.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal:
                              Constants.getFixedHorizontalPadding(context)),
                      child: PText(
                        title: message,
                        size: PSize.textSM,
                        fontColor: Constants.gray600,
                        fontWeight: FontWeight.w400,
                        alignText: TextAlign.center,
                        maxLines: null,
                      ),
                    ),
                  ],
                  // Buttons
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal:
                            Constants.getFixedHorizontalPadding(context),
                        vertical: 20.h),
                    child: Column(
                      children: [
                        // First option button
                        SizedBox(
                          width: double.infinity,
                          child: PButton(
                            onPressed: () =>
                                Navigator.of(context).pop(option1Value),
                            title: option1Text,
                            style: PStyle.tertiary,
                            size: PSize.textMD,
                            textColor: Constants.brand700,
                            borderColor: Constants.brand300,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Second option button
                        SizedBox(
                          width: double.infinity,
                          child: PButton(
                            onPressed: () =>
                                Navigator.of(context).pop(option2Value),
                            title: option2Text,
                            style: PStyle.tertiary,
                            size: PSize.textMD,
                            textColor: Constants.gray700,
                            borderColor: Constants.gray300,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Third option button (link style)
                        SizedBox(
                          width: double.infinity,
                          child: PButton(
                            onPressed: () =>
                                Navigator.of(context).pop(option3Value),
                            title: option3Text,
                            style: PStyle.link,
                            size: PSize.textMD,
                            textColor: Constants.brand700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Shows a save draft dialog with 3 options: Save draft, Discard post, Keep editing
  static Future<String?> showSaveDraftDialog({
    required BuildContext context,
    bool barrierDismissible = true,
  }) async {
    return showThreeOptionDialog(
      context: context,
      title: 'save_this_post_as_draft',
      message: 'discard_draft',
      option1Text: 'save_draft',
      option1Value: 'save_draft',
      option2Text: 'discard_post',
      option2Value: 'discard_post',
      option3Text: 'keep_editing',
      option3Value: 'keep_editing',
      barrierDismissible: barrierDismissible,
    );
  }

  /// Shows a force update dialog using modern dialog with barrierDismissible false
  static void showForceUpdateDialog(BuildContext context, String message) {
    try {
      // Try using the global navigator key first
      final navigatorContext = MyApp.navigatorKey.currentContext;

      if (navigatorContext != null && navigatorContext.mounted) {
        _showForceUpdateDialogWithContext(navigatorContext, message);
      } else {
        if (context.mounted) {
          _showForceUpdateDialogWithContext(context, message);
        } else {}
      }
    } catch (e) {
      log('DialogUtils: Error showing dialog: $e');
    }
  }

  /// Helper method to show force update dialog using modern dialog
  static void _showForceUpdateDialogWithContext(
      BuildContext context, String message) {
    try {
      showDeleteConfirmation(
        context: context,
        title: 'update',
        message: message,
        deleteText: 'update',
        cancelText: 'close_app',
        hasPopNavigation: false,
        barrierDismissible: false,
        onConfirm: _openAppStore,
        onCancel: _closeApp,
      );
    } catch (e) {
      log('DialogUtils: Error in _showForceUpdateDialogWithContext: $e');
    }
  }

  /// Closes the app using platform-specific methods
  static void _closeApp() {
    try {
      if (Platform.isAndroid) {
        // For Android, use SystemNavigator.pop()
        SystemNavigator.pop();
      } else if (Platform.isIOS) {
        // For iOS, use exit(0) - this is more reliable
        exit(0);
      } else {
        // Fallback for other platforms
        SystemNavigator.pop();
      }
    } catch (e) {
      // If all else fails, try exit(0)
      exit(0);
    }
  }

  /// Opens the appropriate app store based on platform
  static Future<void> _openAppStore() async {
    try {
      String url;
      if (Platform.isIOS) {
        // iOS App Store URL - replace with actual App Store URL when available
        url = 'https://apps.apple.com/app/parent-child-care-app/id1152401574';
      } else {
        // Android Play Store URL
        url =
            'https://play.google.com/store/apps/details?id=eu.parent.android.app';
      }

      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      // If URL launching fails, we can't do much about it
      // The user will need to manually go to the app store
    }
  }
}

/// Class to define custom dialog actions
class DialogAction {
  final String text;
  final dynamic value;
  final bool isDefault;
  final Color? textColor;

  const DialogAction({
    required this.text,
    required this.value,
    this.isDefault = false,
    this.textColor,
  });
}
