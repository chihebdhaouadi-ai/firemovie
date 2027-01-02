import 'dart:math' as math;

import 'package:film_wise_mobile/account/data/google_auth.dart';
import 'package:film_wise_mobile/account/views/widgets/google_web_button_stub.dart'
    if (dart.library.js_interop) 'package:film_wise_mobile/account/views/widgets/google_web_button_web.dart';
import 'package:film_wise_mobile/account/views/widgets/social_auth_button.dart';
import 'package:film_wise_mobile/core/l10n_context.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/theme/home_look.dart';
import 'package:film_wise_mobile/core/widgets/ios_glass.dart';
import 'package:flutter/material.dart';

const _height = 48.0;
const _googleMaxWidth = 400.0;

/// "Continue with Google": the app's button on phones, Google's own on the web.
class GoogleAuthButton extends StatefulWidget {
  const GoogleAuthButton({
    super.key,
    required this.google,
    required this.onPressed,
  });

  final GoogleAuth google;

  /// Null while a sign-in is running.
  final VoidCallback? onPressed;

  @override
  State<GoogleAuthButton> createState() => _GoogleAuthButtonState();
}

class _GoogleAuthButtonState extends State<GoogleAuthButton> {
  Future<void>? _ready;

  @override
  void initState() {
    super.initState();
    if (widget.google.usesGoogleButton) _ready = widget.google.prepare();
  }

  @override
  Widget build(BuildContext context) =>
      widget.google.usesGoogleButton ? _googleButton() : _appButton(context);

  Widget _googleButton() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).languageCode;
    return SizedBox(
      height: _height,
      child: FutureBuilder<void>(
        future: _ready,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done ||
              snapshot.hasError) {
            return const SizedBox.shrink();
          }
          return LayoutBuilder(
            builder: (context, constraints) => Center(
              child: googleWebButton(
                width: math.min(constraints.maxWidth, _googleMaxWidth),
                dark: dark,
                locale: locale,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _appButton(BuildContext context) => OutlinedButton(
        onPressed: widget.onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size.fromHeight(isGlassPhone(context) ? 50 : _height),
          backgroundColor:
              isGlassPhone(context) ? HomeLook.soft : AppColors.surface,
          foregroundColor: AppColors.textPrimary,
          side: isGlassPhone(context)
              ? BorderSide.none
              : BorderSide(
                  color: AppColors.outline,
                  width: context.tokens.borderWidth,
                ),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const GoogleGlyph(),
            SizedBox(width: context.tokens.spaceMd),
            Flexible(
              child: Text(
                context.l10n.authContinueWithGoogle,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );
}
