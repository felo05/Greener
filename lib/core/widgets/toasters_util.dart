import 'package:greener/core/localization/app_locales.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_image.dart';
import 'package:greener/core/widgets/p_text.dart';
import 'package:greener/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' show Bidi;

class ToastersUtil {
  // Toast deduplication mechanism
  static final Map<String, DateTime> _lastToastTimes = {};
  static const Duration _toastThrottleDuration = Duration(seconds: 2);

  /// Check if a toast with the same message should be shown
  /// Returns true if the toast should be shown, false if it should be throttled
  static bool _shouldShowToast(String message) {
    final now = DateTime.now();
    final lastShown = _lastToastTimes[message];

    // Clean up old entries to prevent memory leaks
    _cleanupOldEntries(now);

    if (lastShown == null ||
        now.difference(lastShown) > _toastThrottleDuration) {
      _lastToastTimes[message] = now;
      return true;
    }

    return false;
  }

  /// Clean up old entries from the toast times map to prevent memory leaks
  static void _cleanupOldEntries(DateTime now) {
    // Only cleanup occasionally to avoid performance impact
    if (_lastToastTimes.length < 50) return;

    final cutoffTime = now.subtract(const Duration(minutes: 5));
    _lastToastTimes.removeWhere((key, value) => value.isBefore(cutoffTime));
  }

  /// Clear the toast deduplication cache (useful for testing or when changing screens)
  static void clearToastCache() {
    _lastToastTimes.clear();
  }

