import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/session.dart';
import '../../../../../core/auth/auth_gate.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../film_reviews/data/review_repository.dart';
import '../../../../film_reviews/data/take_actions_repository.dart';
import '../../../../film_reviews/domain/poll_option.dart';
import '../../../../film_reviews/domain/take.dart';
import '../../../../film_reviews/domain/take_tag.dart';
import '../../../../film_reviews/domain/topic_person.dart';
import '../../../../film_reviews/presentation/reaction_labels.dart';
import '../../../../film_reviews/presentation/topic_detail_screen.dart';
import '../../../../film_reviews/presentation/widgets/feeling_motion.dart';
import '../../../../film_reviews/presentation/widgets/take_actions.dart';
import '../../../../film_reviews/presentation/widgets/take_heart.dart';
import '../../../../film_reviews/presentation/widgets/take_photo.dart';
import '../../../../film_reviews/presentation/widgets/take_text_block.dart';
import '../../../../film_reviews/presentation/widgets/topic_video.dart';
import '../../../../person/views/person_screen.dart';
import '../../../../profile/views/profile_screen.dart';
import '../../../../social/data/social_repository.dart';
import '../../../bloc/home_bloc.dart';
import '../../../bloc/home_screen_event.dart';
import '../../../bloc/home_screen_state.dart';
import '../../../data/home_models.dart';
import '../../home_navigation.dart';
import '../film_tile.dart';
import '../take_summary_card.dart' show TakeAvatar, relativeTakeTime;
import 'calm_controls.dart';
import 'subject_search.dart';

/// Opens a post on its own page, where its replies are.
Future<void> openPost(
  BuildContext context,
  FeedItem item,
  ReviewRepository reviews,
) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TopicDetailScreen(item: item, repository: reviews),
      ),
    );

bool hasFilm(FeedItem item) => item.film.imdbId.isNotEmpty;

/// The person or film a post is about, in words; empty for neither.
String subjectName(FeedItem item) =>
    item.take.person?.name ?? (hasFilm(item) ? item.film.displayTitle : '');

/// Opens the page of whoever a topic is about.
void openTopicPerson(BuildContext context, TopicPerson person) =>
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PersonScreen(
          personId: person.id,
          name: person.name,
          subtitle: personJob(context.l10n, person),
        ),
      ),
    ));

/// What a post is and what it is about, in words, then its age.
String postDetails(BuildContext context, FeedItem item) {
  final l10n = context.l10n;
  final take = item.take;
  final subject = subjectName(item);
  final reaction = take.reaction;
  final kind = reaction == null
      ? topicTagLabel(l10n, take.tag)
      : reactionLabel(l10n, reaction);
  final what = subject.isEmpty
      ? kind
      : reaction == null
          ? l10n.homeKindOnFilm(kind, subject)
          : l10n.homeFilmFeeling(subject, kind);
  final createdAt = take.createdAt;
  return createdAt == null
      ? what
      : '$what, ${relativeTakeTime(context, createdAt)}';
}

/// A whole poster, never cropped, that opens its film.
class CalmPoster extends StatelessWidget {
  const CalmPoster({super.key, required this.film, required this.width});

  final Film film;
  final double width;

  @override
  Widget build(BuildContext context) {
    final radius = width > 150 ? 12.0 : 8.0;
    return CalmTap(
      key: ValueKey('calm-poster-${film.imdbId}'),
      onTap: () => openOverview(context, film),
      radius: radius,
      label: film.displayTitle,
      builder: (context, hovered) => CalmLift(
        lifted: hovered,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: HomeLook.line),
          ),
          child: FilmPoster(film: film, width: width, radius: radius),
        ),
      ),
    );
  }
}

/// The portrait of the person a topic is about, which opens their page.
class CalmPortrait extends StatelessWidget {
  const CalmPortrait({super.key, required this.person, required this.width});

  final TopicPerson person;
  final double width;

  @override
  Widget build(BuildContext context) {
    final radius = width > 150 ? 12.0 : 8.0;
    return CalmTap(
      key: ValueKey('calm-person-${person.id}'),
      onTap: () => openTopicPerson(context, person),
      radius: radius,
      label: person.name,
      builder: (context, hovered) => CalmLift(
        lifted: hovered,
        child: PersonPhoto(
            person: person, width: width, height: width * 1.3, radius: radius),
      ),
    );
  }
}

/// Adds the film to the viewer's watchlist, or takes it off again. The Home
/// bloc saves it and says so if the server refuses.
class CalmWatchlistButton extends StatelessWidget {
  const CalmWatchlistButton({
    super.key,
    required this.film,
    this.prominent = false,
  });

