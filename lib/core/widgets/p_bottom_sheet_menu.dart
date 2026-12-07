import 'dart:math';

import 'package:collection/collection.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/utils/p_device_type.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'p_button.dart';
import 'p_circular_button.dart';
import 'p_image.dart';
import 'p_text.dart';

class PBottomSheetMenu extends StatelessWidget {
  final Map<String, String>? mapOfSvgs;
  final Map<String, double>? svgSize;
  final Map<String, String>? mapOfSubtitles;
  final String? title, doneText;

  /// A title that has to rebuild — a live count, say. Replaces [title]'s text
  /// while keeping the header's own padding, alignment and close button, so a
  /// caller never has to hand-roll the chrome to get a dynamic heading.
  final Widget? titleWidget;

  final String? selectedValue;
  final Widget? child;
  final PSize? sizeTitle;
  final FontWeight? titleFontWeight;
  final Color? titleColor;
  final Widget? iconCreate;
  final bool showTitleDivider,
      isArrowBack,
      hasDividers,
      showMarkedSelected,
      isApply,
      hasKeyboardPadding,
      isScrollControlled,
      isLeading,
      shouldTakeFullHeight,
      areIconsLeading;
  final void Function(String value)? onSelected;
  final void Function()? onDonePressed, onClosePressed, onPressClearAll;
  final List<String> disabledOptions;
  final bool showGestureHandle;
  final bool showDefaultColor;
  final bool alreadyHasHeader;
  final bool shouldShowTowActionsButtons;
  final BoxFit? fit;
  final double? titleBottomPadding;
  final bool titleAlignStart;
  final bool showCloseButton;
  final String? description;
  final String? routeName;

