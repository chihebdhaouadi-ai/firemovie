import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n_context.dart';
import '../../../core/routing/app_address.dart';
import '../../../core/theme/home_look.dart';
import '../../../l10n/app_localizations.dart';
import '../../find/views/widgets/film/film_facts.dart' show FilmHeading;
import '../../home/views/widgets/calm/calm_controls.dart';
import 'widgets/about_layout.dart';

/// What BFilm knows, who sees it and where it goes. Describes what the app
/// and its server do: change it together with them, and [changed] too.
class PrivacyPage extends StatelessWidget implements AddressedPage {
  const PrivacyPage({super.key, this.contact = _contact});

  /// Where people write about their data, from `--dart-define=CONTACT_EMAIL`.
  /// Left out of the page while there is none.
  final String contact;

  static const _contact = String.fromEnvironment('CONTACT_EMAIL');
  static final changed = DateTime(2027, 1, 1);

  @override
  String get address => AppAddress.privacy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AboutLayout(
      page: AboutPage.privacy,
      maxWidth: 920,
      children: [
        AboutTitle(l10n.privacyTitle),
        const SizedBox(height: 18),
        _words(l10n.privacyLead, size: 20),
        const SizedBox(height: 44),
        FilmHeading(l10n.privacyWho),
        const SizedBox(height: 4),
        _WhoSees(l10n: l10n),
        _part(l10n.privacyKeep, [
          _words(l10n.privacyKeepAccount),
          _words(l10n.privacyKeepAdded),
          _words(l10n.privacyKeepStreak),
          _words(l10n.privacyKeepChats),
          _words(l10n.privacyKeepReview),
        ]),
        _part(l10n.privacyHelpers, [
          _words(l10n.privacyHelpersLead),
          const SizedBox(height: 4),
          for (final (name, what) in [
            ('Cloudflare', l10n.privacyTranslate),
            ('Render', l10n.privacyRender),
            ('Supabase', l10n.privacySupabase),
            ('Google', l10n.privacyGoogle),
            ('YouTube', l10n.privacyYoutube),
            ('Amazon, TMDB', l10n.privacyPosters),
          ])
            _Helper(name: name, what: what),
        ]),
        _part(l10n.privacyDevice, [_words(l10n.privacyDeviceBody)]),
        _part(l10n.privacyDelete, [
          _words(l10n.privacyDeleteBody),
          _words(l10n.privacyDeleteAccount),
          if (contact.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: CalmPill(
                key: const ValueKey('privacy-contact'),
                icon: BootstrapIcons.envelope,
                text: l10n.privacyContact(contact),
                tone: CalmPillTone.soft,
                onTap: () =>
                    unawaited(launchUrl(Uri(scheme: 'mailto', path: contact))),
              ),
            ),
        ]),
        _part(l10n.privacyChanges, [
          _words(l10n.privacyChangesBody),
          Text(
            l10n.privacyChanged(
                DateFormat.yMMMMd(l10n.localeName).format(changed)),
            style: HomeLook.text(15, color: HomeLook.muted),
          ),
        ]),
      ],
    );
  }

  static Widget _words(String text, {double size = 17}) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(text, style: HomeLook.text(size, height: 1.55)),
          ),
        ),
      );

  static Widget _part(String title, List<Widget> children) => Padding(
        padding: const EdgeInsets.only(top: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [FilmHeading(title), ...children],
        ),
      );
}

/// Everything someone puts in BFilm, under those who can see it, from
/// everyone to nobody else. The fewer they are, the darker the ground.
class _WhoSees extends StatelessWidget {
  const _WhoSees({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final groups = [
      (
        BootstrapIcons.globe2,
        l10n.privacyEveryone,
        l10n.privacyEveryoneNote,
        l10n.privacyEveryoneSees
      ),
      (
        BootstrapIcons.people,
        l10n.privacyMembers,
        l10n.privacyMembersNote,
        l10n.privacyMembersSee
      ),
      (
        BootstrapIcons.chat,
        l10n.privacyChosen,
        l10n.privacyChosenNote,
        l10n.privacyChosenSee
      ),
      (
        BootstrapIcons.lock,
        l10n.privacyOnlyYou,
        l10n.privacyOnlyYouNote,
        l10n.privacyOnlyYouSees
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 820
            ? 4
            : constraints.maxWidth >= 480
                ? 2
                : 1;
        Widget row(int from) => IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = from; i < from + columns; i++)
                    Expanded(child: _group(groups[i], i)),
                ],
              ),
            );
        return ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < groups.length; i += columns) row(i),
            ],
          ),
        );
      },
    );
  }

  Widget _group((IconData, String, String, String) group, int index) {
    final (icon, who, note, what) = group;
    final ground = Color.alphaBlend(
      HomeLook.accent.withValues(alpha: const [.05, .12, .2, .3][index]),
      HomeLook.background,
    );
    return Container(
      color: ground,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: HomeLook.ink),
            const SizedBox(height: 14),
            Text(who,
                style: HomeLook.text(17,
                    weight: FontWeight.w600,
                    color: HomeLook.ink,
                    height: 1.25,
                    tracking: -.01)),
            Text(note, style: HomeLook.text(15, height: 1.4)),
            const SizedBox(height: 14),
            for (final thing in what.split('\n'))
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Text(thing,
                    style: HomeLook.text(15, color: HomeLook.ink, height: 1.4)),
              ),
          ],
        ),
      ),
    );
  }
}

/// A company BFilm works with, and what for.
class _Helper extends StatelessWidget {
  const _Helper({required this.name, required this.what});

  final String name;
  final String what;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final title = Text(name,
              style: HomeLook.text(17,
                  weight: FontWeight.w600, color: HomeLook.ink, height: 1.5));
          final words = Text(what, style: HomeLook.text(17, height: 1.5));
          return MergeSemantics(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: HomeLook.line)),
              ),
              child: constraints.maxWidth >= 560
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 180, child: title),
                        Expanded(child: words),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [title, words],
                    ),
            ),
          );
        },
      );
}
