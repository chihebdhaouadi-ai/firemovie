import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' as intl show Bidi;

/// The way somebody's own words run, whatever the language of the app: an
/// English sentence keeps its full stop at its end on an Arabic page.
TextDirection directionOf(String words) =>
    intl.Bidi.detectRtlDirectionality(words)
        ? TextDirection.rtl
        : TextDirection.ltr;

/// Somebody's own words. They run their own way, and start where the page does.
class OwnWords extends StatelessWidget {
  const OwnWords(this.words, {super.key, this.style, this.maxLines});

  final String words;
  final TextStyle? style;

  /// What does not fit ends in dots.
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
        words,
        style: style,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        textDirection: directionOf(words),
        textAlign: Directionality.of(context) == TextDirection.rtl
            ? TextAlign.right
            : TextAlign.left,
      );
}
