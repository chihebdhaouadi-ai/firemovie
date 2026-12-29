import 'package:flutter/material.dart';

import '../../core/l10n_context.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/home_look.dart';
import 'captcha.dart';

/// Runs the [captcha] for [action]. A line nobody sees until Cloudflare wants
/// a box ticked; then the box, with a word about why.
class CaptchaView extends StatefulWidget {
  const CaptchaView({super.key, required this.captcha, required this.action});

  final Captcha captcha;
  final CaptchaAction action;

  @override
  State<CaptchaView> createState() => _CaptchaViewState();
}

class _CaptchaViewState extends State<CaptchaView> {
  @override
  void initState() {
    super.initState();
    widget.captcha.start(widget.action);
  }

  @override
  void didUpdateWidget(CaptchaView old) {
    super.didUpdateWidget(old);
    if (old.action != widget.action || old.captcha != widget.captcha) {
      widget.captcha.start(widget.action);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.captcha,
        builder: (context, _) {
          final captcha = widget.captcha;
          final round = captcha.round;
          final asks = captcha.height > 0;
          final colour = HomeLook.background.toARGB32() & 0xFFFFFF;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (asks)
                Padding(
                  key: const ValueKey('captcha-prompt'),
                  padding: const EdgeInsets.only(top: 20, bottom: 10),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      context.l10n.authCaptchaPrompt,
                      style: HomeLook.text(15, color: HomeLook.ink),
                    ),
                  ),
                ),
              SizedBox(
                key: const ValueKey('captcha-frame'),
                // The page needs to be on screen to run.
                height: asks ? captcha.height : 1,
                child: ExcludeSemantics(
                  excluding: !asks,
                  child: captcha.frame(
                    key: ValueKey(round),
                    query: {
                      'key': captcha.siteKey,
                      'action': captcha.action.name,
                      'theme': AppPalette.current.isDark ? 'dark' : 'light',
                      'lang': Localizations.localeOf(context).languageCode,
                      'bg': colour.toRadixString(16).padLeft(6, '0'),
                    },
                    onMessage: (message) => captcha.hear(round, message),
                  ),
                ),
              ),
            ],
          );
        },
      );
}
