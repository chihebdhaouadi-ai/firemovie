import 'package:flutter/foundation.dart';

/// Who is signed in, as pages show them beside a "write something" line.
/// Written by the Home shell when it loads the profile.
abstract final class Viewer {
  static final ValueNotifier<({String name, String? avatarUrl})?> current =
      ValueNotifier(null);
}
