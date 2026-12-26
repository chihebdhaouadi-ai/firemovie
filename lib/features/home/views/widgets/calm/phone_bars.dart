import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/motion.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/app_sheet.dart';
import '../../../../../core/widgets/bee_face.dart';
import '../../../../../core/widgets/brand.dart';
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
              child: Center(child: BrandLogo(height: 30)),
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
            CalmPill(
              key: const ValueKey('phone-notifications'),
              icon: BootstrapIcons.bell,
              iconColor: HomeLook.ink,
              label: unread > 0
                  ? '${l10n.notificationsTitle}, $unread'
                  : l10n.notificationsTitle,
              badge: unread,
              onTap: onNotifications,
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
  });

  static const height = 62.0;

  final List<PhoneNavItem> before;
  final List<PhoneNavItem> after;
  final VoidCallback onPost;

  @override
  Widget build(BuildContext context) => Container(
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
  const _Place(this.item);

  final PhoneNavItem item;

  @override
  Widget build(BuildContext context) {
    final color = item.selected ? HomeLook.ink : HomeLook.muted;
    return CalmTap(
      key: ValueKey('phone-nav-${item.id}'),
      onTap: item.onTap,
      label: item.label,
      selected: item.selected,
      builder: (context, _) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 32,
            height: 26,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  item.selected ? item.selectedIcon ?? item.icon : item.icon,
                  size: 22,
                  color: color,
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
                        border:
                            Border.all(color: HomeLook.background, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          _BarLabel(item.label, color: color, strong: item.selected),
        ],
      ),
    );
  }
}

/// A word under an icon. It keeps to its slot however large the text is.
class _BarLabel extends StatelessWidget {
  const _BarLabel(this.text, {required this.color, required this.strong});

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
              11.5,
              weight: strong ? FontWeight.w700 : FontWeight.w500,
              color: color,
              height: 1.2,
            ),
          ),
        ),
      );
}

/// The bee: it looks up at the page and blinks when pressed.
class _BeeButton extends StatefulWidget {
  const _BeeButton({required this.onTap});

  final VoidCallback onTap;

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
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: HomeLook.ink,
                  shape: BoxShape.circle,
                ),
                child: BeeFace(
                  size: 31,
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
                                  style: HomeLook.text(14.5,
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
