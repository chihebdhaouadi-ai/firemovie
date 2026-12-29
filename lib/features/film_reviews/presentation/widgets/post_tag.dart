import 'package:flutter/material.dart';

import '../../../../core/theme/home_look.dart';

/// What a post is ("Take", "Question", "List"), beside its author's name.
class PostTag extends StatelessWidget {
  const PostTag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: HomeLook.accent.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          maxLines: 1,
          style: HomeLook.text(12,
              weight: FontWeight.w500, color: HomeLook.accent, height: 1.2),
        ),
      );
}
