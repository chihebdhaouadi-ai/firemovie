import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../l10n/app_localizations.dart';

final _emailRegExp = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
const authMinLength = 6;

String? validateEmail(String? value, AppLocalizations l10n) {
  final trimmed = value?.trim() ?? '';
  if (trimmed.isEmpty) return l10n.authEmailRequired;
  if (!_emailRegExp.hasMatch(trimmed)) return l10n.authEmailInvalid;
  return null;
}

String? validatePassword(String? value, AppLocalizations l10n) {
  if (value == null || value.isEmpty) return l10n.authPasswordRequired;
  if (value.length < authMinLength) return l10n.authPasswordTooShort;
  return null;
}

/// The step's main button; it waits with a small circle. On iPhone it is as
/// wide as the page.
class AuthMainButton extends StatelessWidget {
  const AuthMainButton({
    super.key,
    required this.text,
    required this.busy,
    required this.onTap,
    this.expand = false,
  });

  final String text;
  final bool busy;
  final VoidCallback? onTap;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final ios = isGlassLook(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        CalmPill(
          key: const ValueKey('auth-submit'),
          // The circle takes the word's place.
          text: ios && busy ? '' : text,
          label: ios && busy ? text : null,
          tone: ios ? CalmPillTone.ink : CalmPillTone.accent,
          height: ios ? 50 : 48,
          expand: expand || ios,
          onTap: busy ? null : onTap,
        ),
        if (busy)
          ios
              ? const IgnorePointer(child: CupertinoActivityIndicator())
              : SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: HomeLook.accent,
                  ),
                ),
      ],
    );
  }
}

/// Why the page opened, or what went wrong.
class AuthNotice extends StatelessWidget {
  const AuthNotice({
    super.key,
    required this.icon,
    required this.text,
    this.isError = false,
  });

  final IconData icon;
  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: isError,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon,
                  size: 16, color: isError ? AppColors.error : HomeLook.accent),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: HomeLook.text(15,
                    height: 1.4,
                    color: isError ? AppColors.error : HomeLook.ink),
              ),
            ),
          ],
        ),
      );
}

/// A quiet way elsewhere: a word to tap.
class AuthLink extends StatelessWidget {
  const AuthLink({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 8,
        builder: (context, hovered) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
          child: Text(
            text,
            style: hoverStyle(
                context,
                HomeLook.text(15,
                    weight: FontWeight.w500,
                    color: onTap == null ? HomeLook.muted : HomeLook.accent),
                hovered: hovered),
          ),
        ),
      );
}
