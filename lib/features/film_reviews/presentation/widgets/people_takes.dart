import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:film_wise_mobile/core/theme/home_look.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/layout/window_size.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../angel_bird/angel_bird_host.dart';
import '../../../angel_bird/hold_gesture.dart';
import '../../../debate/presentation/debate_waiting_page.dart';
import '../../../../core/widgets/avatar_frame.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/take_summary_card.dart'
    show absoluteApiUrl, relativeTakeTime;
import '../../data/review_repository.dart';
import '../../domain/film_reaction.dart';
import '../../domain/movie_review_summary.dart';
import '../../domain/take.dart';
import '../../domain/take_tag.dart';
import '../reaction_labels.dart';
import '../../../home/data/home_models.dart';
import '../open_take.dart';
import '../state/movie_reviews_cubit.dart';
import 'take_photo.dart';
import 'take_heart.dart';
import 'take_film_cover.dart';
import 'spoiler_shield.dart';
import 'take_actions.dart';
import 'take_history.dart';
import 'translatable_text.dart';

/// What people wrote about a film, on its page: the best liked takes, and
/// more on request, grouped per person.
class PeopleTakes extends StatefulWidget {
  const PeopleTakes({
    super.key,
    required this.takes,
    required this.movieId,
    this.repository,
    this.cover,
  });

  /// Best liked first.
  final List<Take> takes;
  final String movieId;

  /// The film's cover for the take page opened from a card.
  final TakeCoverInfo? cover;

  /// Passed on to the take page opened from the comment button.
  final ReviewRepository? repository;

  /// Groups [takes] by author, keeping the order people first appear in.
  static List<List<Take>> groupByPerson(List<Take> takes) {
    final groups = <int, List<Take>>{};
    for (final take in takes) {
      groups.putIfAbsent(take.authorId, () => []).add(take);
    }
    return groups.values.toList(growable: false);
  }

  /// A person's feelings for the film (up to three): what the server says
  /// they feel now, or else the feelings stored on their takes.
  static List<FilmReaction> personFeelings(List<Take> takes) {
    for (final take in takes) {
      if (take.authorReactions.isNotEmpty) {
        return take.authorReactions
            .take(MovieReviewSummary.maxFeelings)
            .toList(growable: false);
      }
    }
    return {
      for (final take in takes)
        if (take.reaction case final reaction?) reaction,
    }.take(MovieReviewSummary.maxFeelings).toList(growable: false);
  }

  @override
  State<PeopleTakes> createState() => _PeopleTakesState();
}

class _PeopleTakesState extends State<PeopleTakes> {
  /// Shown at first, and how many come with each tap after that.
  static const _first = 3;
  static const _more = 10;

  int _shown = _first;

  @override
  Widget build(BuildContext context) {
    final people =
        PeopleTakes.groupByPerson(widget.takes.take(_shown).toList());
    final hidden = widget.takes.length - _shown;
    // On wide windows each person has a card, as posts have on Explore.
    final cards =
        isGlassLook(context) && WindowSizeClass.of(context).hasSideNav;
    Widget person(List<Take> takes) => _PersonTakes(
          cover: widget.cover,
          key: ValueKey(takes.first.authorId),
          takes: takes,
          movieId: widget.movieId,
          repository: widget.repository,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < people.length; i++)
          if (cards)
            Padding(
              padding: EdgeInsets.only(top: i > 0 ? 14 : 0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: HomeLook.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: HomeLook.line),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                  child: person(people[i]),
                ),
              ),
            )
          else ...[
            if (i > 0)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(height: 1, thickness: 1, color: LuxeColors.hair),
              ),
            person(people[i]),
          ],
        if (hidden > 0)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: CalmPill(
              key: const ValueKey('film-more-takes'),
              text: context.l10n.filmShowMoreTakes(math.min(hidden, _more)),
              tone: CalmPillTone.soft,
              expand: true,
              onTap: () => setState(() => _shown += _more),
            ),
          ),
      ],
    );
  }
}

/// One person: who, how they felt, and their takes under each other.
class _PersonTakes extends StatelessWidget {
  const _PersonTakes({
    super.key,
    required this.takes,
    required this.movieId,
    this.repository,
    this.cover,
  });