  final Film film;

  /// The filled button under the lead poster; a quiet one elsewhere.
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    // Pages opened over the whole window have no Home above them.
    if (context.read<HomeBloc?>() == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final saved = context.select<HomeBloc, Film?>((bloc) {
      final state = bloc.state;
      if (state is! HomeLoaded) return null;
      final section = state.sections[HomeList.watchlist];
      if (section is! SectionContent) return null;
      return section.films
          .where((other) => other.imdbId == film.imdbId)
          .firstOrNull;
    });
    final on = saved != null;
    return CalmPill(
      key: ValueKey('calm-watchlist-${film.imdbId}'),
      text: on ? l10n.homeOnWatchlist : l10n.homeAddWatchlist,
      tone: !prominent
          ? CalmPillTone.plain
          : on
              ? CalmPillTone.accent
              : CalmPillTone.soft,
      expand: prominent,
      selected: on,
      onTap: () async {
        final bloc = context.read<HomeBloc>();
        if (Session.isGuest &&
            !await signInFirst(context, context.l10n.authReasonFilm)) {
          return;
        }
        bloc.add(on
            ? HomeFilmRemoved(HomeList.watchlist, saved)
            : HomeFilmAdded(HomeList.watchlist, film));
      },
    );
  }
}

/// Avatar, name and what the post is, opening the author's profile; the
/// post's ⋮ menu at the end.
class _Author extends StatelessWidget {
  const _Author({
    required this.item,
    required this.details,
    this.menu,
    this.size = 40,
  });

  final FeedItem item;

  /// The line under the name.
  final String details;
  final double size;
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final take = item.take;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: CalmTap(
              onTap: () => take.isMine
                  ? openProfile(context)
                  : Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => ProfileScreen(userId: take.authorId),
                      ),
                    ),
              builder: (context, hovered) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TakeAvatar(
                    name: take.authorName,
                    url: take.authorAvatarUrl,
                    frame: take.authorFrame,
                    size: size,
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          take.authorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HomeLook.text(
                            15,
                            weight: FontWeight.w600,
                            color: HomeLook.ink,
                            height: 1.35,
                          ).copyWith(
                            decoration:
                                hovered ? TextDecoration.underline : null,
                          ),
                        ),
                        Text(
                          details,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: HomeLook.text(13,
                              color: HomeLook.muted, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (menu != null) SizedBox.square(dimension: 44, child: menu),
      ],
    );
  }
}

/// Heart, replies and send, then the watchlist button for posts on a film.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.item,
    required this.reviews,
    required this.onChanged,
    required this.onOpen,
    this.replyTone = CalmPillTone.plain,
  });

  final FeedItem item;
  final ReviewRepository reviews;
  final ValueChanged<Take> onChanged;
  final VoidCallback onOpen;

  /// Topics invite an answer more than takes do.
  final CalmPillTone replyTone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final take = item.take;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TakeHeart(
              take: take,
              reviews: reviews,
              size: 19,
              foregroundColor: HomeLook.muted,
              activeColor: HomeLook.accent,
              onChanged: onChanged,
            ),
            CalmPill(
              key: ValueKey('calm-replies-${take.id}'),
              icon: BootstrapIcons.chat,
              text: l10n.homeReplies(take.commentCount),
              tone: replyTone,
              onTap: onOpen,
            ),
            CalmPill(
              key: ValueKey('calm-send-${take.id}'),
              icon: BootstrapIcons.send,
              label: l10n.takeActionShare,
              tooltip: l10n.takeActionShare,
              onTap: () => showShareTakeSheet(
                context,
                take: take,
                actions: ApiTakeActionsRepository(),
                social: SocialRepository(),
              ),
            ),
          ],
        ),
        if (hasFilm(item)) CalmWatchlistButton(film: item.film),
      ],
    );
  }
}

/// Keeps a post's fresh copy after hearts, votes, edits or a delete.
mixin _PostState<T extends StatefulWidget> on State<T> {
  late FeedItem item;
  bool removed = false;

  void keep(Take take) =>
      setState(() => item = FeedItem(film: item.film, take: take));

  Widget menu(ReviewRepository reviews, {VoidCallback? onRemoved}) =>
      TakeTopActions(
        key: ValueKey('calm-menu-${item.take.id}'),
        take: item.take,
        vertical: true,
        reviews: reviews,
        onSaved: keep,
        onEdited: keep,
        onDeleted: () {
          setState(() => removed = true);
          onRemoved?.call();
        },
      );
}

