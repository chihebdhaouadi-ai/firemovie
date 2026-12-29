import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/game_parts.dart';
import '../../../articles/data/article.dart';
import '../../../articles/data/article_repository.dart';
import 'section_header.dart';
import 'section_status.dart';

/// Latest published articles. Each card opens the article on the web.
class LatestArticlesSection extends StatefulWidget {
  const LatestArticlesSection({
    super.key,
    required this.title,
    this.repository,
    this.stacked = false,
  });

  final String title;
  final ArticleRepository? repository;

  /// Rows (thumbnail and title) one under another, for a narrow side
  /// column, instead of the sideways row of cards. Shows the first four.
  final bool stacked;

  @override
  State<LatestArticlesSection> createState() => _LatestArticlesSectionState();
}

class _LatestArticlesSectionState extends State<LatestArticlesSection> {
  late Future<List<LatestArticle>> _articles = _load();

  Future<List<LatestArticle>> _load() =>
      (widget.repository ?? ApiArticleRepository()).fetchLatest();

  void _retry() {
    final future = _load();
    setState(() {
      _articles = future;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;

    return FutureBuilder<List<LatestArticle>>(
      future: _articles,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(title: widget.title),
              SectionStatusCard(
                message: l10n.homeSectionErrorTitle,
                actionIcon: BootstrapIcons.arrow_clockwise,
                actionLabel: l10n.homeSectionErrorRetry,
                onAction: _retry,
              ),
            ],
          );
        }
        final articles = snapshot.data;
        if (articles == null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(title: widget.title),
              LinearProgressIndicator(
                color: AppColors.accentGlow,
                backgroundColor: AppColors.surfaceRaised,
              ),
            ],
          );
        }
        if (articles.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: widget.title),
            const SizedBox(height: SectionHeader.contentGap),
            if (widget.stacked)
              for (final article in articles.take(4))
                Padding(
                  padding: EdgeInsets.only(bottom: tokens.spaceSm),
                  child: _ArticleRow(article: article),
                )
            else
              SizedBox(
                height: 232,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  // Room for the cards' 3D lip and shadow so they aren't clipped.
                  padding: const EdgeInsets.only(top: 2, bottom: 12),
                  itemCount: articles.length,
                  separatorBuilder: (_, __) => SizedBox(width: tokens.spaceSm),
                  itemBuilder: (context, index) =>
                      _ArticleCard(article: articles[index]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article});

  final LatestArticle article;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: GameCard(
        padding: EdgeInsets.zero,
        onTap: () => launchUrl(
          Uri.parse(article.url),
          mode: LaunchMode.externalApplication,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 130,
              child: CachedNetworkImage(
                imageUrl: article.coverUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) =>
                    ColoredBox(color: AppColors.surfaceRaised),
                errorWidget: (_, __, ___) =>
                    ColoredBox(color: AppColors.surfaceRaised),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Text(
                article.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.35,
                  fontWeight: FontWeight.w500,
                  color: themed(Colors.white, const Color(0xFF1A1814)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An article as a row: a small cover and its title, opening the article.
class _ArticleRow extends StatelessWidget {
  const _ArticleRow({required this.article});

  final LatestArticle article;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      label: article.title,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => launchUrl(
          Uri.parse(article.url),
          mode: LaunchMode.externalApplication,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 96,
                  height: 64,
                  child: CachedNetworkImage(
                    imageUrl: article.coverUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) =>
                        ColoredBox(color: AppColors.surfaceRaised),
                    errorWidget: (_, __, ___) =>
                        ColoredBox(color: AppColors.surfaceRaised),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  article.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: themed(Colors.white, const Color(0xFF1A1814)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
