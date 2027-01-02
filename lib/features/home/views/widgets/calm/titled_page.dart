import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/layout/window_size.dart';
import '../../../../../core/theme/home_look.dart';
import '../../../../../core/widgets/under_top_bar.dart';
import 'calm_controls.dart';
import 'page_bar.dart';

/// A page that is a title and what it lists: films of a year, similar films,
/// the streaming services. On a wide window the way back and the large title
/// scroll away with the page, which runs on under the shell's bar; on phones
/// they are a bar that stays.
class TitledPage extends StatelessWidget {
  const TitledPage({
    super.key,
    required this.title,
    required this.slivers,
    this.subtitle,
    this.backKey,
    this.actions = const [],
    this.maxWidth = PageWidth.page,
    this.controller,
    this.art,
  });

  final String title;

  /// A line under the title, about what is chosen here.
  final String? subtitle;
  final Key? backKey;
  final List<Widget> actions;

  /// How wide what it lists grows; the title starts on the same edge.
  final double maxWidth;
  final ScrollController? controller;

  /// A picture whose colours lie behind the top of a wide page.
  final String? art;

  /// What it lists. They get the page's sides from here.
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    final wide = WindowSizeClass.of(context).hasSideNav;
    final about = subtitle == null
        ? null
        : Text(subtitle!,
            style: HomeLook.text(wide ? 17 : 15,
                // Over a picture it needs a brighter ink.
                color: wide && art != null ? HomeLook.body : HomeLook.muted,
                height: 1.45));
    if (!wide) {
      return Scaffold(
        backgroundColor: HomeLook.background,
        appBar: SubpageAppBar(title: title, actions: actions, backKey: backKey),
        body: SafeArea(
          top: false,
          bottom: false,
          child: _scroll(
            gutter: 16,
            header: Padding(
              padding: EdgeInsets.only(top: 8, bottom: about == null ? 0 : 16),
              child: about,
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: HomeLook.background,
      body: UnderTopBar(
        art: art,
        artHeight: 520,
        builder: (context, inset) => _scroll(
          gutter: 24,
          header: Padding(
            padding: EdgeInsets.only(top: inset + PageBar.top, bottom: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageBar(back: PageBack(key: backKey), actions: actions),
                const SizedBox(height: PageBar.gap),
                CalmPageTitle(title),
                if (about != null) ...[const SizedBox(height: 10), about],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _scroll({required double gutter, required Widget header}) =>
      LayoutBuilder(builder: (context, box) {
        final side = EdgeInsets.symmetric(
            horizontal: math.max(gutter, (box.maxWidth - maxWidth) / 2));
        return CustomScrollView(
          controller: controller,
          slivers: [
            SliverPadding(
              padding: side,
              sliver: SliverToBoxAdapter(child: header),
            ),
            for (final sliver in slivers)
              SliverPadding(padding: side, sliver: sliver),
            SliverToBoxAdapter(
              child:
                  SizedBox(height: 56 + MediaQuery.paddingOf(context).bottom),
            ),
          ],
        );
      });
}

/// Something in place of what a [TitledPage] lists: it is on its way, there
/// is nothing, or it could not be read.
class TitledPageNote extends StatelessWidget {
  const TitledPageNote({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 80),
          child: child,
        ),
      );
}
