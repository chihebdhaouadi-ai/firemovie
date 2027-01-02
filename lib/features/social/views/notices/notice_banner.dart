import 'dart:async';
import 'dart:math' as math;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/layout/window_size.dart';
import '../../../../core/motion.dart';
import '../../../../core/show_spoilers.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/theme/ios_icons.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/widgets/own_words.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import 'notice_card.dart' show strongNames;

/// What a banner shows and where it leads.
class NoticeBannerData {
  const NoticeBannerData({
    required this.id,
    required this.picture,
    required this.title,
    required this.onOpen,
    this.names = const [],
    this.body = '',
    this.said = '',
    this.hidden = false,
    this.count = 1,
    this.label,
    this.onAct,
    this.settle,
  });

  /// One banner for each chat or card: the next one of the same takes its
  /// place.
  final Object id;
  final WidgetBuilder picture;
  final String title;
  final List<String> names;
  final String body;
  final String said;

  /// [said] may give a film away.
  final bool hidden;

  /// How many messages it stands for.
  final int count;
  final String? label;
  final VoidCallback? onAct;

  /// What the button does without leaving the page: answers with what is now
  /// true, or null when it did not work. Goes before [onAct].
  final Future<String?> Function()? settle;
  final VoidCallback onOpen;
}

/// A small card of glass that comes down from the top, and goes by itself. It
/// stays while the mouse or a finger is on it, and can be pushed back up.
class NoticeBanner extends StatefulWidget {
  const NoticeBanner({super.key, required this.banner, required this.onGone});

  final NoticeBannerData banner;
  final VoidCallback onGone;

  /// What lies under the picture, for the rims in it.
  static Color groundOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF242423)
          : const Color(0xFFFFFFFF);

  @override
  State<NoticeBanner> createState() => _NoticeBannerState();
}

