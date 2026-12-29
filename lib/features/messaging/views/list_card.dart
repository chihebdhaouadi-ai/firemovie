import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';
import '../../../core/widgets/luxe_palette.dart';
import '../../movie_lists/data/movie_list.dart';
import '../../movie_lists/data/movie_list_repository.dart';
import '../../movie_lists/presentation/movie_list_screen.dart';
import '../../profile/views/challenge_screen.dart';
import '../../profile/views/widgets/watch_challenge_card.dart'
    show challengeCopy;
import '../data/messaging_models.dart';

/// A movie list sent in the chat: its name, who made it, a few posters and
/// how many films. Tapping it opens the list.
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.list, this.mine = false});

  final SharedList list;

  /// Whether I sent it (the label then speaks from my side).
  final bool mine;

  void _open(BuildContext context) {
    // The list page loads the full list from this id.
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MovieListScreen(
          list: MovieList(
            id: list.listId,
            name: list.name,
            owner: ListPerson(id: 0, username: list.owner),
            isMine: false,
            filmCount: list.filmCount,
            posters: list.posters,
          ),
          repository: ApiMovieListRepository(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _FilmSetCard(
      icon: BootstrapIcons.collection_play,
      label: mine ? l10n.chatYouSharedList : l10n.chatListShared,
      name: list.name,
      owner: list.owner,
      filmCount: list.filmCount,
      posters: list.posters,
      mine: mine,
      onTap: () => _open(context),
    );
  }
}

/// A watch challenge sent in the chat. Tapping it opens the challenge, where
/// you can join.
class ChallengeChatCard extends StatelessWidget {
  const ChallengeChatCard({
    super.key,
    required this.challenge,
    this.mine = false,
  });

  final SharedChallenge challenge;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Curated ones are named in the reader's language, not the sender's.
    final curated = challengeCopy(l10n, challenge.key).title;
    return _FilmSetCard(
      icon: BootstrapIcons.trophy,
      label: mine ? l10n.chatYouSharedChallenge : l10n.chatChallengeShared,
      name: curated == challenge.key ? challenge.name : curated,
      owner: challenge.owner,
      filmCount: challenge.filmCount,
      posters: challenge.posters,
      mine: mine,
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => ChallengeScreen(challengeKey: challenge.key),
        ),
      ),
    );
  }
}

/// A set of films in the chat: what it is, a few posters, its name and who
/// made it.
class _FilmSetCard extends StatelessWidget {
  const _FilmSetCard({
    required this.icon,
    required this.label,
    required this.name,
    required this.owner,
    required this.filmCount,
    required this.posters,
    required this.mine,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String name;
  final String owner;
  final int filmCount;
  final List<String> posters;
  final bool mine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final posters = this.posters.where((p) => p.startsWith('http')).toList();
    return Semantics(
      button: true,
      child: Material(
        color: mine ? LuxeColors.surface : LuxeColors.surface2,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          hoverColor: LuxeColors.text.withValues(alpha: .07),
          onTap: onTap,
          child: SizedBox(
            width: 360,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 13, color: LuxeColors.muted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: LuxeColors.muted,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(BootstrapIcons.chevron_right,
                          size: 12, color: LuxeColors.muted),
                    ],
                  ),
                  if (posters.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final poster in posters.take(4))
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: CachedNetworkImage(
                                imageUrl: poster,
                                width: 44,
                                height: 64,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => SizedBox(
                                  width: 44,
                                  height: 64,
                                  child: ColoredBox(color: LuxeColors.hair),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: LuxeColors.text,
                      fontSize: 15,
                      height: 1.3,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (owner.isNotEmpty) l10n.listBy(owner),
                      l10n.listFilmCount(filmCount),
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: LuxeColors.muted, fontSize: 15),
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
