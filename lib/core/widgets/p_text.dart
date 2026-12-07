import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/constants.dart';

/// Helper function to get TextStyle matching PText approach
/// This function provides consistent text styling that matches the PText widget
TextStyle getPTextStyle(PSize size,
    {Color? color, FontWeight? fontWeight, double? lineHeight}) {
  final textStyle = getTextStyle(size);
  return TextStyle(
    overflow: TextOverflow.ellipsis,
    fontSize: textStyle.fontSize,
    height: lineHeight ?? (textStyle.lineHeight / textStyle.fontSize),
    color: color,
    fontWeight: fontWeight ?? FontWeight.w500,
    fontFeatures: [FontFeature.stylisticSet(1)],
    fontFamily: 'Poppins',
  );
}

final RegExp _pTextUrlRegexp = RegExp(
  r'https?:\/\/[^\s<>"{}|\\^`\[\]]+|www\.[^\s<>"{}|\\^`\[\]]+',
  caseSensitive: false,
);

String _pTextNormalizeLaunchUrl(String matched) {
  String url = matched;
  while (url.isNotEmpty && '.,;:!?)]}'.contains(url[url.length - 1])) {
    url = url.substring(0, url.length - 1);
  }
  final String lower = url.toLowerCase();
  if (!lower.startsWith('http://') && !lower.startsWith('https://')) {
    url = 'https://$url';
  }
  return url;
}

