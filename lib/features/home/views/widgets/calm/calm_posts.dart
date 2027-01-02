import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/session.dart';
import '../../../../../core/auth/auth_gate.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/show_spoilers.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/theme/post_look.dart';
import '../../../../../core/widgets/app_toast.dart';
import '../../../../../core/widgets/collection_action_snackbar.dart';
import '../../../../film_reviews/data/review_repository.dart';
import '../../../../film_reviews/data/take_actions_repository.dart';
import '../../../../film_reviews/domain/film_reaction.dart';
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
import '../../../../film_reviews/presentation/widgets/take_save_button.dart';
import '../../../../film_reviews/presentation/widgets/spoiler_shield.dart';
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
import '../../../../../core/widgets/ios_glass.dart';
import '../ios_poster_flight.dart';
import 'calm_controls.dart';
import 'subject_search.dart';
import '../../../../film_reviews/presentation/widgets/post_action.dart';
import '../../../../film_reviews/presentation/widgets/post_tag.dart';

/// Opens a post on its own page, where its replies are.
Future<void> openPost(
  BuildContext context,
  FeedItem item,
  ReviewRepository reviews, {
  bool atReplies = false,
}) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TopicDetailScreen(
          item: item,
          repository: reviews,
          openAtReplies: atReplies,
        ),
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

/// The corners of a poster or a portrait, rounder the larger it is.
double _cornerOf(BuildContext context, double width) => width > 150
    ? 14
    : width >= 80 && isGlassLook(context)
        ? 12
        : 8;

/// A whole poster, never cropped, that opens its film.
class CalmPoster extends StatelessWidget {
  const CalmPoster({super.key, required this.film, required this.width});

  final Film film;
  final double width;

  @override
  Widget build(BuildContext context) {
    final radius = _cornerOf(context, width);
    final tag = iosPosterTag(context, film.imdbId);
    return CalmTap(
      key: ValueKey('calm-poster-${film.imdbId}'),
      onTap: () => openOverview(context, film, heroTag: tag),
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
          child: IosPosterHero(
            tag: tag,
            url: film.posterUrl,
            child: FilmPoster(film: film, width: width, radius: radius),
          ),
        ),
      ),
    );
  }
}

/// The portrait of the person a topic is about, which opens their page.
class CalmPortrait extends StatelessWidget {
  const CalmPortrait({
    super.key,
    required this.person,
    required this.width,
    this.height,
  });

  final TopicPerson person;
  final double width;

