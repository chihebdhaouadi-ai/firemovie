import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../features/about/views/widgets/about_layout.dart';
import '../../../core/app_locale.dart';
import '../../../core/ios_motion.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ios_icons.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/bee_face.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../l10n/app_localizations.dart';
import 'login_promo.dart';

/// The page behind sign-in and sign-up. Wide windows: the promo on the start
/// side, the title and the form on the end side. Phones: one column, the promo
/// above the form while signing in.
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    this.stepping = false,
    required this.look,
    required this.eyes,
    required this.form,
    required this.footer,
    this.onClose,
  });

  final String title;

  /// Under the title; left out while the form asks step by step.
  final String subtitle;
  final bool stepping;

  /// Where the bee looks, towards the end side for positive dx.
  final Offset look;
  final BeeEyes eyes;
  final Widget form;

  /// Beside the language choice, under the form.
  final Widget footer;
  final VoidCallback? onClose;

  static const _formWidth = 440.0;

  @override
  Widget build(BuildContext context) {
    final wide = WindowSizeClass.of(context).hasSideNav;
    // On phones the close button lies over the dark promo.
    final onPromo = !wide && !stepping;
    final page = Scaffold(
      backgroundColor: HomeLook.background,
      body: Stack(
        children: [
          Positioned.fill(
            // Tab reaches the form before the promo's buttons.
            child: FocusTraversalGroup(
              policy: OrderedTraversalPolicy(),
              child: wide ? _wide(context) : _narrow(context),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: onClose == null
                    ? null
                    : IconButton(
                        tooltip: context.l10n.authClose,
                        style: onPromo
                            ? IconButton.styleFrom(
                                backgroundColor: const Color(0x8C000000))
                            : null,
                        icon: Icon(BootstrapIcons.x_lg,
                            color: onPromo ? Colors.white : HomeLook.muted),
                        onPressed: onClose,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
    if (!onPromo) return page;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: page,
    );
  }

  static Widget _inOrder(double order, Widget child) => FocusTraversalOrder(
        order: NumericFocusOrder(order),
        child: FocusTraversalGroup(child: child),
      );

  Widget _wide(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Row(
      children: [
        Expanded(child: _inOrder(2, const LoginPromo(wide: true))),
        SizedBox(
          width: (width * .42).clamp(400, 640),
          child: _inOrder(
            1,
            Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                    horizontal: width < 1100 ? 40 : 72, vertical: 72),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _formWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _title(32),
                      const SizedBox(height: 32),
                      _column(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _narrow(BuildContext context) {
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        children: [
          if (!stepping)
            _inOrder(
              2,
              ColoredBox(
                color: Colors.black,
                child: SafeArea(
                  bottom: false,
                  child: const LoginPromo(wide: false),
                ),
              ),
            ),
          SafeArea(
            top: stepping,
            child: _inOrder(
              1,
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _formWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          BeeFace(
                            size: 60,
                            color: HomeLook.ink,
                            eyeColor: HomeLook.background,
                            look: ltr ? look : Offset(-look.dx, look.dy),
                            eyes: eyes,
                          ),
                          const SizedBox(width: 14),
                          Expanded(child: _title(24)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _column(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(double size) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: HomeLook.text(size,
                  weight: FontWeight.w600,
                  color: HomeLook.ink,
                  height: 1.1,
                  tracking: -.03),
            ),
          ),
          if (!stepping) ...[
            const SizedBox(height: 6),
            Text(subtitle,
                style: HomeLook.text(17, color: HomeLook.muted, height: 1.4)),
          ],
        ],
      );

  Widget _column() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          form,
          const SizedBox(height: 24),
          Divider(height: 1, color: HomeLook.line),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const _Quiet(),
              footer,
            ],
          ),
        ],
      );
}

/// The language, and what happens to the data being asked for.
class _Quiet extends StatelessWidget {
  const _Quiet();

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const LanguageMenu(),
          AboutLink(
            key: const ValueKey('auth-privacy'),
            text: context.l10n.aboutPrivacy,
            onTap: () => AboutPage.privacy.open(context),
          ),
        ],
      );
}

/// "Step 1 of 2" over the step's question.
class StepTitle extends StatelessWidget {
  const StepTitle({
    super.key,
    required this.step,
    required this.total,
    required this.title,
    this.body,
  });

  final int step;
  final int total;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.onboardingStepCounter(step, total),
            style: HomeLook.text(15,
                weight: FontWeight.w500, color: HomeLook.muted),
          ),
          const SizedBox(height: 6),
          Semantics(
            header: true,
            child: Text(
              title,
              style: HomeLook.text(24,
                  weight: FontWeight.w600,
                  color: HomeLook.ink,
                  height: 1.2,
                  tracking: -.025),
            ),
          ),
          if (body case final body?) ...[
            const SizedBox(height: 8),
            Text(body, style: HomeLook.text(17, height: 1.45)),
          ],
        ],
      );
}

/// A form field with its name above it, on a soft fill.
class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.focusNode,
    this.validator,
    this.validate = AutovalidateMode.disabled,
    this.errorText,
    this.helper,
    this.enough = 0,
    this.obscure = false,
    this.autofocus = false,
    this.suffix,
    this.keyboardType,
    this.action = TextInputAction.next,
    this.autofillHints = const [],
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final FocusNode? focusNode;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode validate;

  /// What the server said about this field; the validator comes first.
  final String? errorText;
  final String? helper;

  /// iPhone: [helper] is ticked off from this many characters on.
  final int enough;
  final bool obscure;
  final bool autofocus;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction action;
  final Iterable<String> autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: isGlassLook(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // What to type is in the field; its name is only read out.
                  Semantics(label: label, child: _field(context, ios: true)),
                  if (helper case final helper? when errorText == null)
                    _Rule(helper, controller: controller, enough: enough),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(label,
                      style: HomeLook.text(15,
                          weight: FontWeight.w500, color: HomeLook.ink)),
                  const SizedBox(height: 8),
                  _field(context, ios: false),
                ],
              ),
      );

  Widget _field(BuildContext context, {required bool ios}) {
    final decoration = authFieldDecoration(
      context,
      hint: hint,
      icon: icon,
      suffix: suffix,
      helper: ios ? null : helper,
      errorText: errorText,
    );
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      validator: validator,
      autovalidateMode: validate,
      obscureText: obscure,
      autofocus: autofocus,
      keyboardType: keyboardType,
      textInputAction: action,
      autofillHints: autofillHints,
      autocorrect: false,
      enableSuggestions: false,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      cursorColor: HomeLook.accent,
      style: HomeLook.text(17, color: HomeLook.ink),
      decoration: ios ? _rounder(decoration) : decoration,
    );
  }

  static InputDecoration _rounder(InputDecoration decoration) {
    InputBorder? round(InputBorder? border) => border is OutlineInputBorder
        ? border.copyWith(borderRadius: BorderRadius.circular(16))
        : border;
    return decoration.copyWith(
      border: round(decoration.border),
      enabledBorder: round(decoration.enabledBorder),
      focusedBorder: round(decoration.focusedBorder),
      errorBorder: round(decoration.errorBorder),
      focusedErrorBorder: round(decoration.focusedErrorBorder),
    );
  }
}

