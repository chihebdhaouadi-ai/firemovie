import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl show Bidi;

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/show_spoilers.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/theme/ios_icons.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../film_reviews/presentation/widgets/feeling_comb.dart'
    show Honey;
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../data/social_models.dart';
import 'notice_copy.dart';
import 'notice_extras.dart';
import 'notice_picture.dart';

/// One card under the bell: its picture, what happened, what they said, and the
/// one thing to do about it. What is done on it is answered in place.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.item,
    required this.onOpen,
    required this.onAct,
    this.onDecline,
    this.onVote,
    this.onMenu,
    this.busy = false,
    this.kept = false,
    this.reply,
    this.arrived = false,
  });

  final NotificationItem item;
  final VoidCallback onOpen;
  final ValueChanged<NoticeAct> onAct;
  final VoidCallback? onDecline;
  final ValueChanged<int>? onVote;

  /// Held on a phone, or asked for with the mouse.
  final VoidCallback? onMenu;
  final bool busy;

  /// The film was put on To Watch from here.
  final bool kept;

  /// What the viewer just answered.
  final String? reply;

  /// It came in while the page was open, and glows for a moment.
  final bool arrived;

  /// The ground of a card; what is new stands out from the rest.
  static Color groundOf(BuildContext context, {required bool read}) {
    if (read) return HomeLook.card;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Color.alphaBlend(HomeLook.accent.withValues(alpha: dark ? .1 : .08),
        dark ? HomeLook.soft : HomeLook.card);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final copy = noticeCopy(l10n, item);
    final roomy = MediaQuery.sizeOf(context).width >= 640;
    final ground = groundOf(context, read: item.read);
    final actions = _NoticeActions(
      item: item,
      copy: copy,
      busy: busy,
      done: noticeDone(l10n, item, kept: kept, replied: reply != null),
      onAct: onAct,
      onDecline: onDecline,
    );
    final hasActions = copy.act != null;
    final race = item.race;
    final tall = item.poll != null || reply != null || (race != null && _races);
    final spoken = [
      copy.title,
      if (copy.body.isNotEmpty) copy.body,
      if (copy.said.isNotEmpty)
        copy.hidden && !ShowSpoilers.current.value
            ? l10n.spoilerAlert
            : copy.said,
      if (item.createdAt case final at?) noticeTime(l10n, at),
      if (!item.read) l10n.notificationsUnreadCount(1),
    ].join('. ');

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Taps on the words go to the card under them.
        IgnorePointer(
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Title(copy: copy, item: item, roomy: roomy),
                if (copy.body.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    copy.body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(roomy ? 15 : 14,
                        color: HomeLook.muted, height: 1.35),
                  ),
                ],
                if (copy.said.isNotEmpty || copy.hidden) ...[
                  const SizedBox(height: 9),
                  _Said(copy: copy, roomy: roomy),
                ],
              ],
            ),
          ),
        ),
        if (reply case final reply?)
          _SpringDown(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: _Said.mine(reply, roomy: roomy),
            ),
          ),
        if (race != null && race.total > 0 && _races) ...[
          const SizedBox(height: 12),
          _Narrow(
            child: IgnorePointer(
              child: NoticeLanes(race: race, rival: item.actor),
            ),
          ),
        ],
        if (item.poll case final poll?)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _Narrow(
              child: NoticePollChoices(
                  poll: poll, onChoose: onVote ?? (_) => onOpen()),
            ),
          ),
        if (!roomy && hasActions)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Align(
                alignment: AlignmentDirectional.centerStart, child: actions),
          ),
      ],
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: arrived && motionEnabled(context) ? 1 : 0, end: 0),
      duration: const Duration(milliseconds: 2600),
      curve: Curves.easeIn,
      builder: (context, glow, child) => AnimatedContainer(
        duration: motionDuration(context, const Duration(milliseconds: 420)),
        curve: Curves.easeOut,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: ground,
          borderRadius: BorderRadius.circular(22),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            width: glow > 0 ? 1.5 : 1,
            color: Color.lerp(
                item.read
                    ? HomeLook.line
                    : HomeLook.accent.withValues(alpha: .16),
                HomeLook.accent,
                glow)!,
          ),
        ),
        child: child,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onLongPress: onMenu,
              onSecondaryTap: onMenu,
              excludeFromSemantics: true,
              child: CalmTap(
                key: ValueKey('notice-open-${item.id}'),
                onTap: onOpen,
                radius: 22,
                sinks: false,
                label: spoken,
                builder: (context, hovered) => AnimatedContainer(
                  duration: calmMotion(HomeLook.hover),
                  color: hovered
                      ? HomeLook.fill
                      : HomeLook.fill.withValues(alpha: 0),
                ),
              ),
            ),
          ),
          Padding(
            padding: roomy
                ? const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 18)
                : const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 14),
            child: Row(
              // Beside a tall picture a few words stand in the middle.
              crossAxisAlignment: roomy && !tall
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                IgnorePointer(
                  child: NoticePicture(item,
                      width: roomy ? 62 : 54, ground: ground),
                ),
                SizedBox(width: roomy ? 24 : 20),
                Expanded(child: words),
                if (roomy) ...[
                  if (hasActions) ...[
                    const SizedBox(width: 20),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 250),
                      child: actions,
                    ),
                  ],
                  // One column for all of them, wherever the button ends.
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 96),
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                          start: 16, top: tall ? 5 : 0),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        widthFactor: 1,
                        heightFactor: 1,
                        child: IgnorePointer(child: _When(item)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Whether the card shows who stands where.
  bool get _races => switch (item.kind) {
        NotificationKind.challenge ||
        NotificationKind.challengeReminder ||
        NotificationKind.challengeJoined ||
        NotificationKind.challengePassed ||
        NotificationKind.challengeFriendDone ||
        NotificationKind.challengeLastOne ||
        NotificationKind.challengeOneLeft =>
          true,
        _ => false,
      };
}

