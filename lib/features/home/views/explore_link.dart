import 'package:flutter/material.dart';

import '../../../core/routing/app_address.dart';
import '../../../core/routing/app_router.dart';
import 'explore_page.dart';

/// Goes to Explore from a page that has nothing to show yet. In the running
/// app that is the shell's own Explore; a screen shown alone opens one.
void openExplore(BuildContext context) {
  final router = AppRouterScope.maybeOf(context);
  if (router != null && router.openRoot(AppAddress.explore)) return;
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: SafeArea(child: ExplorePage())),
    ),
  );
}