  final List<Take> takes;
  final String movieId;
  final ReviewRepository? repository;
  final TakeCoverInfo? cover;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final first = takes.first;
    final feelings = PeopleTakes.personFeelings(takes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Who and when: photo, name with the time under it, and how
        // they felt on the right.
        Row(
          children: [
            SizedBox.square(
              dimension: 48,
              child: Center(
                child: AvatarFrame(
                  size: 44,
                  avatarUrl: absoluteApiUrl(first.authorAvatarUrl),
                  initial: first.authorName,
                  backgroundColor: LuxeColors.accentLo,
                  ringWidth: 0,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    first.authorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: LuxeColors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      letterSpacing: .1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  TakeMeta(take: first),
                ],
              ),
            ),
            if (feelings.isNotEmpty) ...[
              const SizedBox(width: 8),
              Semantics(
                label: l10n.filmPersonFeelings(
                  feelings.map((f) => reactionLabel(l10n, f)).join(', '),
                ),
                excludeSemantics: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < feelings.length; i++) ...[
                      if (i > 0) const SizedBox(width: 4),
                      _FeelingDot(feeling: feelings[i]),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < takes.length; i++) ...[
          if (i > 0)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, thickness: 1, color: LuxeColors.hair),
            ),
          _ThreadTake(
            cover: cover,
            key: ValueKey(takes[i].id),
            take: takes[i],
            movieId: movieId,
            repository: repository,
            // The first take's time sits under the name already.
            showMeta: i > 0,
          ),
        ],
      ],
    );
  }
}

const _cardRadius = BorderRadius.all(Radius.circular(12));

/// One take under a person: quote, translate / more, and the three vote
/// options (plus its own time line when it is not the person's first). Tapping the card opens the take's
/// detail page; holding it summons the angel bird to debate someone.
class _ThreadTake extends StatelessWidget {
  const _ThreadTake({
    super.key,
    required this.take,
    required this.movieId,
    this.repository,
    this.showMeta = true,
    this.cover,
  });

  final Take take;
  final String movieId;
  final ReviewRepository? repository;
  final TakeCoverInfo? cover;

  /// Whether to show this take's own time line (the first take's is in the
  /// person header).
  final bool showMeta;

  void _openDetail(BuildContext context, {bool atReplies = false}) =>
      unawaited(openTakePage(
        context,
        FeedItem(film: cover?.film ?? Film(imdbId: movieId), take: take),
        reviews: repository,
        atReplies: atReplies,
      ));

  void _summonBird(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<MovieReviewsCubit>();
    AngelBirdHost.summon(
      context,
      BirdRequest(
        question: l10n.angelBirdReviewQuestion,
        pickPrompt: l10n.angelBirdPickPerson,
        emptyMessage: l10n.angelBirdNoPeople,
        failedMessage: l10n.angelBirdPeopleFailed,
        load: () => _participants(cubit),
      ),
    );
  }

