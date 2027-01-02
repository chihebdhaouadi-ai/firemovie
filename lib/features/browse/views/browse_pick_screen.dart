import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/home_look.dart';
import '../../find/views/widgets/empty_error_views.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../home/views/widgets/calm/titled_page.dart';

/// One choice on a [BrowsePickScreen].
class BrowsePickOption {
  const BrowsePickOption({
    required this.label,
    required this.screen,
    this.imageUrl,
  });

  final String label;

  /// Optional small image shown before the label (a country flag).
  final String? imageUrl;

  /// Step 2: the film list opened when this option is picked.
  final Widget Function() screen;
}

/// Step 1 of a two-step browse (genre, country, language): pick one option,
/// then its film list opens.
class BrowsePickScreen extends StatefulWidget {
  const BrowsePickScreen({
    super.key,
    required this.title,
    required this.load,
    this.subtitle,
  });

  final String title;

  /// Optional line under the app bar explaining what the options mean.
  final String? subtitle;
  final Future<List<BrowsePickOption>> Function() load;

  @override
  State<BrowsePickScreen> createState() => _BrowsePickScreenState();
}

class _BrowsePickScreenState extends State<BrowsePickScreen> {
  late Future<List<BrowsePickOption>> _options = widget.load();

  void _retry() => setState(() => _options = widget.load());

  @override
  Widget build(BuildContext context) => FutureBuilder<List<BrowsePickOption>>(
        future: _options,
        builder: (context, snapshot) {
          final options = snapshot.data;
          return TitledPage(
            title: widget.title,
            subtitle: widget.subtitle,
            slivers: [
              if (snapshot.hasError)
                TitledPageNote(child: SearchError(onRetry: _retry))
              else if (options == null)
                const SliverToBoxAdapter(
                    child: ShimmerLoading(LoadingShape.rows, count: 8))
              else if (options.isEmpty)
                TitledPageNote(
                  child: FindMessageView(
                    icon: BootstrapIcons.inbox,
                    title: context.l10n.browsePickEmpty,
                  ),
                )
              else if (WindowSizeClass.of(context).hasSideNav)
                SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 330,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    mainAxisExtent:
                        MediaQuery.textScalerOf(context).scale(24) + 40,
                  ),
                  itemCount: options.length,
                  itemBuilder: (context, index) =>
                      _OptionTile(option: options[index]),
                )
              else
                SliverToBoxAdapter(
                  child: IosGroup(
                    children: [
                      for (final option in options) _OptionRow(option: option),
                    ],
                  ),
                ),
            ],
          );
        },
      );
}

void _open(BuildContext context, BrowsePickOption option) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => option.screen()),
    );

/// A country's flag before its name.
class _Flag extends StatelessWidget {
  const _Flag(this.url, {this.width = 32});

  final String url;
  final double width;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: CachedNetworkImage(
          imageUrl: url,
          width: width,
          height: width * .69,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) =>
              SizedBox(width: width, height: width * .69),
        ),
      );
}

/// Phones: a row of the group.
class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.option});

  final BrowsePickOption option;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: () => _open(context, option),
        radius: 0,
        sinks: false,
        label: option.label,
        builder: (context, _) => Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            children: [
              if (option.imageUrl case final image?) ...[
                _Flag(image),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Text(option.label,
                    style: HomeLook.text(16, color: HomeLook.ink)),
              ),
              Icon(AppIcons.forwardFor(context),
                  size: 14, color: HomeLook.muted),
            ],
          ),
        ),
      );
}

/// Wide windows: a card of its own among the others.
class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.option});

  final BrowsePickOption option;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: () => _open(context, option),
        radius: 22,
        label: option.label,
        builder: (context, hovered) => CalmLift(
          lifted: hovered,
          radius: 22,
          by: 1.03,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: hovered ? HomeLook.cardHover : HomeLook.card,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: HomeLook.line),
            ),
            child: Row(
              children: [
                if (option.imageUrl case final image?) ...[
                  _Flag(image, width: 38),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeLook.text(17,
                        weight: FontWeight.w500, color: HomeLook.ink),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(AppIcons.forwardFor(context),
                    size: 15, color: hovered ? HomeLook.ink : HomeLook.muted),
              ],
            ),
          ),
        ),
      );
}
