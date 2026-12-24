import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../find/data/movie.dart';
import 'films_step.dart';

/// The end of setting up: the two kinds of post, each drawn as it looks in
/// the feed. The take is about the person's own favourite when they chose one.
class DoneStep extends StatelessWidget {
  const DoneStep({super.key, this.film});

  final Movie? film;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final film = this.film;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.onboardingDoneTitle,
            style: HomeLook.text(30,
                weight: FontWeight.w700,
                color: HomeLook.ink,
                height: 1.1,
                tracking: -.035),
          ),
        ),
        const SizedBox(height: 8),
        Text(l10n.onboardingDoneBody, style: HomeLook.text(17, height: 1.45)),
        const SizedBox(height: 32),
        _Kind(name: l10n.onboardingTakeName, body: l10n.onboardingTakeBody),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: HomeLook.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: HomeLook.line),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 68,
                  height: 102,
                  child: film == null
                      ? ColoredBox(
                          color: HomeLook.soft,
                          child:
                              Icon(BootstrapIcons.film, color: HomeLook.muted),
                        )
                      : FilmPoster(film: film),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (film != null) ...[
                      Text(
                        film.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.heading,
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(l10n.onboardingTakeSample,
                        style: HomeLook.text(15, height: 1.45)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _Kind(name: l10n.onboardingTopicName, body: l10n.onboardingTopicBody),
        Divider(height: 1, color: HomeLook.line),
        const SizedBox(height: 14),
        Text(
          l10n.onboardingTopicSample,
          style: HomeLook.text(19,
              weight: FontWeight.w600,
              color: HomeLook.ink,
              height: 1.25,
              tracking: -.02),
        ),
      ],
    );
  }
}

class _Kind extends StatelessWidget {
  const _Kind({required this.name, required this.body});

  final String name;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text.rich(
          TextSpan(
            text: '$name  ',
            style:
                HomeLook.text(16, weight: FontWeight.w700, color: HomeLook.ink),
            children: [
              TextSpan(
                text: body,
                style: HomeLook.text(16, color: HomeLook.muted),
              ),
            ],
          ),
        ),
      );
}
