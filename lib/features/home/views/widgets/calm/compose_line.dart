import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/layout/window_size.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../take_summary_card.dart' show TakeAvatar;
import 'calm_controls.dart';

/// A line that opens a form: the viewer, a few words and Post. All of it is
/// one button. "What's new?" on Explore, "Share your take" on a film.
class ComposeLine extends StatelessWidget {
  const ComposeLine({
    super.key,
    required this.text,
    required this.onTap,
    this.name,
    this.avatarUrl,
  });

  final String text;
  final VoidCallback onTap;

  /// Nobody for guests.
  final String? name;
  final String? avatarUrl;

  /// The glass look: one capsule, as its search fields are, with a pencil for
  /// Post.
  Widget _capsule({required bool wide}) => CalmTap(
        key: const ValueKey('compose-line'),
        onTap: onTap,
        radius: 28,
        label: text,
        builder: (context, hovered) => ExcludeSemantics(
          child: AnimatedContainer(
            duration: calmMotion(HomeLook.hover),
            constraints: BoxConstraints(minHeight: wide ? 58 : 50),
            padding: EdgeInsetsDirectional.fromSTEB(
                wide ? 9 : 7, 5, wide ? 22 : 16, 5),
            decoration: BoxDecoration(
              color: hovered ? HomeLook.fillHover : HomeLook.fill,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(
              children: [
                WriterFace(name: name, url: avatarUrl, size: wide ? 40 : 34),
                SizedBox(width: wide ? 14 : 12),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(16, color: HomeLook.muted),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(CupertinoIcons.square_pencil,
                    size: 21, color: HomeLook.accent),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (isGlassLook(context)) {
      return _capsule(wide: WindowSizeClass.of(context).hasSideNav);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: HomeLook.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: CalmTap(
          key: const ValueKey('compose-line'),
          onTap: onTap,
          label: text,
          builder: (context, hovered) => ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  WriterFace(name: name, url: avatarUrl, size: 40),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeLook.text(17, color: HomeLook.muted),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Gives way when the text is very large.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: 40,
                      maxWidth: MediaQuery.sizeOf(context).width * .45,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: hovered ? HomeLook.soft : null,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: HomeLook.line, width: 1.5),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        child: Center(
                          widthFactor: 1,
                          heightFactor: 1,
                          child: Text(
                            l10n.homePost,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HomeLook.text(
                              15,
                              weight: FontWeight.w500,
                              color: HomeLook.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The photo of whoever is about to write; a plain figure for guests.
class WriterFace extends StatelessWidget {
  const WriterFace({super.key, this.name, this.url, required this.size});

  final String? name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (name case final name?) {
      return TakeAvatar(name: name, url: url, size: size);
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: HomeLook.soft, shape: BoxShape.circle),
      child: Icon(BootstrapIcons.person, size: size / 2, color: HomeLook.muted),
    );
  }
}
