import 'package:flutter/material.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';

/// The top of a page on iPhone that has pictures of its own: a film's poster
/// or a collection's, edge to edge, fading into the page, with what it is and
/// what to do with it over their foot.
class FilmIosHero extends StatelessWidget {
  const FilmIosHero({
    super.key,
    required this.poster,
    required this.title,
    required this.details,
    this.primary,
    this.actions = const [],
    this.note,
    this.height,
    this.afterPoster = false,
  });

  /// Fills the artwork's box.
  final Widget poster;
  final Widget title;

  /// Year, running time, genres and the like, under the title.
  final List<Widget> details;
  final Widget? primary;
  final List<Widget> actions;

  /// A line under the actions, about one of them.
  final Widget? note;

  /// Of the artwork; a tall poster's when left out.
  final double? height;

  /// The poster grows into place from the page before, over what is written
  /// here: that comes in once it has landed.
  final bool afterPoster;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final art = (height ?? size.width * 1.3).clamp(0.0, size.height * .66);
    final page = HomeLook.background;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRect(
      clipper: const OpenTopClip(),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: art,
            child: IosStretch(
              height: art,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  poster,
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          // The clock stays readable: white on a bright picture,
                          // and black on a dark one, which needs more.
                          page.withValues(alpha: dark ? .5 : .78),
                          page.withValues(alpha: 0),
                          page.withValues(alpha: 0),
                          page.withValues(alpha: .8),
                          page,
                        ],
                        stops: const [0, .24, .42, .76, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            // The title starts where the artwork has begun to fade.
            padding: EdgeInsets.fromLTRB(20, art * .74, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IosAppear(afterPage: afterPoster, child: Center(child: title)),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: details,
                  ),
                ],
                if (primary case final primary?) ...[
                  const SizedBox(height: 16),
                  IosAppear(index: 2, afterPage: afterPoster, child: primary),
                ],
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (index, action) in actions.indexed)
                        Expanded(
                            child: IosAppear(
                                index: 3 + index,
                                afterPage: afterPoster,
                                child: action)),
                    ],
                  ),
                  if (note case final note?) note,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A round button with its name under it.
class FilmIosAction extends StatelessWidget {
  const FilmIosAction({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
    this.on = false,
  });

  final IconData icon;
  final String text;
  final VoidCallback? onTap;
  final bool on;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 16,
        label: text,
        selected: on,
        builder: (context, _) => Opacity(
          opacity: onTap == null ? .4 : 1,
          child: Column(
            children: [
              IosBurst(
                on: on,
                color: HomeLook.accent,
                size: 96,
                child: AnimatedContainer(
                  duration: calmMotion(const Duration(milliseconds: 280)),
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? HomeLook.accent : HomeLook.soft,
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: on ? HomeLook.onAccent : HomeLook.ink,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              ExcludeSemantics(
                child: Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.3),
                  style: HomeLook.text(12,
                      weight: FontWeight.w500,
                      color: HomeLook.muted,
                      height: 1.2),
                ),
              ),
            ],
          ),
        ),
      );
}
