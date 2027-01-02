import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../home/views/widgets/calm/ios_parts.dart' show GlassButton;
import '../../../core/api_config.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/theme/ios_icons.dart';
import '../../../core/viewer.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/composer_parts.dart' show SwitchTrack;
import '../bloc/streak_cubit.dart';
import '../data/evening_reminder.dart';
import '../data/streak.dart';
import 'popcorn/popcorn_bucket.dart';
import 'popcorn/popcorn_painter.dart';
import 'share/share_picture.dart';
import 'share/streak_card.dart';
import 'streak_parts.dart';
import 'streak_ways.dart';

/// Opens the bucket over the page, and then whatever was chosen in it.
Future<void> showStreak(BuildContext context) async {
  final cubit = StreakCubit.maybeOf(context);
  if (cubit == null || cubit.state.streak == null || StreakPage.open) return;
  final wide = WindowSizeClass.of(context).hasSideNav;
  StreakPage.open = true;
  final way = await showAppSheet<StreakWay>(
    context: context,
    // It draws its own ground: the light of a cinema.
    backgroundColor: const Color(0x00000000),
    isScrollControlled: true,
    useSafeArea: true,
    constraints: BoxConstraints(maxWidth: wide ? 420 : 640),
    builder: (_) => BlocProvider.value(value: cubit, child: const StreakPage()),
  ).whenComplete(() => StreakPage.open = false);
  if (way != null && context.mounted) openWay(context, way);
}

/// The bucket and what there is to know about it at a glance: how full it is,
/// the number, one line, the week and the one thing to do next. What is rarely
/// needed is behind the button at the start of the bar.
class StreakPage extends StatefulWidget {
  const StreakPage({super.key, this.sharer = const PictureSharer()});

  /// It is on show: nothing has to be told beside it.
  static bool open = false;

  final PictureSharer sharer;

  @override
  State<StreakPage> createState() => _StreakPageState();
}

class _StreakPageState extends State<StreakPage> {
  final _picture = GlobalKey();

