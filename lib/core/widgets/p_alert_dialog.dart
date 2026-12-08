import 'package:easy_localization/easy_localization.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_image.dart';
import 'package:greener/core/widgets/p_text.dart';

class PAlertDialog extends StatelessWidget {
  final dynamic title; // Can be PImage or String
  final String body;
  final String cancelText;
  final String confirmText;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;
  final bool showCancelButton;
  final bool showConfirmButton;
  final Color? cancelButtonColor;
  final Color? confirmButtonColor;
  final Color? cancelTextColor;
  final Color? confirmTextColor;

  const PAlertDialog({
    super.key,
    required this.title,
    required this.body,
    required this.cancelText,
    required this.confirmText,
    this.onCancel,
    this.onConfirm,
    this.showCancelButton = true,
    this.showConfirmButton = true,
    this.cancelButtonColor,
    this.confirmButtonColor,
    this.cancelTextColor,
    this.confirmTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoAlertDialog(
      title: _buildTitle(),
      content: Padding(
        padding: EdgeInsets.only(top: 8.h),
        child: PText(
          title: body,
          size: PSize.medium,
          fontColor: Constants.gray800,
          fontWeight: FontWeight.w400,
          alignText: TextAlign.center,
        ),
      ),
      actions: _buildActions(context),
    );
  }

  Widget _buildTitle() {
    if (title is PImage) {
      return title as PImage;
    } else if (title is String) {
      return PText(
        title: title as String,
        size: PSize.large,
        fontColor: Constants.gray800,
        fontWeight: FontWeight.w600,
        alignText: TextAlign.center,
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  List<Widget> _buildActions(BuildContext context) {
    final actions = <Widget>[];

    if (showCancelButton) {
      actions.add(
        CupertinoDialogAction(
          onPressed: onCancel ?? () => Navigator.of(context).pop(),
          child: PText(
            title: cancelText,
            size: PSize.medium,
            fontColor: cancelTextColor ?? Constants.gray600,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    if (showConfirmButton) {
      actions.add(
        CupertinoDialogAction(
          onPressed: onConfirm ?? () => Navigator.of(context).pop(),
          isDefaultAction: true,
          child: PText(
            title: confirmText,
            size: PSize.medium,
            fontColor: confirmTextColor ?? Constants.brand600,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return actions;
  }

  /// Static method to show the alert dialog
  static Future<bool?> show({
    required BuildContext context,
    required dynamic title,
    required String body,
    required String cancelText,
    required String confirmText,
    VoidCallback? onCancel,
    VoidCallback? onConfirm,
    bool showCancelButton = true,
    bool showConfirmButton = true,
    Color? cancelButtonColor,
    Color? confirmButtonColor,
    Color? cancelTextColor,
    Color? confirmTextColor,
  }) {
    return showCupertinoDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return PAlertDialog(
          title: title,
          body: body,
          cancelText: cancelText,
          confirmText: confirmText,
          onCancel: onCancel,
          onConfirm: onConfirm,
          showCancelButton: showCancelButton,
          showConfirmButton: showConfirmButton,
          cancelButtonColor: cancelButtonColor,
          confirmButtonColor: confirmButtonColor,
          cancelTextColor: cancelTextColor,
          confirmTextColor: confirmTextColor,
        );
      },
    );
  }

  /// Static method to show a simple confirmation dialog
  static Future<bool?> showConfirmation({
    required BuildContext context,
    required String title,
    required String body,
    String? cancelText,
    String? confirmText,
    VoidCallback? onCancel,
    VoidCallback? onConfirm,
  }) {
    return show(
      context: context,
      title: title,
      body: body,
      cancelText: cancelText ?? 'common.cancel'.tr(),
      confirmText: confirmText ?? 'common.confirm'.tr(),
      onCancel: onCancel,
      onConfirm: onConfirm,
    );
  }

  /// Static method to show an alert with an image title
  static Future<bool?> showWithImage({
    required BuildContext context,
    required PImage titleImage,
    required String body,
    required String cancelText,
    required String confirmText,
    VoidCallback? onCancel,
    VoidCallback? onConfirm,
  }) {
    return show(
      context: context,
      title: titleImage,
      body: body,
      cancelText: cancelText,
      confirmText: confirmText,
      onCancel: onCancel,
      onConfirm: onConfirm,
    );
  }

  /// Static method to show a simple alert (only confirm button)
  static Future<bool?> showAlert({
    required BuildContext context,
    required String title,
    required String body,
    String? confirmText,
    VoidCallback? onConfirm,
  }) {
    return show(
      context: context,
      title: title,
      body: body,
      cancelText: '',
      confirmText: confirmText ?? 'common.ok'.tr(),
      showCancelButton: false,
      onConfirm: onConfirm,
    );
  }
}
