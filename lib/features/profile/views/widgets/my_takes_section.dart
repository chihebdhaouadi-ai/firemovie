import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/layout/window_size.dart';
import '../../../../features/find/views/find_film_screen.dart';
import '../../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../home/data/home_models.dart';
import 'profile_take_grid.dart';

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
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final items = _items;

    return Column(
      key: const Key('profile-my-takes'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: tokens.spaceLg),
        if (items == null && !_failed)
          Text(
            l10n.overviewLoading,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: AppColors.textMuted),
          )
        else if (_failed)
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.reviewTakesFailed,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _items = null;
                    _failed = false;
                  });
                  unawaited(_load());
                },
                child: Text(l10n.profileRetry),
              ),
            ],
          )
        else if (items!.isEmpty && !WindowSizeClass.of(context).hasSideNav)
          Text(
            l10n.homeMyTakesEmpty,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: AppColors.textMuted),
          )
        else if (items.isEmpty)
          CalmEmpty(
            text: l10n.homeMyTakesEmpty,
            action: l10n.profileFindFilm,
            onAction: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => const FindFilmScreen()),
            ),
          )
        else
          ProfileTakeGrid(
            items: items,
            reviews: _reviews,
            keyPrefix: 'profile-take',
          ),
      ],
    );
  }
}
