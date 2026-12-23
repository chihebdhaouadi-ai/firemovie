import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/session.dart';
import '../../../../core/auth/auth_gate.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../film_reviews/presentation/widgets/take_heart.dart'
    show heartColor;
import '../../../home/views/widgets/film_tile.dart';
import '../../data/movie_list.dart';
import '../../data/movie_list_repository.dart';

/// Width of a list card in a row.
const double movieListCardWidth = 280;

/// Height of the poster collage on a list card.
const double movieListArtworkHeight = 308;

/// Height reserved for each card in the horizontal list.
const double movieListCardHeight = 420;

/// A posted list: a poster collage, title, owner and film count, plus actions.
///
/// The heart and save work from the card when a [repository] is given; they
/// fill at once and go back if the server refuses. Comments open the list.
/// Owners see the save count but cannot save their own list.
class MovieListCard extends StatefulWidget {
  const MovieListCard({
    super.key,
    required this.list,
    required this.onTap,
    this.repository,
    this.onComment,
  });

  final MovieList list;

  /// Opens the list.
  final VoidCallback onTap;

  /// Where hearts and saves go. Without one the row only shows the counts.
  final MovieListRepository? repository;

  /// Opens the list's comments; [onTap] when left out.
  final VoidCallback? onComment;

  @override
  State<MovieListCard> createState() => _MovieListCardState();
}

class _MovieListCardState extends State<MovieListCard> {
  late MovieList _list = widget.list;
  bool _busy = false;

