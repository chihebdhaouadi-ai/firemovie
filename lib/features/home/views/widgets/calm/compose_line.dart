import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
                      style: HomeLook.text(16, color: HomeLook.muted),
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
                              weight: FontWeight.w600,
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
