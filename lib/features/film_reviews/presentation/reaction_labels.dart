import 'package:flutter/material.dart';

import '../../../core/motion.dart';
import '../../../core/theme/home_look.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/film_reaction.dart';
import '../domain/take.dart';
import '../domain/take_tag.dart';
import '../domain/vote_kind.dart';

String reactionLabel(AppLocalizations l10n, FilmReaction reaction) =>
    switch (reaction) {
      FilmReaction.loved => l10n.reviewReactionLoved,
      FilmReaction.madeLaugh => l10n.reviewReactionMadeLaugh,
      FilmReaction.feelGood => l10n.reviewReactionFeelGood,
      FilmReaction.madeCry => l10n.reviewReactionMadeCry,
      FilmReaction.thrilling => l10n.reviewReactionThrilling,
      FilmReaction.scary => l10n.reviewReactionScary,
      FilmReaction.disturbing => l10n.reviewReactionDisturbing,
      FilmReaction.blewMind => l10n.reviewReactionBlewMind,
      FilmReaction.madeThink => l10n.reviewReactionMadeThink,
      FilmReaction.bored => l10n.reviewReactionBored,
      FilmReaction.disappointed => l10n.reviewReactionDisappointed,
      FilmReaction.masterpiece => l10n.reviewReactionMasterpiece,
    };

String reactionEmoji(FilmReaction reaction) => switch (reaction) {
      FilmReaction.loved => '❤️',
      FilmReaction.madeLaugh => '😂',
      FilmReaction.feelGood => '☀️',
      FilmReaction.madeCry => '😢',
      FilmReaction.thrilling => '😬',
      FilmReaction.scary => '😱',
      FilmReaction.disturbing => '😧',
      FilmReaction.blewMind => '🤯',
      FilmReaction.madeThink => '💭',
      FilmReaction.bored => '😴',
      FilmReaction.disappointed => '😕',
      FilmReaction.masterpiece => '🏆',
    };

/// The feeling's picture, from Microsoft's Fluent emoji (assets/feelings).
/// Pictures rather than emoji letters: those look different on every device
/// and are missing on some.
String reactionPicture(FilmReaction reaction) =>
    'assets/feelings/${switch (reaction) {
      FilmReaction.loved => 'loved',
      FilmReaction.madeLaugh => 'funny',
      FilmReaction.feelGood => 'feel_good',
      FilmReaction.madeCry => 'moved',
      FilmReaction.thrilling => 'thrilling',
      FilmReaction.scary => 'scary',
      FilmReaction.disturbing => 'disturbing',
      FilmReaction.blewMind => 'mind_blown',
      FilmReaction.madeThink => 'thoughtful',
      FilmReaction.bored => 'boring',
      FilmReaction.disappointed => 'disappointing',
      FilmReaction.masterpiece => 'masterpiece',
    }}.png';

/// Two-stop colours for a feeling: its gradient (chips, audience bar) runs
/// from the first colour to the second, and the first tints its chip.
(Color, Color) reactionColors(FilmReaction reaction) => switch (reaction) {
      FilmReaction.loved => (const Color(0xFFFF6B88), const Color(0xFFFF2D55)),
      FilmReaction.madeLaugh => (
          const Color(0xFFFFD34D),
          const Color(0xFFF59E0B)
        ),
      FilmReaction.feelGood => (
          const Color(0xFFFFB65C),
          const Color(0xFFF97316)
        ),
      FilmReaction.madeCry => (
          const Color(0xFF5BB6FF),
          const Color(0xFF2F6BFF)
        ),
      FilmReaction.thrilling => (
          const Color(0xFFFF8F7A),
          const Color(0xFFE4472E)
        ),
      FilmReaction.scary => (const Color(0xFF7C9BFF), const Color(0xFF3B55D9)),
      FilmReaction.disturbing => (
          const Color(0xFFA9A2F2),
          const Color(0xFF6B5BD2)
        ),
      FilmReaction.blewMind => (
          const Color(0xFF43E0D0),
          const Color(0xFF1BA6C9)
        ),
      FilmReaction.madeThink => (
          const Color(0xFFC08BFF),
          const Color(0xFF7C4DFF)
        ),
      FilmReaction.bored => (const Color(0xFFB4B8C8), const Color(0xFF6E7387)),
      FilmReaction.disappointed => (
          const Color(0xFF9DB4CC),
          const Color(0xFF4F6A85)
        ),
      FilmReaction.masterpiece => (
          const Color(0xFFFFD54A),
          const Color(0xFFE8A100)
        ),
    };

/// The feeling's gradient, light at the start and deep at the end.
LinearGradient reactionGradient(
  FilmReaction reaction, {
  AlignmentGeometry begin = Alignment.topLeft,
  AlignmentGeometry end = Alignment.bottomRight,
}) {
  final (light, deep) = reactionColors(reaction);
  return LinearGradient(begin: begin, end: end, colors: [light, deep]);
}

/// The feeling's picture, for chips and rows.
Widget reactionIcon(FilmReaction reaction, {double size = 16}) => Image.asset(
      reactionPicture(reaction),
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      // In a browser they arrive one by one.
      frameBuilder: (context, child, frame, atOnce) => atOnce
          ? child
          : AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: motionDuration(context, HomeLook.open),
              child: child,
            ),
    );

String reactionChipLabel(AppLocalizations l10n, FilmReaction reaction) {
  return '${reactionEmoji(reaction)} ${reactionLabel(l10n, reaction)}';
}

String topicTagLabel(AppLocalizations l10n, TakeTag tag) {
  return switch (tag) {
    TakeTag.review => l10n.topicTagReview,
    TakeTag.question => l10n.topicTagQuestion,
    TakeTag.discussion => l10n.topicTagDiscussion,
    TakeTag.poll => l10n.topicTagPoll,
    TakeTag.scene => l10n.topicTagScene,
  };
}

/// Reaction chip for reviews; the tag name for questions and discussions.
String takeBadgeLabel(AppLocalizations l10n, Take take) {
  final reaction = take.reaction;
  return reaction == null
      ? topicTagLabel(l10n, take.tag)
      : reactionChipLabel(l10n, reaction);
}

String voteLabel(AppLocalizations l10n, VoteKind kind) {
  return switch (kind) {
    VoteKind.up => l10n.reviewVoteUp,
    VoteKind.draw => l10n.reviewVoteDraw,
    VoteKind.down => l10n.reviewVoteDown,
  };
}
