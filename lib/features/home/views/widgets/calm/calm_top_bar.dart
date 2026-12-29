import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../../../core/widgets/brand.dart';
import '../../../../../core/l10n_context.dart';
import '../../../../../core/theme/home_look.dart';
import 'calm_controls.dart';

/// The wide shell's top bar: the wordmark and search, and for guests the ways
/// in. Everything else is in the side bar. Pages scroll under it.
class CalmTopBar extends StatelessWidget {
  const CalmTopBar({
    super.key,
    required this.onHome,
    required this.search,
    this.showSearch = true,
    this.onSignIn,
    this.onJoin,
  });

  /// Set for guests: Sign in and Create account.
  final VoidCallback? onSignIn;
  final VoidCallback? onJoin;

  /// Off on the search page, which has its own larger field.
  final bool showSearch;

  final VoidCallback onHome;

  /// The search field with its panel.
  final Widget search;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bar = Container(
      key: const ValueKey('calm-top-bar'),
      height: HomeLook.barHeight,
      padding: const EdgeInsetsDirectional.only(start: 26, end: 28),
      decoration: BoxDecoration(
        color: HomeLook.glass,
        border: Border(bottom: BorderSide(color: HomeLook.line)),
      ),
      child: Row(
        children: [
          CalmTap(
            onTap: onHome,
            label: l10n.navHome,
            builder: (context, _) => SizedBox(
              height: 44,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: const BrandLogo(height: 38),
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: showSearch
                    ? KeyedSubtree(
                        key: const ValueKey('tour-search'), child: search)
                    : const SizedBox.shrink(),
              ),
            ),
          ),
          const SizedBox(width: 24),
          if (onSignIn != null) ...[
            CalmPill(
              key: const ValueKey('calm-sign-in'),
              text: l10n.authSignIn,
              onTap: onSignIn,
            ),
            const SizedBox(width: 6),
            CalmPill(
              key: const ValueKey('calm-join'),
              text: l10n.authCreateAccount,
              tone: CalmPillTone.ink,
              onTap: onJoin,
            ),
          ] else
            // As wide as the wordmark, so search is in the middle.
            const SizedBox(width: 111),
        ],
      ),
    );
    return FrostedGlass(child: bar);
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
