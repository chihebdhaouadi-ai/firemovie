import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/theme/app_theme.dart' show AppFonts;
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/bee_portrait.dart';
import '../../home/views/explore_link.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import 'widgets/about_layout.dart';
import 'widgets/ten_feelings.dart';

/// Why BFilm exists, told by the two people who made it.
class OurStoryPage extends StatelessWidget implements AddressedPage {
  const OurStoryPage({super.key});

  @override
  String get address => AppAddress.story;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget words(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Text(text, style: HomeLook.text(19, height: 1.6)),
        );
    Widget loud(String text) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 40),
          child: Text(
            text,
            style: HomeLook.text(24,
                weight: FontWeight.w600,
                color: HomeLook.ink,
                height: 1.25,
                tracking: -.025),
          ),
        );
    return AboutLayout(
      page: AboutPage.story,
      maxWidth: 720,
      children: [
        AboutTitle(l10n.ourStoryTitle),
        const SizedBox(height: 32),
        const TenFeelings(),
        const SizedBox(height: 56),
        words(l10n.ourStoryTalk),
        words(l10n.ourStoryNumber),
        loud(l10n.ourStoryScore),
        words(l10n.ourStoryQuestion),
        words(l10n.ourStoryPlace),
        words(l10n.ourStoryBuilt),
        const SizedBox(height: 26),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BeePortrait(
              size: 88,
              look: BeeLook(
                prop: BeeProp.clapper,
                backdrop: BeeBackdrop.sage,
              ),
            ),
            const SizedBox(width: 22),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(l10n.ourStoryBeeTitle,
                        style: HomeLook.text(20,
                            weight: FontWeight.w600,
                            color: HomeLook.ink,
                            tracking: -.015)),
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.ourStoryBee,
                      style: HomeLook.text(17, height: 1.55)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 72),
        // Last on the screen, like the end title.
        LayoutBuilder(
          builder: (context, constraints) => Text(
            l10n.ourStoryEnd,
            style: TextStyle(
              fontFamily: AppFonts.display,
              fontSize: (constraints.maxWidth * .078).clamp(26.0, 52.0),
              fontWeight: FontWeight.w700,
              height: 1.22,
              letterSpacing: -.5,
              color: HomeLook.ink,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(l10n.ourStorySigned,
            style: HomeLook.text(17, color: HomeLook.muted)),
        const SizedBox(height: 32),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            CalmPill(
              key: const ValueKey('story-explore'),
              text: l10n.homeSeeDiscussions,
              tone: CalmPillTone.accent,
              onTap: () => openExplore(context),
            ),
            CalmPill(
              text: l10n.aboutNewHere,
              tone: CalmPillTone.soft,
              onTap: () => AboutPage.newHere.open(context),
            ),
          ],
        ),
      ],
    );
  }
}
