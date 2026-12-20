import 'package:flutter/material.dart';

import '../../../../core/widgets/luxe_palette.dart';
import '../../domain/take.dart';
import '../../domain/take_skin.dart';
import 'take_skin_background.dart';

/// A take's own words as every list and page shows them: its title (when it
/// has one) above its text, drawn on the card skin its author picked.
///
/// Each place keeps its own way of showing the text ([body]: folded, with
/// "See more", translatable…); this adds the title and the skin around it so
/// a post looks the same wherever it appears.
class TakeTextBlock extends StatelessWidget {
  const TakeTextBlock({
    super.key,
    required this.take,
    this.body,
    this.titleStyle,
    this.titleMaxLines,
    this.gap = 6,
    this.skinPadding = const EdgeInsets.fromLTRB(14, 12, 14, 14),
    this.skinRadius = const BorderRadius.all(Radius.circular(16)),
    this.plainWrapper,
    this.sceneInset = true,
  });

  final Take take;

  /// The take's text. Null when it has none (a title-only topic).
  final Widget? body;

  final TextStyle? titleStyle;
  final int? titleMaxLines;

  /// Space between the title and the text.
  final double gap;

  final EdgeInsetsGeometry skinPadding;
  final BorderRadius skinRadius;

  /// Decoration for the normal skin, such as a quote rule (skinned takes
  /// draw their own background instead).
  final Widget Function(Widget child)? plainWrapper;

  /// See [TakeSkinBackground.sceneInset]: off for compact cards.
  final bool sceneInset;

  @override
  Widget build(BuildContext context) {
    final title = take.title.trim();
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

    if (take.skin == TakeSkin.normal) {
      return plainWrapper?.call(text) ?? text;
    }
    return TakeSkinBackground(
      key: ValueKey('take-skin-${take.id}'),
      skin: take.skin,
      padding: skinPadding,
      borderRadius: skinRadius,
      sceneInset: sceneInset,
      child: SizedBox(width: double.infinity, child: text),
    );
  }
}
