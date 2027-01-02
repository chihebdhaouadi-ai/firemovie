import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/ios_icons.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/glass_alert.dart';
import '../../../../core/widgets/glass_menu.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/session.dart';
import '../../../../core/auth/auth_gate.dart';
import '../../../../core/api_config.dart';
import '../../../../core/routing/app_address.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../social/data/social_models.dart';
import '../../../social/data/social_repository.dart';
import '../../../home/data/home_models.dart' show Film;
import '../../../home/views/widgets/film_tile.dart' show FilmPoster;
import '../../../home/views/widgets/take_summary_card.dart' show absoluteApiUrl;
import '../../data/api_review_repository.dart';
import '../../data/review_repository.dart';
import '../../data/take_actions_repository.dart';
import '../../domain/report_reason.dart';
import '../../domain/take.dart';
import '../../domain/take_tag.dart';
import '../../../find/data/movie.dart' show ServerFailure;
import 'take_form.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';

String reportReasonLabel(AppLocalizations l10n, ReportReason reason) =>
    switch (reason) {
      ReportReason.spam => l10n.takeReportSpam,
      ReportReason.harassment => l10n.takeReportHarassment,
      ReportReason.hate => l10n.takeReportHate,
      ReportReason.spoiler => l10n.takeReportSpoiler,
      ReportReason.other => l10n.takeReportOther,
    };

/// What the author can do: change the words, for a day if it is a take; put a
/// take away for themselves, or bring it back; delete it.
List<Widget> _ownTiles(AppLocalizations l10n, Take take) => [
      if (take.isEditable)
        _ActionTile(
          key: const Key('take-top-edit'),
          icon: BootstrapIcons.pencil,
          label: l10n.takeActionEdit,
          value: _TakeAction.edit,
        ),
      // Not with a server that has no archive.
      if (take.tag == TakeTag.review && take.archived != null)
        _ActionTile(
          key: const Key('take-top-archive'),
          icon: take.isArchived
              ? BootstrapIcons.arrow_counterclockwise
              : BootstrapIcons.archive,
          label: take.isArchived
              ? l10n.takeActionUnarchive
              : l10n.takeActionArchive,
          value: _TakeAction.archive,
        ),
      _ActionTile(
        key: const Key('take-top-delete'),
        icon: BootstrapIcons.trash,
        label: l10n.takeActionDelete,
        value: _TakeAction.delete,
        destructive: true,
      ),
    ];

/// The ⋯ button on a take's page. The author can share, edit, put away or
/// delete it; everyone else can share or report it.
class TakeMenuButton extends StatelessWidget {
  const TakeMenuButton({
    super.key,
    required this.take,
    required this.onEdited,
    required this.onDeleted,
    this.actions,
    this.social,
    this.vertical = false,
  });

  final Take take;

  /// Shows the dots stacked (⋮) instead of in a row (⋯).
  final bool vertical;

  /// Called with the saved take after the author edits it.
  final ValueChanged<Take> onEdited;

  /// Called once the author deleted the take.
  final VoidCallback onDeleted;
  final TakeActionsRepository? actions;
  final SocialRepository? social;