/// One post in the feed. There are two kinds, and they look it: a take is a
/// verdict on a film, so the film comes first, in a card of its own; a topic
/// is something to talk about, so the words do, open on the page.
class CalmPost extends StatelessWidget {
  const CalmPost({
    super.key,
    required this.item,
    required this.reviews,
    this.onOpen,
    this.onRemoved,
  });

  final FeedItem item;
  final ReviewRepository reviews;

  /// Opens the post's page; its own way when left out.
  final VoidCallback? onOpen;

  /// Called once the author deleted it from the ⋮ menu.
  final VoidCallback? onRemoved;

  @override
  Widget build(BuildContext context) => item.take.tag == TakeTag.review
      ? CalmTakeCard(
          item: item, reviews: reviews, onOpen: onOpen, onRemoved: onRemoved)
      : CalmTopicCard(
          item: item, reviews: reviews, onOpen: onOpen, onRemoved: onRemoved);
}

/// How long ago, for a post whose kind is already said elsewhere.
String _age(BuildContext context, Take take) => switch (take.createdAt) {
      final at? => relativeTakeTime(context, at),
      null => '',
    };

/// A take: the whole poster, the film's name, how it felt, then why.
class CalmTakeCard extends StatefulWidget {
  const CalmTakeCard({
    super.key,
    required this.item,
    required this.reviews,
    this.onOpen,
    this.onRemoved,
  });

  final FeedItem item;
  final ReviewRepository reviews;
  final VoidCallback? onOpen;
  final VoidCallback? onRemoved;

  @override
  State<CalmTakeCard> createState() => _CalmTakeCardState();
}

class _CalmTakeCardState extends State<CalmTakeCard>
    with _PostState<CalmTakeCard> {
  @override
  void initState() {
    super.initState();
    item = widget.item;
  }

  @override
  void didUpdateWidget(CalmTakeCard old) {
    super.didUpdateWidget(old);
    if (old.item != widget.item) item = widget.item;
  }

  @override
  Widget build(BuildContext context) {
    if (removed) return const SizedBox.shrink();
    final l10n = context.l10n;
    final take = item.take;
    final feelings = take.authorFeelings;
    final open = widget.onOpen ??
        () => unawaited(openPost(context, item, widget.reviews));

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasFilm(item))
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CalmTap(
              key: ValueKey('calm-take-film-${take.id}'),
              onTap: () => openOverview(context, item.film),
              radius: 6,
              builder: (context, hovered) => Text(
                item.film.displayTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(24,
                        weight: FontWeight.w600,
                        color: HomeLook.ink,
                        height: 1.2,
                        tracking: -.02)
                    .copyWith(
                        decoration: hovered ? TextDecoration.underline : null),
              ),
            ),
          ),
        if (feelings.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final feeling in feelings)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FeelingIcon(feeling: feeling, size: 20),
                    const SizedBox(width: 7),
                    Text(reactionLabel(l10n, feeling),
                        style: HomeLook.text(15,
                            weight: FontWeight.w600, color: HomeLook.ink)),
                  ],
                ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        _Words(
          item: item,
          reviews: widget.reviews,
          onOpen: open,
          onChanged: keep,
          titleSize: 18,
          bodySize: 17,
        ),
      ],
    );
    return LayoutBuilder(builder: (context, constraints) {
      final narrow = constraints.maxWidth < 480;
      return Container(
        key: ValueKey('calm-take-${take.id}'),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: HomeLook.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: HomeLook.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasFilm(item)) ...[
                  CalmPoster(film: item.film, width: narrow ? 92 : 148),
                  SizedBox(width: narrow ? 16 : 24),
                ],
                Expanded(child: words),
              ],
            ),
            const SizedBox(height: 16),
            Divider(height: 1, thickness: 1, color: HomeLook.line),
            const SizedBox(height: 12),
            _Author(
              item: item,
              size: 34,
              details: [topicTagLabel(l10n, take.tag), _age(context, take)]
                  .where((part) => part.isNotEmpty)
                  .join(', '),
              menu: menu(widget.reviews, onRemoved: widget.onRemoved),
            ),
            const SizedBox(height: 4),
            _Actions(
              item: item,
              reviews: widget.reviews,
              onChanged: keep,
              onOpen: open,
            ),
          ],
        ),
      );
    });
  }
}