  const PBottomSheetMenu(
      {super.key,
      this.mapOfSvgs,
      this.isScrollControlled = true,
      this.title,
      this.titleWidget,
      this.selectedValue,
      this.onSelected,
      this.sizeTitle,
      this.titleColor,
      this.titleFontWeight,
      this.onClosePressed,
      this.child,
      this.iconCreate,
      this.showTitleDivider = true,
      this.onDonePressed,
      this.onPressClearAll,
      this.disabledOptions = const [],
      this.isArrowBack = false,
      this.hasKeyboardPadding = true,
      this.showDefaultColor = false,
      this.shouldTakeFullHeight = false,
      this.isApply = false,
      this.isLeading = true,
      this.areIconsLeading = true,
      this.shouldShowTowActionsButtons = false,
      this.svgSize,
      this.mapOfSubtitles,
      this.hasDividers = true,
      this.showMarkedSelected = false,
      this.doneText,
      this.fit,
      this.showGestureHandle = true,
      this.titleBottomPadding,
      this.alreadyHasHeader = false,
      this.titleAlignStart = false,
      this.showCloseButton = false,
      this.description,
      this.routeName})
      : assert(mapOfSvgs != null || child != null);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (details) {
        if ((mapOfSvgs?.length ?? 0) > 1) {
          showSheet(context, offset: details.globalPosition);
        } else {
          if (onSelected != null) onSelected!(mapOfSvgs!.keys.first);
        }
      },
      child: PImage(
        (mapOfSvgs?.length ?? 0) > 1
            ? '3-dots-vertical'
            : mapOfSvgs![mapOfSvgs!.keys.first]!,
        color:
            (mapOfSvgs?.length ?? 0) > 1 ? Constants.gray500 : Constants.yellow,
        height: 20, // svgSize?[mapOfSvgs!.values.first],
        width: 20, // svgSize?[mapOfSvgs!.values.first],
        fit: fit ?? BoxFit.cover,
      ),
    );
  }

  Future<dynamic> showSheet(BuildContext context, {Offset? offset}) async {
    // Ensure any focused input (e.g., TextField) is unfocused before opening the sheet
    FocusManager.instance.primaryFocus?.unfocus();
    final isTablet = PDeviceType.isTablet(context);
    /*    if (isTablet && offset != null) {
      double left = offset.dx ?? 0;
      double top = offset.dy ?? 0;
      await showMenu(
        context: context,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
        position: RelativeRect.fromLTRB(left, top, left + 1, top + 1),
        items: mapOfSvgs!.keys.map(
          (key) {
            return PopupMenuItem<String>(
                value: key,
                enabled: !disabledOptions.contains(key),
                child: Row(
                  children: [
                    PImage(
                      mapOfSvgs![key]!,
                      height: svgSize?[mapOfSvgs![key]!] ?? 24,
                      width: svgSize?[mapOfSvgs![key]!] ?? 24,
                      fit: BoxFit.cover,
                      color: disabledOptions.contains(key)
                          ? Constants.gray500
                          : (key == 'delete'
                              ? Constants.error600
                              : showDefaultColor
                                  ? null
                                  : Constants.gray500),
                    ),
                    SizedBox(
                      width: 8.w,
                    ),
                    Expanded(
                      child: PText(
                        title: key.tr(),
                        size: PSize.textMD,
                        fontColor: disabledOptions.contains(key)
                            ? Constants.gray300
                            : (key == 'delete' ? Constants.error600 : Constants.gray800),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (selectedValue == key)
                      const PImage(
                        'Success',
                        color: Constants.brand600,
                        height: 16,
                        width: 16,
                      ),
                  ],
                ));
          },
        ).toList(),
        elevation: 8.0,
      ).then(
        (value) {
          if (onSelected != null) onSelected!(value ?? '');
        },
      );
    } else { */
    return showModalBottomSheet(
        backgroundColor: Colors.transparent,
        barrierColor: Constants.blueBGSheet,
        isScrollControlled: isScrollControlled,
        useSafeArea: true,
        context: context,
        routeSettings:
            routeName == null ? null : RouteSettings(name: routeName),
        builder: (context) {
          return PopScope(
            canPop: true,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) return;
              if (onClosePressed != null) {
                onClosePressed!();
              }
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: isTablet
                      ? Constants.getFixedHorizontalPadding(context)
                      : 0),
              // Use Material (not a colored DecoratedBox) so ListTile/CheckboxListTile
              // ink and backgrounds paint correctly inside the sheet.
              child: Material(
                color: Constants.white,
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20)),
                clipBehavior: Clip.antiAlias,
                child: AnimatedPadding(
                  duration: Duration.zero,
                  curve: Curves.linear,
                  padding: hasKeyboardPadding
                      ? EdgeInsets.only(
                          bottom: max(
                              MediaQuery.of(context).viewInsets.bottom, 8.h))
                      : EdgeInsets.zero,
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!alreadyHasHeader) ...[
                          SizedBox(
                            child: PBottomSheetHeader(
                              sizeTitle: sizeTitle,
                              title: title,
                              titleWidget: titleWidget,
                              titleColor: titleColor,
                              titleFontWeight: titleFontWeight,
                              showGestureHandle: showGestureHandle,
                              doneText: doneText,
                              isApply: isApply,
                              showTitleDivider: showTitleDivider,
                              onDonePressed: onDonePressed,
                              onClosePressed: onClosePressed,
                              isArrowBack: isArrowBack,
                              iconCreate: iconCreate,
                              isLeading: isLeading,
                              bottomPadding: titleBottomPadding,
                              titleAlignStart: titleAlignStart,
                              showCloseButton: showCloseButton,
                              description: description,
                            ),
                          ),
                          // A close-button head ends with its own 12pt padding
                          // and the content follows immediately; the classic
                          // head still needs this gap beneath it.
                          if (!showCloseButton) SizedBox(height: 16.h),
                        ],
                        if (child != null)
                          shouldTakeFullHeight
                              ? Expanded(child: child!)
                              : child!
                        else ...[
                          ...mapOfSvgs!.keys.mapIndexed(
                            (i, key) {
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    onTap: disabledOptions.contains(key)
                                        ? null
                                        : () {
                                            Navigator.pop(context);
                                            if (onSelected != null) {
                                              onSelected!(key);
                                            }
                                          },
                                    child: Container(
                                      margin: EdgeInsets.only(
                                          left: 8.w, right: 8.w, top: 6.h),
                                      padding: EdgeInsets.only(
                                          left: 12.w,
                                          right: 12.w,
                                          top: 12.h,
                                          bottom: 12.h),
                                      child: areIconsLeading
                                          ? Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                if ((mapOfSvgs?[key] != null &&
                                                    mapOfSvgs![key]!
                                                        .isNotEmpty)) ...[
                                                  PImage(
                                                    mapOfSvgs![key]!,
                                                    height: svgSize?[
                                                            mapOfSvgs![key]!] ??
                                                        24,
                                                    width: svgSize?[
                                                            mapOfSvgs![key]!] ??
                                                        24,
                                                    fit: BoxFit.contain,
                                                    color: disabledOptions
                                                            .contains(key)
                                                        ? Constants.gray300
                                                        : key.toLowerCase().contains(
                                                                    'delete') ||
                                                                key
                                                                    .toLowerCase()
                                                                    .contains(
                                                                        'logout')
                                                            ? Constants.error600
                                                            : showDefaultColor
                                                                ? null
                                                                : Constants
                                                                    .gray400,
                                                  ),
                                                  const SizedBox(
                                                    width: 8,
                                                  )
                                                ],
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      PText(
                                                        title: key,
                                                        size: PSize.textMD,
                                                        lineHeight: 1,
                                                        fontColor: disabledOptions
                                                                .contains(key)
                                                            ? Constants.gray300
                                                            : (key.toLowerCase().contains(
                                                                        'delete') ||
                                                                    key
                                                                        .toLowerCase()
                                                                        .contains(
                                                                            'logout')
                                                                ? Constants
                                                                    .error600
                                                                : selectedValue ==
                                                                        key
                                                                    ? Constants
                                                                        .brand600
                                                                    : Constants
                                                                        .gray800),
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                      if (mapOfSubtitles?[
                                                              key] !=
                                                          null) ...[
                                                        SizedBox(height: 2.h),
                                                        PText(
                                                          title:
                                                              mapOfSubtitles![
                                                                  key]!,
                                                          size: PSize.textSM,
                                                          fontColor:
                                                              disabledOptions
                                                                      .contains(
                                                                          key)
                                                                  ? Constants
                                                                      .gray300
                                                                  : Constants
                                                                      .gray500,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                                if (selectedValue == key)
                                                  const PImage(
                                                    'Success',
                                                    color: Constants.brand600,
                                                    height: 12,
                                                    width: 12,
                                                  ),
                                              ],
                                            )
                                          : Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      PText(
                                                        title: key,
                                                        size: PSize.textMD,
                                                        lineHeight: 1,
                                                        fontColor: disabledOptions
                                                                .contains(key)
                                                            ? Constants.gray300
                                                            : (key.toLowerCase().contains(
                                                                        'delete') ||
                                                                    key
                                                                        .toLowerCase()
                                                                        .contains(
                                                                            'logout')
                                                                ? Constants
                                                                    .error600
                                                                : selectedValue ==
                                                                        key
                                                                    ? Constants
                                                                        .brand600
                                                                    : Constants
                                                                        .gray800),
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                      if (mapOfSubtitles?[
                                                              key] !=
                                                          null) ...[
                                                        SizedBox(height: 2.h),
                                                        PText(
                                                          title:
                                                              mapOfSubtitles![
                                                                  key]!,
                                                          size: PSize.textSM,
                                                          fontColor:
                                                              disabledOptions
                                                                      .contains(
                                                                          key)
                                                                  ? Constants
                                                                      .gray300
                                                                  : Constants
                                                                      .gray500,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: 8.w,
                                                ),
                                                if ((mapOfSvgs?[key] != null &&
                                                    mapOfSvgs![key]!
                                                        .isNotEmpty))
                                                  PImage(
                                                    mapOfSvgs![key]!,
                                                    height: svgSize?[
                                                            mapOfSvgs![key]!] ??
                                                        16,
                                                    width: svgSize?[
                                                            mapOfSvgs![key]!] ??
                                                        16,
                                                    fit: BoxFit.contain,
                                                    color: disabledOptions
                                                            .contains(key)
                                                        ? Constants.gray300
                                                        : (key.toLowerCase().contains(
                                                                    'delete') ||
                                                                key
                                                                    .toLowerCase()
                                                                    .contains(
                                                                        'logout')
                                                            ? Constants.error600
                                                            : showDefaultColor
                                                                ? null
                                                                : Constants
                                                                    .gray800),
                                                  ),
                                                if (selectedValue == key)
                                                  const PImage(
                                                    'Success',
                                                    color: Constants.brand600,
                                                    height: 16,
                                                    width: 16,
                                                  ),
                                              ],
                                            ),
                                    ),
                                  ),
                                  /*  if (i != (mapOfSvgs?.length ?? 1) - 1 && hasDividers)
                              const Divider(
                                height: 0,
                                color: Constants.gray200,
                                thickness: 1,
                              )
                            else
                              SizedBox(
                                height: 8.h,
                              ) */
                                ],
                              );
                            },
                          ),
                        ],
                        onDonePressed != null
                            ? Padding(
                                padding: EdgeInsets.only(
                                  left: 16.w,
                                  right: 16.w,
                                  top: 12.h,
                                ),
                                child: PButton(
                                  onPressed: onDonePressed!,
                                  title:
                                      doneText ?? (isApply ? 'apply' : 'done'),
                                  style: PStyle.secondary,
                                  fontWeight: FontWeight.w600,
                                  size: PSize.textMD,
                                  isFitWidth: true,
                                ),
                              )
                            : const SizedBox.shrink()
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20), topRight: Radius.circular(20))));
  }
}