  Future<List<BirdOption>> _participants(MovieReviewsCubit cubit) async {
    final comments = await cubit.loadComments(take.id);
    if (comments == null) throw StateError('Comments unavailable');
    final seen = <int>{};
    final options = <BirdOption>[];
    void add(int userId, String name) {
      if (!seen.add(userId)) return;
      options.add(
        BirdOption(
          label: name,
          page: (_) =>
              DebateWaitingPage(opponentId: userId, opponentName: name),
        ),
      );
    }

    if (!take.isMine) add(take.authorId, take.authorName);
    for (final comment in comments) {
      add(comment.authorId, comment.authorName);
    }
    return options;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BirdHoldRegion(
      onHold: () => _summonBird(context),
      // Takes sit flat inside the section card: more room for text.
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _openDetail(context),
          borderRadius: _cardRadius,
          child: Stack(
            // A spoiler's blur runs out past the words, with no cut edge.
            clipBehavior: Clip.none,
            children: [
              Padding(
                // Room at the top end for the ⋮ button.
                padding: const EdgeInsetsDirectional.only(
                    top: 2, bottom: 2, end: 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showMeta) ...[
                      TakeMeta(take: take),
                      const SizedBox(height: 6),
                    ],
                    SpoilerShield(
                      hidden: take.spoiler,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (take.imageUrl != null) ...[
                            TakePhoto(url: take.imageUrl!),
                            const SizedBox(height: 8),
                          ],
                          // A topic's title is what it asks; a take speaks
                          // for itself.
                          if (take.title.trim().isNotEmpty &&
                              (take.tag != TakeTag.review ||
                                  take.body.trim().isEmpty)) ...[
                            Text(
                              take.title.trim(),
                              key: ValueKey('take-title-${take.id}'),
                              style: HomeLook.title(20, height: 1.3),
                            ),
                            const SizedBox(height: 4),
                          ],
                          ConstrainedBox(
                            // Room for the spoiler veil on one-line takes.
                            constraints: BoxConstraints(
                              minHeight: take.spoiler ? 72 : 0,
                            ),
                            child: TranslatableText(
                              text: take.body,
                              format: l10n.reviewQuote,
                              style: TextStyle(
                                color: LuxeColors.text,
                                fontSize: 15,
                                height: 1.5,
                              ),
                              // Long takes (up to 15,000 characters) fold to 8
                              // lines.
                              collapsedMaxLines: 8,
                              linkStyle: TextStyle(
                                color: LuxeColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // The one reaction on takes, and the way to the replies.
                    // Their tap areas already leave room above them.
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Builder(builder: (context) {
                          // The film page's state, when this list sits on it.
                          final cubit = context.read<MovieReviewsCubit?>();
                          return TakeHeart(
                            take: take,
                            reviews: repository ?? cubit?.repository,
                            onChanged: cubit?.takeChanged,
                          );
                        }),
                        const SizedBox(width: 6),
                        TakeReplies(
                          take: take,
                          onTap: () => _openDetail(context,
                              atReplies: isGlassPhone(context)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                top: -4,
                end: -6,
                child: Builder(builder: (context) {
                  final cubit = context.read<MovieReviewsCubit?>();
                  return SizedBox(
                    width: 32,
                    height: 32,
                    child: TakeTopActions(
                      key: ValueKey('people-take-menu-${take.id}'),
                      take: take,
                      vertical: true,
                      reviews: repository ?? cubit?.repository,
                      onSaved: (updated) => cubit?.takeChanged(updated),
                      onEdited: (updated) => cubit?.takeChanged(updated),
                      onDeleted: () => cubit?.takeDeleted(),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A hot take's own colour.
Color get _flame => themed(const Color(0xFFFF9A4D), const Color(0xFFB4490A));

/// How many replies a take has, beside its heart; opens them.
class TakeReplies extends StatelessWidget {
  const TakeReplies({super.key, required this.take, required this.onTap});

  final Take take;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.filmTakeComments(take.commentCount);
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        onTap: onTap,
        excludeSemantics: true,
        child: InkResponse(
          key: Key('take-replies-${take.id}'),
          onTap: onTap,
          radius: 24,
          child: ConstrainedBox(
            // As the heart beside it.
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(BootstrapIcons.chat, size: 18, color: LuxeColors.muted),
                  const SizedBox(width: 6),
                  Text(
                    '${take.commentCount}',
                    style: TextStyle(
                      color: LuxeColors.text,
                      fontSize: 18 * .76,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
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

/// A take's quiet details on one line: when it was posted, and whether it is
/// the hot one.
class TakeMeta extends StatelessWidget {
  const TakeMeta({super.key, required this.take});

  final Take take;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final createdAt = take.createdAt;
    final isTop = take.isMostHelpful && !take.isMine;
    final muted = TextStyle(color: LuxeColors.muted, fontSize: 12);

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (createdAt != null)
          Text(relativeTakeTime(context, createdAt), style: muted),
        if (take.edited) ...[
          const SizedBox(width: 10),
          TakeEditedMark(take: take),
        ],
        if (isTop) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: _flame.withValues(alpha: .14),
              borderRadius: const BorderRadius.all(Radius.circular(6)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(BootstrapIcons.fire, size: 12, color: _flame),
                const SizedBox(width: 4),
                Text(
                  l10n.filmTopTake,
                  style: TextStyle(
                    color: _flame,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// One of a person's feelings as its picture.
class _FeelingDot extends StatelessWidget {
  const _FeelingDot({required this.feeling});

  final FilmReaction feeling;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: reactionLabel(context.l10n, feeling),
        child: SizedBox.square(
          dimension: 24,
          child: Center(child: reactionIcon(feeling, size: 21)),
        ),
      );
}