  @override
  void didUpdateWidget(covariant MovieListCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_busy && widget.list != oldWidget.list) _list = widget.list;
  }

  Future<void> _toggleHeart() async {
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonReact)) {
      return;
    }
    if (!mounted) return;
    final repository = widget.repository;
    if (repository == null || _busy) return;
    final before = _list;
    final liked = !before.liked;
    unawaited(HapticFeedback.lightImpact());
    setState(() {
      _busy = true;
      _list =
          before.copyWith(liked: liked, likes: before.likes + (liked ? 1 : -1));
    });
    try {
      final saved = await repository.setLike(before.id, active: liked);
      if (!mounted) return;
      setState(
          () => _list = _list.copyWith(liked: saved.liked, likes: saved.likes));
    } catch (_) {
      if (!mounted) return;
      setState(() => _list = before);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(context.l10n.reviewVoteFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleSave() async {
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonSave)) {
      return;
    }
    if (!mounted) return;
    final repository = widget.repository;
    if (repository == null || _busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final before = _list;
    final saved = !before.saved;
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _busy = true;
      _list = before.copyWith(
        saved: saved,
        saves: (before.saves + (saved ? 1 : -1)).clamp(0, 1 << 30),
      );
    });
    messenger?.hideCurrentSnackBar();
    try {
      final result = await repository.setSaved(before.id, active: saved);
      if (!mounted) return;
      setState(() =>
          _list = _list.copyWith(saved: result.saved, saves: result.saves));
      messenger?.showSnackBar(SnackBar(
        content: Text(saved ? l10n.listSavedToast : l10n.listUnsavedToast),
      ));
    } catch (_) {
      if (!mounted) return;
      setState(() => _list = before);
      messenger?.showSnackBar(SnackBar(content: Text(l10n.listSaveFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = _list;
    final canAct = widget.repository != null;
    return SizedBox(
      width: movieListCardWidth,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: LuxeColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: LuxeColors.hair),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    button: true,
                    label:
                        '${list.name}, ${l10n.listFilmCount(list.filmCount)}, '
                        '${l10n.listBy('@${list.owner.username}')}',
                    // The tap area is excluded below; keep its action for screen readers.
                    onTap: widget.onTap,
                    excludeSemantics: true,
                    child: GestureDetector(
                      key: Key('movie-list-${list.id}'),
                      onTap: widget.onTap,
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MovieListPosterGrid(
                            posters: list.posters,
                            filmCount: list.filmCount,
                            height: movieListArtworkHeight,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            list.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: LuxeColors.text,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${l10n.listBy('@${list.owner.username}')} · '
                          '${l10n.listFilmCount(list.filmCount)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              TextStyle(color: LuxeColors.muted, fontSize: 12),
                        ),
                      ),
                      _Stat(
                        key: Key('movie-list-heart-${list.id}'),
                        icon: list.liked
                            ? BootstrapIcons.heart_fill
                            : BootstrapIcons.heart,
                        color: list.liked ? heartColor : LuxeColors.muted,
                        count: list.likes,
                        label:
                            '${l10n.takeHeartLike}, ${l10n.takeHeartCount(list.likes)}',
                        selected: list.liked,
                        onTap: canAct ? _toggleHeart : null,
                      ),
                      const SizedBox(width: 8),
                      _Stat(
                        key: Key('movie-list-comments-${list.id}'),
                        icon: BootstrapIcons.chat,
                        color: LuxeColors.muted,
                        count: list.comments,
                        label: l10n.listCommentCount(list.comments),
                        onTap: widget.onComment ?? widget.onTap,
                      ),
                    ],
                  ),
                ],
              ),
              Positioned(
                top: 8,
                right: 8,
                child: _SaveButton(
                  key: Key('movie-list-save-${list.id}'),
                  saved: list.saved,
                  saves: list.saves,
                  isMine: list.isMine,
                  onTap: canAct && !list.isMine ? _toggleSave : null,
                  label: list.isMine
                      ? l10n.listSaveCount(list.saves)
                      : list.saved
                          ? l10n.listUnsave
                          : l10n.listSave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({
    super.key,
    required this.saved,
    required this.saves,
    required this.isMine,
    required this.onTap,
    required this.label,
  });

  final bool saved;
  final int saves;
  final bool isMine;
  final VoidCallback? onTap;
  final String label;

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          Tooltip(
            message: label,
            child: Semantics(
              button: onTap != null,
              selected: saved,
              label: isMine ? label : '$label, ${_Stat._short(saves)}',
              onTap: onTap,
              excludeSemantics: true,
              child: Material(
                color: Colors.black.withValues(alpha: .68),
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onTap,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      saved
                          ? BootstrapIcons.bookmark_fill
                          : BootstrapIcons.bookmark,
                      size: 19,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: -5,
            bottom: -3,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: LuxeColors.surface2,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: LuxeColors.hair),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  child: Text(
                    _Stat._short(saves),
                    style: TextStyle(
                      color: LuxeColors.text,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
}

/// One icon in the card's action row, with an optional count. Keeps a
/// 44 pt tall tap area even though the icon is small.
class _Stat extends StatelessWidget {
  const _Stat({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.count,
    this.selected = false,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback? onTap;
  final int? count;
  final bool selected;

  static String _short(int n) =>
      n >= 1000 ? '${(n / 1000).toStringAsFixed(n >= 10000 ? 0 : 1)}k' : '$n';

  @override
  Widget build(BuildContext context) {
    final count = this.count;
    return Tooltip(
      message: label,
      child: Semantics(
        button: onTap != null,
        selected: selected,
        label: label,
        // The tap area is excluded below; keep its action for screen readers.
        onTap: onTap,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 22,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 32),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: motionDuration(
                      context, const Duration(milliseconds: 200)),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child:
                      Icon(icon, key: ValueKey(icon), size: 20, color: color),
                ),
                if (count != null) ...[
                  const SizedBox(width: 5),
                  Text(
                    _short(count),
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A compact poster mosaic, with a larger lead poster and a final-tile count.
class MovieListPosterGrid extends StatelessWidget {
  const MovieListPosterGrid({
    super.key,
    required this.posters,
    required this.filmCount,
    required this.height,
    this.onPosterTap,
  });

  final List<String> posters;
  final int filmCount;
  final double height;

  /// Called with a cover's position when it is tapped; covers are not
  /// tappable on their own when this is left out.
  final ValueChanged<int>? onPosterTap;

  @override
  Widget build(BuildContext context) {
    final visiblePosters = posters.take(5).toList();
    final count = visiblePosters.isEmpty ? 1 : visiblePosters.length;
    final tiles = [
      for (var i = 0; i < count; i++)
        _PosterTile(
          url: visiblePosters.isEmpty ? null : visiblePosters[i],
          moreCount: i == count - 1 && filmCount > count
              ? filmCount - count + 1
              : null,
          onTap: visiblePosters.isEmpty || onPosterTap == null
              ? null
              : () => onPosterTap!(i),
          key: ValueKey('movie-list-poster-$i'),
        ),
    ];

    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: switch (count) {
          1 => tiles.single,
          2 || 3 => Row(
              children: [
                for (var i = 0; i < count; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(child: tiles[i]),
                ],
              ],
            ),
          4 => Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: tiles[0]),
                      const SizedBox(width: 4),
                      Expanded(child: tiles[1]),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: tiles[2]),
                      const SizedBox(width: 4),
                      Expanded(child: tiles[3]),
                    ],
                  ),
                ),
              ],
            ),
          _ => Row(
              children: [
                Expanded(flex: 2, child: tiles[0]),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(child: tiles[1]),
                      const SizedBox(height: 4),
                      Expanded(child: tiles[2]),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(child: tiles[3]),
                      const SizedBox(height: 4),
                      Expanded(child: tiles[4]),
                    ],
                  ),
                ),
              ],
            ),
        },
      ),
    );
  }
}

class _PosterTile extends StatelessWidget {
  const _PosterTile({
    super.key,
    required this.url,
    this.moreCount,
    this.onTap,
  });

  final String? url;
  final int? moreCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (url == null || url!.isEmpty)
                const PosterPlaceholder()
              else
                PosterImage(
                  url: url!,
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                ),
              if (moreCount case final count?)
                ColoredBox(
                  color: Colors.black.withValues(alpha: .68),
                  child: Center(
                    child: Text(
                      '+$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              if (onTap != null)
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: onTap),
                ),
            ],
          ),
        ),
      );
}