/// Bars and choices are read at one glance: never wider than that.
class _Narrow extends StatelessWidget {
  const _Narrow({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420), child: child),
      );
}

/// The sentence with its names standing out. On a phone, when it was stands
/// beside it; wide cards have a column for that.
class _Title extends StatelessWidget {
  const _Title({required this.copy, required this.item, required this.roomy});

  final NoticeCopy copy;
  final NotificationItem item;
  final bool roomy;

  @override
  Widget build(BuildContext context) {
    final sentence = Text.rich(
      TextSpan(children: strongNames(copy.title, copy.names)),
      maxLines: 4,
      overflow: TextOverflow.ellipsis,
      style: HomeLook.text(roomy ? 17 : 16,
          color: item.read ? HomeLook.body : HomeLook.ink, height: 1.3),
    );
    if (roomy) return sentence;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: sentence),
        const SizedBox(width: 10),
        Padding(padding: const EdgeInsets.only(top: 2), child: _When(item)),
      ],
    );
  }
}

/// How long ago, or how long there still is, and the dot of what is new.
class _When extends StatelessWidget {
  const _When(this.item);

  final NotificationItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final left = item.expiresAt?.difference(DateTime.now());
    final soon = left != null && left < const Duration(hours: 2);
    final at = item.createdAt;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      // Small beside the sentence, however large the letters.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (soon)
              Text(
                l10n.noticeMinutesLeft(left.inMinutes.clamp(1, 120)),
                style: HomeLook.text(12,
                    weight: FontWeight.w600,
                    color: dark ? Honey.drop : const Color(0xFF8A5A00)),
              )
            else if (at != null)
              Text(noticeTime(l10n, at),
                  style: HomeLook.text(12, color: HomeLook.muted)),
            // The dot goes when it is read, and the words move up to its place.
            AnimatedContainer(
              duration:
                  motionDuration(context, const Duration(milliseconds: 420)),
              curve: IosMotion.smooth,
              width: item.read ? 0 : 15,
              height: 8,
              alignment: AlignmentDirectional.centerEnd,
              child: item.read
                  ? null
                  : Container(
                      key: Key('notification-unread-${item.id}'),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, color: HomeLook.accent),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [text] with each of [names] in it set stronger. It works in any language,
/// because it looks for the names inside the translated sentence.
List<InlineSpan> strongNames(String text, List<String> names) {
  final wanted = {...names}.where((name) => name.isNotEmpty).toList()
    // "Sara K" before "Sara".
    ..sort((a, b) => b.length.compareTo(a.length));
  final found = <Match>[];
  for (final name in wanted) {
    final free = [
      for (final match in RegExp(RegExp.escape(name)).allMatches(text))
        if (!found
            .any((other) => match.start < other.end && other.start < match.end))
          match,
    ];
    // "ed" in "ed liked it" is the first word, not the end of the second; but
    // "Sara" may stand in "Saras Liste".
    final alone = free.where((match) => _standsAlone(text, match));
    found.addAll(alone.isEmpty ? free.take(1) : alone);
  }
  found.sort((a, b) => a.start.compareTo(b.start));
  final spans = <InlineSpan>[];
  var at = 0;
  for (final match in found) {
    if (match.start > at) {
      spans.add(TextSpan(text: text.substring(at, match.start)));
    }
    spans.add(TextSpan(
      text: match[0],
      style: TextStyle(fontWeight: FontWeight.w600, color: HomeLook.ink),
    ));
    at = match.end;
  }
  if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
  return spans;
}

/// Letters that words are parted by spaces in. Japanese and Arabic put theirs
/// right beside a name.
final _joined =
    RegExp(r'[\p{Script=Latin}\p{Script=Cyrillic}\p{N}_]', unicode: true);

bool _standsAlone(String text, Match match) =>
    (match.start == 0 || !_joined.hasMatch(text[match.start - 1])) &&
    (match.end == text.length || !_joined.hasMatch(text[match.end]));

/// The way somebody's own words run, whatever the language of the app: an
/// English sentence keeps its full stop at its end on an Arabic page.
TextDirection directionOf(String words) =>
    intl.Bidi.detectRtlDirectionality(words)
        ? TextDirection.rtl
        : TextDirection.ltr;

/// Somebody's own words in a bubble; the viewer's answer in the accent.
class _Said extends StatelessWidget {
  _Said({required NoticeCopy copy, required this.roomy})
      : text = copy.said,
        hidden = copy.hidden,
        mine = false;

  const _Said.mine(this.text, {required this.roomy})
      : hidden = false,
        mine = true;

  final String text;
  final bool hidden;
  final bool roomy;
  final bool mine;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: ShowSpoilers.current,
        builder: (context, shows, _) {
          final l10n = context.l10n;
          final covered = hidden && !shows;
          const near = Radius.circular(6);
          const far = Radius.circular(16);
          return Align(
            alignment: mine
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: mine ? HomeLook.accent : HomeLook.fill,
                borderRadius: BorderRadiusDirectional.only(
                  topStart: mine ? far : near,
                  topEnd: mine ? near : far,
                  bottomStart: far,
                  bottomEnd: far,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (covered) ...[
                    Icon(platformIcon(context, BootstrapIcons.eye_slash_fill),
                        size: 14, color: HomeLook.muted),
                    const SizedBox(width: 7),
                  ],
                  Flexible(
                    child: Text(
                      // Spoilers stay hidden until the post is opened.
                      covered
                          ? l10n.spoilerAlert
                          : mine
                              ? text
                              : l10n.reviewQuote(text),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textDirection: covered ? null : directionOf(text),
                      style: HomeLook.text(
                        roomy ? 16 : 15,
                        color: mine
                            ? HomeLook.onAccent
                            : covered
                                ? HomeLook.muted
                                : HomeLook.ink,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
}

/// Opens downwards with a spring, once.
class _SpringDown extends StatelessWidget {
  const _SpringDown({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: motionEnabled(context) ? 0 : 1, end: 1),
        duration: motionDuration(context, IosMotion.move),
        curve: IosMotion.smooth,
        builder: (context, open, child) => ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: open.clamp(0, 1),
            child: Opacity(opacity: open.clamp(0, 1), child: child),
          ),
        ),
        child: child,
      );
}

/// The button, and "No thanks" where that is an answer. Once it is done, a tick
/// and what is now true take its place.
class _NoticeActions extends StatelessWidget {
  const _NoticeActions({
    required this.item,
    required this.copy,
    required this.busy,
    required this.done,
    required this.onAct,
    required this.onDecline,
  });

  final NotificationItem item;
  final NoticeCopy copy;
  final bool busy;
  final String? done;
  final ValueChanged<NoticeAct> onAct;
  final VoidCallback? onDecline;

  /// Those that change something; the others only lead somewhere.
  bool get _strong => switch (copy.act) {
        NoticeAct.followBack || NoticeAct.keep || NoticeAct.join => true,
        _ => false,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = this.done;
    final act = copy.act!;
    return IosBurst(
      on: done != null,
      color: HomeLook.accent,
      size: 96,
      child: AnimatedSwitcher(
        duration: motionDuration(context, const Duration(milliseconds: 420)),
        switchInCurve: const SpringCurve(bounce: .2),
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, shown) => FadeTransition(
          opacity: shown,
          child: ScaleTransition(
            scale: Tween<double>(begin: .86, end: 1).animate(shown),
            child: child,
          ),
        ),
        layoutBuilder: (now, before) => Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [...before, if (now != null) now],
        ),
        child: done != null
            ? Padding(
                key: const ValueKey('done'),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                        iosIcon(context, CupertinoIcons.checkmark_circle_fill,
                            BootstrapIcons.check_circle_fill),
                        size: 18,
                        color: HomeLook.accent),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(done,
                          key: ValueKey('notice-done-${item.id}'),
                          style: HomeLook.text(14,
                              weight: FontWeight.w500, color: HomeLook.ink)),
                    ),
                  ],
                ),
              )
            : Wrap(
                key: const ValueKey('ask'),
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CalmPill(
                    key: ValueKey('notice-act-${item.id}'),
                    text: copy.label,
                    tone: _strong ? CalmPillTone.accent : CalmPillTone.soft,
                    height: 40,
                    onTap: busy ? null : () => onAct(act),
                  ),
                  if (copy.declinable && onDecline != null)
                    CalmPill(
                      key: ValueKey('notice-decline-${item.id}'),
                      text: act == NoticeAct.join
                          ? l10n.challengeDecline
                          : l10n.friendDecline,
                      height: 40,
                      onTap: busy ? null : onDecline,
                    ),
                ],
              ),
      ),
    );
  }
}

