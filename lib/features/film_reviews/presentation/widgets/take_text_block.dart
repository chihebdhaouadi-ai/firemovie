import 'package:flutter/material.dart';

import '../../../../core/widgets/luxe_palette.dart';
import '../../domain/take.dart';

/// A take's own words as every list and page shows them: its title (when it
/// has one) above its text.
///
/// Each place keeps its own way of showing the text ([body]: folded, with
/// "See more", translatable…).
class TakeTextBlock extends StatelessWidget {
  const TakeTextBlock({
    super.key,
    required this.take,
    this.body,
    this.titleStyle,
    this.titleMaxLines,
    this.gap = 6,
    this.plainWrapper,
    this.title,
  });

  /// Shown for the take's own title, such as its translation.
  final String? title;

  final Take take;

  /// The take's text. Null when it has none (a title-only topic).
  final Widget? body;

  final TextStyle? titleStyle;
  final int? titleMaxLines;

  /// Space between the title and the text.
  final double gap;

  /// Decoration around both, such as a quote rule.
  final Widget Function(Widget child)? plainWrapper;

  @override
  Widget build(BuildContext context) {
    final title = (this.title ?? take.title).trim();
    final body = this.body;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: body == null ? 0 : gap),
            child: Text(
              title,
              key: ValueKey('take-title-${take.id}'),
              maxLines: titleMaxLines,
              overflow: titleMaxLines == null ? null : TextOverflow.ellipsis,
              style: titleStyle ??
                  TextStyle(
                    color: LuxeColors.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
            ),
          ),
        if (body != null) body,
      ],
    );

    return plainWrapper?.call(text) ?? text;
  }
}
