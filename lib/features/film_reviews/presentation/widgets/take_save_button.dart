import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/auth/auth_gate.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/session.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../data/review_repository.dart';
import '../../domain/take.dart';
import 'post_action.dart';

/// Keeps a take or topic for later, or lets go of it. Turns at once and saves
/// in the background, turning back if the server refuses. Saved posts are on
/// your profile. Your own need no saving.
class TakeSaveButton extends StatefulWidget {
  const TakeSaveButton({
    super.key,
    required this.take,
    required this.reviews,
    required this.onChanged,
  });

  final Take take;
  final ReviewRepository reviews;

  /// The post as the server has it after a save.
  final ValueChanged<Take> onChanged;

  @override
  State<TakeSaveButton> createState() => _TakeSaveButtonState();
}

class _TakeSaveButtonState extends State<TakeSaveButton> {
  /// What was asked for while the answer is on its way.
  bool? _asked;

  bool get _saved => _asked ?? widget.take.isSaved;

  Future<void> _toggle() async {
    if (_asked != null) return;
    if (Session.isGuest &&
        !await signInFirst(context, context.l10n.authReasonSave)) {
      return;
    }
    if (!mounted) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final saved = !_saved;
    setState(() => _asked = saved);
    var failed = false;
    try {
      final updated =
          await widget.reviews.setSaved(widget.take.id, active: saved);
      if (mounted) widget.onChanged(updated);
    } catch (_) {
      failed = true;
    }
    if (mounted) setState(() => _asked = null);
    if (failed) {
      messenger?.toastFailed(l10n.takeSaveFailed);
    } else {
      messenger?.toastSaved(saved ? l10n.takeSavedToast : l10n.takeUnsavedToast,
          saved: saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.take.isMine) return const SizedBox.shrink();
    final l10n = context.l10n;
    return PostAction(
      key: ValueKey('take-save-${widget.take.id}'),
      icon: _saved ? BootstrapIcons.bookmark_fill : BootstrapIcons.bookmark,
      label: _saved ? l10n.takeActionUnsave : l10n.takeActionSave,
      selected: _saved,
      onTap: () => unawaited(_toggle()),
    );
  }
}
