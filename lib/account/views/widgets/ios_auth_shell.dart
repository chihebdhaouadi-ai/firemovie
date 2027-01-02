import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/ios_motion.dart';
import '../../../core/l10n_context.dart';
import '../../../core/motion.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/bee_face.dart';
import '../../../features/home/views/widgets/calm/ios_parts.dart';
import '../../../features/about/views/widgets/about_layout.dart';
import 'auth_shell.dart';
import 'login_promo.dart';

/// Sign-in, sign-up and a forgotten password in the glass look: one question
/// on the page, under the bee, with the way back above it. It all fits without
/// scrolling while the keyboard is away. Beside a side bar's width of room it
/// is a panel next to the promo.
class IosAuthShell extends StatelessWidget {
  const IosAuthShell({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
    required this.art,
    required this.form,
    this.footer,
    this.onBack,
    this.onClose,
    this.progress,
    this.languages = false,
    this.foldsSubtitle = true,
  });

  /// Which question it is; higher ones come from the end side.
  final int step;
  final String title;
  final String subtitle;

  /// Over the title. Gets smaller while someone types.
  final Widget Function(double height) art;
  final Widget form;

  /// At the foot of the page.
  final Widget? footer;
  final VoidCallback? onBack;
  final VoidCallback? onClose;

  /// (this one, all), for questions that are asked in a row.
  final (int, int)? progress;
  final bool languages;

  /// Whether the words under the title give way to the keyboard, for forms
  /// that need the room.
  final bool foldsSubtitle;

  @override
  Widget build(BuildContext context) {
    final page = Stack(
      children: [
        const Positioned.fill(child: AuthLight()),
        SafeArea(child: _content(context)),
      ],
    );
    final width = MediaQuery.sizeOf(context).width;
    if (width < 640) {
      return Scaffold(backgroundColor: HomeLook.background, body: page);
    }
    final panel = Container(
      margin: const EdgeInsets.all(20),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: HomeLook.card,
        borderRadius: BorderRadius.circular(36),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: HomeLook.line),
      ),
      child: page,
    );
    // Tab reaches the form before the promo's buttons.
    Widget inOrder(double order, Widget child) => FocusTraversalOrder(
          order: NumericFocusOrder(order),
          child: FocusTraversalGroup(child: child),
        );
    return Scaffold(
      backgroundColor: HomeLook.background,
      body: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: width < 840
            ? Center(child: SizedBox(width: 560, child: panel))
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: inOrder(2, const LoginPromo(wide: true))),
                  SizedBox(
                    width: (width * .4).clamp(420, 660),
                    child: inOrder(1, panel),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final l10n = context.l10n;
    final roomy = MediaQuery.sizeOf(context).width >= 640;
    return Column(
      children: [
        Padding(
          padding: roomy
              ? const EdgeInsets.fromLTRB(20, 20, 20, 0)
              : const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                if (onBack ?? onClose case final leave?)
                  GlassButton(
                    key: const ValueKey('auth-leave'),
                    icon: onBack == null
                        ? CupertinoIcons.xmark
                        : AppIcons.backFor(context),
                    label: onBack == null ? l10n.authClose : l10n.createBack,
                    onTap: leave,
                  )
                else
                  const SizedBox(width: 44),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: progress == null
                        ? null
                        : IosSteps(at: progress!.$1, of: progress!.$2),
                  ),
                ),
                if (languages)
                  const LanguageMenu()
                else
                  const SizedBox(width: 44),
              ],
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(20, 12, 20, roomy ? 24 : 12),
              child: Center(
                  child: ConstrainedBox(
                constraints: BoxConstraints(
                    // Google's button grows no wider, and all of it lines up.
                    maxWidth: 400,
                    minHeight: (box.maxHeight - (roomy ? 36 : 24))
                        .clamp(0, double.infinity)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // The question stands in the middle of a panel.
                    if (roomy) const SizedBox.shrink(),
                    Column(
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(
                              end: !typing
                                  ? (roomy ? 104 : 84)
                                  : foldsSubtitle
                                      ? 48
                                      : 72),
                          duration: motionDuration(context, IosMotion.move),
                          curve: IosMotion.smooth,
                          builder: (context, height, _) =>
                              SizedBox(height: height, child: art(height)),
                        ),
                        const SizedBox(height: 14),
                        IosStepTurn(
                          step: step,
                          child: _question(context, typing: typing),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: IosAppear(
                        index: 5,
                        child: Column(
                          children: [
                            if (footer case final footer?) footer,
                            // Phones have it on their first page.
                            if (roomy)
                              AboutLink(
                                key: const ValueKey('auth-privacy'),
                                text: l10n.aboutPrivacy,
                                onTap: () => AboutPage.privacy.open(context),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )),
            ),
          ),
        ),
      ],
    );
  }

  Widget _question(BuildContext context, {required bool typing}) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IosAppear(
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: HomeLook.text(
                    MediaQuery.sizeOf(context).width >= 640 ? 36 : 28,
                    weight: FontWeight.w600,
                    color: HomeLook.ink,
                    height: 1.15,
                    tracking: -.03),
              ),
            ),
          ),
          // Folds away while someone types, so the button stays over the
          // keyboard.
          AnimatedSize(
            duration: motionDuration(context, HomeLook.open),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: typing && foldsSubtitle
                ? const SizedBox(width: double.infinity)
                : IosAppear(
                    index: 1,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                      child: Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: HomeLook.text(16,
                            color: HomeLook.muted, height: 1.4),
                      ),
                    ),
                  ),
          ),
          SizedBox(height: typing ? 16 : 24),
          IosAppear(index: 2, child: form),
        ],
      );
}

/// The bee of the account pages. It breathes in when the page opens.
class IosAuthBee extends StatelessWidget {
  const IosAuthBee({
    super.key,
    required this.size,
    required this.look,
    required this.eyes,
  });

  final double size;
  final Offset look;
  final BeeEyes eyes;

  @override
  Widget build(BuildContext context) {
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return IosAppear(
      rise: 30,
      child: BeeFace(
        size: size,
        color: HomeLook.ink,
        eyeColor: HomeLook.background,
        look: ltr ? look : Offset(-look.dx, look.dy),
        eyes: eyes,
      ),
    );
  }
}

/// How far along someone is: one bar a question, filling up.
class IosSteps extends StatelessWidget {
  const IosSteps({super.key, required this.at, required this.of});

  /// From 1.
  final int at;
  final int of;

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.l10n.onboardingStepCounter(at.clamp(1, of), of),
        child: Row(
          children: [
            for (var i = 1; i <= of; i++) ...[
              if (i > 1) const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: ColoredBox(
                    color: HomeLook.ink.withValues(alpha: .16),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: i <= at ? 1 : 0),
                      duration: motionDuration(context, IosMotion.move),
                      curve: IosMotion.smooth,
                      builder: (context, full, _) => Align(
                        alignment: AlignmentDirectional.centerStart,
                        heightFactor: 1,
                        child: FractionallySizedBox(
                          widthFactor: full,
                          child: SizedBox(
                            height: 4,
                            child: ColoredBox(color: HomeLook.accent),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
}

/// A little of the accent from above, so the page is not a flat black.
class AuthLight extends StatelessWidget {
  const AuthLight({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -1.05),
            radius: .95,
            colors: [
              HomeLook.accent.withValues(alpha: .2),
              HomeLook.accent.withValues(alpha: 0),
            ],
          ),
        ),
      );
}
