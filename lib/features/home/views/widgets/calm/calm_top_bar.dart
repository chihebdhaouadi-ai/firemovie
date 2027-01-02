import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import 'calm_controls.dart';

/// What floats over the pages of a wide window: the search in the middle and,
/// for guests, the ways in. It has no ground of its own; the page under it
/// fades away behind it (`UnderTopBar`).
class CalmTopBar extends StatelessWidget {
  const CalmTopBar({
    super.key,
    required this.search,
    this.showSearch = true,
    this.onSignIn,
    this.onJoin,
  });

  /// Given to guests only: Sign in and Create account.
  final VoidCallback? onSignIn;
  final VoidCallback? onJoin;

  /// Off on the search page, which has its own larger field.
  final bool showSearch;

  /// The search field with its panel.
  final Widget search;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final guest = onSignIn != null;
    return SizedBox(
      key: const ValueKey('calm-top-bar'),
      height: HomeLook.barHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        // The ways in take the room they need. Search is in the middle of the
        // window, or moves aside when they reach it.
        child: NavigationToolbar(
          middle: showSearch
              ? KeyedSubtree(key: const ValueKey('tour-search'), child: search)
              : null,
          trailing: guest
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: CalmPill(
                        key: const ValueKey('calm-sign-in'),
                        text: l10n.authSignIn,
                        onTap: onSignIn,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: CalmPill(
                        key: const ValueKey('calm-join'),
                        text: l10n.authCreateAccount,
                        tone: CalmPillTone.ink,
                        onTap: onJoin,
                      ),
                    ),
                  ],
                )
              : null,
        ),
      ),
    );
  }
}

/// Blurs what passes behind [child], whose colour is see-through
/// ([HomeLook.glass]).
class FrostedGlass extends StatelessWidget {
  const FrostedGlass({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: child,
        ),
      );
}