Future<void> _pTextOpenUrl(String url) async {
  final Uri? uri = Uri.tryParse(url);
  if (uri != null && await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _PTextRichLinks extends StatefulWidget {
  const _PTextRichLinks({
    required this.title,
    required this.textAlign,
    required this.baseStyle,
    required this.linkColor,
    this.maxLines,
    this.overflow,
    this.highlightRanges = const <(int, int)>[],
    this.highlightColor,
    this.highlightTextColor,
  });

  final String title;
  final TextAlign textAlign;
  final TextStyle baseStyle;
  final Color linkColor;
  final int? maxLines;
  final TextOverflow? overflow;

  /// Half-open ranges of [title] to wash in [highlightColor] â€” search matches.
  /// Empty on every non-search render, which is when this walks URLs only.
  final List<(int, int)> highlightRanges;
  final Color? highlightColor;

  /// Foreground for the washed spans. Null leaves them in the base colour, which
  /// is right wherever the two already contrast; a light body over a pale wash
  /// (white text on a dark bubble) has to override it or the match disappears.
  final Color? highlightTextColor;

  @override
  State<_PTextRichLinks> createState() => _PTextRichLinksState();
}

class _PTextRichLinksState extends State<_PTextRichLinks> {
  /// (start, end, recognizer) per URL match in [widget.title].
  final List<(int, int, TapGestureRecognizer)> _urlRanges =
      <(int, int, TapGestureRecognizer)>[];

  @override
  void initState() {
    super.initState();
    _rebuildRecognizers();
  }

  @override
  void didUpdateWidget(covariant _PTextRichLinks oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.title != widget.title) {
      _rebuildRecognizers();
    }
  }

  @override
  void dispose() {
    for (final (_, _, TapGestureRecognizer r) in _urlRanges) {
      r.dispose();
    }
    super.dispose();
  }

  void _rebuildRecognizers() {
    for (final (_, _, TapGestureRecognizer r) in _urlRanges) {
      r.dispose();
    }
    _urlRanges.clear();
    final String text = widget.title;
    for (final RegExpMatch match in _pTextUrlRegexp.allMatches(text)) {
      final String raw = text.substring(match.start, match.end);
      final String target = _pTextNormalizeLaunchUrl(raw);
      final TapGestureRecognizer recognizer = TapGestureRecognizer()
        ..onTap = () => _pTextOpenUrl(target);
      _urlRanges.add((match.start, match.end, recognizer));
    }
  }

  /// The highlight ranges, clipped to [widget.title] and stripped of empties.
  ///
  /// The query and the text reach this widget on separate rebuild paths, so a
  /// range can briefly outlive the string it was measured against. Clipping here
  /// is what keeps that a missing highlight rather than a `RangeError` from
  /// `substring`.
  List<(int, int)> get _safeHighlights {
    final Color? color = widget.highlightColor;
    if (color == null || widget.highlightRanges.isEmpty) {
      return const <(int, int)>[];
    }
    final int len = widget.title.length;
    final List<(int, int)> out = <(int, int)>[];
    for (final (int s, int e) in widget.highlightRanges) {
      final int start = s.clamp(0, len);
      final int end = e.clamp(start, len);
      if (end > start) out.add((start, end));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final String text = widget.title;
    final List<(int, int)> highlights = _safeHighlights;

    // Both range sets are walked over one cursor rather than one after the other,
    // so a match that falls inside a link keeps the link's recognizer *and* gains
    // the wash. Cutting the string at every boundary of either set is what makes
    // the two independent.
    final List<int> cuts = <int>{
      0,
      text.length,
      for (final (int s, int e, _) in _urlRanges) ...<int>[s, e],
      for (final (int s, int e) in highlights) ...<int>[s, e],
    }.where((int i) => i >= 0 && i <= text.length).toList()
      ..sort();

    final List<InlineSpan> children = <InlineSpan>[];
    for (int i = 0; i < cuts.length - 1; i++) {
      final int from = cuts[i];
      final int to = cuts[i + 1];
      if (to <= from) continue;
      // A segment is wholly inside or wholly outside each range, since every
      // range boundary is a cut point â€” so testing its first character is enough.
      TapGestureRecognizer? recognizer;
      for (final (int s, int e, TapGestureRecognizer r) in _urlRanges) {
        if (from >= s && from < e) {
          recognizer = r;
          break;
        }
      }
      bool isMatch = false;
      for (final (int s, int e) in highlights) {
        if (from >= s && from < e) {
          isMatch = true;
          break;
        }
      }
      TextStyle style = widget.baseStyle;
      if (recognizer != null) {
        style = style.copyWith(
          color: widget.linkColor,
          decoration: TextDecoration.underline,
          decorationColor: widget.linkColor,
        );
      }
      if (isMatch) {
        style = style.copyWith(
          backgroundColor: widget.highlightColor,
          color: widget.highlightTextColor ?? style.color,
        );
      }
      children.add(TextSpan(
          text: text.substring(from, to),
          style: style,
          recognizer: recognizer));
    }
    if (children.isEmpty) {
      children.add(TextSpan(text: text, style: widget.baseStyle));
    }
    return Text.rich(
      TextSpan(children: children),
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
      overflow: widget.overflow ?? TextOverflow.clip,
    );
  }
}

class PText extends StatelessWidget {
  final String title;
  final String? fontFamily;
  final PSize? size;
  final TextDecoration? decoration;
  final FontWeight fontWeight;
  final FontStyle? fontStyle;
  final Color fontColor;
  final int? maxLines;
  final int? maxLength;
  final TextOverflow? overflow;
  final TextAlign? alignText;
  final double? lineHeight, customFontSize;
  final bool makeLinksClickable;

  /// Half-open ranges of [title] to wash in [highlightColor] â€” the search-match
  /// emphasis. Both default to inert, so every existing call site renders exactly
  /// as before.
  final List<(int, int)> highlightRanges;
  final Color? highlightColor;

  /// Foreground for the washed spans â€” see [_PTextRichLinks.highlightTextColor].
  final Color? highlightTextColor;

  const PText({
    super.key,
    required this.title,
    this.size,
    this.fontColor = Constants.white,
    this.fontWeight = FontWeight.w600,
    this.fontStyle,
    this.maxLength,
    this.overflow,
    this.lineHeight,
    this.maxLines,
    this.decoration = TextDecoration.none,
    this.alignText,
    this.fontFamily,
    this.customFontSize,
    this.makeLinksClickable = false,
    this.highlightRanges = const <(int, int)>[],
    this.highlightColor,
    this.highlightTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle =
        size != null ? getTextStyle(size!) : getTextStyle(PSize.textMD);
    final double fontSize = customFontSize ?? textStyle.fontSize;
    final double effectiveLineHeight =
        lineHeight ?? (textStyle.lineHeight / textStyle.fontSize);
    final bool truncated = maxLength != null && title.length > maxLength!;
    final bool highlightsUsable = highlightRanges.isNotEmpty && !truncated;
    final TextStyle effectiveStyle = TextStyle(
      fontWeight: fontWeight,
      fontSize: fontSize,
      color: fontColor,
      height: effectiveLineHeight,
      decoration: decoration,
      fontFamily: fontFamily ?? 'Poppins',
      fontStyle: fontStyle,
      fontFeatures: <FontFeature>[FontFeature.stylisticSet(1)],
      overflow: overflow,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(
          child: Directionality(
            textDirection: TextDirection.ltr,
            // Truncating shifts every offset past the cut, so a truncated string
            // gives up its highlights rather than misplacing them.
            child: makeLinksClickable ||
                    (highlightsUsable && highlightColor != null)
                ? _PTextRichLinks(
                    title: title,
                    textAlign: alignText ?? TextAlign.start,
                    baseStyle: effectiveStyle,
                    linkColor: Constants.brand600,
                    maxLines: maxLines,
                    overflow: overflow,
                    highlightRanges: highlightsUsable
                        ? highlightRanges
                        : const <(int, int)>[],
                    highlightColor: highlightColor,
                    highlightTextColor: highlightTextColor,
                  )
                : Text(
                    maxLength != null && title.length > maxLength!
                        ? '${title.substring(0, maxLength)}â€¦'
                        : title,
                    textAlign: alignText ?? TextAlign.start,
                    style: effectiveStyle,
                    maxLines: maxLines,
                  ),
          ),
        ),
      ],
    );
  }
}

/// Shows [title] in at most [maxLines] lines without cutting it: when the text
/// needs more lines at the available width, it is laid out wider and scaled down
/// with a [FittedBox] until it fits.
class PFitText extends StatelessWidget {
  final String title;
  final PSize size;
  final Color fontColor;
  final FontWeight fontWeight;
  final int maxLines;

  const PFitText({
    super.key,
    required this.title,
    required this.size,
    required this.fontColor,
    this.fontWeight = FontWeight.w400,
    this.maxLines = 2,
  });

  @override
  Widget build(BuildContext context) {
    final PText text = PText(
        title: title, size: size, fontColor: fontColor, fontWeight: fontWeight);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;
        if (!maxWidth.isFinite || title.isEmpty) return text;
        final TextStyle style =
            getPTextStyle(size, color: fontColor, fontWeight: fontWeight);
        bool fits(double width) {
          final TextPainter painter = TextPainter(
            text: TextSpan(text: title, style: style),
            textDirection: TextDirection.ltr,
            maxLines: maxLines,
          )..layout(maxWidth: width);
          final bool ok = !painter.didExceedMaxLines;
          painter.dispose();
          return ok;
        }

        if (fits(maxWidth)) return text;
        // Smallest layout width that keeps the text within maxLines.
        double low = maxWidth;
        double high = maxWidth * 4;
        for (int i = 0; i < 12; i++) {
          final double mid = (low + high) / 2;
          if (fits(mid)) {
            high = mid;
          } else {
            low = mid;
          }
        }
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(width: high, child: text),
        );
      },
    );
  }
}