/// The mark each kind of topic goes by.
IconData topicIcon(TakeTag tag) => switch (tag) {
      TakeTag.question => BootstrapIcons.question_circle,
      TakeTag.discussion => BootstrapIcons.chat_square_text,
      TakeTag.poll => BootstrapIcons.bar_chart,
      TakeTag.scene => BootstrapIcons.film,
      TakeTag.review => BootstrapIcons.pencil_square,
    };

/// A topic: who, what kind, the words large, and a way into the talk.
class CalmTopicCard extends StatefulWidget {
  const CalmTopicCard({
    super.key,
    required this.item,
    required this.reviews,
    this.onOpen,
    this.onRemoved,
  });

  final FeedItem item;
  final ReviewRepository reviews;
  final VoidCallback? onOpen;
  final VoidCallback? onRemoved;

  @override
  State<CalmTopicCard> createState() => _CalmTopicCardState();
}

class _CalmTopicCardState extends State<CalmTopicCard>
    with _PostState<CalmTopicCard> {
  /// Whether the reader asked to see a spoiler; its video waits for that.
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    item = widget.item;
  }

  @override
  void didUpdateWidget(CalmTopicCard old) {
    super.didUpdateWidget(old);
    if (old.item != widget.item) item = widget.item;
  }

  @override
  Widget build(BuildContext context) {
    if (removed) return const SizedBox.shrink();
    final l10n = context.l10n;
    final take = item.take;
    final open = widget.onOpen ??
        () => unawaited(openPost(context, item, widget.reviews));

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(topicIcon(take.tag), size: 17, color: HomeLook.accent),
            const SizedBox(width: 8),
            Text(
              topicTagLabel(l10n, take.tag),
              key: ValueKey('calm-topic-kind-${take.id}'),
              style: HomeLook.text(15,
                  weight: FontWeight.w600, color: HomeLook.accent),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _Words(
          item: item,
          reviews: widget.reviews,
          onOpen: open,
          onChanged: keep,
          onRevealed: () => setState(() => _revealed = true),
          titleSize: 26,
          bodySize: take.title.trim().isNotEmpty
              ? 18
              : take.body.trim().length <= 140
                  ? 26
                  : 21,
        ),
      ],
    );
    return Padding(
      key: ValueKey('calm-topic-${take.id}'),
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Author(
            item: item,
            details: [subjectName(item), _age(context, take)]
                .where((part) => part.isNotEmpty)
                .join(', '),
            menu: menu(widget.reviews, onRemoved: widget.onRemoved),
          ),
          const SizedBox(height: 18),
          if (take.person != null || hasFilm(item))
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: words),
                const SizedBox(width: 24),
                if (take.person case final person?)
                  CalmPortrait(person: person, width: 104)
                else
                  CalmPoster(film: item.film, width: 104),
              ],
            )
          else
            words,
          if (take.videoUrl case final url?
              when !take.spoiler || take.isMine || _revealed) ...[
            const SizedBox(height: 18),
            TopicVideo(url: url),
          ],
          const SizedBox(height: 14),
          _Actions(
            item: item,
            reviews: widget.reviews,
            onChanged: keep,
            onOpen: open,
            replyTone: CalmPillTone.soft,
          ),
        ],
      ),
    );
  }
}

/// A post's own words, with whatever comes with them: the scene, a photo, a
/// poll. Spoilers stay covered until asked for.
class _Words extends StatefulWidget {
  const _Words({
    required this.item,
    required this.reviews,
    required this.onOpen,
    required this.onChanged,
    required this.titleSize,
    required this.bodySize,
    this.onRevealed,
  });

  /// Called when a covered spoiler is asked for.
  final VoidCallback? onRevealed;

  final FeedItem item;
  final ReviewRepository reviews;
  final VoidCallback onOpen;
  final ValueChanged<Take> onChanged;
  final double titleSize;
  final double bodySize;

  @override
  State<_Words> createState() => _WordsState();
}