/// How long ago, in as few letters as possible.
String noticeTime(AppLocalizations l10n, DateTime at) {
  final now = DateTime.now();
  final elapsed = now.difference(at);
  if (elapsed.inMinutes < 1) return l10n.notificationsTimeNow;
  if (elapsed.inHours < 1) {
    return l10n.notificationsTimeMinutes(elapsed.inMinutes);
  }
  final daysAgo = DateTime(now.year, now.month, now.day)
      .difference(DateTime(at.year, at.month, at.day))
      .inDays;
  if (daysAgo <= 0) return l10n.notificationsTimeHours(elapsed.inHours);
  if (daysAgo == 1) return l10n.notificationsTimeYesterday;
  return l10n.notificationsTimeDays(daysAgo);
}

/// Lets a card in and out of the list: it opens its place and comes down into
/// it, or folds away.
class NoticeMotion extends StatefulWidget {
  const NoticeMotion({
    super.key,
    required this.arrives,
    required this.leaving,
    required this.child,
  });

  /// Read once: it came in while the page was open.
  final bool arrives;
  final bool leaving;
  final Widget child;

  @override
  State<NoticeMotion> createState() => _NoticeMotionState();
}

class _NoticeMotionState extends State<NoticeMotion>
    with SingleTickerProviderStateMixin {
  late final _there = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
    reverseDuration: const Duration(milliseconds: 320),
    value: widget.leaving ? 0 : 1,
  );
  late final _room = CurvedAnimation(
      parent: _there, curve: IosMotion.smooth, reverseCurve: Curves.easeInOut);
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    if (widget.arrives && !widget.leaving && motionEnabled(context)) {
      _there.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(NoticeMotion old) {
    super.didUpdateWidget(old);
    if (old.leaving == widget.leaving) return;
    if (!motionEnabled(context)) {
      _there.value = widget.leaving ? 0 : 1;
    } else {
      widget.leaving ? _there.reverse() : _there.forward();
    }
  }

  @override
  void dispose() {
    _room.dispose();
    _there.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _there,
        builder: (context, child) {
          final open = _room.value;
          if (_there.isCompleted) return child!;
          if (_there.isDismissed) return const SizedBox.shrink();
          return ClipRect(
            child: Align(
              alignment: Alignment.bottomCenter,
              heightFactor: open.clamp(0, 1),
              child: Opacity(
                opacity: _there.value,
                child: Transform.scale(scale: .94 + .06 * open, child: child),
              ),
            ),
          );
        },
        child: widget.child,
      );
}
