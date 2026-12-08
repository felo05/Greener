import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Plain text that is cut to [maxLines] with an inline "Show more" link,
/// and shows the whole text with a "Show less" link once expanded.
class PExpandableText extends StatefulWidget {
  final String text;
  final TextStyle textStyle;
  final int maxLines;
  final Color linkColor;

  /// Defaults to the translated "Show more" / "Show less".
  final String? showMoreLabel;
  final String? showLessLabel;

  const PExpandableText({
    super.key,
    required this.text,
    required this.textStyle,
    this.maxLines = 4,
    required this.linkColor,
    this.showMoreLabel,
    this.showLessLabel,
  });

  @override
  State<PExpandableText> createState() => _PExpandableTextState();
}

class _PExpandableTextState extends State<PExpandableText> {
  static const _ellipsis = '… ';

  String get _showMore => widget.showMoreLabel ?? 'common.show_more'.tr();
  String get _showLess => widget.showLessLabel ?? 'common.show_less'.tr();

  bool _expanded = false;
  late final TapGestureRecognizer _toggleRecognizer = TapGestureRecognizer()
    ..onTap = () => setState(() => _expanded = !_expanded);

  @override
  void didUpdateWidget(PExpandableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _expanded = false;
  }

  @override
  void dispose() {
    _toggleRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text.trim();
    if (text.isEmpty) return const SizedBox.shrink();

    final style = DefaultTextStyle.of(context).style.merge(widget.textStyle);
    final linkStyle =
        style.copyWith(color: widget.linkColor, fontWeight: FontWeight.w500);
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(builder: (context, constraints) {
      final maxWidth = constraints.maxWidth;

      final fullPainter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: textDirection,
        textScaler: textScaler,
        maxLines: widget.maxLines,
      )..layout(maxWidth: maxWidth);

      // Fits within maxLines: no toggle needed.
      if (!fullPainter.didExceedMaxLines) {
        fullPainter.dispose();
        return SelectionArea(child: Text(text, style: style));
      }

      final InlineSpan body;
      if (_expanded) {
        body = TextSpan(text: '$text ', style: style);
      } else {
        // Leave room at the end of the last visible line for "… Show more".
        final linkPainter = TextPainter(
          text: TextSpan(children: [
            TextSpan(text: _ellipsis, style: style),
            TextSpan(text: _showMore, style: linkStyle),
          ]),
          textDirection: textDirection,
          textScaler: textScaler,
        )..layout();

        final position = fullPainter.getPositionForOffset(
          Offset(
            textDirection == TextDirection.rtl
                ? linkPainter.width
                : maxWidth - linkPainter.width,
            fullPainter.height,
          ),
        );
        final cut =
            (fullPainter.getOffsetBefore(position.offset) ?? position.offset)
                .clamp(0, text.length);
        linkPainter.dispose();

        body = TextSpan(
            text: '${text.substring(0, cut).trimRight()}$_ellipsis',
            style: style);
      }
      fullPainter.dispose();

      return SelectionArea(
        child: Text.rich(
          TextSpan(children: [
            body,
            TextSpan(
              text: _expanded ? _showLess : _showMore,
              style: linkStyle,
              recognizer: _toggleRecognizer,
            ),
          ]),
        ),
      );
    });
  }
}
