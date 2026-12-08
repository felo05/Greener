import 'package:easy_localization/easy_localization.dart';
import 'package:greener/core/constants/constants.dart';
import 'package:greener/core/widgets/p_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'p_text.dart';

class PTextField extends StatefulWidget {
  final String? hintText, errorText, obscuringCharacter;
  final String? initialText;
  final Color fillColor, borderColor, focusedColor;
  final bool isObscured;
  final double borderRadius;
  final TextEditingController? controller;
  final int? maxLines, maxLength;
  final FontWeight? fontWeight;
  final bool? enabled;
  final bool? isDense;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? textInputType;
  final Color? textColor;
  final InputBorder? focuseInputBorder;
  final InputBorder? enabledInputBorder;
  final EdgeInsetsGeometry? contentPadding, margins;
  final GlobalKey<FormState>? formKey;
  final void Function(String? value)? feedback;
  final FocusNode? focusNode;
  final void Function(String value)? onSubmitted;
  final TextInputAction? textInputAction;
  final Widget? Function(BuildContext context,
      {required int currentLength,
      required bool isFocused,
      int? maxLength})? buildCounter;
  final String? Function(String? value)? validator;
  final Widget? prefixIcon;
  final bool? numberKeyboard;
  final bool hideColor;

  final bool shouldUseValidator;

  final Widget? suffixIcon;

  const PTextField(
      {super.key,
      required this.hintText,
      this.shouldUseValidator = true,
      this.suffixIcon,
      this.inputFormatters,
      this.margins,
      this.textInputType = TextInputType.text,
      this.textColor = Constants.gray800,
      this.focuseInputBorder,
      this.contentPadding,
      this.enabledInputBorder,
      this.buildCounter,
      this.feedback,
      this.focusNode,
      this.onSubmitted,
      this.textInputAction,
      this.fillColor = Constants.white,
      this.focusedColor = Constants.brand600,
      this.borderColor = Constants.gray200,
      this.isObscured = false,
      this.errorText,
      this.controller,
      this.enabled = true,
      this.obscuringCharacter = '*',
      this.fontWeight = FontWeight.w400,
      this.isDense = false,
      this.validator,
      this.formKey,
      this.borderRadius = 27,
      this.maxLines,
      this.maxLength,
      this.initialText,
      this.prefixIcon,
      this.numberKeyboard = false,
      this.hideColor = false});

  @override
  State<PTextField> createState() => _PTextFieldState();
}

class _PTextFieldState extends State<PTextField> {
  TextEditingController? controller;
  ScrollController scrollController = ScrollController();
  late final FocusNode myFocusNode = widget.focusNode ?? FocusNode();

  bool isFocused = false;
  bool isValid = true;
  String? res;

  @override
  void initState() {
    controller ??= TextEditingController()..text = widget.initialText ?? '';
    myFocusNode.addListener(() {
      isFocused = myFocusNode.hasFocus;
      setState(() {});
    });

    super.initState();
  }

  @override
  void dispose() {
    if (widget.focusNode == null) myFocusNode.dispose();
    controller?.dispose();
    scrollController.dispose();
    super.dispose();
  }

