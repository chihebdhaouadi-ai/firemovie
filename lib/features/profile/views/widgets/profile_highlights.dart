import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n_context.dart';
import '../../../home/bloc/home_bloc.dart';
import '../../../home/bloc/home_screen_event.dart';
import '../../../home/data/home_models.dart';
import '../../../home/data/home_repository.dart';
import '../../../home/views/edit_film_list_screen.dart';
import '../../../movie_lists/data/movie_list_repository.dart';
import '../../../movie_lists/presentation/create_movie_list_screen.dart';
import 'own_profile_header.dart';

/// The circular shortcuts above the profile tabs.
class ProfileHighlights extends StatefulWidget {
  const ProfileHighlights(
      {super.key, this.repository, this.movieLists, this.onCreated});
  final HomeRepository? repository;
  final MovieListRepository? movieLists;
  final VoidCallback? onCreated;

  @override
  State<ProfileHighlights> createState() => _ProfileHighlightsState();
}

class _ProfileHighlightsState extends State<ProfileHighlights> {
  late final HomeRepository _repository =
      widget.repository ?? ApiHomeRepository();
  static const lists = [HomeList.top5, HomeList.watched, HomeList.watchlist];
  Map<HomeList, List<Film>> _films = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      for (final list in lists)
        _repository.fetch(list).catchError((Object _) => const <Film>[]),
    ]);
    if (mounted) setState(() => _films = Map.fromIterables(lists, results));
  }

  Future<void> _open(HomeList list, String title) async {
    final existing = context.read<HomeBloc?>();
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) {
        final page = EditFilmListScreen(list: list, title: title);
        return existing != null
            ? BlocProvider.value(value: existing, child: page)
            : BlocProvider(
                create: (_) => HomeBloc(
                    repository: _repository, gateway: FakePointsGateway())
                  ..add(const HomeStarted()),
                child: page);
      },
    ));
    if (mounted) _load();
  }

  Future<void> _newList() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => CreateMovieListScreen(
              repository: widget.movieLists ?? ApiMovieListRepository())),
    );
    if (result != null && mounted) {
      widget.onCreated?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [
      l10n.profileTopFive,
      l10n.homeWatchedTitle,
      l10n.homeWatchlistTitle,
      l10n.notificationsGroupNew
    ];
    return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: constraints.maxWidth > 640
                  ? const EdgeInsetsDirectional.fromSTEB(32, 40, 32, 28)
                  : const EdgeInsetsDirectional.fromSTEB(12, 24, 12, 20),
              child: Row(children: [
                for (var i = 0; i < 4; i++) ...[
                  if (i > 0) const SizedBox(width: 18),
                  _Highlight(
                    label: labels[i],
                    image: i < 3 && (_films[lists[i]]?.isNotEmpty ?? false)
                        ? _films[lists[i]]!.first.posterUrl
                        : null,
                    isNew: i == 3,
                    onTap: i == 3
                        ? _newList
                        : () => _open(
                            lists[i], i == 0 ? l10n.homeTop5Title : labels[i]),
                  ),
                ],
              ]),
            ));
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight(
      {required this.label,
      required this.image,
      required this.isNew,
      required this.onTap});
  final String label;
  final String? image;
  final bool isNew;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 84,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 78,
              height: 78,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border:
                      Border.all(color: ProfileColors.line(context), width: 2)),
              child: ClipOval(
                  child: image != null && image!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: image!,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => _placeholder(context))
                      : _placeholder(context)),
            ),
            const SizedBox(height: 8),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    TextStyle(fontSize: 13, color: ProfileColors.ink(context))),
          ]),
        ),
      );

  Widget _placeholder(BuildContext context) => ColoredBox(
        color: ProfileColors.card(context),
        child: Center(
            child: Icon(isNew ? Icons.add : Icons.movie_outlined,
                color: ProfileColors.muted(context), size: 30)),
      );
}