class _NoticeBannerState extends State<NoticeBanner>
    with SingleTickerProviderStateMixin {
  static const _length = Duration(seconds: 6);

  late final _in = AnimationController(
      vsync: this,
      duration: IosMotion.enter,
      reverseDuration: const Duration(milliseconds: 260));
  late final _arrived = CurvedAnimation(
      parent: _in, curve: IosMotion.spring, reverseCurve: Curves.easeIn);
  Timer? _stay;
  bool _ready = false;
  bool _leaving = false;

  /// How far it was pushed.
  double _pushed = 0;

  /// The button was pressed, and what came of it.
  bool _settling = false;
  String? _settled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    motionEnabled(context) ? _in.forward() : _in.value = 1;
    _wait();
  }

  @override
  void didUpdateWidget(NoticeBanner old) {
    super.didUpdateWidget(old);
    // One more message: there is time to read it.
    if (old.banner != widget.banner && !_leaving) _wait();
  }

  @override
  void dispose() {
    _stay?.cancel();
    _arrived.dispose();
    _in.dispose();
    super.dispose();
  }

  void _wait() {
    // Answered, it goes as soon as it has said so.
    if (_settling) return;
    _stay?.cancel();
    // A button must not run away from someone with a screen reader.
    if (MediaQuery.accessibleNavigationOf(context)) return;
    _stay = Timer(_length, () => unawaited(_leave()));
  }

  /// Whoever points at it or pushes it is still reading.
  void _hold() {
    if (!_settling) _stay?.cancel();
  }

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    _stay?.cancel();
    if (motionEnabled(context)) await _in.reverse();
    if (mounted) widget.onGone();
  }

  void _take(VoidCallback? go) {
    unawaited(_leave());
    go?.call();
  }

  /// Does it here, says so for a moment, and goes.
  Future<void> _settle(Future<String?> Function() settle) async {
    _hold();
    setState(() => _settling = true);
    final settled = await settle();
    if (!mounted) return;
    if (settled == null) {
      unawaited(_leave());
      return;
    }
    setState(() => _settled = settled);
    _stay =
        Timer(const Duration(milliseconds: 2200), () => unawaited(_leave()));
  }

  @override
  Widget build(BuildContext context) {
    final wide = WindowSizeClass.of(context).hasSideNav;
    return PositionedDirectional(
      top: MediaQuery.viewPaddingOf(context).top + (wide ? 18 : 8),
      start: wide ? null : 10,
      end: wide ? 20 : 10,
      child: Align(
        alignment: wide ? AlignmentDirectional.topEnd : Alignment.topCenter,
        child: AnimatedBuilder(
          animation: _arrived,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, -140 * (1 - _arrived.value) + _pushed),
            child: Opacity(opacity: _in.value.clamp(0, 1), child: child),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: MouseRegion(
              // Not on enter: a mouse may rest where the banner comes down.
              onHover: (_) => _hold(),
              onExit: (_) => _wait(),
              child: GestureDetector(
                onVerticalDragStart: (_) => _hold(),
                onVerticalDragUpdate: (drag) => setState(
                    () => _pushed = math.min(10, _pushed + drag.delta.dy)),
                onVerticalDragEnd: (drag) {
                  if (_pushed < -24 ||
                      drag.velocity.pixelsPerSecond.dy < -300) {
                    unawaited(_leave());
                  } else {
                    setState(() => _pushed = 0);
                    _wait();
                  }
                },
                child: _card(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final l10n = context.l10n;
    final banner = widget.banner;
    final covered = banner.hidden && !ShowSpoilers.current.value;
    final second = _settled ??
        (covered
            ? l10n.spoilerAlert
            : banner.said.isNotEmpty
                ? l10n.reviewQuote(banner.said)
                : banner.body);
    return Semantics(
      liveRegion: true,
      container: true,
      child: GlassSurface(
        radius: 24,
        dense: true,
        child: Material(
          type: MaterialType.transparency,
          child: CalmTap(
            key: const ValueKey('notice-banner'),
            onTap: () => _take(banner.onOpen),
            radius: 24,
            builder: (context, _) => Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
              child: Row(
                children: [
                  ExcludeSemantics(
                      child:
                          SizedBox(width: 42, child: banner.picture(context))),
                  const SizedBox(width: 18),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: motionDuration(
                          context, const Duration(milliseconds: 260)),
                      layoutBuilder: (now, before) => Stack(
                        alignment: AlignmentDirectional.centerStart,
                        children: [...before, if (now != null) now],
                      ),
                      child: Column(
                        key: ValueKey('${banner.title}$second'),
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                                children:
                                    strongNames(banner.title, banner.names)),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: HomeLook.text(15,
                                color: HomeLook.ink, height: 1.3),
                          ),
                          if (second.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Row(
                                children: [
                                  if (covered && _settled == null) ...[
                                    Icon(
                                        platformIcon(context,
                                            BootstrapIcons.eye_slash_fill),
                                        size: 13,
                                        color: HomeLook.muted),
                                    const SizedBox(width: 6),
                                  ],
                                  Flexible(
                                    child: Text(
                                      second,
                                      textDirection: _settled == null &&
                                              !covered &&
                                              banner.said.isNotEmpty
                                          ? directionOf(banner.said)
                                          : null,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: HomeLook.text(14,
                                          color: HomeLook.body, height: 1.3),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (banner.count > 1)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                l10n.noticeNewMessages(banner.count),
                                style: HomeLook.text(12,
                                    weight: FontWeight.w500,
                                    color: HomeLook.accent),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (banner.label case final label?) ...[
                    const SizedBox(width: 10),
                    _button(context, banner, label),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The button; a tick takes its place once it is done.
  Widget _button(BuildContext context, NoticeBannerData banner, String label) {
    final settle = banner.settle;
    final done = _settled != null;
    return IosBurst(
      on: done,
      color: HomeLook.accent,
      size: 84,
      child: AnimatedSwitcher(
        duration: motionDuration(context, const Duration(milliseconds: 420)),
        switchInCurve: const SpringCurve(bounce: .3),
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, shown) => FadeTransition(
          opacity: shown,
          child: ScaleTransition(scale: shown, child: child),
        ),
        child: done
            ? Padding(
                key: const ValueKey('notice-banner-done'),
                padding: const EdgeInsets.all(6),
                child: Icon(
                    platformIcon(context, BootstrapIcons.check_circle_fill),
                    size: 26,
                    color: HomeLook.accent),
              )
            : ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 132),
                child: CalmPill(
                  key: const ValueKey('notice-banner-act'),
                  text: label,
                  tone:
                      settle == null ? CalmPillTone.soft : CalmPillTone.accent,
                  height: 36,
                  onTap: _settling
                      ? null
                      : settle == null
                          ? () => _take(banner.onAct)
                          : () => unawaited(_settle(settle)),
                ),
              ),
      ),
    );
  }
}
