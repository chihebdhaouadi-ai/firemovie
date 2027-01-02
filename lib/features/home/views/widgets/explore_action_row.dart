import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/session.dart';
import '../../../../core/auth/auth_gate.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../film_reviews/data/api_review_repository.dart';
import '../../../film_reviews/data/review_repository.dart';
import '../../../film_reviews/data/take_actions_repository.dart';
import '../../../film_reviews/domain/take.dart';
import '../../../film_reviews/presentation/widgets/take_actions.dart';
import '../../../film_reviews/presentation/widgets/post_action.dart';
import '../../../film_reviews/presentation/widgets/take_heart.dart';
import '../../../social/data/social_repository.dart';

/// Icon size shared by every button in the row.
const double exploreActionIconSize = 22;

/// The one action row under every Explore post, whatever its type:
/// heart · comments · send ··········· save.
///
/// The heart is [TakeHeart]; comments open the thread through [onComment];
/// send opens the existing "Send to friends" sheet; save bookmarks the take
/// to the viewer's profile. Authors cannot save their own take, so the save
/// button is left out for them.
class ExploreActionRow extends StatefulWidget {
  const ExploreActionRow({
    super.key,
    required this.take,
    required this.onComment,
    this.commentCount,
    this.reviews,
    this.actions,
    this.social,
    this.foregroundColor,
    this.onChanged,
  });

  final Take take;

  /// Opens the take's replies.
  final VoidCallback onComment;

  /// The comment count to show; [Take.commentCount] when left out.
  final int? commentCount;

  /// Where hearts and saves go; the real API when left out.
  final ReviewRepository? reviews;

  /// Where shares go; the real API when left out.
  final TakeActionsRepository? actions;

  /// Where the friends list for sharing comes from.
  final SocialRepository? social;

  /// Overrides default icon/count colors when the row is over a dark overlay.
  final Color? foregroundColor;

  /// Called with the saved take after a heart or a save went through.
  final ValueChanged<Take>? onChanged;

  @override
  State<ExploreActionRow> createState() => _ExploreActionRowState();
}

class _ExploreActionRowState extends State<ExploreActionRow> {
  late bool _saved = widget.take.isSaved;
  bool _saving = false;

  @override
  void didUpdateWidget(covariant ExploreActionRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_saving && widget.take.isSaved != oldWidget.take.isSaved) {
      _saved = widget.take.isSaved;
    }
  }

  /// Flips the bookmark at once and saves in the background, going back if
  /// the server refuses.
  Future<void> _toggleSave() async {
    if (_saving) return;
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonSave)) {
      return;
    }
    if (!mounted) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final saved = !_saved;
    setState(() {
      _saving = true;
      _saved = saved;
    });
    try {
      final updated = await (widget.reviews ?? ApiReviewRepository())
          .setSaved(widget.take.id, active: saved);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saved = updated.isSaved;
      });
      widget.onChanged?.call(updated);
      messenger?.toastSaved(saved ? l10n.takeSavedToast : l10n.takeUnsavedToast,
          saved: saved);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saved = !saved;
      });
      messenger?.toastFailed(l10n.takeSaveFailed);
    }
  }

  Future<void> _share() => showShareTakeSheet(
        context,
        take: widget.take,
        actions: widget.actions ?? ApiTakeActionsRepository(),
        social: widget.social ?? SocialRepository(),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final take = widget.take;
    final comments = widget.commentCount ?? take.commentCount;
    return Row(
      children: [
        TakeHeart(
          take: take,
          reviews: widget.reviews,
          size: exploreActionIconSize,
          foregroundColor: widget.foregroundColor,
          pill: widget.foregroundColor == null,
          onChanged: widget.onChanged,
        ),
        if (widget.foregroundColor == null) const SizedBox(width: 8),
        _ActionButton(
          key: Key('explore-comments-${take.id}'),
          icon: BootstrapIcons.chat,
          label: l10n.filmTakeComments(comments),
          count: comments,
          foregroundColor: widget.foregroundColor,
          onTap: widget.onComment,
        ),
        if (widget.foregroundColor == null) const SizedBox(width: 8),
        _ActionButton(
          key: Key('explore-send-${take.id}'),
          icon: AppIcons.share,
          label: l10n.takeActionShare,
          foregroundColor: widget.foregroundColor,
          onTap: _share,
        ),
        const Spacer(),
        if (!take.isMine)
          _ActionButton(
            key: Key('explore-save-${take.id}'),
            icon:
                _saved ? BootstrapIcons.bookmark_fill : BootstrapIcons.bookmark,
            label: _saved ? l10n.takeActionUnsave : l10n.takeActionSave,
            selected: _saved,
            foregroundColor: widget.foregroundColor,
            onTap: _toggleSave,
          ),
      ],
    );
  }
}

/// One icon button in the row, with an optional count beside it. Matches
/// [TakeHeart]'s 44 pt reach and type so the row reads as one piece.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.count,
    this.selected = false,
    this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int? count;
  final bool selected;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    const size = exploreActionIconSize;
    final count = this.count;
    // On the page, like every other post; over a picture, only the icon.
    if (foregroundColor == null) {
      return PostAction(
        icon: icon,
        label: label,
        text: count == null ? null : PostAction.count(count),
        selected: selected,
        onTap: onTap,
      );
    }
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        // The tap area is excluded below; keep its action for screen readers.
        onTap: onTap,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: size + 6,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: size,
                    color: foregroundColor ??
                        (selected ? LuxeColors.text : LuxeColors.muted),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      '$count',
                      style: TextStyle(
                        color: foregroundColor ?? LuxeColors.text,
                        fontSize: size * .76,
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
      ),
    );
  }
}
