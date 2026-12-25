import 'dart:async';

import 'package:film_wise_mobile/core/widgets/brand.dart';
import 'package:film_wise_mobile/features/home/views/widgets/calm/snowfall.dart';

/// Runs before every test file. The bee and the snow never stop
/// moving, so `pumpAndSettle` would never finish.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  BrandMotion.enabled = false;
  Snowfall.enabled = false;
  await testMain();
}
