import 'package:flutter/material.dart';

import '../../features/home/views/widgets/calm/calm_controls.dart';
import '../ios_motion.dart';
import '../motion.dart';
import '../theme/home_look.dart';
import '../theme/text_size.dart';
import 'ios_glass.dart';
import 'own_words.dart';

/// Asks before something that cannot be taken back. True for [yes]; a tap
/// beside it, Escape and the way back all mean [no].
///
/// In the glass look it is the system's alert: what is asked, what goes with it
/// ([about]) and the two answers side by side. Android keeps Material's dialog.
Future<bool> askFirst(
  BuildContext context, {
  required String title,
  required String yes,
  required String no,
  String? body,
  Widget? about,
  Key? yesKey,
  Key? noKey,
}) async {
  final answer = isGlassLook(context)
      ? await showGeneralDialog<bool>(
          context: context,
          barrierDismissible: true,
          barrierLabel:
              MaterialLocalizations.of(context).modalBarrierDismissLabel,
          barrierColor: const Color(0x8C000000),
          transitionDuration: calmMotion(const Duration(milliseconds: 380)),
          pageBuilder: (_, __, ___) => _Alert(
            title: title,
            body: body,
            about: about,
            yes: yes,
            no: no,
            yesKey: yesKey,
            noKey: noKey,
          ),
          transitionBuilder: (_, animation, __, child) => FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: const Interval(0, .5, curve: Curves.easeOut),
              reverseCurve: Curves.easeIn,
            ),
            // It settles onto the page, as the system's alerts do.
            child: ScaleTransition(
              scale: Tween<double>(begin: 1.1, end: 1).animate(CurvedAnimation(
                parent: animation,
                curve: IosMotion.smooth,
                // Gone without moving.
                reverseCurve: const Threshold(0),
              )),
              child: child,
            ),
          ),
        )
      : await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: body == null ? null : Text(body),
            actions: [
              TextButton(
                key: noKey,
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(no),
              ),
              TextButton(
                key: yesKey,
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: HomeLook.danger),
                child: Text(yes),
              ),
            ],
          ),
        );
  return answer ?? false;
}

class _Alert extends StatelessWidget {
  const _Alert({
    required this.title,
    required this.yes,
    required this.no,
    this.body,
    this.about,
    this.yesKey,
    this.noKey,
  });

  final String title;
  final String? body;
  final Widget? about;
  final String yes;
  final String no;
  final Key? yesKey;
  final Key? noKey;

  static const _width = 320.0;
  static const _pad = 20.0;
  static const _between = 10.0;

  @override
  Widget build(BuildContext context) {
    final window = MediaQuery.sizeOf(context);
    return SafeArea(
      minimum: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxWidth: _width, maxHeight: window.height * .8),
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: title,
            child: GlassSurface(
              radius: 32,
              dense: true,
              child: Material(
                type: MaterialType.transparency,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(_pad, 22, _pad, _pad),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          title,
                          style: HomeLook.text(18,
                              weight: FontWeight.w600,
                              color: HomeLook.ink,
                              height: 1.25,
                              tracking: -.01),
                        ),
                      ),
                      if (body case final body?)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                          child:
                              Text(body, style: HomeLook.text(15, height: 1.4)),
                        ),
                      if (about case final about?)
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: about,
                        ),
                      const SizedBox(height: 20),
                      _answers(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Side by side; one over the other where a language needs more room.
  Widget _answers() => LayoutBuilder(builder: (context, constraints) {
        final each = (constraints.maxWidth - _between) / 2 - 2 * _Answer.side;
        final beside = [yes, no].every((text) =>
            widthOf(context, text, _Answer.style(HomeLook.ink)) <= each);
        final stay = _Answer(
            key: noKey,
            text: no,
            onTap: () => Navigator.of(context).pop(false));
        final go = _Answer(
            key: yesKey,
            text: yes,
            harm: true,
            onTap: () => Navigator.of(context).pop(true));
        return beside
            ? Row(children: [
                Expanded(child: stay),
                const SizedBox(width: _between),
                Expanded(child: go),
              ])
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [go, const SizedBox(height: 8), stay],
              );
      });
}

class _Answer extends StatelessWidget {
  const _Answer({
    super.key,
    required this.text,
    required this.onTap,
    this.harm = false,
  });

  final String text;
  final VoidCallback onTap;
  final bool harm;

  static const side = 14.0;

  static TextStyle style(Color color) =>
      HomeLook.text(16, weight: FontWeight.w500, color: color);

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 24,
        builder: (context, hovered) => AnimatedContainer(
          duration: calmMotion(HomeLook.hover),
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: side, vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: harm
                ? HomeLook.danger.withValues(alpha: hovered ? .24 : .16)
                : hovered
                    ? HomeLook.fillHover
                    : HomeLook.fill,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: style(harm ? HomeLook.danger : HomeLook.ink),
          ),
        ),
      );
}

/// Some words of what is asked about, on a ground of their own, beside the
/// picture that goes with them.
class AlertQuote extends StatelessWidget {
  const AlertQuote(this.text, {super.key, this.picture});

  final String text;
  final Widget? picture;

  @override
  Widget build(BuildContext context) => Container(
        padding: picture == null
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 11)
            : const EdgeInsetsDirectional.fromSTEB(8, 8, 14, 8),
        decoration: BoxDecoration(
          color: HomeLook.fill,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            if (picture case final picture?) ...[
              picture,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: OwnWords(
                text,
                maxLines: 3,
                style: HomeLook.text(15, color: HomeLook.ink, height: 1.35),
              ),
            ),
          ],
        ),
      );
}