  /// A little under a poster's when left out.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final radius = _cornerOf(context, width);
    return CalmTap(
      key: ValueKey('calm-person-${person.id}'),
      onTap: () => openTopicPerson(context, person),
      radius: radius,
      label: person.name,
      builder: (context, hovered) => CalmLift(
        lifted: hovered,
        child: PersonPhoto(
            person: person,
            width: width,
            height: height ?? width * 1.3,
            radius: radius),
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

  /// As wide as the lead poster it stands under.
  final bool prominent;

  /// This film as it is on To Watch, if it is.
  Film? _saved(HomeScreenState state) {
    if (state is! HomeLoaded) return null;
    final section = state.sections[HomeList.watchlist];
    if (section is! SectionContent) return null;
    return section.films
        .where((other) => other.imdbId == film.imdbId)
        .firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    // Pages opened over the whole window have no Home above them.
    if (context.read<HomeBloc?>() == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final saved = context.select<HomeBloc, Film?>((bloc) => _saved(bloc.state));
    final on = saved != null;
    // Seen already: nothing left to put off.
    final watched = context.select<HomeBloc, bool>((bloc) {
      final state = bloc.state;
      if (state is! HomeLoaded) return false;
      final section = state.sections[HomeList.watched];
      return section is SectionContent &&
          section.films.any((other) => other.imdbId == film.imdbId);
    });
    if (watched && !on) return const SizedBox.shrink();
    Future<void> toggle() async {
      final bloc = context.read<HomeBloc>();
      if (Session.isGuest &&
          !await signInFirst(context, context.l10n.authReasonFilm)) {
        return;
      }
      if (on) return bloc.add(HomeFilmRemoved(HomeList.watchlist, saved));
      bloc.add(HomeFilmAdded(HomeList.watchlist, film));
      if (!context.mounted) return;
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(collectionActionSnackBar(
          title: film.displayTitle,
          said: l10n.findAddedSnackbar(l10n.homeWatchlistTitle),
          posterUrl: film.posterUrl,
          undoLabel: l10n.homeUndo,
          onUndo: () {
            final mine = _saved(bloc.state);
            if (mine != null)
              bloc.add(HomeFilmRemoved(HomeList.watchlist, mine));
          },
        ));
    }

    final key = ValueKey('calm-watchlist-${film.imdbId}');
    final label = on ? l10n.homeOnWatchlist : l10n.homeAddWatchlist;
    return CalmPill(
      key: key,
      text: label,
      tone: on ? CalmPillTone.accent : CalmPillTone.soft,
      expand: prominent,
      selected: on,
      onTap: () => unawaited(toggle()),
    );
  }
}

/// Avatar, name and what the post is on one line, opening the author's
/// profile; the post's ⋮ menu level with them at the end.
class _Author extends StatelessWidget {
  const _Author({
    required this.item,
    required this.when,
    this.menu,
  });

  final FeedItem item;

  /// How long ago, after the name and the kind of post.
  final String when;
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final take = item.take;
    return LayoutBuilder(builder: (context, constraints) {
      // Phones give the name a line of its own, so it is never cut short.
      final narrow = constraints.maxWidth < 480;
      Widget name(bool hovered) => Text(
            take.authorName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: hoverStyle(context, PostLook.name, hovered: hovered),
          );
      final kind = PostTag(
        topicTagLabel(context.l10n, take.tag),
        key: ValueKey('calm-kind-${take.id}'),
      );
      final age = Text(
        when,
        maxLines: 1,
        style: PostLook.detail,
      );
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
                      // As tall as the lines beside it.
                      size: narrow ? 40 : 32,
                    ),
                    SizedBox(width: narrow ? 12 : 10),
                    Flexible(
                      child: narrow
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                name(hovered),
                                const SizedBox(height: 3),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    kind,
                                    const SizedBox(width: 8),
                                    Flexible(child: age),
                                  ],
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                Flexible(child: name(hovered)),
                                const SizedBox(width: 10),
                                kind,
                                const SizedBox(width: 10),
                                age,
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
    });
  }
}

/// Heart, replies and send, then the bookmark that keeps the post.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.item,
    required this.reviews,
    required this.onChanged,
    required this.onReplies,
  });

  final FeedItem item;
  final ReviewRepository reviews;
  final ValueChanged<Take> onChanged;
  final VoidCallback onReplies;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final take = item.take;
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TakeHeart(
                take: take,
                reviews: reviews,
                pill: true,
                onChanged: onChanged,
              ),
              const SizedBox(width: 8),
              PostAction(
                key: ValueKey('calm-replies-${take.id}'),
                icon: BootstrapIcons.chat,
                label: l10n.homeReplies(take.commentCount),
                // The iPhone's cards are narrower: the number, as the heart.
                text: isGlassPhone(context)
                    ? PostAction.count(take.commentCount)
                    : l10n.homeReplies(take.commentCount),
                onTap: onReplies,
              ),
              const SizedBox(width: 8),
              PostAction(
                key: ValueKey('calm-send-${take.id}'),
                icon: AppIcons.share,
                label: l10n.takeActionShare,
                onTap: () => showShareTakeSheet(
                  context,
                  take: take,
                  actions: ApiTakeActionsRepository(),
                  social: SocialRepository(),
                ),
              ),
            ],
          ),
          TakeSaveButton(take: take, reviews: reviews, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// Keeps a post's fresh copy after hearts, votes, edits or a delete.
mixin _PostState<T extends StatefulWidget> on State<T> {
  late FeedItem item;
  bool removed = false;

  /// Told about every fresh copy, so that the feed opens that one.
  ValueChanged<Take>? get onKept;

  void keep(Take take) {
    // "Undo" can come after the post has scrolled away.
    if (!mounted) return;
    setState(() {
      item = FeedItem(film: item.film, take: take);
      // Put away by its author, and back again with Undo.
      removed = take.isArchived;
    });
    onKept?.call(take);
  }

  Widget menu(ReviewRepository reviews, {VoidCallback? onRemoved}) =>
      TakeTopActions(
        key: ValueKey('calm-menu-${item.take.id}'),
        take: item.take,
        film: hasFilm(item) ? item.film : null,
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
    this.onOpenReplies,
    this.onRemoved,
    this.onChanged,
  });

  final FeedItem item;
  final ReviewRepository reviews;

  /// Opens the post's page; its own way when left out.
  final VoidCallback? onOpen;

  /// Opens it at its replies; as [onOpen] when left out.
  final VoidCallback? onOpenReplies;

  /// Called once the author deleted it from the ⋮ menu.
  final VoidCallback? onRemoved;

  /// The post after a heart, a vote or an edit.
  final ValueChanged<Take>? onChanged;

  @override
  Widget build(BuildContext context) => item.take.tag == TakeTag.review
      ? CalmTakeCard(
          item: item,
          reviews: reviews,
          onOpen: onOpen,
          onOpenReplies: onOpenReplies,
          onRemoved: onRemoved,
          onChanged: onChanged)
      : CalmTopicCard(
          item: item,
          reviews: reviews,
          onOpen: onOpen,
          onOpenReplies: onOpenReplies,
          onRemoved: onRemoved,
          onChanged: onChanged);
}

