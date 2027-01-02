import 'dart:async';

import 'package:flutter/material.dart';

import '../../../film_reviews/presentation/widgets/my_takes.dart';
import '../../../film_reviews/data/take_actions_repository.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../features/find/views/find_film_screen.dart';
import '../../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../../core/l10n_context.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../home/data/home_models.dart';
import 'profile_loading.dart';
import 'profile_takes.dart';

class MyTakesSection extends StatefulWidget {
  const MyTakesSection({super.key, this.reviews, this.actions});

  final ReviewRepository? reviews;

  /// Where the archived ones come from; the real API when left out.
  final TakeActionsRepository? actions;

  @override
  State<MyTakesSection> createState() => _MyTakesSectionState();
}

class _MyTakesSectionState extends State<MyTakesSection> {
  late final ReviewRepository _reviews =
      widget.reviews ?? ApiReviewRepository();
  late final TakeActionsRepository _actions =
      widget.actions ?? ApiTakeActionsRepository();
  List<FeedItem>? _items;
  bool _failed = false;

  /// What only the viewer sees, folded up under the others.
  List<FeedItem> _archived = const [];
  bool _archiveOpen = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    unawaited(_load());
    unawaited(_loadArchive());
  }

  Future<void> _loadArchive() async {
    try {
      final items = await _actions.archivedTakes();
      if (mounted) setState(() => _archived = items);
    } catch (_) {
      // Without them the page is as it was.
    }
  }

  Future<void> _load() async {
    try {
      final items = await _reviews.fetchMyTakes();
      if (!mounted) return;
      setState(() {
        _items = items;
        _failed = false;
      });
    } catch (_) {
      // What is there already stays.
      if (!mounted || _items != null) return;
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = _items;
    return KeyedSubtree(
      key: const Key('profile-my-takes'),
      child: _failed
          ? CalmEmpty(
              text: l10n.reviewTakesFailed,
              action: l10n.profileRetry,
              onAction: () {
                setState(() => _failed = false);
                unawaited(_load());
              },
            )
          : items == null
              ? const ProfileLoading()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (items.isEmpty)
                      CalmEmpty(
                        text: l10n.homeMyTakesEmpty,
                        action: l10n.profileFindFilm,
                        onAction: () => Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                              builder: (_) => const FindFilmScreen()),
                        ),
                      )
                    else
                      _takes(items),
                    if (_archived.isNotEmpty) ..._archive(l10n),
                  ],
                ),
    );
  }

  Widget _takes(List<FeedItem> items) => ProfileTakes(
        items: items,
        reviews: _reviews,
        // It may have been edited, put away or deleted there.
        onClosed: _reload,
      );

  List<Widget> _archive(AppLocalizations l10n) => [
        const SizedBox(height: 12),
        ArchiveLine(
          text: l10n.takesArchived(_archived.length),
          open: _archiveOpen,
          onTap: () => setState(() => _archiveOpen = !_archiveOpen),
        ),
        if (_archiveOpen) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(l10n.takesArchivedNote,
                style: HomeLook.text(13, color: HomeLook.muted)),
          ),
          _takes(_archived),
        ],
      ];
}