  // Progress toast controller to update and close the overlay
  static ProgressToastController showProgress({
    required String title,
    String? subtitle,
    Color trackColor = Constants.gray200,
    Color progressColor = Constants.brand600,
  }) {
    final BuildContext? context = MyApp.navigatorKey.currentContext;
    // If there is no context yet, return a no-op controller to avoid crashes
    if (context == null) {
      final ValueNotifier<_ProgressToastState> dummyState = ValueNotifier<
              _ProgressToastState>(
          _ProgressToastState(title: title, subtitle: subtitle, progress: 0.0));
      return ProgressToastController._(_ProgressToastHandle(
          entry: OverlayEntry(builder: (_) => const SizedBox.shrink()),
          state: dummyState));
    }
    final OverlayState? overlayState =
        Overlay.maybeOf(context, rootOverlay: true);
    if (overlayState == null) {
      final ValueNotifier<_ProgressToastState> dummyState = ValueNotifier<
              _ProgressToastState>(
          _ProgressToastState(title: title, subtitle: subtitle, progress: 0.0));
      return ProgressToastController._(_ProgressToastHandle(
          entry: OverlayEntry(builder: (_) => const SizedBox.shrink()),
          state: dummyState));
    }
    final ValueNotifier<_ProgressToastState> state =
        ValueNotifier<_ProgressToastState>(
      _ProgressToastState(title: title, subtitle: subtitle, progress: 0.0),
    );

    final OverlayEntry entry = OverlayEntry(
      builder: (context) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: ValueListenableBuilder<_ProgressToastState>(
            valueListenable: state,
            builder: (context, value, _) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    clipBehavior: Clip.antiAlias,
                    margin: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom != 0
                          ? MediaQuery.of(context).viewInsets.bottom + 40
                          : 80,
                    ),
                    constraints: BoxConstraints(minHeight: 56.h),
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.only(
                          bottomRight: Radius.circular(12),
                          topRight: Radius.circular(12)),
                      color: Constants.white,
                      border: Border(
                          left:
                              BorderSide(color: Constants.brand600, width: 3)),
                      boxShadow: Constants.shadowDropdown,
                    ),
                    child: IntrinsicWidth(
                      child: SizedBox(
                        width: 360.w,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                              ),
                              child: SizedBox(
                                width: 36,
                                height: 36,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    CircularProgressIndicator(
                                      value: value.progress.clamp(0.0, 1.0),
                                      strokeWidth: 4,
                                      color: progressColor,
                                      backgroundColor: trackColor,
                                    ),
                                    PText(
                                      title:
                                          '${(value.progress * 100).toInt()}%',
                                      size: PSize.xSmall,
                                      lineHeight: 1,
                                      fontWeight: FontWeight.w600,
                                      fontColor: Constants.gray700,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                padding: EdgeInsets.only(right: 12.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    PText(
                                      title: value.title,
                                      size: PSize.textSM,
                                      fontColor: Constants.brand900,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    // if (value.subtitle != null && value.subtitle!.isNotEmpty)
                                    //   PText(
                                    //     title: value.subtitle!,
                                    //     size: PSize.textXS,
                                    //     fontColor: Constants.gray600,
                                    //     maxLines: 2,
                                    //     overflow: TextOverflow.ellipsis,
                                    //   ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().slideY(
                      duration: const Duration(milliseconds: 200),
                      begin: 0.8,
                      end: 0),
                ],
              );
            },
          ),
        );
      },
    );

    overlayState.insert(entry);
    return ProgressToastController._(
        _ProgressToastHandle(entry: entry, state: state));
  }

  static Future<void> showDefault({
    required String msg,
    String? status,
    BuildContext? context,
  }) async {
    // Check if we should show this toast (deduplication)
    if (!_shouldShowToast(msg)) return;

    await _showToast(
      msg: msg,
      status: status,
      backgroundColor: Constants.brand25,
      color: Constants.brand600,
      containerColor: Constants.brand100,
      fontColor: Constants.brand900,
      icon: const PImage("published",
          color: Constants.brand600, height: 16, width: 16),
      context: context,
    );
  }

  static Future<void> showSuccess({
    required String msg,
    String? status,
    BuildContext? context,
  }) async {
    // Check if we should show this toast (deduplication)
    if (!_shouldShowToast(msg)) return;

    await _showToast(
      msg: msg,
      status: status,
      backgroundColor: Constants.success25,
      color: Constants.success600,
      containerColor: Constants.success100,
      fontColor: Constants.success800,
      icon: const PImage("checkmark-big",
          color: Constants.success600, height: 20, width: 20),
      context: context,
      shimmer: false,
    );
  }

  /// Success toast with a bold title plus a supporting second line (Figma
  /// "Toast - web" component, e.g. 14131:95307 unarchive / 14050:319800 add).
  static Future<void> showSuccessWithDescription({
    required String title,
    String? description,
    BuildContext? context,
  }) async {
    // Check if we should show this toast (deduplication)
    if (!_shouldShowToast(title)) return;

    await _showToast(
      msg: title,
      description: description,
      backgroundColor: Constants.success25,
      color: Constants.success600,
      containerColor: Constants.success100,
      fontColor: Constants.success800,
      icon: const PImage("checkmark-big",
          color: Constants.success600, height: 20, width: 20),
      context: context,
      shimmer: false,
    );
  }

  /// Success toast with a trailing tappable action (e.g. "Undo"). Tapping the
  /// action dismisses the toast and runs [onAction]. Uses a longer default
  /// dismiss window than [showSuccess] so the action stays reachable.
  static Future<void> showSuccessWithAction({
    required String msg,
    required String actionLabel,
    required VoidCallback onAction,
    String? status,
    BuildContext? context,
    int dismissDuration = 5,
  }) async {
    // Check if we should show this toast (deduplication)
    if (!_shouldShowToast(msg)) return;

    await _showToast(
      msg: msg,
      status: status,
      backgroundColor: Constants.success25,
      color: Constants.success600,
      containerColor: Constants.success100,
      fontColor: Constants.success800,
      icon: const PImage("checkmark-big",
          color: Constants.success600, height: 20, width: 20),
      context: context,
      shimmer: false,
      actionLabel: actionLabel,
      onAction: onAction,
      dismissDuration: dismissDuration,
    );
  }

  static Future<void> showFailed(
      {required String msg,
      String? status,
      BuildContext? context,
      int dismissDuration = 2}) async {
    // Failure messages may be translation keys (see Failure).
    msg = trMessage(msg);
    // Check if we should show this toast (deduplication)
    if (!_shouldShowToast(msg)) return;

    await _showToast(
      msg: msg,
      status: status,
      dismissDuration: dismissDuration,
      backgroundColor: Constants.error25,
      color: Constants.error600,
      containerColor: Constants.error100,
      fontColor: Constants.error800,
      icon: const PImage("Alert",
          color: Constants.error600, height: 20, width: 20),
      context: context,
      shake: false,
    );
  }

  static Future<void> showWarning({
    required String msg,
    String? status,
    BuildContext? context,
  }) async {
    // Check if we should show this toast (deduplication)
    if (!_shouldShowToast(msg)) return;

    await _showToast(
      msg: msg,
      status: status,
      color: Constants.warning600,
      backgroundColor: Constants.warning25,
      containerColor: Constants.warning100,
      fontColor: Constants.warning800,
      icon: const PImage("Alert",
          color: Constants.warning600, height: 20, width: 20),
      context: context,
      shake: false,
    );
  }

  static Future<void> _showToast(
      {required String msg,
      String? status,
      String? description,
      required Color color,
      required Color containerColor,
      required Color fontColor,
      required Color backgroundColor,
      required Widget icon,
      BuildContext? context,
      bool shimmer = false,
      bool shake = false,
      bool showCloseIcon = true,
      String? actionLabel,
      VoidCallback? onAction,
      int dismissDuration = 2}) async {
    context ??= MyApp.navigatorKey.currentContext;
    if (context == null) {
      return; // No safe place to show the toast
    }
    // final height = MediaQuery.of(context).size.height;
    // final width = MediaQuery.of(context).size.width;
    final OverlayState? overlayState =
        Overlay.maybeOf(context, rootOverlay: true);
    if (overlayState == null) {
      return; // Can't show without an Overlay
    }
    Widget animatedIcon = icon;
    if (shimmer) {
      animatedIcon = (icon as PImage)
          .animate()
          .shimmer(duration: const Duration(seconds: 2));
    } else if (shake) {
      animatedIcon = (icon as PImage)
          .animate()
          .shake(duration: const Duration(seconds: 1));
    }
    late OverlayEntry overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Align(
        alignment: Alignment.bottomCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () {
                if (overlayEntry.mounted) {
                  overlayEntry.remove();
                }
              },
              child: Container(
                clipBehavior: Clip.antiAlias,
                margin: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom != 0
                      ? MediaQuery.of(context).viewInsets.bottom + 40
                      : 80,
                ),
                constraints: BoxConstraints(
                  minHeight: 40.h,
                ),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                      bottomRight: Radius.circular(12),
                      topRight: Radius.circular(12)),
                  color: backgroundColor,
                  border: Border(
                    left: BorderSide(color: color, width: 3),
                  ),
                  boxShadow: Constants.shadowDropdown,
                ),
                child: IntrinsicWidth(
                  child: SizedBox(
                    width: 360.w,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          margin:
                              EdgeInsets.only(left: 8.w, top: 8.h, bottom: 8.h),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: containerColor,
                          ),
                          padding: const EdgeInsets.all(4.0),
                          child: animatedIcon,
                        ),
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12.0, vertical: 10.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: PText(
                                    title: Bidi.stripHtmlIfNeeded(
                                        msg.isNotEmpty ? msg : status ?? ''),
                                    size: PSize.textSM,
                                    overflow: TextOverflow.ellipsis,
                                    fontColor: fontColor,
                                    maxLines: 3,
                                    fontWeight: FontWeight.w500,
                                    lineHeight: 1,
                                  ),
                                ),
                                if (description != null &&
                                    description.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Flexible(
                                    child: PText(
                                      title:
                                          Bidi.stripHtmlIfNeeded(description),
                                      size: PSize.textXS,
                                      overflow: TextOverflow.ellipsis,
                                      fontColor: Constants.gray600,
                                      maxLines: 2,
                                      fontWeight: FontWeight.w400,
                                      lineHeight: 1.3,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (actionLabel != null && onAction != null)
                          GestureDetector(
                            onTap: () {
                              if (overlayEntry.mounted) {
                                overlayEntry.remove();
                              }
                              onAction();
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              child: PText(
                                title: actionLabel,
                                size: PSize.textSM,
                                fontColor: color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (showCloseIcon)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: PImage('close-medium'),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ).animate().slideY(
                duration: const Duration(milliseconds: 200),
                begin: 0.8,
                end: 0),
          ],
        ),
      ),
    );
    overlayState.insert(overlayEntry);

    // Use a timer that works even when app is in background
    await Future<void>.delayed(Duration(seconds: dismissDuration)).then((_) {
      // Double-check if still mounted when timer fires
      if (overlayEntry.mounted) {
        overlayEntry.remove();
      }
    }).catchError((_) {
      // If there's any error, try to remove anyway
      if (overlayEntry.mounted) {
        overlayEntry.remove();
      }
    });

    // Don't await - let it dismiss in background
  }
}

class _ProgressToastState {
  final String title;
  final String? subtitle;
  final double progress; // 0.0 .. 1.0
  const _ProgressToastState(
      {required this.title, required this.progress, this.subtitle});

  _ProgressToastState copyWith(
          {String? title, String? subtitle, double? progress}) =>
      _ProgressToastState(
        title: title ?? this.title,
        subtitle: subtitle ?? this.subtitle,
        progress: progress ?? this.progress,
      );
}

class _ProgressToastHandle {
  final OverlayEntry entry;
  final ValueNotifier<_ProgressToastState> state;
  _ProgressToastHandle({required this.entry, required this.state});
}

class ProgressToastController {
  final _ProgressToastHandle _handle;
  ProgressToastController._(this._handle);

  void update({double? progress, required String? title, String? subtitle}) {
    final current = _handle.state.value;
    _handle.state.value = current.copyWith(
      progress: progress != null ? progress.clamp(0.0, 1.0) : current.progress,
      title: title,
      subtitle: subtitle,
    );
  }

  void close() {
    if (_handle.entry.mounted) {
      _handle.entry.remove();
    }
  }
}