/// How long ago, for a post whose kind is already said elsewhere.
String _age(BuildContext context, Take take) => switch (take.createdAt) {
      final at? => relativeTakeTime(context, at),
      null => '',
    };

/// A take: who, then the whole poster, the film's name, how it felt and why.
class CalmTakeCard extends StatefulWidget {
  const CalmTakeCard({
    super.key,
    required this.item,
    required this.reviews,
    this.onOpen,
    this.onOpenReplies,
    this.onRemoved,
    this.onChanged,
  });

  final FeedItem item;
  final ReviewRepository reviews;
  final VoidCallback? onOpen;
  final VoidCallback? onOpenReplies;
  final VoidCallback? onRemoved;

  /// The post after a heart, a vote or an edit.
  final ValueChanged<Take>? onChanged;

  @override
  State<CalmTakeCard> createState() => _CalmTakeCardState();
}

class _CalmTakeCardState extends State<CalmTakeCard>
    with _PostState<CalmTakeCard> {
  @override
  ValueChanged<Take>? get onKept => widget.onChanged;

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
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => PostTextSize(
            child: _card(context, narrow: constraints.maxWidth < 480)),
      );

  Widget _card(BuildContext context, {required bool narrow}) {
    if (removed) return const SizedBox.shrink();
    final take = item.take;
    final feelings = take.authorFeelings;
    final open = widget.onOpen ??
        () => unawaited(openPost(context, item, widget.reviews));
    final replies = widget.onOpenReplies ??
        widget.onOpen ??
        () => unawaited(openPost(context, item, widget.reviews,
            atReplies: isGlassPhone(context)));

    final said = _Words(
      item: item,
      reviews: widget.reviews,
      onOpen: open,
      onChanged: keep,
      // The film is the title.
      withTitle: false,
      titleStyle: PostLook.title,
      bodyStyle: PostLook.review,
    );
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
                style: hoverStyle(context, PostLook.title, hovered: hovered),
              ),
            ),
          ),
        if (feelings.isNotEmpty) ...[
          const SizedBox(height: 10),
          FeelingChips(feelings),
        ],
        if (!narrow) ...[const SizedBox(height: 12), said],
      ],
    );
    // Open on the page, as topics are; a line between posts is enough.
    return Padding(
      key: ValueKey('calm-take-${take.id}'),
      padding: PostLook.paddingOf(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Author(
            item: item,
            when: _age(context, take),
            menu: menu(widget.reviews, onRemoved: widget.onRemoved),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasFilm(item)) ...[
                CalmPoster(film: item.film, width: PostLook.posterWidth),
                const SizedBox(width: PostLook.posterGap),
              ],
              Expanded(child: words),
            ],
          ),
          // Phones: the words get the whole width, under the film.
          if (narrow) ...[const SizedBox(height: 14), said],
          const SizedBox(height: 20),
          _Actions(
            item: item,
            reviews: widget.reviews,
            onChanged: keep,
            onReplies: replies,
          ),
        ],
      ),
    );
  }
}

/// How a film felt to someone, each feeling in its colour.
class FeelingChips extends StatelessWidget {
  const FeelingChips(this.feelings, {super.key});

  final List<FilmReaction> feelings;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final feeling in feelings)
            Container(
              padding: const EdgeInsetsDirectional.fromSTEB(7, 3, 9, 3),
              decoration: BoxDecoration(
                color: reactionColors(feeling).$1.withValues(alpha: .22),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FeelingIcon(feeling: feeling, size: 14),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(reactionLabel(context.l10n, feeling),
                        style: HomeLook.text(12, color: HomeLook.ink)),
                  ),
                ],
              ),
            ),
        ],
      );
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
    this.onOpenReplies,
    this.onRemoved,
    this.onChanged,
  });

  final FeedItem item;
  final ReviewRepository reviews;
  final VoidCallback? onOpen;
  final VoidCallback? onOpenReplies;
  final VoidCallback? onRemoved;

  /// The post after a heart, a vote or an edit.
  final ValueChanged<Take>? onChanged;

  @override
  State<CalmTopicCard> createState() => _CalmTopicCardState();
}

