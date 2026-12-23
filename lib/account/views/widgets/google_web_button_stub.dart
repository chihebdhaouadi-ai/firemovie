import 'package:flutter/widgets.dart';

/// Google's own button exists only on the web.
Widget googleWebButton({
  required double width,
  required bool dark,
  required String locale,
}) =>
    const SizedBox.shrink();
