import 'dart:ui' show lerpDouble;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../../../social/views/notices/notice_bell.dart';
import '../../../../streak/views/streak_button.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/ios_motion.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/app_sheet.dart';
import '../../../../../core/widgets/bee_face.dart';
import '../../../../../core/widgets/brand.dart';
import '../../../../../core/widgets/ios_glass.dart';
import '../take_summary_card.dart' show TakeAvatar;
import 'calm_controls.dart';
import 'calm_top_bar.dart' show FrostedGlass;

/// The top of every main page on phones: the wordmark, then notifications
/// and you, or the way in for guests. Search and Post are at the thumb, in
/// [PhoneNavBar].
class PhoneTopBar extends StatelessWidget {
  const PhoneTopBar({
    super.key,
    required this.onHome,
    required this.onNotifications,
    required this.onProfile,
    this.onSignIn,
    this.unread = 0,
    this.name,
    this.avatarUrl,
  });

  static const height = 56.0;

  final VoidCallback onHome;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  /// Set for guests, in place of notifications and the profile.
  final VoidCallback? onSignIn;
  final int unread;
  final String? name;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FrostedGlass(
        child: Container(
      key: const ValueKey('phone-top-bar'),
      height: height,
      color: HomeLook.glass,
      padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
      child: Row(
        children: [
          CalmTap(
            onTap: onHome,
            label: l10n.navHome,
            builder: (context, _) => const SizedBox(
              height: 44,
              child: Center(child: BrandLogo(height: 28)),
            ),
          ),
          const Spacer(),
          if (onSignIn != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: CalmPill(
                key: const ValueKey('phone-sign-in'),
                text: l10n.authSignIn,
                tone: CalmPillTone.ink,
                height: 40,
                onTap: onSignIn,
              ),
            )
          else ...[
            const StreakButton(),
            BellSwing(
              count: unread,
              child: CalmPill(
                key: const ValueKey('phone-notifications'),
                icon: isGlassLook(context)
                    ? CupertinoIcons.bell
                    : BootstrapIcons.bell,
                iconColor: HomeLook.ink,
                label: unread > 0
                    ? '${l10n.notificationsTitle}, $unread'
                    : l10n.notificationsTitle,
                badge: unread,
                onTap: onNotifications,
              ),
            ),
            CalmTap(
              key: const ValueKey('phone-profile'),
              onTap: onProfile,
              radius: 24,
              label: l10n.navProfile,
              builder: (context, _) => SizedBox.square(
                dimension: 48,
                child: Center(
                  child: TakeAvatar(name: name ?? '', url: avatarUrl, size: 34),
                ),
              ),
            ),
          ],
        ],
      ),
    ));
  }
}

/// One place in [PhoneNavBar].
class PhoneNavItem {
  const PhoneNavItem({
    required this.id,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selectedIcon,
    this.selected = false,
    this.dot = false,
  });

  final String id;
  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  /// Something new is waiting there.
  final bool dot;
}

/// The bottom bar on phones: the places by name, with the bee in the middle
/// to post something.
class PhoneNavBar extends StatelessWidget {
  const PhoneNavBar({
    super.key,
    required this.before,
    required this.after,
    required this.onPost,
    this.small,
  });

  /// iPhone: true while someone reads down the page, so the bar gives way.
  final ValueListenable<bool>? small;

  static const height = 62.0;

  final List<PhoneNavItem> before;
  final List<PhoneNavItem> after;
  final VoidCallback onPost;

  @override
  Widget build(BuildContext context) =>
      isGlassLook(context) ? _floating(context) : _strip(context);

