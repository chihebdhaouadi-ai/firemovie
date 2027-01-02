import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/ios_glass.dart';

/// Horizontal list of recent searches, tappable to reuse and swipeable/clearable.
class RecentSearches extends StatelessWidget {
  const RecentSearches({
    super.key,
    required this.terms,
    required this.onSelected,
    required this.onClear,
  });

  final List<String> terms;
  final ValueChanged<String> onSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;

    if (terms.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.findRecentTitle,
                style: isGlassLook(context)
                    ? HomeLook.text(19,
                        weight: FontWeight.w600, color: HomeLook.ink)
                    : Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
              ),
            ),
            TextButton(
              onPressed: onClear,
              child: Text(l10n.findRecentClear),
            ),
          ],
        ),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: terms.length,
            separatorBuilder: (_, __) => SizedBox(width: tokens.spaceSm),
            itemBuilder: (context, index) {
              final term = terms[index];
              return InputChip(
                avatar: Icon(
                  iosIcon(context, CupertinoIcons.clock,
                      BootstrapIcons.clock_history),
                  size: 16,
                  color: AppColors.textMuted,
                ),
                label: Text(term),
                onPressed: () => onSelected(term),
                onDeleted: null,
                deleteButtonTooltipMessage: l10n.findRecentSwipeDelete,
                backgroundColor: isGlassLook(context)
                    ? HomeLook.soft
                    : AppColors.surfaceRaised,
                shape: isGlassLook(context) ? const StadiumBorder() : null,
                side: isGlassLook(context)
                    ? BorderSide.none
                    : BorderSide(color: AppColors.outline, width: 0.5),
                labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              );
            },
          ),
        ),
      ],
    );
  }
}