class _WordsState extends State<_Words> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final take = item.take;
    if (take.spoiler && !take.isMine && !_revealed) {
      return CalmSpoilerCover(
        film: hasFilm(item) ? item.film : null,
        onShow: () {
          setState(() => _revealed = true);
          widget.onRevealed?.call();
        },
      );
    }
    final body = take.body.trim();
    TextStyle style(double size) => size >= 24
        ? HomeLook.text(size,
            weight: FontWeight.w600,
            color: HomeLook.ink,
            height: 1.27,
            tracking: -.02)
        : HomeLook.text(size, color: HomeLook.ink, height: 1.48);
    final scene = [
      if (take.scene.isNotEmpty) take.scene,
      if (take.timecode.isNotEmpty) take.timecode,
    ].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (scene.isNotEmpty) ...[
          Text(scene,
              style: HomeLook.text(14,
                  weight: FontWeight.w600, color: HomeLook.muted)),
          const SizedBox(height: 6),
        ],
        CalmTap(
          onTap: widget.onOpen,
          radius: 8,
          builder: (context, _) => TakeTextBlock(
            take: take,
            gap: 8,
            titleStyle:
                style(widget.titleSize).copyWith(fontWeight: FontWeight.w600),
            body: body.isEmpty
                ? null
                : Text(
                    body,
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                    style: style(widget.bodySize),
                  ),
          ),
        ),
        if (take.imageUrl case final url? when url.isNotEmpty) ...[
          const SizedBox(height: 16),
          TakePhoto(url: url),
        ],
        if (take.tag == TakeTag.poll) ...[
          const SizedBox(height: 18),
          CalmPoll(
            take: take,
            reviews: widget.reviews,
            onChanged: widget.onChanged,
          ),
        ],
      ],
    );
  }
}

/// Stands in for a spoiler until the reader asks to see it. Names the film,
/// so they can decide.
class CalmSpoilerCover extends StatelessWidget {
  const CalmSpoilerCover({super.key, required this.onShow, this.film});

  final Film? film;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final film = this.film;
    return CalmTap(
      key: const ValueKey('calm-spoiler'),
      onTap: onShow,
      radius: 18,
      builder: (context, hovered) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
        decoration: BoxDecoration(
          color: HomeLook.soft,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                film == null
                    ? l10n.topicSpoilerLabel
                    : l10n.homeSpoilerNotice(film.displayTitle),
                style: HomeLook.text(16, height: 1.4),
              ),
            ),
            const SizedBox(width: 16),
            Text(
              l10n.homeSpoilerShow,
              style: HomeLook.text(16,
                  weight: FontWeight.w600, color: HomeLook.accent),
            ),
          ],
        ),
      ),
    );
  }
}

/// A poll's choices. Results show once the viewer has voted (or on their
/// own poll); the vote moves at once and goes back if the server refuses.
class CalmPoll extends StatefulWidget {
  const CalmPoll({
    super.key,
    required this.take,
    required this.reviews,
    required this.onChanged,
  });

  final Take take;
  final ReviewRepository reviews;
  final ValueChanged<Take> onChanged;

  @override
  State<CalmPoll> createState() => _CalmPollState();
}

class _CalmPollState extends State<CalmPoll> {
  bool _saving = false;

  Future<void> _vote(PollOption option) async {
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonReact)) {
      return;
    }
    if (!mounted) return;
    final before = widget.take;
    if (_saving || before.myPollOptionId == option.id) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failed = context.l10n.reviewVoteFailed;
    _saving = true;
    widget.onChanged(before.withPollVote(option.id));
    try {
      final saved = await widget.reviews.setPollVote(before.id, option.id);
      if (mounted) widget.onChanged(saved);
    } catch (_) {
      if (mounted) widget.onChanged(before);
      messenger?.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final take = widget.take;
    final total = take.totalPollVotes;
    final results = take.myPollOptionId != null || take.isMine;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in take.pollOptions)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _option(option, total, results),
          ),
        Text(l10n.pollVoteCount(total),
            style: HomeLook.text(13, color: HomeLook.muted)),
      ],
    );
  }

  Widget _option(PollOption option, int total, bool results) {
    final mine = widget.take.myPollOptionId == option.id;
    final share = results && total > 0 ? option.votes / total : 0.0;
    return CalmTap(
      key: ValueKey('calm-poll-${option.id}'),
      onTap: () => _vote(option),
      radius: 16,
      selected: mine,
      builder: (context, hovered) => Container(
        constraints: const BoxConstraints(minHeight: 52),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: hovered ? HomeLook.soft : null,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: mine ? HomeLook.accent : HomeLook.line),
        ),
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Positioned.fill(
              child: AnimatedFractionallySizedBox(
                duration: calmMotion(HomeLook.open),
                curve: Curves.easeOut,
                alignment: AlignmentDirectional.centerStart,
                widthFactor: share,
                child:
                    ColoredBox(color: HomeLook.accent.withValues(alpha: .16)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(option.label,
                        style: HomeLook.text(16,
                            weight: FontWeight.w500, color: HomeLook.ink)),
                  ),
                  if (results)
                    Text('${(share * 100).round()}%',
                        style: HomeLook.text(14,
                            weight: FontWeight.w600,
                            color: mine ? HomeLook.accent : HomeLook.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
