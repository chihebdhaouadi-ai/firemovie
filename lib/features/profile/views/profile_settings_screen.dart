import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../account/views/widgets/auth_shell.dart' show languageNames;
import '../../../core/app_locale.dart';
import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../../core/widgets/ios_glass.dart';
import 'widgets/profile_layout.dart' show ProfileSettingsAction;

/// Opens the settings over the profile.
Future<void> showProfileSettings(
  BuildContext context,
  List<ProfileSettingsAction> actions, {
  Widget? account,
}) {
  final ios = isGlassPhone(context);
  final settings = ProfileSettings(actions: actions, account: account);
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: !ios,
    backgroundColor: ios ? Colors.transparent : HomeLook.background,
    constraints: BoxConstraints(maxWidth: isGlassLook(context) ? 600 : 520),
    builder: (_) => ios ? _IosSheet(child: settings) : settings,
  );
}

/// The sheet's own ground, so it changes with the light and dark choice made
/// on it; the colour a sheet opens with stays.
class _IosSheet extends StatelessWidget {
  const _IosSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
        valueListenable: AppThemeMode.current,
        builder: (context, _, __) {
          // Rebuilds when the system's own mode changes too.
          Theme.of(context);
          return Material(
            color: HomeLook.background,
            clipBehavior: Clip.antiAlias,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 5,
                  margin: const EdgeInsets.only(top: 8, bottom: 14),
                  decoration: BoxDecoration(
                    color: HomeLook.muted.withValues(alpha: .5),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Flexible(child: child),
              ],
            ),
          );
        },
      );
}

/// Your account, how the app looks and speaks, all changed on the spot, then
/// the places settings lead to.
class ProfileSettings extends StatelessWidget {
  const ProfileSettings({super.key, required this.actions, this.account});

  final List<ProfileSettingsAction> actions;

