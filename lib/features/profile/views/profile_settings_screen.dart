import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../account/views/widgets/auth_shell.dart' show languageNames;
import '../../../core/app_locale.dart';
import '../../../core/l10n_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import 'widgets/profile_layout.dart' show ProfileSettingsAction;

/// Opens the settings over the profile.
Future<void> showProfileSettings(
  BuildContext context,
  List<ProfileSettingsAction> actions, {
  Widget? account,
}) =>
    showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: HomeLook.background,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (_) => ProfileSettings(actions: actions, account: account),
    );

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
