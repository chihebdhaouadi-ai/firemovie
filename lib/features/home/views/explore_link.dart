import 'package:flutter/material.dart';

import '../../../core/routing/app_address.dart';
import '../../../core/routing/app_router.dart';
import '../data/explore_feed.dart';
import 'explore_page.dart';
import 'tabs/explore_tab.dart';

/// Goes to Explore from a page that has nothing to show yet, on the posts of
/// one [kind] when given. In the running app that is the shell's own Explore;
/// a screen shown alone opens one.
void openExplore(BuildContext context, {ExploreKind? kind}) {
  if (kind != null) ExploreTab.wanted.value = kind;
  final router = AppRouterScope.maybeOf(context);
  if (router != null && router.openRoot(AppAddress.explore)) return;
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: SafeArea(child: ExplorePage())),
    ),
  );
}
