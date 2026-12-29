import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../features/find/views/find_film_screen.dart';
import '../../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../../core/l10n_context.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../home/data/home_models.dart';
import 'profile_loading.dart';
import 'profile_takes.dart';

class MyTakesSection extends StatefulWidget {
  const MyTakesSection({super.key, this.reviews});

  final ReviewRepository? reviews;

  @override
  State<MyTakesSection> createState() => _MyTakesSectionState();
}

class _MyTakesSectionState extends State<MyTakesSection> {
  late final ReviewRepository _reviews =
      widget.reviews ?? ApiReviewRepository();
  List<FeedItem>? _items;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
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
              : items.isEmpty
                  ? CalmEmpty(
                      text: l10n.homeMyTakesEmpty,
                      action: l10n.profileFindFilm,
                      onAction: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                            builder: (_) => const FindFilmScreen()),
                      ),
                    )
                  : ProfileTakes(
                      items: items,
                      reviews: _reviews,
                      // It may have been edited or deleted there.
                      onClosed: () => unawaited(_load()),
                    ),
    );
  }
}
