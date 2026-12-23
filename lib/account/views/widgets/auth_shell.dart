import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../core/app_locale.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/bee_face.dart';
import '../../../core/widgets/brand.dart';
import '../../../l10n/app_localizations.dart';

/// The page behind sign-in and sign-up. Wide windows: the bee and a large
/// title on the start side, the form on the end side. Phones: one column.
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

  /// Under the title; phones leave it out while the form asks step by step.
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
    return Scaffold(
      backgroundColor: HomeLook.background,
      body: Stack(
        children: [
          Positioned.fill(child: wide ? _wide(context) : _narrow(context)),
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
                        icon: Icon(BootstrapIcons.x_lg, color: HomeLook.muted),
                        onPressed: onClose,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bee(BuildContext context, double size) {
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return BeeFace(
      size: size,
      color: HomeLook.ink,
      eyeColor: HomeLook.background,
      look: ltr ? look : Offset(-look.dx, look.dy),
      eyes: eyes,
    );
  }

  Widget _wide(BuildContext context) => Row(
        children: [
          Expanded(
            flex: 5,
            child: ColoredBox(
              color: HomeLook.soft,
              child: Stack(
                children: [
                  const PositionedDirectional(
                    top: 28,
                    start: 32,
                    child:
                        BrandLogo(key: ValueKey('auth-wordmark'), height: 38),
                  ),
                  Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 56, vertical: 88),
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _bee(context, 176),
                            const SizedBox(height: 28),
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                textAlign: TextAlign.end,
                                style: HomeLook.text(56,
                                    weight: FontWeight.w700,
                                    color: HomeLook.ink,
                                    height: 1.05,
                                    tracking: -.035),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              subtitle,
                              textAlign: TextAlign.end,
                              style: HomeLook.text(18, height: 1.45),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 7,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 72, vertical: 72),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _formWidth),
                  child: _column(),
                ),
              ),
            ),
          ),
        ],
      );

  Widget _narrow(BuildContext context) => SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _formWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bee(context, 84),
                  const SizedBox(height: 16),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: HomeLook.text(34,
                          weight: FontWeight.w700,
                          color: HomeLook.ink,
                          height: 1.1,
                          tracking: -.03),
                    ),
                  ),
                  if (!stepping) ...[
                    const SizedBox(height: 6),
                    Text(subtitle,
                        style: HomeLook.text(16,
                            color: HomeLook.muted, height: 1.4)),
                  ],
                  const SizedBox(height: 28),
                  _column(),
                ],
              ),
            ),
          ),
        ),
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
            children: [const LanguageMenu(), footer],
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
            style: HomeLook.text(14,
                weight: FontWeight.w500, color: HomeLook.muted),
          ),
          const SizedBox(height: 6),
          Semantics(
            header: true,
            child: Text(
              title,
              style: HomeLook.text(28,
                  weight: FontWeight.w700,
                  color: HomeLook.ink,
                  height: 1.2,
                  tracking: -.025),
            ),
          ),
          if (body case final body?) ...[
            const SizedBox(height: 8),
            Text(body, style: HomeLook.text(16, height: 1.45)),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label,
                style: HomeLook.text(14,
                    weight: FontWeight.w600, color: HomeLook.ink)),
            const SizedBox(height: 8),
            TextFormField(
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
              style: HomeLook.text(16, color: HomeLook.ink),
              decoration: authFieldDecoration(
                context,
                hint: hint,
                icon: icon,
                suffix: suffix,
                helper: helper,
                errorText: errorText,
              ),
            ),
          ],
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
    hintStyle: HomeLook.text(16, color: HomeLook.muted),
    helperText: helper,
    helperStyle: HomeLook.text(13, color: HomeLook.muted),
    errorText: errorText,
    errorMaxLines: 3,
    errorStyle: HomeLook.text(13, color: AppColors.error),
    filled: true,
    fillColor: HomeLook.soft,
    prefixIcon: Icon(icon, size: 19, color: HomeLook.muted),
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
};

/// The current language, and a menu to change it.
class LanguageMenu extends StatelessWidget {
  const LanguageMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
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
                      ? FontWeight.w600
                      : FontWeight.w400),
            ),
          ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(BootstrapIcons.globe2, size: 17, color: HomeLook.muted),
            const SizedBox(width: 8),
            Text(languageNames[code] ?? code,
                style: HomeLook.text(14,
                    weight: FontWeight.w500, color: HomeLook.ink)),
            const SizedBox(width: 6),
            Icon(BootstrapIcons.chevron_down, size: 12, color: HomeLook.muted),
          ],
        ),
      ),
    );
  }
}
