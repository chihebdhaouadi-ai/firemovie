import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/composer_parts.dart' show SwitchTrack;
import '../../../home/views/widgets/calm/ios_parts.dart';
import '../../../streak/data/evening_reminder.dart';
import '../../data/social_models.dart';
import '../../data/social_repository.dart';
import 'notice_extras.dart' show NoticeProblem;

/// Opens the switches over the page.
Future<void> showNotificationSettings(
  BuildContext context, {
  required SocialRepository social,
}) =>
    showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: HomeLook.sheet,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (_) => OnSheet(child: NotificationSettingsSheet(social: social)),
    );

/// What a part is called on its switch.
String notificationGroupName(AppLocalizations l10n, NotificationGroup group) =>
    switch (group) {
      NotificationGroup.friends => l10n.noticeSetFriends,
      NotificationGroup.answers => l10n.noticeSetAnswers,
      NotificationGroup.common => l10n.noticeSetCommon,
      NotificationGroup.challenges => l10n.navChallenges,
      NotificationGroup.me => l10n.noticeSetMe,
    };

/// What may interrupt: six parts, the popcorn's evening notice where the device
/// has one, and the one thing that needs a yes first.
class NotificationSettingsSheet extends StatefulWidget {
  const NotificationSettingsSheet({super.key, required this.social});

  final SocialRepository social;

  @override
  State<NotificationSettingsSheet> createState() =>
      _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState extends State<NotificationSettingsSheet> {
  NotificationSwitches? _switches;
  bool _failed = false;

  /// Why a switch did not turn, in place of the line under the heading.
  String? _problem;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final switches = await widget.social.notificationSwitches();
      NotificationSwitches.current.value = switches;
      if (mounted) setState(() => _switches = switches);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// Turns at once, and back if it could not be saved.
  Future<void> _turn(String name, bool on, NotificationSwitches after) async {
    final before = _switches;
    final failed = context.l10n.profileSaveFailed;
    unawaited(HapticFeedback.selectionClick());
    NotificationSwitches.current.value = after;
    setState(() {
      _switches = after;
      _problem = null;
    });
    try {
      await widget.social.setNotificationSwitches({name: on});
    } catch (_) {
      NotificationSwitches.current.value = before;
      if (!mounted) return;
      setState(() {
        _switches = before;
        _problem = failed;
      });
    }
  }

  Future<void> _remind(bool on) async {
    if (!on) return EveningReminder.want(false);
    final off = context.l10n.streakRemindOff;
    if (await EveningReminder.instance.allow()) {
      await EveningReminder.want(true);
    } else if (mounted) {
      setState(() => _problem = off);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final switches = _switches;
    final phone = isGlassPhone(context);
    return SingleChildScrollView(
      key: const ValueKey('notification-settings'),
      padding: EdgeInsets.fromLTRB(phone ? 16 : 24, 4, phone ? 16 : 24,
          24 + MediaQuery.viewPaddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.notificationsTitle,
              style: HomeLook.text(phone ? 22 : 26,
                  weight: FontWeight.w600, color: HomeLook.ink, tracking: -.02),
            ),
          ),
          const SizedBox(height: 6),
          if (_problem case final problem?)
            NoticeProblem(problem)
          else
            Text(l10n.noticeSettingsHint,
                style: HomeLook.text(14, color: HomeLook.muted, height: 1.4)),
          const SizedBox(height: 18),
          if (_failed)
            CalmEmpty(
              text: l10n.notificationsFailed,
              action: l10n.profileRetry,
              onAction: _load,
            )
          else if (switches == null)
            const ShimmerLoading(LoadingShape.rows, count: 4)
          else ...[
            IosGroup(
              indent: 52,
              children: [
                for (final group in NotificationGroup.values) ...[
                  NoticeSwitch(
                    key: ValueKey('notice-switch-${group.name}'),
                    icon: _icon(context, group),
                    title: notificationGroupName(l10n, group),
                    on: switches.groups.contains(group),
                    onChanged: (on) => unawaited(_turn(
                        group.name, on, switches.withGroup(group, on: on))),
                  ),
                  // Chats stand between what others do and what is yours.
                  if (group == NotificationGroup.challenges)
                    NoticeSwitch(
                      key: const ValueKey('notice-switch-chats'),
                      icon: iosIcon(context, CupertinoIcons.chat_bubble,
                          BootstrapIcons.chat),
                      title: l10n.noticeSetChats,
                      on: switches.chats,
                      onChanged: (on) => unawaited(
                          _turn('chats', on, switches.copyWith(chats: on))),
                    ),
                ],
                if (EveningReminder.instance.available)
                  ValueListenableBuilder<bool>(
                    valueListenable: EveningReminder.wanted,
                    builder: (context, on, _) => NoticeSwitch(
                      key: const ValueKey('notice-switch-evening'),
                      icon: iosIcon(
                          context, CupertinoIcons.moon, BootstrapIcons.moon),
                      title: l10n.streakRemind,
                      on: on,
                      onChanged: (on) => unawaited(_remind(on)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            IosGroup(
              children: [
                NoticeSwitch(
                  key: const ValueKey('notice-switch-film_match'),
                  icon: iosIcon(
                      context, CupertinoIcons.film, BootstrapIcons.film),
                  title: l10n.noticeSetMatch,
                  body: l10n.noticeSetMatchBody,
                  on: switches.filmMatch,
                  onChanged: (on) => unawaited(_turn(
                      'film_match', on, switches.copyWith(filmMatch: on))),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(l10n.noticeSafetyNote,
                  style: HomeLook.text(13, color: HomeLook.muted)),
            ),
          ],
        ],
      ),
    );
  }

  static IconData _icon(BuildContext context, NotificationGroup group) =>
      switch (group) {
        NotificationGroup.friends =>
          iosIcon(context, CupertinoIcons.person_2, BootstrapIcons.people),
        NotificationGroup.answers =>
          iosIcon(context, CupertinoIcons.heart, BootstrapIcons.heart),
        NotificationGroup.common =>
          iosIcon(context, CupertinoIcons.ticket, BootstrapIcons.film),
        NotificationGroup.challenges =>
          iosIcon(context, CupertinoIcons.rosette, BootstrapIcons.trophy),
        NotificationGroup.me =>
          iosIcon(context, CupertinoIcons.sparkles, BootstrapIcons.star),
      };
}

/// One row with a switch.
class NoticeSwitch extends StatelessWidget {
  const NoticeSwitch({
    super.key,
    required this.icon,
    required this.title,
    required this.on,
    required this.onChanged,
    this.body,
  });

  final IconData icon;
  final String title;
  final String? body;
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          toggled: on,
          child: CalmTap(
            onTap: () => onChanged(!on),
            radius: 0,
            sinks: false,
            builder: (context, _) => Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              child: Row(
                children: [
                  Icon(icon, size: 21, color: HomeLook.accent),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: HomeLook.text(16,
                                color: HomeLook.ink, height: 1.3)),
                        if (body case final body?)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(body,
                                style: HomeLook.text(13,
                                    color: HomeLook.muted, height: 1.4)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  SwitchTrack(on: on),
                ],
              ),
            ),
          ),
        ),
      );
}
