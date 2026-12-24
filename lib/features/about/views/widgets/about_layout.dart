import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/layout/window_size.dart';
import '../../../../core/routing/app_address.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../pro/views/pro_pricing_screen.dart';
import '../new_here_page.dart';
import '../our_story_page.dart';
import '../privacy_page.dart';

/// The pages about BFilm itself. Everyone can read them, signed in or not.
enum AboutPage {
  newHere(AppAddress.newHere),
  story(AppAddress.story),
  privacy(AppAddress.privacy);

  const AboutPage(this.address);

  final String address;

  String label(AppLocalizations l10n) => switch (this) {
        newHere => l10n.aboutNewHere,
        story => l10n.aboutStory,
        privacy => l10n.aboutPrivacy,
      };

  void open(BuildContext context) => unawaited(Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => switch (this) {
            newHere => const NewHerePage(),
            story => const OurStoryPage(),
            privacy => const PrivacyPage(),
          },
        ),
      ));
}

/// Links to the pages about BFilm, as small quiet words.
class AboutLinks extends StatelessWidget {
  const AboutLinks({super.key, this.except, this.oneLine = false});

  /// The page these links stand on.
  final AboutPage? except;

  /// Smaller and never wrapped, for the narrow column beside the feed.
  final bool oneLine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = oneLine ? 12.0 : 13.0;
    final links = [
      AboutLink(
        key: const ValueKey('calm-pro-link'),
        text: l10n.proLabel,
        size: size,
        onTap: () => unawaited(openProPricing(context)),
      ),
      for (final page in AboutPage.values)
        if (page != except)
          AboutLink(
            key: ValueKey('about-${page.name}'),
            text: page.label(l10n),
            size: size,
            onTap: () => page.open(context),
          ),
    ];
    if (!oneLine) return Wrap(spacing: 18, children: links);
    // Longer languages shrink a little before they would wrap.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(spacing: 14, children: links),
      ),
    );
  }
}

class AboutLink extends StatelessWidget {
  const AboutLink({
    super.key,
    required this.text,
    required this.onTap,
    this.size = 13,
  });

  final String text;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 8,
        builder: (context, hovered) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              text,
              style: HomeLook.text(size,
                  color: hovered ? HomeLook.ink : HomeLook.muted),
            ),
          ),
        ),
      );
}

/// The frame of a page about BFilm: the way back, its content, then the
/// other pages.
class AboutLayout extends StatelessWidget {
  const AboutLayout({
    super.key,
    required this.page,
    required this.maxWidth,
    required this.children,
  });

  final AboutPage page;
  final double maxWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final wide = WindowSizeClass.of(context).hasSideNav;
    return Scaffold(
      backgroundColor: HomeLook.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, wide ? 16 : 4, 20, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CalmPill(
                      key: const ValueKey('about-back'),
                      icon: AppIcons.backFor(context),
                      label: context.l10n.profileBack,
                      tooltip: context.l10n.profileBack,
                      onTap: () => Navigator.maybePop(context),
                    ),
                  ),
                  SizedBox(height: wide ? 24 : 12),
                  ...children,
                  const SizedBox(height: 64),
                  Divider(height: 1, color: HomeLook.line),
                  const SizedBox(height: 8),
                  AboutLinks(except: page),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A page's own heading, larger than the app's: these pages are read.
class AboutTitle extends StatelessWidget {
  const AboutTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => Semantics(
          header: true,
          child: Text(
            text,
            style: HomeLook.text(
              constraints.maxWidth >= 560 ? 38 : 27,
              weight: FontWeight.w700,
              color: HomeLook.ink,
              height: 1.08,
              tracking: -.035,
            ),
          ),
        ),
      );
}