class PBottomSheetHeader extends StatelessWidget {
  const PBottomSheetHeader({
    super.key,
    this.title,
    this.titleWidget,
    this.doneText,
    this.showTitleDivider = true,
    this.isApply = true,
    this.onDonePressed,
    this.onClosePressed,
    this.sizeTitle,
    this.titleColor,
    this.titleFontWeight,
    this.isArrowBack = false,
    this.isLeading = true,
    this.iconCreate,
    this.showGestureHandle = true,
    this.bottomPadding,
    this.titleAlignStart = false,
    this.showCloseButton = false,
    this.description,
    this.descriptionAlignment = AlignmentDirectional.centerStart,
  });

  final String? title, doneText;

  /// Rendered in place of [title]'s text when supplied, for headings that have
  /// to rebuild.
  final Widget? titleWidget;

  final bool showTitleDivider,
      isArrowBack,
      isApply,
      isLeading,
      showGestureHandle;
  final void Function()? onDonePressed, onClosePressed;
  final PSize? sizeTitle;
  final Widget? iconCreate;
  final double? bottomPadding;
  final bool titleAlignStart;
  final bool showCloseButton;
  final String? description;
  final AlignmentGeometry descriptionAlignment;
  final FontWeight? titleFontWeight;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        if (!showCloseButton)
          SizedBox(
            height: 12.h,
          ),
        if (showGestureHandle && !showCloseButton)
          Container(
            width: 48.w,
            height: 4.h,
            decoration: const BoxDecoration(
                color: Constants.gray300,
                borderRadius: BorderRadius.all(Radius.circular(8))),
          ),
        if (title != null || titleWidget != null) ...[
          Padding(
            // With a close button this is a self-contained 60pt modal head:
            // 12 above a 36pt title row and 12 below, inset 16 from the start
            // and 12 from the end. Without one it keeps its original spacing,
            // where the sheet supplies the gap beneath instead.
            padding: showCloseButton
                ? EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 12.w, 12.h)
                : EdgeInsetsDirectional.only(start: 16.w, end: 8.w, top: 12.h),
            child: titleWidget != null || (title?.isNotEmpty ?? false)
                ? Row(
                    // Centred against the 36pt button, not hung from the top.
                    crossAxisAlignment: showCloseButton
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Align(
                          // `titleAlignStart` has always meant the *reading*
                          // edge — the name says so, and the `TextAlign.start`
                          // and `CrossAxisAlignment.start` beside it already
                          // behave that way. Only this one was physical, so a
                          // start-aligned title stayed on the left in Arabic
                          // while the text inside it read right-to-left.
                          alignment: titleAlignStart
                              ? AlignmentDirectional.centerStart
                              : Alignment.center,
                          child: Column(
                            crossAxisAlignment: titleAlignStart
                                ? CrossAxisAlignment.start
                                : CrossAxisAlignment.center,
                            children: [
                              titleWidget ??
                                  PText(
                                    title: title!,
                                    size: sizeTitle ?? PSize.textLG,
                                    fontWeight:
                                        titleFontWeight ?? FontWeight.w600,
                                    fontColor: titleColor ?? Constants.gray800,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              // Only earns its space when something follows.
                              if (description != null &&
                                  description!.isNotEmpty)
                                const SizedBox(height: 2),
                              if (description != null &&
                                  description!.isNotEmpty)
                                Align(
                                  alignment: titleAlignStart
                                      ? descriptionAlignment
                                      : Alignment.center,
                                  child: PText(
                                    title: description!,
                                    size: PSize.textSM,
                                    fontColor: Constants.gray600,
                                    fontWeight: FontWeight.w400,
                                    alignText: titleAlignStart
                                        ? TextAlign.start
                                        : TextAlign.center,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      if (showCloseButton)
                        PCircularButton(
                          onPressed:
                              onClosePressed ?? () => Navigator.pop(context),
                          size: PButtonSizeStyle.buttonSM,
                          // 36pt, per the modal-head spec.
                          width: 36,
                          height: 36,
                          style: PStyle.tertiary,
                          image: const PImage('close-medium',
                              width: 24, height: 24, color: Constants.gray500),
                        ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
          // The modal head is ruled off from the body. `showTitleDivider` had
          // been declared and threaded through for a long time without ever
          // being read; honouring it is scoped to this variant so the classic
          // gesture-handle head keeps behaving exactly as it always has.
          if (showCloseButton && showTitleDivider)
            const Divider(height: 1, thickness: 1, color: Constants.gray200),
        ],
      ],
    );
  }
}