  late bool isObscured = widget.isObscured;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _wrapInForm(
          Container(
            padding: widget.margins ?? const EdgeInsets.all(5),
            decoration: widget.hideColor
                ? null
                : BoxDecoration(
                    color: isFocused || !isValid
                        ? isValid
                            ? Constants.brand300
                            : const Color(0xFFED4B9E).withValues(alpha: .20)
                        : null,
                    borderRadius: BorderRadius.all(
                        Radius.circular(widget.borderRadius + 5)),
                  ),
            child: TextFormField(
                focusNode: myFocusNode,
                enabled: widget.enabled,
                maxLength: widget.maxLength,
                buildCounter: widget.buildCounter,
                // inputFormatters: [
                //    FilteringTextInputFormatter.digitsOnly,
                // ],

                scrollController: scrollController,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                controller: widget.controller ?? controller,
                obscureText: isObscured,
                keyboardType: widget.numberKeyboard == true
                    ? TextInputType.number
                    : widget.textInputType ?? TextInputType.text,
                inputFormatters: widget.numberKeyboard == true
                    ? [FilteringTextInputFormatter.digitsOnly]
                    : widget.inputFormatters ?? [],
                obscuringCharacter: widget.obscuringCharacter ?? '*',
                style: TextStyle(
                    fontWeight: widget.fontWeight ?? FontWeight.w400,
                    fontSize: 16,
                    color: widget.textColor ?? Constants.gray600),
                maxLines: !isObscured ? widget.maxLines : 1,
                textInputAction: widget.textInputAction ?? TextInputAction.done,
                onFieldSubmitted: widget.onSubmitted,
                onChanged: (value) {
                  if (widget.validator != null) {
                    res = widget.validator!(value);
                  }

                  isValid = res == null;
                  setState(() {});
                  widget.feedback?.call(value);
                },
                validator: (value) {
                  return widget.shouldUseValidator && widget.validator != null
                      ? widget.validator!(value)
                      : null;
                },
                decoration: InputDecoration(
                  isDense: widget.isDense ?? false,
                  contentPadding:
                      widget.contentPadding ?? const EdgeInsets.all(20),
                  suffixIcon: widget.isObscured
                      ? IconButton(
                          tooltip: isObscured
                              ? 'common.show_password'.tr()
                              : 'common.hide_password'.tr(),
                          icon: PImage(
                            isObscured ? "Eye-inactive" : "Eye-active",
                            color: Constants.gray400,
                          ),
                          onPressed: () {
                            setState(() {
                              isObscured = !isObscured;
                            });
                          })
                      : widget.suffixIcon,
                  prefixIcon: widget.prefixIcon,
                  filled: true,
                  fillColor: widget.fillColor,
                  hintStyle: const TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 16,
                      color: Constants.gray500),
                  focusedBorder: widget.focuseInputBorder ??
                      OutlineInputBorder(
                        borderSide: BorderSide(
                            color: !isValid && !widget.shouldUseValidator
                                ? Constants.red
                                : widget.focusedColor,
                            width: 1),
                        borderRadius: BorderRadius.all(
                            Radius.circular(widget.borderRadius)),
                      ),
                  errorBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Constants.red1),
                    borderRadius:
                        BorderRadius.all(Radius.circular(widget.borderRadius)),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Constants.red),
                    borderRadius:
                        BorderRadius.all(Radius.circular(widget.borderRadius)),
                  ),
                  enabledBorder: widget.enabledInputBorder ??
                      OutlineInputBorder(
                        borderSide: BorderSide(
                            color: !isValid && !widget.shouldUseValidator
                                ? Constants.red
                                : widget.borderColor,
                            width: 1),
                        borderRadius: BorderRadius.all(
                            Radius.circular(widget.borderRadius)),
                      ),
                  disabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Constants.white,
                      width: 2.0,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: !isValid && !widget.shouldUseValidator
                          ? Constants.red
                          : widget.borderColor,
                      width: 1,
                    ),
                    borderRadius:
                        BorderRadius.all(Radius.circular(widget.borderRadius)),
                  ),
                  hintText: widget.hintText,
                )),
          ),
        ),
        if (!isValid && !widget.shouldUseValidator)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
            child: PText(
              title: res ?? "",
              size: PSize.small,
              fontColor: Constants.red1,
              fontWeight: FontWeight.w400,
            ),
          ),
      ],
    );
  }

  /// Only owns a [Form] when given a [PTextField.formKey]; otherwise the field
  /// registers with the screen's own Form, so its validate() covers it.
  Widget _wrapInForm(Widget child) =>
      widget.formKey == null ? child : Form(key: widget.formKey, child: child);
}
