import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../data/profile_models.dart';
import 'own_profile_header.dart';

class PublicProfileHeader extends StatelessWidget {
  const PublicProfileHeader(
      {super.key, required this.profile, required this.topInset, this.action});

  final UserProfile? profile;
  final double topInset;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final ink = ProfileColors.ink(context);
    final muted = ProfileColors.muted(context);
    final cover = p?.coverUrl;
    final name = p?.username ?? '';
    final joined = p?.joinedAt;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Stack(clipBehavior: Clip.none, children: [
        SizedBox(
            key: const ValueKey('profile-cover'),
            height: 212 + topInset,
            width: double.infinity,
            child: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                    height: 160 + topInset,
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                            Color(0xFF5A3A24),
                            Color(0xFF1B1B22),
                            Color(0xFF1A2A44)
                          ])),
                      child: cover != null && cover.startsWith('http')
                          ? CachedNetworkImage(
                              key: const ValueKey('profile-cover-image'),
                              imageUrl: cover,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) =>
                                  const SizedBox.shrink())
                          : const SizedBox.shrink(),
                    )))),
        PositionedDirectional(
          top: 160 + topInset - 44,
          start: 20,
          end: 20,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(
                width: 96,
                height: 96,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ProfileColors.background(context)),
                child: ProfilePhoto(url: p?.avatarUrl, name: name, size: 88)),
            const SizedBox(width: 16),
            Expanded(
                child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: ink,
                                  fontSize: 24,
                                  height: 1.15,
                                  fontWeight: FontWeight.w600)),
                          if (joined != null)
                            Text(
                                '${context.l10n.profileJoined} ${MaterialLocalizations.of(context).formatMonthYear(joined)}',
                                style: TextStyle(color: muted, fontSize: 15)),
                        ]))),
            if (action != null) ...[const SizedBox(width: 8), action!],
          ]),
        ),
      ]),
    ]);
  }
}