class _CalmTopicCardState extends State<CalmTopicCard>
    with _PostState<CalmTopicCard>, FollowsShowSpoilers {
  @override
  ValueChanged<Take>? get onKept => widget.onChanged;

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
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => PostTextSize(
            child: _card(context, narrow: constraints.maxWidth < 480)),
      );

  Widget _card(BuildContext context, {required bool narrow}) {
    if (removed) return const SizedBox.shrink();
    final take = item.take;
    final open = widget.onOpen ??
        () => unawaited(openPost(context, item, widget.reviews));
    final replies = widget.onOpenReplies ??
        widget.onOpen ??
        () => unawaited(openPost(context, item, widget.reviews,
            atReplies: isGlassPhone(context)));

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (subjectName(item) case final subject when subject.isNotEmpty) ...[
          Text(
            subject,
            key: ValueKey('calm-topic-subject-${take.id}'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PostLook.label,
          ),
          const SizedBox(height: 4),
        ],
        _Words(
          item: item,
          reviews: widget.reviews,
          onOpen: open,
          onChanged: keep,
          onRevealed: () => setState(() => _revealed = true),
          // It has the whole card's width, under the words and the poster.
          withPhoto: false,
          titleStyle: PostLook.title,
          // A few words without a title are one themselves.
          bodyStyle: take.title.trim().isEmpty && take.body.trim().length <= 140
              ? PostLook.title
              : PostLook.body,
        ),
      ],
    );
    final shown = !take.spoiler || take.isMine || _revealed || showSpoilers;
    final photo = switch (take.imageUrl) {
      final url? when url.isNotEmpty && shown => url,
      _ => null,
    };
    final video = shown ? take.videoUrl : null;
    // A poster as high as the words: a larger one would leave a hole beside
    // the picture. Small from the start where a spoiler still hides it.
    final small = (take.imageUrl?.isNotEmpty ?? false) || take.videoUrl != null;
    return Padding(
      key: ValueKey('calm-topic-${take.id}'),
      padding: PostLook.paddingOf(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Author(
            item: item,
            when: _age(context, take),
            menu: menu(widget.reviews, onRemoved: widget.onRemoved),
          ),
          const SizedBox(height: 16),
          if (take.person != null || hasFilm(item))
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The words lead a topic; the film leads a take.
                Expanded(child: words),
                const SizedBox(width: PostLook.posterGap),
                if (take.person case final person?)
                  CalmPortrait(
                    person: person,
                    width: small
                        ? PostLook.smallPosterWidth
                        : PostLook.posterWidth,
                    height: small
                        ? PostLook.smallPosterHeight
                        : PostLook.posterHeight,
                  )
                else
                  CalmPoster(
                      film: item.film,
                      width: small
                          ? PostLook.smallPosterWidth
                          : PostLook.posterWidth),
              ],
            )
          else
            words,
          if (photo != null) ...[
            const SizedBox(height: 16),
            TakePhoto(url: photo),
          ],
          if (video != null) ...[
            const SizedBox(height: 16),
            TopicVideo(url: video),
          ],
          const SizedBox(height: 20),
          _Actions(
            item: item,
            reviews: widget.reviews,
            onChanged: keep,
            onReplies: replies,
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
    required this.titleStyle,
    required this.bodyStyle,
    this.withTitle = true,
    this.withPhoto = true,
    this.onRevealed,
  });

  /// Whether the post's own title shows. Words that are only a title always
  /// do.
  final bool withTitle;

  /// Whether the post's photo stands under its words.
  final bool withPhoto;

  /// Called when a covered spoiler is asked for.
  final VoidCallback? onRevealed;

  final FeedItem item;
  final ReviewRepository reviews;
  final VoidCallback onOpen;
  final ValueChanged<Take> onChanged;
  final TextStyle titleStyle;
  final TextStyle bodyStyle;

  @override
  State<_Words> createState() => _WordsState();
}