  /// iPhone: the places and the bee in one glass capsule, with Search in a
  /// circle of its own beside it. The page scrolls on underneath.
  Widget _floating(BuildContext context) {
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    final small = this.small;
    return Padding(
      key: const ValueKey('phone-nav-bar'),
      // Sits into the home indicator's margin, as the system's bar does.
      padding: EdgeInsets.fromLTRB(16, 8, 16, inset > 24 ? inset - 12 : 12),
      child: SizedBox(
        // Keeps its place in the page while it gets lower, so nothing behind
        // it is laid out again.
        height: _iosHeight,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: small == null
                ? _glass(context, 0)
                : ValueListenableBuilder<bool>(
                    valueListenable: small,
                    builder: (context, small, _) =>
                        TweenAnimationBuilder<double>(
                      tween: Tween(end: small ? 1 : 0),
                      duration: motionDuration(context, IosMotion.move),
                      curve: IosMotion.smooth,
                      builder: (context, low, _) => _glass(context, low),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  static const _iosHeight = 56.0;
  static const _iosLow = 44.0;

  /// [low] goes from 0, with the places' names, to 1: icons alone.
  Widget _glass(BuildContext context, double low) {
    final all = [...before, ...after];
    final search = all.where((item) => item.id == 'search').firstOrNull;
    final places = all.where((item) => item.id != 'search').toList();
    // Either side of the bee.
    final half = places.length ~/ 2 + places.length % 2;
    final tall = lerpDouble(_iosHeight, _iosLow, low)!;
    final chosen = places.indexWhere((item) => item.selected);
    return Row(
      children: [
        Expanded(
          child: GlassSurface(
            child: SizedBox(
              height: tall,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: LayoutBuilder(builder: (context, box) {
                  final slot = box.maxWidth / (places.length + 1);
                  return Stack(
                    children: [
                      // One pill that slides to the chosen place.
                      if (chosen >= 0)
                        AnimatedPositionedDirectional(
                          key: const ValueKey('phone-nav-pill'),
                          duration: motionDuration(context, IosMotion.move),
                          curve: IosMotion.spring,
                          start: slot * (chosen < half ? chosen : chosen + 1),
                          width: slot,
                          top: 0,
                          bottom: 0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: HomeLook.ink.withValues(alpha: .1),
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                        ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final item in places.take(half))
                            Expanded(child: _Place(item, pill: true, low: low)),
                          Expanded(
                            child: _BeeButton(
                                onTap: onPost, size: lerpDouble(42, 34, low)!),
                          ),
                          for (final item in places.skip(half))
                            Expanded(child: _Place(item, pill: true, low: low)),
                        ],
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
        if (search != null) ...[
          const SizedBox(width: 10),
          GlassSurface(
            child: SizedBox.square(
              dimension: tall,
              child: CalmTap(
                key: const ValueKey('phone-nav-search'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  search.onTap();
                },
                radius: tall / 2,
                label: search.label,
                builder: (context, _) => Icon(CupertinoIcons.search,
                    size: lerpDouble(22, 19, low), color: HomeLook.ink),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _strip(BuildContext context) => Container(
        key: const ValueKey('phone-nav-bar'),
        decoration: BoxDecoration(
          color: HomeLook.background,
          border: Border(top: BorderSide(color: HomeLook.line)),
        ),
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewPaddingOf(context).bottom),
        // Tablets keep the places together in the middle.
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SizedBox(
              height: height,
              child: Row(
                children: [
                  for (final item in before) Expanded(child: _Place(item)),
                  Expanded(child: _BeeButton(onTap: onPost)),
                  for (final item in after) Expanded(child: _Place(item)),
                ],
              ),
            ),
          ),
        ),
      );
}

class _Place extends StatelessWidget {
  const _Place(this.item, {this.pill = false, this.low = 0});

  final PhoneNavItem item;

  /// How far the floating bar is without its names.
  final double low;

  /// In the floating bar, whose own pill lies behind the selected place.
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final color = item.selected
        ? (pill ? HomeLook.accent : HomeLook.ink)
        : (pill ? HomeLook.ink : HomeLook.muted);
    return CalmTap(
      key: ValueKey('phone-nav-${item.id}'),
      onTap: () {
        if (pill) HapticFeedback.selectionClick();
        item.onTap();
      },
      radius: pill ? 28 : 12,
      label: item.label,
      selected: item.selected,
      builder: (context, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 32,
              height: 26,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: pill
                        ? motionDuration(context, IosMotion.release)
                        : Duration.zero,
                    switchInCurve: IosMotion.spring,
                    // The old one is gone before the new one is seen twice.
                    switchOutCurve: const Interval(.7, 1),
                    transitionBuilder: (child, shown) => ScaleTransition(
                      scale: Tween<double>(begin: .7, end: 1).animate(shown),
                      child: FadeTransition(
                        opacity: shown.drive(_WithinOne()),
                        child: child,
                      ),
                    ),
                    child: Icon(
                      item.selected
                          ? item.selectedIcon ?? item.icon
                          : item.icon,
                      key: ValueKey(item.selected),
                      size: pill ? 21 : 22,
                      color: color,
                    ),
                  ),
                  if (item.dot)
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: Container(
                        key: ValueKey('phone-nav-dot-${item.id}'),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: HomeLook.accent,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: HomeLook.background, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (!pill) ...[
              const SizedBox(height: 4),
              _BarLabel(item.label, color: color, strong: item.selected),
            ] else if (low < 1)
              ClipRect(
                child: Align(
                  heightFactor: 1 - low,
                  child: Opacity(
                    opacity: (1 - low * 2).clamp(0.0, 1.0),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: _BarLabel(item.label,
                          color: color, strong: item.selected, size: 10.5),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Keeps a spring that goes past its end inside what a fade can show.
class _WithinOne extends Animatable<double> {
  @override
  double transform(double t) => t.clamp(0.0, 1.0);
}

/// A word under an icon. It keeps to its slot however large the text is.
class _BarLabel extends StatelessWidget {
  const _BarLabel(
    this.text, {
    required this.color,
    required this.strong,
    this.size = 12,
  });

  final double size;

  final String text;
  final Color color;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            textScaler:
                MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
            style: HomeLook.text(
              size,
              weight: strong ? FontWeight.w500 : FontWeight.w500,
              color: color,
              height: 1.2,
            ),
          ),
        ),
      );
}

/// The bee: it looks up at the page and blinks when pressed.
class _BeeButton extends StatefulWidget {
  const _BeeButton({required this.onTap, this.size = 52});

  final VoidCallback onTap;
  final double size;

  @override
  State<_BeeButton> createState() => _BeeButtonState();
}

class _BeeButtonState extends State<_BeeButton> {
  bool _pressed = false;

  void _press(bool pressed) {
    if (mounted && pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _press(true),
        onPointerUp: (_) => _press(false),
        onPointerCancel: (_) => _press(false),
        child: CalmTap(
          key: const ValueKey('phone-nav-post'),
          onTap: widget.onTap,
          label: context.l10n.homePost,
          builder: (context, _) => Center(
            child: AnimatedScale(
              scale: _pressed ? .92 : 1,
              duration: calmMotion(const Duration(milliseconds: 120)),
              child: Container(
                width: widget.size,
                height: widget.size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: HomeLook.ink,
                  shape: BoxShape.circle,
                ),
                child: BeeFace(
                  size: widget.size * .6,
                  color: HomeLook.background,
                  eyeColor: HomeLook.ink,
                  look: const Offset(0, -.6),
                  eyes: _pressed ? BeeEyes.shut : BeeEyes.open,
                ),
              ),
            ),
          ),
        ),
      );
}

/// What someone wants to make, from [showPostSheet].
enum PostChoice { take, topic, list, challenge }

/// Asks what to post: the four things people make on BFilm, in plain words.
Future<PostChoice?> showPostSheet(BuildContext context) =>
    showAppSheet<PostChoice>(
      context: context,
      backgroundColor: HomeLook.card,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        final l10n = context.l10n;
        final rows = [
          (
            PostChoice.take,
            BootstrapIcons.pencil_square,
            l10n.topicTagReview,
            l10n.postSheetTakeBody
          ),
          (
            PostChoice.topic,
            BootstrapIcons.chat_square_text,
            l10n.postSheetTopic,
            l10n.postSheetTopicBody
          ),
          (
            PostChoice.list,
            BootstrapIcons.collection,
            l10n.postSheetList,
            l10n.postSheetListBody
          ),
          (
            PostChoice.challenge,
            BootstrapIcons.trophy,
            l10n.postSheetChallenge,
            l10n.postSheetChallengeBody
          ),
        ];
        return SingleChildScrollView(
          key: const ValueKey('post-sheet'),
          padding: EdgeInsets.fromLTRB(
              8, 0, 8, 16 + MediaQuery.viewPaddingOf(context).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (choice, icon, title, body) in rows)
                CalmTap(
                  key: ValueKey('post-sheet-${choice.name}'),
                  onTap: () => Navigator.of(context).pop(choice),
                  radius: 14,
                  builder: (context, hovered) => Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: hovered ? HomeLook.soft : null,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(icon, size: 24, color: HomeLook.ink),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title,
                                  style: HomeLook.text(17,
                                      weight: FontWeight.w600,
                                      color: HomeLook.ink)),
                              const SizedBox(height: 2),
                              Text(body,
                                  style: HomeLook.text(15,
                                      color: HomeLook.muted, height: 1.35)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
