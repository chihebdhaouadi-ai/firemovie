import 'dart:async';

import 'package:film_wise_mobile/core/widgets/brand.dart';

/// Runs before every test file. The bee never stops moving, so
/// `pumpAndSettle` would never finish.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  BrandMotion.enabled = false;
  await testMain();
}