  /// What can be changed about you, on top.
  final Widget? account;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (isGlassLook(context)) return _ios(context, l10n);
    return SingleChildScrollView(
      key: const Key('profile-settings'),
      padding: EdgeInsets.fromLTRB(
          24, 8, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.profileSettingsTooltip,
                    style: HomeLook.text(20,
                        weight: FontWeight.w600,
                        color: HomeLook.ink,
                        tracking: -.02),
                  ),
                ),
              ),
              CalmPill(
                icon: BootstrapIcons.x_lg,
                label: MaterialLocalizations.of(context).closeButtonTooltip,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (account case final account?) ...[
            _label(l10n.settingsAccount),
            account,
            const SizedBox(height: 22),
          ],
          _label(l10n.profileThemeDialogTitle),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: AppThemeMode.current,
            builder: (context, current, _) => _choices([
              for (final (mode, name, icon) in [
                (
                  ThemeMode.system,
                  l10n.profileThemeSystem,
                  BootstrapIcons.circle_half
                ),
                (ThemeMode.light, l10n.profileThemeLight, BootstrapIcons.sun),
                (ThemeMode.dark, l10n.profileThemeDark, BootstrapIcons.moon),
              ])
                _choice(
                  'theme-${mode.name}',
                  name,
                  icon: icon,
                  chosen: mode == current,
                  onTap: () => AppThemeMode.select(mode),
                ),
            ]),
          ),
          const SizedBox(height: 22),
          _label(l10n.profileLanguageDialogTitle),
          ValueListenableBuilder<Locale?>(
            valueListenable: AppLocale.current,
            builder: (context, current, _) => _choices([
              for (final (locale, name) in <(Locale?, String)>[
                (null, l10n.profileLanguageSystem),
                for (final locale in AppLocalizations.supportedLocales)
                  (
                    locale,
                    languageNames[locale.languageCode] ?? locale.languageCode
                  ),
              ])
                _choice(
                  'language-${locale?.languageCode ?? 'system'}',
                  name,
                  chosen: locale?.languageCode == current?.languageCode,
                  onTap: () => AppLocale.select(locale),
                ),
            ]),
          ),
          const SizedBox(height: 18),
          Divider(height: 1, color: HomeLook.line),
          const SizedBox(height: 8),
          for (final action in actions)
            CalmTap(
              onTap: () {
                Navigator.of(context).pop();
                action.onTap();
              },
              builder: (context, hovered) {
                final color =
                    action.destructive ? AppColors.error : HomeLook.ink;
                return Container(
                  constraints: const BoxConstraints(minHeight: 50),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: hovered ? HomeLook.soft : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(action.icon,
                          size: 19,
                          color: action.destructive ? color : HomeLook.muted),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(action.label,
                            style: HomeLook.text(15,
                                weight: FontWeight.w500, color: color)),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  /// The glass look: everything in rounded groups of rows.
  Widget _ios(BuildContext context, AppLocalizations l10n) {
    final close = MaterialLocalizations.of(context).closeButtonTooltip;
    Widget label(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 8),
          child: Text(text,
              style: HomeLook.text(15,
                  weight: FontWeight.w500, color: HomeLook.muted)),
        );
    IosRow row(ProfileSettingsAction action) => IosRow(
          icon: action.icon,
          label: action.label,
          color: action.destructive ? AppColors.error : null,
          end: action.destructive ? const SizedBox.shrink() : null,
          onTap: () {
            Navigator.of(context).pop();
            action.onTap();
          },
        );
    final places = [
      for (final action in actions)
        if (!action.destructive) row(action),
    ];
    final last = [
      for (final action in actions)
        if (action.destructive) row(action),
    ];
    return SingleChildScrollView(
      key: const Key('profile-settings'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: isGlassPhone(context)
          ? EdgeInsets.fromLTRB(
              16,
              0,
              16,
              24 +
                  MediaQuery.viewPaddingOf(context).bottom +
                  MediaQuery.viewInsetsOf(context).bottom)
          : const EdgeInsets.fromLTRB(24, 12, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.profileSettingsTooltip,
                    style: HomeLook.text(isGlassPhone(context) ? 22 : 26,
                        weight: FontWeight.w600,
                        color: HomeLook.ink,
                        tracking: -.02),
                  ),
                ),
              ),
              CalmPill(
                icon: CupertinoIcons.xmark,
                label: close,
                tooltip: close,
                tone: CalmPillTone.soft,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          if (account case final account?) ...[
            label(l10n.settingsAccount),
            account,
          ],
          label(l10n.profileThemeDialogTitle),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: AppThemeMode.current,
            builder: (context, current, _) => IosGroup(
              indent: IosRow.afterIcon,
              children: [
                for (final (mode, name, icon) in [
                  (
                    ThemeMode.system,
                    l10n.profileThemeSystem,
                    CupertinoIcons.circle_lefthalf_fill
                  ),
                  (
                    ThemeMode.light,
                    l10n.profileThemeLight,
                    CupertinoIcons.sun_max
                  ),
                  (ThemeMode.dark, l10n.profileThemeDark, CupertinoIcons.moon),
                ])
                  IosRow(
                    key: Key('theme-${mode.name}'),
                    icon: icon,
                    label: name,
                    selected: mode == current,
                    end: IosTick(on: mode == current),
                    onTap: () => AppThemeMode.select(mode),
                  ),
              ],
            ),
          ),
          label(l10n.profileLanguageDialogTitle),
          const _IosLanguages(),
          const SizedBox(height: 28),
          if (places.isNotEmpty)
            IosGroup(indent: IosRow.afterIcon, children: places),
          if (last.isNotEmpty) ...[
            const SizedBox(height: 28),
            IosGroup(indent: IosRow.afterIcon, children: last),
          ],
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: HomeLook.text(15,
                weight: FontWeight.w500, color: HomeLook.ink)),
      );

  Widget _choices(List<Widget> choices) =>
      Wrap(spacing: 8, runSpacing: 8, children: choices);

  Widget _choice(
    String key,
    String name, {
    IconData? icon,
    required bool chosen,
    required VoidCallback onTap,
  }) =>
      CalmPill(
        key: Key(key),
        icon: icon,
        text: name,
        selected: chosen,
        tone: chosen ? CalmPillTone.ink : CalmPillTone.outline,
        onTap: onTap,
      );
}

/// The language in use; the others come out under it, so ten of them do not
/// stand between the settings.
class _IosLanguages extends StatefulWidget {
  const _IosLanguages();

  @override
  State<_IosLanguages> createState() => _IosLanguagesState();
}

class _IosLanguagesState extends State<_IosLanguages> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale?>(
        valueListenable: AppLocale.current,
        builder: (context, current, _) {
          String name(Locale? locale) => locale == null
              ? context.l10n.profileLanguageSystem
              : languageNames[locale.languageCode] ?? locale.languageCode;
          return IosGroup(
            children: [
              IosRow(
                key: const Key('language-open'),
                label: name(current),
                end: Icon(
                  _open
                      ? CupertinoIcons.chevron_up
                      : CupertinoIcons.chevron_down,
                  size: 18,
                  color: HomeLook.muted,
                ),
                onTap: () => setState(() => _open = !_open),
              ),
              if (_open)
                for (final locale in <Locale?>[
                  null,
                  ...AppLocalizations.supportedLocales,
                ])
                  IosRow(
                    key: Key('language-${locale?.languageCode ?? 'system'}'),
                    label: name(locale),
                    selected: locale?.languageCode == current?.languageCode,
                    end: IosTick(
                        on: locale?.languageCode == current?.languageCode),
                    onTap: () => AppLocale.select(locale),
                  ),
            ],
          );
        },
      );
}