  void _options() {
    final cubit = StreakCubit.maybeOf(context);
    if (cubit == null) return;
    unawaited(showAppSheet<void>(
      context: context,
      menu: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: HomeLook.sheet,
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const StreakOptions()),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final state = StreakCubit.watch(context);
    final streak = state?.streak;
    if (state == null || streak == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final phone = !WindowSizeClass.of(context).hasSideNav;
    return Material(
      key: const ValueKey('streak-page'),
      color: HomeLook.sheet,
      clipBehavior: Clip.antiAlias,
      borderRadius: phone
          ? const BorderRadius.vertical(top: Radius.circular(28))
          : BorderRadius.zero,
      child: Stack(
        children: [
          // The picture to share is drawn under the page, which covers it.
          if (streak.days > 0)
            Positioned(
              left: 0,
              top: 0,
              width: StreakCard.size.width,
              height: StreakCard.size.height,
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  key: _picture,
                  child: ValueListenableBuilder(
                    valueListenable: Viewer.current,
                    builder: (context, viewer, _) =>
                        StreakCard(days: streak.days, name: viewer?.name),
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -1.1),
                  radius: 1.15,
                  colors: [
                    Color(dark ? 0xFF6E2A2B : 0xFFFFDA86),
                    Color(dark ? 0xFF3A1A1C : 0xFFFFEFCB),
                    HomeLook.sheet,
                  ],
                  stops: const [0, .5, 1],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
                24, 62, 24, 24 + MediaQuery.viewPaddingOf(context).bottom),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Hero(state: state),
                    const SizedBox(height: 28),
                    if (streak.today)
                      _ShareButton(
                          days: streak.days,
                          picture: _picture,
                          sharer: widget.sharer)
                    else
                      const WayCards(),
                  ],
                ),
              ),
            ),
          ),
          if (phone)
            Positioned(
              top: 6,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 36,
                  height: 5,
                  decoration: BoxDecoration(
                    color: HomeLook.muted.withValues(alpha: .5),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          Positioned(
            top: 14,
            left: 14,
            right: 14,
            child: Row(
              children: [
                GlassButton(
                  key: const ValueKey('streak-options'),
                  icon:
                      platformIcon(context, BootstrapIcons.three_dots_vertical),
                  label: l10n.profileMoreTooltip,
                  onTap: _options,
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.streakTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: HomeLook.text(17,
                          weight: FontWeight.w600, color: HomeLook.ink),
                    ),
                  ),
                ),
                GlassButton(
                  key: const ValueKey('streak-close'),
                  icon: platformIcon(context, AppIcons.close),
                  label: l10n.chatClose,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The bucket, the number under it, what it means and the last seven days.
class _Hero extends StatelessWidget {
  const _Hero({required this.state});

  final StreakState state;

  /// A bucket falls over in front of the person once; after that it lies
  /// there until they start again.
  static DateTime? _fell;

  /// Of the bucket, and how much higher its stage is: popcorn needs room to
  /// fall.
  static const _height = 184.0, _stage = 1.44;

  /// What everything else on the page takes.
  static const _others = 352.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final streak = state.streak!;
    final spilled = streak.spilled;
    final words = streakWords(l10n, state);
    final falls = spilled != null && spilled.date != _fell;
    if (spilled != null) _fell = spilled.date;
    // Smaller where the window is low, so the buttons stay in sight.
    final height =
        ((MediaQuery.sizeOf(context).height * .86 - _others) / _stage)
            .clamp(96.0, _height);
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, box) =>
              _bucket(l10n, falls, height, Size(box.maxWidth, height * _stage)),
        ),
        const SizedBox(height: 4),
        ExcludeSemantics(
          child: Column(
            key: const ValueKey('streak-words'),
            children: [
              if (streak.days > 0) ...[
                TurningNumber(
                  streak.days,
                  style: HomeLook.text(76,
                          weight: FontWeight.w600,
                          color: dark ? PopcornColors.butter : HomeLook.ink,
                          height: 1,
                          tracking: -.05)
                      .copyWith(fontFeatures: const [
                    ui.FontFeature.tabularFigures()
                  ]),
                ),
                Text(
                  l10n.streakInARow(streak.days),
                  style: HomeLook.text(20,
                      weight: FontWeight.w600, color: HomeLook.ink),
                ),
              ] else
                Text(
                  words.title,
                  textAlign: TextAlign.center,
                  style: HomeLook.text(24,
                      weight: FontWeight.w600,
                      color: HomeLook.ink,
                      height: 1.2,
                      tracking: -.02),
                ),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Text(
                  // With a number over it the warning says enough by itself.
                  state.shaky ? words.title : words.body,
                  textAlign: TextAlign.center,
                  style: HomeLook.text(17,
                      weight: state.shaky ? FontWeight.w500 : FontWeight.w400,
                      color: state.shaky ? HomeLook.ink : HomeLook.muted,
                      height: 1.35),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        WeekStrip(streak: streak),
      ],
    );
  }

  Widget _bucket(AppLocalizations l10n, bool falls, double height, Size size) {
    final streak = state.streak!;
    final lost = switch (streak.spilled) {
      final spilled? => math.min(spilled.days, Streak.full),
      null => null,
    };
    return Semantics(
      image: true,
      label: streakSpoken(l10n, state),
      child: PopcornBucket(
        key: const ValueKey('streak-bucket'),
        level: lost ?? streak.level,
        from: lost != null
            ? (falls ? lost : null)
            // Today's popcorn comes in as they look.
            : streak.today
                ? streak.level - 1
                : null,
        mood: lost != null
            ? BucketMood.spilled
            : state.shaky
                ? BucketMood.shaky
                : BucketMood.calm,
        delay: const Duration(milliseconds: 420),
        waiting: lost == null && !streak.today && !state.shaky,
        playful: true,
        height: height,
        size: size,
        margin: 16,
      ),
    );
  }
}

/// Hands the streak on as a picture, or saves it where a browser cannot.
class _ShareButton extends StatefulWidget {
  const _ShareButton(
      {required this.days, required this.picture, required this.sharer});

  final int days;
  final GlobalKey picture;
  final PictureSharer sharer;

  @override
  State<_ShareButton> createState() => _ShareButtonState();
}

class _ShareButtonState extends State<_ShareButton> {
  Uint8List? _ready;
  Timer? _soon;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _prepareSoon();
  }

  @override
  void didUpdateWidget(_ShareButton old) {
    super.didUpdateWidget(old);
    if (old.days != widget.days) {
      _ready = null;
      _prepareSoon();
    }
  }

  @override
  void dispose() {
    _soon?.cancel();
    super.dispose();
  }

  /// Made before it is asked for: a browser only shares right after the tap.
  void _prepareSoon() {
    _soon?.cancel();
    _soon = Timer(const Duration(milliseconds: 900), () => unawaited(_make()));
  }

  Future<Uint8List?> _make() async {
    if (_ready case final ready?) return ready;
    final drawn = widget.picture.currentContext?.findRenderObject();
    if (drawn is! RenderRepaintBoundary) return null;
    final image = await drawn.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return _ready = bytes?.buffer.asUint8List();
  }

  Future<void> _share() async {
    if (_busy) return;
    _busy = true;
    final toasts = ScaffoldMessenger.maybeOf(context);
    final failed = context.l10n.homeGenericErrorSnackbar;
    final words =
        '${context.l10n.streakShareText(widget.days)}\n${ApiConfig.webUrl}';
    final box = context.findRenderObject();
    final from = box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    try {
      final picture = await _make();
      if (picture == null) return;
      widget.sharer.canShare
          ? await widget.sharer.share(picture, words, from: from)
          : await widget.sharer.save(picture);
    } catch (_) {
      toasts?.toastFailed(failed);
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shares = widget.sharer.canShare;
    return CalmPill(
      key: const ValueKey('streak-share'),
      icon: shares
          ? platformIcon(context, AppIcons.share)
          : BootstrapIcons.download,
      text: shares ? l10n.listShare : l10n.streakSavePicture,
      tone: CalmPillTone.ink,
      height: 50,
      expand: true,
      onTap: () => unawaited(_share()),
    );
  }
}

/// The two choices about the bucket: beside the name for everybody, and a
/// notice in the evening.
class StreakOptions extends StatelessWidget {
  const StreakOptions({super.key});

  Future<void> _onProfile(BuildContext context, bool shown) async {
    final toasts = ScaffoldMessenger.maybeOf(context);
    final failed = context.l10n.profileSaveFailed;
    final cubit = StreakCubit.maybeOf(context);
    if (!(await cubit?.showOnProfile(shown) ?? true)) {
      toasts?.toastFailed(failed);
    }
  }

  Future<void> _remind(BuildContext context, bool on) async {
    if (!on) return EveningReminder.want(false);
    final toasts = ScaffoldMessenger.maybeOf(context);
    final off = context.l10n.streakRemindOff;
    if (await EveningReminder.instance.allow()) {
      await EveningReminder.want(true);
    } else {
      toasts?.toastInfo(off);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final streak = StreakCubit.watch(context)?.streak;
    if (streak == null) return const SizedBox.shrink();
    final reminder = EveningReminder.instance;
    return Padding(
      padding:
          EdgeInsets.only(bottom: 6 + MediaQuery.viewPaddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Choice(
            key: const ValueKey('streak-on-profile'),
            title: l10n.streakOnProfile,
            on: streak.onProfile,
            onTap: () => unawaited(_onProfile(context, !streak.onProfile)),
          ),
          if (reminder.available) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Divider(height: 1, color: HomeLook.line),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: EveningReminder.wanted,
              builder: (context, on, _) => _Choice(
                key: const ValueKey('streak-remind'),
                title: l10n.streakRemind,
                body: reminder.needsApp ? l10n.streakRemindWeb : null,
                on: on,
                onTap: () => unawaited(_remind(context, !on)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.title,
    required this.on,
    required this.onTap,
    this.body,
  });

  final String title;
  final String? body;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          toggled: on,
          child: CalmTap(
            onTap: onTap,
            radius: 20,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: HomeLook.text(16,
                                weight: FontWeight.w500,
                                color: HomeLook.ink,
                                height: 1.3)),
                        if (body case final body?)
                          Text(body,
                              style: HomeLook.text(13,
                                  color: HomeLook.muted, height: 1.4)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  SwitchTrack(on: on),
                ],
              ),
            ),
          ),
        ),
      );
}