class _WordsState extends State<_Words> with FollowsShowSpoilers {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final take = item.take;
    final body = take.body.trim();
    final title = widget.withTitle || body.isEmpty ? null : '';
    if (take.spoiler && !take.isMine && !_revealed && !showSpoilers) {
      return CalmSpoilerCover(
        take: take,
        title: title,
        titleStyle: widget.titleStyle,
        bodyStyle: widget.bodyStyle,
        onShow: () {
          setState(() => _revealed = true);
          widget.onRevealed?.call();
        },
      );
    }
    final scene = [
      if (take.scene.isNotEmpty) take.scene,
      if (take.timecode.isNotEmpty) take.timecode,
    ].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (scene.isNotEmpty) ...[
          Text(scene, style: PostLook.label),
          const SizedBox(height: 4),
        ],
        CalmTap(
          onTap: widget.onOpen,
          radius: 8,
          builder: (context, _) => TakeTextBlock(
            take: take,
            gap: 8,
            title: title,
            titleStyle: widget.titleStyle,
            body: body.isEmpty
                ? null
                : Text(
                    body,
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                    style: widget.bodyStyle,
                  ),
          ),
        ),
        if (take.imageUrl case final url?
            when widget.withPhoto && url.isNotEmpty) ...[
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

/// A spoiler's own words out of focus until the reader asks to see them. Only
/// its first lines, and nothing else that comes with it.
class CalmSpoilerCover extends StatelessWidget {
  const CalmSpoilerCover({
    super.key,
    required this.take,
    required this.onShow,
    required this.titleStyle,
    required this.bodyStyle,
    this.title,
  });

  /// Shown for the post's own title; empty for none.
  final String? title;

  final Take take;
  final VoidCallback onShow;
  final TextStyle titleStyle;
  final TextStyle bodyStyle;

  @override
  Widget build(BuildContext context) {
    final body = take.body.trim();
    return OutOfFocus(
      key: const ValueKey('calm-spoiler'),
      onShown: onShow,
      child: TakeTextBlock(
        take: take,
        gap: 8,
        title: title,
        titleStyle: titleStyle,
        titleMaxLines: 2,
        body: body.isEmpty
            ? null
            : Text(body,
                maxLines: 4, overflow: TextOverflow.clip, style: bodyStyle),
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
    this.labelOf,
  });

  final Take take;
  final ReviewRepository reviews;
  final ValueChanged<Take> onChanged;

  /// Other words for an answer, such as its translation; null for its own.
  final String? Function(PollOption option)? labelOf;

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
      messenger?.toastFailed(failed);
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
            padding: const EdgeInsets.only(bottom: 8),
            child: _option(option, total, results),
          ),
        const SizedBox(height: 4),
        Text(l10n.pollVoteCount(total),
            style: HomeLook.text(13, color: HomeLook.muted)),
      ],
    );
  }

  /// Read as plain text; only the reader's own choice is bold.
  Widget _option(PollOption option, int total, bool results) {
    final mine = widget.take.myPollOptionId == option.id;
    final share = results && total > 0 ? option.votes / total : 0.0;
    return CalmTap(
      key: ValueKey('calm-poll-${option.id}'),
      onTap: () => _vote(option),
      radius: 12,
      selected: mine,
      builder: (context, hovered) => Container(
        constraints: const BoxConstraints(minHeight: 46),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: hovered
              ? Color.alphaBlend(HomeLook.line, HomeLook.soft)
              : HomeLook.soft,
          borderRadius: BorderRadius.circular(12),
        ),
        foregroundDecoration: mine
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: HomeLook.accent, width: 1.5),
              )
            : null,
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Positioned.fill(
              child: AnimatedFractionallySizedBox(
                duration: calmMotion(HomeLook.open),
                curve: Curves.easeOut,
                alignment: AlignmentDirectional.centerStart,
                widthFactor: share,
                child: ColoredBox(color: HomeLook.accent.withValues(alpha: .2)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              child: Row(
                children: [
                  Expanded(
                    child: Text(widget.labelOf?.call(option) ?? option.label,
                        style: HomeLook.text(17,
                            weight: mine ? FontWeight.w600 : FontWeight.w400,
                            color: mine ? HomeLook.ink : HomeLook.body,
                            height: 1.35)),
                  ),
                  if (results) ...[
                    const SizedBox(width: 12),
                    Text('${(share * 100).round()}%',
                        style: HomeLook.text(15,
                            weight: mine ? FontWeight.w500 : FontWeight.w400,
                            color: mine ? HomeLook.accent : HomeLook.muted)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
