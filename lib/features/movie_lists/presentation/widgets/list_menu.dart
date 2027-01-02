import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/ios_icons.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/luxe_palette.dart';
import '../../data/movie_list.dart';

enum ListMenuAction { share, edit, delete, save, report }

/// The ⋮ menu of a list, on its page and in Explore: Share, then Edit and
/// Delete for its owner; others can report it, and save it where nothing
/// else on the page does ([canSave]).
Future<ListMenuAction?> showListMenu(
  BuildContext context,
  MovieList list, {
  bool canSave = false,
}) {
  final l10n = context.l10n;
  Widget tile(ListMenuAction action, IconData icon, String label,
      {bool destructive = false}) {
    final color = destructive
        ? themed(const Color(0xFFFF6B6B), const Color(0xFFB3261E))
        : LuxeColors.text;
    return Builder(
      builder: (context) => ListTile(
        key: Key('list-menu-${action.name}'),
        leading: Icon(platformIcon(context, icon), color: color),
        title: Text(label, style: TextStyle(color: color, fontSize: 17)),
        onTap: () => Navigator.of(context).pop(action),
      ),
    );
  }

  return showAppSheet<ListMenuAction>(
    menu: true,
    context: context,
    backgroundColor: LuxeColors.surface,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          tile(ListMenuAction.share, AppIcons.share, l10n.listShare),
          if (list.isMine) ...[
            tile(ListMenuAction.edit, BootstrapIcons.pencil, l10n.listEdit),
            tile(ListMenuAction.delete, BootstrapIcons.trash3, l10n.listDelete,
                destructive: true),
          ] else ...[
            if (canSave)
              tile(
                ListMenuAction.save,
                list.saved
                    ? BootstrapIcons.bookmark_fill
                    : BootstrapIcons.bookmark,
                list.saved ? l10n.listUnsave : l10n.listSave,
              ),
            tile(ListMenuAction.report, BootstrapIcons.flag,
                l10n.takeActionReport,
                destructive: true),
          ],
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Asks before a list goes for good.
Future<bool> confirmDeleteList(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(context.l10n.listDeleteConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.listCancel)),
          TextButton(
            key: const Key('list-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.listDelete),
          ),
        ],
      ),
    ) ??
    false;
