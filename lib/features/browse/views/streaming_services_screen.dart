import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/theme/home_look.dart';
import '../../find/views/widgets/empty_error_views.dart';
import '../data/browse_repository.dart';
import '../domain/streaming_service.dart';
import 'browse_films_screen.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/titled_page.dart';

/// Step 1 of Browse by streaming service: pick a service. Step 2 is
/// [BrowseFilmsScreen] with the films on that service.
class StreamingServicesScreen extends StatefulWidget {
  const StreamingServicesScreen({super.key, this.repository});

  final BrowseRepository? repository;

  @override
  State<StreamingServicesScreen> createState() =>
      _StreamingServicesScreenState();
}

class _StreamingServicesScreenState extends State<StreamingServicesScreen> {
  late final BrowseRepository _repository =
      widget.repository ?? ApiBrowseRepository();
  late Future<List<StreamingService>> _services =
      _repository.fetchStreamingServices();

  void _retry() =>
      setState(() => _services = _repository.fetchStreamingServices());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = WindowSizeClass.of(context).hasSideNav;
    return FutureBuilder<List<StreamingService>>(
      future: _services,
      builder: (context, snapshot) {
        final services = snapshot.data;
        return TitledPage(
          title: l10n.browseServicesTitle,
          slivers: [
            if (snapshot.hasError)
              TitledPageNote(child: SearchError(onRetry: _retry))
            else if (services == null)
              const SliverToBoxAdapter(
                  child: ShimmerLoading(LoadingShape.rows, count: 8))
            else if (services.isEmpty)
              TitledPageNote(
                child: FindMessageView(
                  icon: BootstrapIcons.tv,
                  title: l10n.browseServicesEmpty,
                ),
              )
            else
              SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: wide ? 190 : 130,
                  mainAxisSpacing: wide ? 18 : 12,
                  crossAxisSpacing: wide ? 18 : 12,
                  mainAxisExtent: (wide ? 124 : 100) +
                      MediaQuery.textScalerOf(context).scale(38),
                ),
                itemCount: services.length,
                itemBuilder: (context, index) => _ServiceTile(
                  service: services[index],
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => BrowseFilmsScreen(
                        title: services[index].name,
                        serviceId: services[index].id,
                        repository: widget.repository,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.service, required this.onTap});

  final StreamingService service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final logo = service.logoUrl;
    final wide = WindowSizeClass.of(context).hasSideNav;
    final blank = ColoredBox(
      color: HomeLook.fill,
      child: Icon(BootstrapIcons.tv_fill, color: HomeLook.muted),
    );
    return CalmTap(
      onTap: onTap,
      radius: 24,
      label: service.name,
      builder: (context, hovered) => CalmLift(
        lifted: hovered,
        radius: 24,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: hovered ? HomeLook.cardHover : HomeLook.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: HomeLook.line),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox.square(
                  dimension: wide ? 80 : 60,
                  child: logo == null
                      ? blank
                      : CachedNetworkImage(
                          imageUrl: logo,
                          fit: BoxFit.cover,
                          memCacheWidth: 200,
                          errorWidget: (_, __, ___) => blank,
                        ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                service.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: HomeLook.text(wide ? 15 : 13,
                    weight: FontWeight.w500, color: HomeLook.ink, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