  Future<void> _open(BuildContext context) async {
    final l10n = context.l10n;
    final choice = await showAppSheet<_TakeAction>(
      menu: true,
      context: context,
      backgroundColor: LuxeColors.surface,
      showDragHandle: true,
      // As high as what is in it, and to scroll on a short screen.
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Nobody else could open one that was put away.
              if (!take.isArchived)
                _ActionTile(
                  icon: AppIcons.share,
                  label: l10n.takeActionShare,
                  value: _TakeAction.share,
                ),
              _ActionTile(
                key: const Key('take-menu-copy-link'),
                icon: BootstrapIcons.link_45deg,
                label: l10n.takeActionCopyLink,
                value: _TakeAction.copyLink,
              ),
              if (take.body.trim().isNotEmpty || take.title.trim().isNotEmpty)
                _ActionTile(
                  key: const Key('take-menu-copy-text'),
                  icon: BootstrapIcons.clipboard,
                  label: l10n.chatCopy,
                  value: _TakeAction.copyText,
                ),
              if (take.isMine)
                ..._ownTiles(l10n, take)
              else
                _ActionTile(
                  icon: BootstrapIcons.flag,
                  label: l10n.takeActionReport,
                  value: _TakeAction.report,
                  destructive: true,
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    await _runTakeAction(
      context,
      choice,
      take: take,
      actions: actions,
      social: social,
      onEdited: onEdited,
      onDeleted: onDeleted,
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.takeMenuTooltip,
      onPressed: () => _open(context),
      icon: Icon(
        platformIcon(context, AppIcons.more),
        size: vertical ? null : 22,
        color: LuxeColors.muted,
      ),
    );
  }
}

enum _TakeAction {
  share,
  save,
  edit,
  archive,
  delete,
  report,
  copyLink,
  copyText,
}

/// The address a take can be opened at from outside the app.
String takeShareLink(Take take) =>
    '${ApiConfig.webUrl}${AppAddress.take(take.id)}';

/// Lets the author change [take]; [onEdited] gets it as it is then.
Future<void> editTake(
  BuildContext context, {
  required Take take,
  required ValueChanged<Take> onEdited,
  Film? film,
  TakeActionsRepository? actions,
}) =>
    _runTakeAction(context, _TakeAction.edit,
        take: take,
        film: film,
        onEdited: onEdited,
        onDeleted: () {},
        actions: actions);

/// Runs one take action: the same whether it comes from the ⋯ sheet on a
/// review or the ⋯ options in the top right of a take's page. Save is handled
/// by the page's options button itself, since it keeps the bookmark state.
Future<void> _runTakeAction(
  BuildContext context,
  _TakeAction choice, {
  required Take take,
  required ValueChanged<Take> onEdited,
  required VoidCallback onDeleted,
  Film? film,
  TakeActionsRepository? actions,
  SocialRepository? social,
}) async {
  final repository = actions ?? ApiTakeActionsRepository();
  switch (choice) {
    case _TakeAction.share:
      await showShareTakeSheet(
        context,
        take: take,
        actions: repository,
        social: social ?? SocialRepository(),
      );
    case _TakeAction.save:
      return;
    case _TakeAction.edit:
      final saved = await showEditTakeSheet(
        context,
        take: take,
        film: film,
        actions: repository,
      );
      if (saved != null) onEdited(saved);
    case _TakeAction.archive:
      await archiveTake(
        context,
        take: take,
        archived: !take.isArchived,
        onChanged: onEdited,
        actions: repository,
      );
    case _TakeAction.delete:
      final deleted = await confirmDeleteTake(
        context,
        take: take,
        film: film,
        actions: repository,
      );
      if (deleted) onDeleted();
    case _TakeAction.report:
      await showReportTakeSheet(context, take: take, actions: repository);
    case _TakeAction.copyLink:
      final messenger = ScaffoldMessenger.maybeOf(context);
      final copied = context.l10n.takeLinkCopied;
      await Clipboard.setData(ClipboardData(text: takeShareLink(take)));
      messenger?.toast(copied, icon: BootstrapIcons.link_45deg);
    case _TakeAction.copyText:
      final messenger = ScaffoldMessenger.maybeOf(context);
      final copied = context.l10n.chatCopied;
      final text = [
        if (take.title.trim().isNotEmpty) take.title.trim(),
        take.body.trim(),
      ].where((part) => part.isNotEmpty).join('\n\n');
      await Clipboard.setData(ClipboardData(text: text));
      messenger?.toast(copied, icon: BootstrapIcons.copy);
  }
}

/// The take's options in the top right of its page: one ⋯ button that opens
/// a sheet. Share for everyone; the owner also gets Edit, Archive and Delete;
/// anyone else can save (bookmark) or report it.
class TakeTopActions extends StatefulWidget {
  const TakeTopActions({
    super.key,
    required this.take,
    required this.onEdited,
    required this.onDeleted,
    this.film,
    this.actions,
    this.social,
    this.reviews,
    this.onSaved,
    this.vertical = false,
    this.iconColor,
  });

  final Take take;

  /// What it is about, for the window its words are changed in.
  final Film? film;

  /// Shows a quieter ⋮ (for feed posts) instead of the page's ⋯.
  final bool vertical;
  final ValueChanged<Take> onEdited;
  final VoidCallback onDeleted;
  final TakeActionsRepository? actions;
  final SocialRepository? social;

  /// Where Save goes; the real API when left out.
  final ReviewRepository? reviews;

  /// Called with the take once a save or unsave went through.
  final ValueChanged<Take>? onSaved;
  final Color? iconColor;

  @override
  State<TakeTopActions> createState() => _TakeTopActionsState();
}

class _TakeTopActionsState extends State<TakeTopActions> {
  late bool _saved = widget.take.isSaved;
  bool _saving = false;

  @override
  void didUpdateWidget(covariant TakeTopActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_saving && widget.take.isSaved != oldWidget.take.isSaved) {
      _saved = widget.take.isSaved;
    }
  }

  /// Save, as a bookmark: flips at once and saves in the background, going
  /// back if the server refuses. Saved takes show on your profile.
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
      widget.onSaved?.call(updated);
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

  /// What can be done with it, in the order of the sheet.
  List<MenuChoice<_TakeAction>> _choices(AppLocalizations l10n, Take take) => [
        // Nobody else could open one that was put away.
        if (!take.isArchived)
          MenuChoice(_TakeAction.share, AppIcons.share, l10n.takeActionShare,
              key: const Key('take-top-share')),
        MenuChoice(_TakeAction.copyLink, BootstrapIcons.link_45deg,
            l10n.takeActionCopyLink,
            key: const Key('take-top-copy-link')),
        if (take.body.trim().isNotEmpty || take.title.trim().isNotEmpty)
          MenuChoice(_TakeAction.copyText, BootstrapIcons.copy, l10n.chatCopy,
              key: const Key('take-top-copy-text')),
        if (take.isMine) ...[
          if (take.isEditable)
            MenuChoice(
                _TakeAction.edit, BootstrapIcons.pencil, l10n.takeActionEdit,
                key: const Key('take-top-edit')),
          // Not with a server that has no archive.
          if (take.tag == TakeTag.review && take.archived != null)
            MenuChoice(
                _TakeAction.archive,
                take.isArchived
                    ? BootstrapIcons.arrow_counterclockwise
                    : BootstrapIcons.archive,
                take.isArchived
                    ? l10n.takeActionUnarchive
                    : l10n.takeActionArchive,
                key: const Key('take-top-archive')),
          MenuChoice(
              _TakeAction.delete, BootstrapIcons.trash, l10n.takeActionDelete,
              key: const Key('take-top-delete'), harm: true),
        ] else ...[
          MenuChoice(
              _TakeAction.save,
              _saved ? BootstrapIcons.bookmark_fill : BootstrapIcons.bookmark,
              _saved ? l10n.takeActionUnsave : l10n.takeActionSave,
              key: const Key('take-top-save')),
          MenuChoice(
              _TakeAction.report, BootstrapIcons.flag, l10n.takeActionReport,
              key: const Key('take-top-report'), harm: true),
        ],
      ];

  Future<_TakeAction?> _openSheet(AppLocalizations l10n, Take take) {
    return showAppSheet<_TakeAction>(
      menu: true,
      context: context,
      backgroundColor: LuxeColors.surface,
      showDragHandle: true,
      // As high as what is in it, and to scroll on a short screen.
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Nobody else could open one that was put away.
              if (!take.isArchived)
                _ActionTile(
                  key: const Key('take-top-share'),
                  icon: AppIcons.share,
                  label: l10n.takeActionShare,
                  value: _TakeAction.share,
                ),
              _ActionTile(
                key: const Key('take-top-copy-link'),
                icon: BootstrapIcons.link_45deg,
                label: l10n.takeActionCopyLink,
                value: _TakeAction.copyLink,
              ),
              if (take.body.trim().isNotEmpty || take.title.trim().isNotEmpty)
                _ActionTile(
                  key: const Key('take-top-copy-text'),
                  icon: BootstrapIcons.clipboard,
                  label: l10n.chatCopy,
                  value: _TakeAction.copyText,
                ),
              if (take.isMine)
                ..._ownTiles(l10n, take)
              else ...[
                _ActionTile(
                  key: const Key('take-top-save'),
                  icon: _saved
                      ? BootstrapIcons.bookmark_fill
                      : BootstrapIcons.bookmark,
                  label: _saved ? l10n.takeActionUnsave : l10n.takeActionSave,
                  value: _TakeAction.save,
                ),
                _ActionTile(
                  key: const Key('take-top-report'),
                  icon: BootstrapIcons.flag,
                  label: l10n.takeActionReport,
                  value: _TakeAction.report,
                  destructive: true,
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _open() async {
    final l10n = context.l10n;
    final take = widget.take;
    final choice = isGlassLook(context)
        ? await showGlassMenu(context, choices: _choices(l10n, take))
        : await _openSheet(l10n, take);
    if (choice == null || !mounted) return;
    if (choice == _TakeAction.save) {
      await _toggleSave();
      return;
    }
    await _runTakeAction(
      context,
      choice,
      take: take,
      film: widget.film,
      actions: widget.actions,
      social: widget.social,
      onEdited: widget.onEdited,
      onDeleted: widget.onDeleted,
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('take-top-menu'),
      tooltip: context.l10n.takeMenuTooltip,
      onPressed: _open,
      icon: Icon(platformIcon(context, AppIcons.more),
          color: widget.iconColor ?? LuxeColors.muted, size: 22),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final _TakeAction value;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive
        ? themed(const Color(0xFFFF6B6B), const Color(0xFFB3261E))
        : LuxeColors.text;
    return ListTile(
      leading: Icon(platformIcon(context, icon), color: color),
      title: Text(label, style: TextStyle(color: color, fontSize: 17)),
      onTap: () => Navigator.of(context).pop(value),
    );
  }
}

/// Sheet padding that keeps content above the keyboard.
Widget _sheet(BuildContext context, List<Widget> children) {
  return Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

Text _sheetTitle(String text) => Text(
      text,
      style: TextStyle(
        color: LuxeColors.text,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    );

InputDecoration _fieldDecoration(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: LuxeColors.muted),
      counterStyle: TextStyle(color: LuxeColors.muted, fontSize: 12),
      filled: true,
      fillColor: LuxeColors.surface2,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide.none,
      ),
    );

Future<T?> _showSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showAppSheet<T>(
      context: context,
      backgroundColor: LuxeColors.surface,
      isScrollControlled: true,
      showDragHandle: true,
      builder: builder,
    );

// ---------------------------------------------------------------- edit

/// Lets the author rewrite their take, in the form it was written in, or their
/// topic with its title. Returns what was saved, or null when dismissed.
Future<Take?> showEditTakeSheet(
  BuildContext context, {
  required Take take,
  required TakeActionsRepository actions,
  Film? film,
}) async {
  final l10n = context.l10n;
  final topic = take.tag != TakeTag.review;
  final subject = topic ? TextEditingController(text: take.title) : null;
  final name = topic ? l10n.topicEditTitle : l10n.takeEditTitle;
  return _showEditForm<Take>(
    context,
    said: topic ? l10n.editSaved : l10n.takeEditSaved,
    form: (context, send) => TakeForm(
      title: name,
      label: name,
      hint: topic ? l10n.topicBodyHint : l10n.reviewWhyHint,
      submit: l10n.takeEditSave,
      name: take.authorName,
      avatarUrl: take.authorAvatarUrl,
      film: film,
      subject: subject,
      body: take.body,
      spoiler: take.spoiler,
      note: takeEditLeft(l10n, take),
      onClose: () => Navigator.of(context).pop(),
      onSend: (body, {required spoiler}) => send(() => actions.editTake(
            take.id,
            body: body,
            spoiler: spoiler,
            title: subject?.text.trim(),
          )),
    ),
  );
}

/// The same for the viewer's own comment, on a post or a list. [save] sends
/// the new words.
Future<TakeComment?> showEditCommentSheet(
  BuildContext context, {
  required TakeComment comment,
  required Future<TakeComment> Function(String body) save,
}) {
  final l10n = context.l10n;
  return _showEditForm<TakeComment>(
    context,
    said: l10n.editSaved,
    form: (context, send) => TakeForm(
      title: l10n.commentEditTitle,
      label: l10n.commentEditTitle,
      hint: l10n.reviewCommentHint,
      submit: l10n.takeEditSave,
      name: comment.authorName,
      avatarUrl: comment.authorAvatarUrl,
      body: comment.body,
      canSpoil: false,
      wordsNeeded: comment.imageUrl == null,
      onClose: () => Navigator.of(context).pop(),
      onSend: (body, {required spoiler}) => send(() => save(body)),
    ),
  );
}

/// Opens [form] in a window. Its `send` closes it with what was saved, or
/// gives back what to tell the writer.
Future<T?> _showEditForm<T>(
  BuildContext context, {
  required String said,
  required TakeForm Function(
    BuildContext context,
    Future<String?> Function(Future<T> Function() save) send,
  ) form,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;
  final saved = await showTakeForm<T>(
    context,
    builder: (context) => form(context, (save) async {
      try {
        final saved = await save();
        if (context.mounted) Navigator.of(context).pop(saved);
        return null;
      } on ServerFailure catch (failure) {
        return failure.code == 'edit_closed'
            ? l10n.takeEditClosed
            : l10n.takeEditFailed;
      } catch (_) {
        return l10n.takeEditFailed;
      }
    }),
  );
  if (saved != null) messenger?.toast(said);
  return saved;
}

/// How long the author can still change the words of [take]; null once that
/// is over, and for topics, which stay open.
String? takeEditLeft(AppLocalizations l10n, Take take) {
  final left = take.editableUntil?.difference(DateTime.now());
  if (left == null || left <= Duration.zero) return null;
  final minutes = left.inMinutes + 1;
  return minutes < 60
      ? l10n.takeEditLeftMinutes(minutes)
      : l10n.takeEditLeftHours((minutes + 29) ~/ 60);
}

// ---------------------------------------------------------------- archive

/// Puts [take] away for its author alone, or with [archived] false brings it
/// back for everyone, and says so. [onChanged] gets it as it is then.
Future<void> archiveTake(
  BuildContext context, {
  required Take take,
  required bool archived,
  required ValueChanged<Take> onChanged,
  TakeActionsRepository? actions,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final repository = actions ?? ApiTakeActionsRepository();
  Future<bool> set(bool archived) async {
    try {
      onChanged(await repository.setArchived(take.id, archived: archived));
      return true;
    } catch (_) {
      messenger?.toastFailed(l10n.takeArchiveFailed);
      return false;
    }
  }

  if (!await set(archived)) return;
  messenger?.toast(
    archived ? l10n.takeArchived : l10n.takeBroughtBack,
    kind: archived ? ToastKind.removed : ToastKind.done,
    icon: archived ? BootstrapIcons.archive : null,
    action: archived
        ? ToastAction(
            label: l10n.findUndo, onPressed: () => unawaited(set(false)))
        : null,
  );
}

// ---------------------------------------------------------------- delete

/// Asks the author to confirm, then deletes the take. Returns true once
/// deleted.
Future<bool> confirmDeleteTake(
  BuildContext context, {
  required Take take,
  required TakeActionsRepository actions,
  Film? film,
}) {
  final l10n = context.l10n;
  final words = [take.title.trim(), take.body.trim()]
      .firstWhere((text) => text.isNotEmpty, orElse: () => '');
  final poster = film?.posterUrl?.isNotEmpty ?? false ? film : null;
  return _confirmDelete(
    context,
    title: l10n.takeDeleteTitle,
    body: l10n.takeDeleteBody,
    about: words.isEmpty && poster == null
        ? null
        : AlertQuote(
            words.isEmpty ? film!.displayTitle : words,
            picture: poster == null
                ? null
                : FilmPoster(film: poster, width: 40, height: 60, radius: 7),
          ),
    gone: l10n.takeDeleted,
    delete: () => actions.deleteTake(take.id),
  );
}

/// The same for the viewer's own [comment], on a post or a list, with the
/// [answers] that go with it. [delete] tells the server.
Future<bool> confirmDeleteComment(
  BuildContext context, {
  required TakeComment comment,
  required int answers,
  required Future<void> Function() delete,
}) {
  final l10n = context.l10n;
  final words = comment.body.trim();
  return _confirmDelete(
    context,
    title: l10n.commentDeleteTitle,
    body: answers == 0 ? l10n.commentDeleteAlone : l10n.commentDeleteBody,
    about: words.isEmpty ? null : AlertQuote(words),
    gone: l10n.commentDeleted,
    delete: delete,
  );
}

Future<bool> _confirmDelete(
  BuildContext context, {
  required String title,
  required String body,
  required String gone,
  required Future<void> Function() delete,
  Widget? about,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;
  final confirmed = await askFirst(
    context,
    title: title,
    body: body,
    about: about,
    yes: l10n.takeActionDelete,
    no: l10n.takeCancel,
    yesKey: const ValueKey('delete-yes'),
  );
  if (!confirmed) return false;
  try {
    await delete();
  } catch (_) {
    messenger?.toastFailed(l10n.takeDeleteFailed);
    return false;
  }
  messenger?.toastRemoved(gone, icon: BootstrapIcons.trash3);
  return true;
}

// ---------------------------------------------------------------- report

/// Lets a viewer report someone else's take with a reason.
Future<void> showReportTakeSheet(
  BuildContext context, {
  required Take take,
  required TakeActionsRepository actions,
}) =>
    showReportSheet(
      context,
      title: context.l10n.takeReportTitle,
      send: (reason, details) =>
          actions.reportTake(take.id, reason: reason, details: details),
    );

/// Asks why something is reported, then [send]s it to the moderators.
Future<void> showReportSheet(
  BuildContext context, {
  required String title,
  required SendReport send,
}) async {
  if (Session.isGuest &&
      !await signInFirst(context, context.l10n.authReasonReport)) {
    return;
  }
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;
  final sent = await _showSheet<bool>(
    context,
    (_) => _ReportSheet(title: title, send: send),
  );
  if (sent == true) messenger?.toast(l10n.takeReportThanks);
}

typedef SendReport = Future<void> Function(ReportReason reason, String details);

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.title, required this.send});

  final String title;
  final SendReport send;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _details = TextEditingController();
  ReportReason? _reason;
  bool _sending = false;
  bool _failed = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final reason = _reason;
    if (reason == null || _sending) return;
    setState(() {
      _sending = true;
      _failed = false;
    });
    try {
      await widget.send(reason, _details.text.trim());
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return _sheet(context, [
      _sheetTitle(widget.title),
      const SizedBox(height: 6),
      Text(
        l10n.takeReportHint,
        style: TextStyle(color: LuxeColors.muted, fontSize: 15),
      ),
      const SizedBox(height: 8),
      RadioGroup<ReportReason>(
        groupValue: _reason,
        onChanged: (value) {
          if (!_sending) setState(() => _reason = value);
        },
        child: Column(
          children: [
            for (final reason in ReportReason.values)
              RadioListTile<ReportReason>(
                value: reason,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  reportReasonLabel(l10n, reason),
                  style: TextStyle(color: LuxeColors.text),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 4),
      TextField(
        controller: _details,
        enabled: !_sending,
        minLines: 2,
        maxLines: 4,
        maxLength: 500,
        style: TextStyle(color: LuxeColors.text, fontSize: 15),
        decoration: _fieldDecoration(l10n.takeReportDetailsHint),
      ),
      if (_failed)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l10n.takeReportFailed,
            style: TextStyle(
                color: themed(const Color(0xFFFF6B6B), const Color(0xFFB3261E)),
                fontSize: 13),
          ),
        ),
      FilledButton(
        onPressed: _reason == null || _sending ? null : _send,
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          backgroundColor: const Color(0xFFE5484D),
        ),
        child: _sending
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(l10n.takeReportSend),
      ),
    ]);
  }
}

// ---------------------------------------------------------------- share

/// Lets the viewer pick friends (and add a note) to send the take to.
Future<void> showShareTakeSheet(
  BuildContext context, {
  required Take take,
  required TakeActionsRepository actions,
  required SocialRepository social,
}) async {
  if (Session.isGuest &&
      !await signInFirst(context, context.l10n.authReasonShare)) {
    return;
  }
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;
  final sent = await _showSheet<int>(
    context,
    (_) => _ShareTakeSheet(take: take, actions: actions, social: social),
  );
  if (sent != null && sent > 0) messenger?.toast(l10n.takeShareSent(sent));
}

class _ShareTakeSheet extends StatefulWidget {
  const _ShareTakeSheet({
    required this.take,
    required this.actions,
    required this.social,
  });

  final Take take;
  final TakeActionsRepository actions;
  final SocialRepository social;

  @override
  State<_ShareTakeSheet> createState() => _ShareTakeSheetState();
}

class _ShareTakeSheetState extends State<_ShareTakeSheet> {
  final _message = TextEditingController();
  final Set<int> _picked = {};
  List<SocialUser>? _friends;
  bool _loadFailed = false;
  bool _sending = false;
  bool _sendFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadFailed = false);
    try {
      final connections = await widget.social.connections();
      if (!mounted) return;
      setState(() => _friends = connections.friends);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadFailed = true);
    }
  }

  Future<void> _send() async {
    if (_picked.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _sendFailed = false;
    });
    try {
      final sent = await widget.actions.shareTake(
        widget.take.id,
        recipientIds: _picked.toList(),
        message: _message.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(sent);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sendFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final friends = _friends;

    final Widget list;
    if (_loadFailed) {
      list = RetryNote(
        text: l10n.takeShareFriendsFailed,
        action: l10n.reviewRetry,
        onRetry: _load,
      );
    } else if (friends == null) {
      list = Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: const ShimmerLoading(LoadingShape.rows, count: 3),
      );
    } else if (friends.isEmpty) {
      list = Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          l10n.takeShareNoFriends,
          textAlign: TextAlign.center,
          style: TextStyle(color: LuxeColors.muted, fontSize: 15),
        ),
      );
    } else {
      list = ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .4,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final friend in friends)
              CheckboxListTile(
                key: ValueKey('share-friend-${friend.id}'),
                value: _picked.contains(friend.id),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.trailing,
                onChanged: _sending
                    ? null
                    : (checked) => setState(() {
                          if (checked ?? false) {
                            _picked.add(friend.id);
                          } else {
                            _picked.remove(friend.id);
                          }
                        }),
                secondary: _FriendAvatar(user: friend),
                title: Text(
                  friend.username,
                  style: TextStyle(color: LuxeColors.text),
                ),
              ),
          ],
        ),
      );
    }

    return _sheet(context, [
      _sheetTitle(l10n.takeShareTitle),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LuxeColors.surface2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: LuxeColors.hair),
        ),
        child: Text(
          widget.take.title.trim().isNotEmpty
              ? widget.take.title.trim()
              : l10n.reviewQuote(widget.take.body.trim()),
          maxLines: 6,
          overflow: TextOverflow.fade,
          style: TextStyle(color: LuxeColors.text, fontSize: 15, height: 1.5),
        ),
      ),
      const SizedBox(height: 12),
      list,
      if (friends != null && friends.isNotEmpty) ...[
        const SizedBox(height: 8),
        TextField(
          controller: _message,
          enabled: !_sending,
          maxLength: 280,
          style: TextStyle(color: LuxeColors.text, fontSize: 15),
          decoration: _fieldDecoration(l10n.takeShareMessageHint),
        ),
        if (_sendFailed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.takeShareFailed,
              style: TextStyle(
                  color:
                      themed(const Color(0xFFFF6B6B), const Color(0xFFB3261E)),
                  fontSize: 13),
            ),
          ),
        FilledButton.icon(
          onPressed: _picked.isEmpty || _sending ? null : _send,
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          icon: _sending
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(BootstrapIcons.send_fill, size: 18),
          label: Text(l10n.takeShareSend(_picked.length)),
        ),
      ],
    ]);
  }
}

class _FriendAvatar extends StatelessWidget {
  const _FriendAvatar({required this.user});

  final SocialUser user;

  @override
  Widget build(BuildContext context) {
    final url = absoluteApiUrl(user.avatarUrl);
    final name = user.username;
    return CircleAvatar(
      radius: 18,
      backgroundColor: LuxeColors.accentLo,
      backgroundImage: url == null ? null : CachedNetworkImageProvider(url),
      child: url == null
          ? Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: TextStyle(color: LuxeColors.text),
            )
          : null,
    );
  }
}
