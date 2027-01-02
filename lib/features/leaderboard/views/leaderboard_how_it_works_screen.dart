import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../film_reviews/presentation/widgets/post_tag.dart';
import '../../home/views/widgets/calm/titled_page.dart';

/// Explains how the reviewer ranking works.
class LeaderboardHowItWorksScreen extends StatelessWidget {
  const LeaderboardHowItWorksScreen({super.key});

  /// The glass look: each part is one ground of rows.
  Widget _glass(BuildContext context) {
    final l10n = context.l10n;
    // The lines between rows start under the words, past a picture as wide
    // as [leading].
    Widget group(double leading, List<Widget> rows) => IosGroup(
          indent: _GlassRow.side(context) +
              (leading == 0 ? 0 : leading + _GlassRow.gap(context)),
          children: rows,
        );
    return TitledPage(
      title: l10n.leaderboardHowItWorks,
      maxWidth: PageWidth.main,
      slivers: [
        SliverList.list(children: [
          _Title(text: l10n.howRankingTitle, first: true),
          group(34, [
            for (final (index, (title, body)) in [
              (l10n.howStep1Title, l10n.howStep1Body),
              (l10n.howStep2Title, l10n.howStep2Body),
              (l10n.howStep3Title, l10n.howStep3Body),
            ].indexed)
              _GlassRow(
                leading: Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: HomeLook.accent, shape: BoxShape.circle),
                  child: Text('${index + 1}',
                      style: HomeLook.text(16,
                          weight: FontWeight.w600, color: HomeLook.onAccent)),
                ),
                title: title,
                body: body,
              ),
          ]),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final label in [
                l10n.badgeWellArguedTitle,
                l10n.badgeChangedMindTitle,
                l10n.badgeDisagreeTitle,
              ])
                PostTag(label),
            ],
          ),
          const SizedBox(height: 18),
          for (final note in [
            l10n.howNoteReset,
            l10n.howNoteOncePerReview,
            l10n.howNoteTie,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(note,
                  style: HomeLook.text(15, color: HomeLook.muted, height: 1.5)),
            ),
        ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isGlassLook(context)) return _glass(context);
    final l10n = context.l10n;
    final tokens = context.tokens;

    final parts = <Widget>[
      _Title(text: l10n.howRankingTitle),
      _Step(number: 1, title: l10n.howStep1Title, body: l10n.howStep1Body),
      _Step(number: 2, title: l10n.howStep2Title, body: l10n.howStep2Body),
      _Step(number: 3, title: l10n.howStep3Title, body: l10n.howStep3Body),
      SizedBox(height: tokens.spaceMd),
      Wrap(
        spacing: tokens.spaceSm,
        runSpacing: tokens.spaceSm,
        children: [
          _ReactionChip(label: l10n.badgeWellArguedTitle),
          _ReactionChip(label: l10n.badgeChangedMindTitle),
          _ReactionChip(label: l10n.badgeDisagreeTitle),
        ],
      ),
      SizedBox(height: tokens.spaceMd),
      _Note(text: l10n.howNoteReset),
      _Note(text: l10n.howNoteOncePerReview),
      _Note(text: l10n.howNoteTie),
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(l10n.leaderboardHowItWorks),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: tokens.maxContentWidth),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              tokens.spaceLg,
              tokens.spaceSm,
              tokens.spaceLg,
              tokens.spaceXl,
            ),
            children: parts,
          ),
        ),
      ),
    );
  }
}

/// What a part of this page lies on.
BoxDecoration _ground(BuildContext context) => BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(context.tokens.radiusLg),
    );

/// A row of a part: a number, what it is and what it asks.
class _GlassRow extends StatelessWidget {
  const _GlassRow({required this.title, this.leading, this.body});

  final String title;
  final Widget? leading;
  final String? body;

  static double side(BuildContext context) => isGlassPhone(context) ? 16 : 22;
  static double gap(BuildContext context) => isGlassPhone(context) ? 14 : 18;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(
            horizontal: side(context), vertical: body == null ? 15 : 14),
        child: Row(
          children: [
            if (leading case final leading?) ...[
              leading,
              SizedBox(width: gap(context)),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: HomeLook.text(17,
                          weight:
                              body == null ? FontWeight.w400 : FontWeight.w600,
                          color: HomeLook.ink,
                          height: 1.3)),
                  if (body case final body?) ...[
                    const SizedBox(height: 3),
                    Text(body,
                        style: HomeLook.text(15,
                            color: HomeLook.muted, height: 1.4)),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}

class _Title extends StatelessWidget {
  const _Title({required this.text, this.first = false});

  final String text;

  /// Right under the page's own title.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.only(
          top: first
              ? 4
              : isGlassRoomy(context)
                  ? 44
                  : tokens.spaceXl,
          bottom: tokens.spaceMd),
      child: Text(
        text,
        style: isGlassLook(context)
            ? HomeLook.text(isGlassPhone(context) ? 19 : 23,
                weight: FontWeight.w600, color: HomeLook.ink, tracking: -.02)
            : Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.body});

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spaceSm),
      child: Container(
        padding: EdgeInsets.all(tokens.spaceMd),
        decoration: _ground(context),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: AppColors.accent,
              child: Text(
                '$number',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.onPrimaryButton,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: tokens.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReactionChip extends StatelessWidget {
  const _ReactionChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.tabUnselected,
        borderRadius: BorderRadius.circular(tokens.radiusSm),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spaceSm + tokens.spaceXs,
          vertical: tokens.spaceXs + 2,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spaceXs),
      child: Text(
        '•  $text',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              height: 1.5,
            ),
      ),
    );
  }
}