/// What a password needs, ticked off while it is typed.
class _Rule extends StatelessWidget {
  const _Rule(this.text, {required this.controller, required this.enough});

  final String text;
  final TextEditingController controller;
  final int enough;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, typed, _) {
          final met = enough > 0 && typed.text.trim().length >= enough;
          return Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
            child: Row(
              children: [
                IosPop(
                  on: met,
                  from: .5,
                  child: Icon(
                    met
                        ? CupertinoIcons.checkmark_circle_fill
                        : CupertinoIcons.circle,
                    size: 15,
                    color: met ? HomeLook.accent : HomeLook.muted,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(text,
                      style: HomeLook.text(13,
                          color: met ? HomeLook.ink : HomeLook.muted)),
                ),
              ],
            ),
          );
        },
      );
}

/// Shows and hides what is typed in a password field.
class PasswordEye extends StatelessWidget {
  const PasswordEye({super.key, required this.visible, required this.onTap});

  final bool visible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: visible
            ? context.l10n.authHidePassword
            : context.l10n.authShowPassword,
        onPressed: onTap,
        icon: Icon(
          platformIcon(
              context, visible ? BootstrapIcons.eye_slash : BootstrapIcons.eye),
          size: 19,
          color: HomeLook.muted,
        ),
      );
}

InputDecoration authFieldDecoration(
  BuildContext context, {
  required String hint,
  required IconData icon,
  Widget? suffix,
  String? helper,
  String? errorText,
}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: 1.5),
      );
  final none = border(HomeLook.soft.withValues(alpha: 0));
  return InputDecoration(
    hintText: hint,
    hintStyle: HomeLook.text(17, color: HomeLook.muted),
    helperText: helper,
    helperStyle: HomeLook.text(13, color: HomeLook.muted),
    errorText: errorText,
    errorMaxLines: 3,
    errorStyle: HomeLook.text(13, color: AppColors.error),
    filled: true,
    fillColor: HomeLook.soft,
    prefixIcon:
        Icon(platformIcon(context, icon), size: 19, color: HomeLook.muted),
    suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: none,
    enabledBorder: none,
    focusedBorder: border(HomeLook.accent),
    errorBorder: border(AppColors.error),
    focusedErrorBorder: border(AppColors.error),
  );
}

/// The app's languages by their own names.
const languageNames = {
  'en': 'English',
  'fr': 'Français',
  'ar': 'العربية',
  'ru': 'Русский',
  'de': 'Deutsch',
  'es': 'Español',
  'pt': 'Português',
  'ja': '日本語',
  'ko': '한국어',
};

/// The current language, and a menu to change it.
class LanguageMenu extends StatelessWidget {
  const LanguageMenu({super.key, this.onDark = false});

  /// Over a dark picture, whatever the theme.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    final ink = onDark ? const Color(0xFFF5F4F1) : HomeLook.ink;
    final muted = onDark ? const Color(0xFFB9B6AE) : HomeLook.muted;
    return PopupMenuButton<Locale>(
      tooltip: context.l10n.profileLanguageDialogTitle,
      onSelected: AppLocale.select,
      color: HomeLook.card,
      itemBuilder: (context) => [
        for (final locale in AppLocalizations.supportedLocales)
          PopupMenuItem(
            value: locale,
            child: Text(
              languageNames[locale.languageCode] ?? locale.languageCode,
              style: HomeLook.text(15,
                  color: HomeLook.ink,
                  weight: locale.languageCode == code
                      ? FontWeight.w500
                      : FontWeight.w400),
            ),
          ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(BootstrapIcons.globe2, size: 17, color: muted),
            const SizedBox(width: 8),
            Text(languageNames[code] ?? code,
                style: HomeLook.text(15, weight: FontWeight.w500, color: ink)),
            const SizedBox(width: 6),
            Icon(BootstrapIcons.chevron_down, size: 12, color: muted),
          ],
        ),
      ),
    );
  }
}
