import 'package:flutter/widgets.dart';

import '../widgets/ios_glass.dart';
import 'app_palette.dart';
import 'home_look.dart';
import 'text_size.dart';

/// Sizes and colours of the posts in the feed: takes, topics and lists share
/// one set, so they read as one family. See "Posts" in docs/brand.md.
abstract final class PostLook {
  static const padding = EdgeInsets.only(top: 24, bottom: 28);

  /// The air over and under a post: less inside a card, which has a ground of
  /// its own.
  static EdgeInsets paddingOf(BuildContext context) => isGlassPhone(context)
      ? const EdgeInsets.symmetric(vertical: 16)
      : isGlassLook(context)
          ? const EdgeInsets.symmetric(vertical: 22)
          : padding;

  static const posterWidth = 120.0;
  static const posterHeight = 180.0;
  static const posterRadius = 12.0;

  /// Beside the words of a post that has a picture of its own: about as high
  /// as a title and a line, so the picture starts right under both.
  static const smallPosterWidth = 56.0;
  static const smallPosterHeight = 84.0;

  /// Between a poster and the words beside it.
  static const posterGap = 20.0;

  static Color get divider => themed(const Color(0xFF222222), HomeLook.line);
  static Color get _quiet =>
      themed(const Color(0xFF8A8A8A), const Color(0xFF6A675F));

  static TextStyle get name => HomeLook.text(13,
      weight: FontWeight.w500,
      color: themed(const Color(0xFFD0D0D0), const Color(0xFF1F1E1B)));

  /// The time of a post, the number of films in a list.
  static TextStyle get detail => HomeLook.text(13, color: _quiet);

  /// The film over a topic's title.
  static TextStyle get label =>
      HomeLook.text(13, weight: FontWeight.w500, color: _quiet);

  /// The film of a take, the title of a topic, the name of a list.
  static TextStyle get title => HomeLook.text(17,
      weight: FontWeight.w500,
      color: themed(const Color(0xFFEDEDED), const Color(0xFF1F1E1B)),
      height: 1.35);

  /// What someone thinks of a film: the brightest text to read.
  static TextStyle get review => HomeLook.text(16,
      color: themed(const Color(0xFFE4E4E4), const Color(0xFF2A2926)),
      height: 1.6);

  /// The text under a topic's title.
  static TextStyle get body => HomeLook.text(16,
      color: themed(const Color(0xFFB8B8B8), const Color(0xFF55524C)),
      height: 1.6);
}

/// Draws the text of a post at the sizes [PostLook] names, whatever the page
/// around it does to its own. The person's text size still applies.
class PostTextSize extends StatelessWidget {
  const PostTextSize({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: asWritten(MediaQuery.textScalerOf(context))),
        child: child,
      );
}
