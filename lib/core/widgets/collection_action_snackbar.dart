import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../theme/home_look.dart';
import '../theme/ios_icons.dart';
import 'app_toast.dart';

/// "Arrival, added to To Watch": what just happened to a film, with its
/// poster and the way back.
SnackBar collectionActionSnackBar({
  required String said,
  required String title,
  required String undoLabel,
  required VoidCallback onUndo,
  String? year,
  String? posterUrl,
  bool removed = false,
  VoidCallback? onVisible,
}) {
  final kind = removed ? ToastKind.removed : ToastKind.done;
  return toastBar(
    length: toastActionTime,
    action: ToastAction(label: undoLabel, onPressed: onUndo),
    onVisible: onVisible,
    mark: _Poster(url: posterUrl, kind: kind),
    child: _FilmWords(title: title, year: year, said: said, removed: removed),
  );
}

class _FilmWords extends StatelessWidget {
  const _FilmWords({
    required this.title,
    required this.year,
    required this.said,
    required this.removed,
  });

  final String title;
  final String? year;
  final String said;
  final bool removed;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(15,
                      weight: FontWeight.w500,
                      color: HomeLook.ink,
                      height: 1.3),
                ),
              ),
              if (year case final year? when year.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(year,
                    style:
                        HomeLook.text(13, color: HomeLook.muted, height: 1.3)),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            said,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: HomeLook.text(13,
                color: removed ? HomeLook.muted : HomeLook.accent, height: 1.3),
          ),
        ],
      );
}

class _Poster extends StatelessWidget {
  const _Poster({required this.url, required this.kind});

  final String? url;
  final ToastKind kind;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    final none = ColoredBox(
      color: HomeLook.fill,
      child: Center(
        child: Icon(platformIcon(context, BootstrapIcons.film),
            color: HomeLook.muted, size: 18),
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 40,
            height: 58,
            child: url == null || url.isEmpty
                ? none
                : Image.network(url,
                    fit: BoxFit.cover, errorBuilder: (_, __, ___) => none),
          ),
        ),
        PositionedDirectional(
          end: -6,
          bottom: -4,
          child: ToastMark(kind: kind, size: 22, edge: HomeLook.raised),
        ),
      ],
    );
  }
}
