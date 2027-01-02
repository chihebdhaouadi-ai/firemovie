import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/theme/ios_icons.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/subject_search.dart';
import '../../../social/data/social_models.dart';
import '../../data/suggestion.dart';
import 'people_search.dart';

/// What the iPhone's search finds while someone types, as the web's panel
/// has it: films and the people who make them, best match first, then
/// members, then the way to every film with those words.
class SuggestionResults extends StatelessWidget {
  const SuggestionResults({
    super.key,
    required this.search,
    required this.words,
    required this.onPick,
    required this.onRetry,
    this.members,
    this.onMember,
    this.onSeeAll,
  });

  final SuggestionSearch search;

  /// As typed, for what is said about them.
  final String words;
  final ValueChanged<Suggestion> onPick;
  final VoidCallback onRetry;

  /// Searched beside the films; null where they are not wanted.
  final PeopleSearch? members;
  final ValueChanged<SocialUser>? onMember;
  final VoidCallback? onSeeAll;

  /// As many as the web shows.
  static const _membersShown = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final found = search.found ?? const <Suggestion>[];
    final people = members?.people ?? const <SocialUser>[];
    final asking = search.loading || (members?.loading ?? false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, row) in found.indexed) ...[
          if (index > 0) _line,
          IosAppear(
            index: index,
            rise: 10,
            child: SuggestionRow(
              row: row,
              query: search.query,
              marked: false,
              onTap: () => onPick(row),
            ),
          ),
        ],
        if (search.failed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(l10n.topicSearchFailed,
                        style: HomeLook.text(15,
                            color: HomeLook.muted, height: 1.4)),
                  ),
                ),
                const SizedBox(width: 12),
                CalmPill(
                  key: const ValueKey('search-suggest-retry'),
                  text: l10n.homeSectionErrorRetry,
                  tone: CalmPillTone.soft,
                  onTap: onRetry,
                ),
              ],
            ),
          )
        else if (found.isEmpty && people.isEmpty)
          asking
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: ShimmerLoading(LoadingShape.rows, count: 5),
                )
              : Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.composerNothingFound(words),
                      key: const ValueKey('search-nothing'),
                      style:
                          HomeLook.text(17, color: HomeLook.muted, height: 1.4),
                    ),
                  ),
                ),
        if (people.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 24, 12, 6),
            child: Semantics(
              header: true,
              child: Text(l10n.searchTabMembers,
                  style: HomeLook.text(19,
                      weight: FontWeight.w600, color: HomeLook.ink)),
            ),
          ),
          PeopleResults(
            people: people.take(_membersShown).toList(),
            onOpened: onMember,
          ),
        ],
        if (onSeeAll case final seeAll?) ...[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: CalmTap(
              key: const ValueKey('search-see-all'),
              onTap: seeAll,
              radius: 26,
              builder: (context, _) => Container(
                constraints: const BoxConstraints(minHeight: 46),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: HomeLook.soft,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Row(
                  children: [
                    Icon(platformIcon(context, BootstrapIcons.search),
                        size: 18, color: HomeLook.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.searchSeeAll(words),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(15,
                            weight: FontWeight.w500, color: HomeLook.accent),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Under the words, past the picture.
  static Widget get _line => Divider(
      height: 1, thickness: 1, indent: 66, endIndent: 12, color: HomeLook.line);
}
