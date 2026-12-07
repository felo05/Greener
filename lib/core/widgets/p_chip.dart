import 'package:greener/core/constants/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'p_text.dart';

enum PChipSize {
  chipCaption,
  chipXS,
  chipSM,
  chipMD,
  chipLG,
}

class PChip extends StatefulWidget {
  final void Function()? onDelete;
  final int id;
  final Color bgColor;
  final Color textColor;
  final Color? borderColor;
  final double? borderRadius;
  final String name;
  final PChipSize size;
  final EdgeInsets? margin;
  final Widget? leadingWidget;
  final int? maxLines;
  const PChip(
      {super.key,
      this.onDelete,
      required this.id,
      required this.name,
      this.bgColor = Constants.white,
      this.textColor = Constants.gray700,
      this.borderColor,
      this.size = PChipSize.chipMD,
      this.margin,
      this.maxLines,
      this.borderRadius,
      this.leadingWidget});

  @override
  State<PChip> createState() => _PChipState();
}

class _PChipState extends State<PChip> {
  @override
  Widget build(BuildContext context) {
    // A fixed height only fits a single line, so let the chip size to its
    // content whenever it's allowed to wrap onto multiple lines.
    final bool canWrap = (widget.maxLines ?? 1) > 1;
    return Container(
      height: canWrap
          ? null
          : widget.size == PChipSize.chipCaption
              ? 18
              : widget.size == PChipSize.chipXS
                  ? 20.h
                  : widget.size == PChipSize.chipMD
                      ? 24.h
                      : 28.h,
      key: ValueKey(widget.id),
      margin: widget.margin ?? EdgeInsets.symmetric(vertical: 8.h),
      padding: widget.size == PChipSize.chipCaption
          ? EdgeInsets.symmetric(horizontal: 6, vertical: 2)
          : EdgeInsets.symmetric(horizontal: 8.w, vertical: 4),
      decoration: BoxDecoration(
        color: widget.bgColor,
        borderRadius: BorderRadius.circular(widget.borderRadius ?? 6.r),
        border: Border.all(
            color: widget.borderColor ?? Constants.gray300, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (widget.leadingWidget != null) ...[
            widget.leadingWidget!,
            SizedBox(width: 4.w),
          ],
          Flexible(
            child: PText(
              title: widget.name,
              size: widget.size == PChipSize.chipCaption
                  ? PSize.caption
                  : widget.size == PChipSize.chipXS
                      ? PSize.textXS
                      : PSize.textSM,
              fontWeight: FontWeight.w500,
              fontColor: widget.textColor,
              lineHeight: 1,
              maxLines: widget.maxLines,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (widget.onDelete != null) ...[
            SizedBox(width: 6.w),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onDelete != null
                  ? () {
                      widget.onDelete?.call();
                    }
                  : null,
              child: const Icon(
                Icons.close,
                size: 16,
                color: Constants.gray400,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
