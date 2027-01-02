import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/profile_models.dart';
import 'profile_game_kit.dart';
import '../../../../core/widgets/game_button.dart';

/// Stat accents, matching the SAGE game palette.
Color get _reviewsColor =>
    themed(const Color(0xFF6AA8FF), const Color(0xFF1C5FB0));
Color get _reactionsColor =>
    themed(const Color(0xFFFFD75E), const Color(0xFF8A5A00));
Color get _commentsColor =>
    themed(const Color(0xFFFF8A4A), const Color(0xFFB0481A));

/// Three raised stat cards: reviews, reactions received, comments written.
class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow({super.key, required this.progress});

  final ProfileProgress progress;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: GameStatCard(
            label: l10n.profileStatReviews,
            value: _compact(progress.reviews),
            color: _reviewsColor,
          ),
        ),
        SizedBox(width: tokens.spaceSm),
        Expanded(
          child: GameStatCard(
            label: l10n.profileStatReactions,
            value: _compact(progress.reactions),
            color: _reactionsColor,
          ),
        ),
        SizedBox(width: tokens.spaceSm),
        Expanded(
          child: GameStatCard(
            label: l10n.profileStatComments,
            value: _compact(progress.comments),
            color: _commentsColor,
          ),
        ),
      ],
    );
  }

  static String _compact(int value) {
    if (value >= 1000) {
      final thousands = value / 1000;
      return '${thousands.toStringAsFixed(thousands >= 10 ? 0 : 1)}K';
    }
    return '$value';
  }
}

Future<void> showProfileBlockDialog(BuildContext context) {
  final l10n = context.l10n;

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(l10n.profileBlockTitle),
      content: TextField(
        maxLines: 3,
        decoration: InputDecoration(hintText: l10n.profileBlockReasonHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.profileBlockNo),
        ),
        GameButton(
          label: l10n.profileBlockYes,
          style: GameButtonStyle.dark,
          onPressed: null,
        ),
      ],
    ),
  );
}
