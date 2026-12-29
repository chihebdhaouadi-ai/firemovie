import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart';

/// Google's own button, the only way to sign in with Google on the web.
Widget googleWebButton({
  required double width,
  required bool dark,
  required String locale,
}) =>
    renderButton(
      configuration: GSIButtonConfiguration(
        theme: dark ? GSIButtonTheme.filledBlack : GSIButtonTheme.outline,
        size: GSIButtonSize.large,
        text: GSIButtonText.continueWith,
        shape: GSIButtonShape.pill,
        minimumWidth: width,
        locale: locale,
      ),
    );
