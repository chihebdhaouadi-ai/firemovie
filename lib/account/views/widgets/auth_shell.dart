import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../features/about/views/widgets/about_layout.dart';
import '../../../core/app_locale.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/bee_face.dart';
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
        Expanded(child: _inOrder(2, LoginPromo(eyes: eyes, wide: true))),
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
                      _title(40),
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
                  child: LoginPromo(eyes: eyes, wide: false),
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
                          Expanded(child: _title(28)),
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
                  weight: FontWeight.w700,
                  color: HomeLook.ink,
                  height: 1.1,
                  tracking: -.03),
            ),
          ),
          if (!stepping) ...[
            const SizedBox(height: 6),
            Text(subtitle,
                style: HomeLook.text(16, color: HomeLook.muted, height: 1.4)),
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
            style: HomeLook.text(14,
                weight: FontWeight.w500, color: HomeLook.muted),
          ),
          const SizedBox(height: 6),
          Semantics(
            header: true,
            child: Text(
              title,
              style: HomeLook.text(24,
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
  'de': 'Deutsch',
  'es': 'Español',
  'pt': 'Português',
  'ja': '日本語',
  'ko': '한국어',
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
