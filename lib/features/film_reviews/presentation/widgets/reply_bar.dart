import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/theme/ios_icons.dart';
import '../../../../core/viewer.dart';
import '../../../../core/widgets/app_toast.dart' show ToastFloor;
import '../../../../core/widgets/ios_glass.dart';
import '../../../../core/widgets/own_words.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/compose_line.dart' show WriterFace;
import '../../../home/views/widgets/calm/composer_parts.dart';
import '../../../social/data/social_models.dart';
import '../../domain/take.dart' show maxWords;
import 'mention_suggestions.dart';

/// Writing a comment in the glass look: the viewer's face, the words and, once
/// there is something to send, a round button for it, in one capsule that grows
/// with what is in it. What is answered, a photo and friends to name stand over
/// the words in the same capsule.
///
/// With a keyboard Enter sends and Shift with Enter starts a line; on phones
/// the return key starts a line.
class ReplyBar extends StatefulWidget {
  const ReplyBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.sending,
    required this.onSend,
    required this.hint,
    this.floating = false,
    this.replyingTo,
    this.replyingWords,
    this.onCancelReply,
    this.mentionFriends = const [],
    this.onPickPhoto,
    this.photo,
    this.onRemovePhoto,
    this.sendButtonKey,
    this.problem,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool sending;
  final VoidCallback onSend;
  final String hint;

  /// Stands over the page, as glass; otherwise it is a ground in a card or a
  /// sheet.
  final bool floating;

  /// Who is answered, and what they said.
  final String? replyingTo;
  final String? replyingWords;
  final VoidCallback? onCancelReply;
  final List<SocialUser> mentionFriends;
  final VoidCallback? onPickPhoto;
  final Uint8List? photo;
  final VoidCallback? onRemovePhoto;
  final Key? sendButtonKey;

  /// Why it was not sent.
  final String? problem;

  @override
  State<ReplyBar> createState() => _ReplyBarState();
}

class _ReplyBarState extends State<ReplyBar> {
  static const _height = 52.0;
  static const _face = 34.0;

  bool get _keyboard => switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux =>
          true,
        _ => false,
      };

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final enter = event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (!enter || event is KeyUpEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    final asked = keys.isControlPressed || keys.isMetaPressed;
    if (!asked && (!_keyboard || keys.isShiftPressed)) {
      return KeyEventResult.ignored;
    }
    // While Japanese or Korean is being put together, Enter picks a word.
    final composing = widget.controller.value.composing;
    if (composing.isValid && !composing.isCollapsed) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) widget.onSend();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final inside = Material(
      type: MaterialType.transparency,
      child: IosGrow(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.problem case final problem?) _problem(problem),
            if (widget.replyingTo case final name?) _answering(name),
            if (widget.mentionFriends.isNotEmpty)
              MentionSuggestions(
                controller: widget.controller,
                friends: widget.mentionFriends,
              ),
            if (widget.photo case final bytes?) _photo(bytes),
            _row(),
          ],
        ),
      ),
    );
    // All of it belongs to the field: naming a friend or adding a photo leaves
    // the cursor where it is.
    return TextFieldTapRegion(
      child: widget.floating
          ? GlassSurface(radius: _height / 2, child: inside)
          : DecoratedBox(
              decoration: BoxDecoration(
                color: HomeLook.fill,
                borderRadius: BorderRadius.circular(_height / 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_height / 2),
                child: inside,
              ),
            ),
    );
  }

  Widget _row() {
    final l10n = context.l10n;
    final style = HomeLook.text(16, color: HomeLook.ink, height: 1.35);
    final bar = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _height),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(9, 9, 11, 9),
            child: ExcludeSemantics(
              child: ValueListenableBuilder(
                valueListenable: Viewer.current,
                builder: (context, viewer, _) => WriterFace(
                    name: viewer?.name, url: viewer?.avatarUrl, size: _face),
              ),
            ),
          ),
          Expanded(
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: _onKey,
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                readOnly: widget.sending,
                // Grows with a long comment, then scrolls.
                minLines: 1,
                maxLines: 7,
                maxLength: maxWords,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                cursorColor: HomeLook.accent,
                style: style,
                buildCounter: (_,
                        {required currentLength,
                        required isFocused,
                        required maxLength}) =>
                    null,
                decoration: bareField(widget.hint, style, hintLines: 1)
                    .copyWith(
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 15)),
              ),
            ),
          ),
          const SizedBox(width: 4),
          if (widget.onPickPhoto != null)
            _Icon(
              key: const Key('comment-add-photo'),
              icon: BootstrapIcons.image,
              label: l10n.commentAddPhoto,
              onTap: widget.sending ? null : widget.onPickPhoto,
            ),
          _send(),
          const SizedBox(width: 4),
        ],
      ),
    );
    return bar;
  }

  /// Comes up as soon as there is something to send.
  Widget _send() => ValueListenableBuilder<TextEditingValue>(
        valueListenable: widget.controller,
        builder: (context, value, _) {
          final ready = value.text.trim().isNotEmpty || widget.photo != null;
          final left = maxWords - value.text.length;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (left <= roomWarning)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 17),
                  child: Text('$left',
                      style: HomeLook.text(13,
                          color: left <= 0 ? HomeLook.danger : HomeLook.muted,
                          height: 1.35)),
                ),
              AnimatedContainer(
                duration: calmMotion(const Duration(milliseconds: 260)),
                curve: IosMotion.smooth,
                width: ready || widget.sending ? 44 : 6,
                height: _height,
                // The button keeps its shape while there is no room for it yet.
                child: OverflowBox(
                  minWidth: 44,
                  maxWidth: 44,
                  child: AnimatedSwitcher(
                    duration: calmMotion(const Duration(milliseconds: 260)),
                    transitionBuilder: (child, animation) => ScaleTransition(
                      // It springs up; what fades may not go past its end.
                      scale:
                          animation.drive(CurveTween(curve: IosMotion.spring)),
                      child: FadeTransition(
                        opacity: animation
                            .drive(CurveTween(curve: const Interval(0, .6))),
                        child: child,
                      ),
                    ),
                    child: ready || widget.sending
                        ? Center(
                            child: FormButton(
                              key: widget.sendButtonKey ??
                                  const ValueKey('comment-send'),
                              icon: CupertinoIcons.arrow_up,
                              label: context.l10n.reviewSend,
                              size: 36,
                              on: true,
                              busy: widget.sending,
                              onTap: widget.onSend,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          );
        },
      );

  Widget _answering(String name) {
    final l10n = context.l10n;
    final words = widget.replyingWords?.trim().replaceAll(RegExp(r'\s+'), ' ');
    return Padding(
      key: const ValueKey('comment-answering'),
      padding: const EdgeInsetsDirectional.fromSTEB(18, 9, 4, 0),
      child: Row(
        children: [
          Container(
            width: 3,
            height: words == null || words.isEmpty ? 20 : 36,
            decoration: BoxDecoration(
              color: HomeLook.accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.reviewReplyingTo(name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeLook.text(13,
                      weight: FontWeight.w500,
                      color: HomeLook.accent,
                      height: 1.35),
                ),
                if (words != null && words.isNotEmpty)
                  OwnWords(words,
                      maxLines: 1, style: HomeLook.text(13, height: 1.35)),
              ],
            ),
          ),
          _Icon(
            key: const ValueKey('comment-answer-cancel'),
            icon: BootstrapIcons.x_lg,
            size: 14,
            label: l10n.reviewCancelReply,
            onTap: widget.onCancelReply,
          ),
        ],
      ),
    );
  }

  Widget _photo(Uint8List bytes) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 0),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  bytes,
                  key: const Key('comment-photo-preview'),
                  height: 112,
                  fit: BoxFit.cover,
                  // A wide one is not wider than the words.
                  frameBuilder: (context, child, _, __) => ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: 220, minWidth: 64),
                    child: child,
                  ),
                ),
              ),
              PositionedDirectional(
                top: 0,
                end: 0,
                child: CalmTap(
                  key: const ValueKey('comment-photo-remove'),
                  onTap: widget.sending ? null : widget.onRemovePhoto,
                  radius: 20,
                  label: context.l10n.commentRemovePhoto,
                  tooltip: context.l10n.commentRemovePhoto,
                  builder: (context, _) => SizedBox.square(
                    dimension: 40,
                    child: Center(
                      child: Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Color(0x99000000),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(platformIcon(context, BootstrapIcons.x_lg),
                            size: 13, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _problem(String text) => Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(18, 13, 18, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(CupertinoIcons.exclamationmark_circle,
                  size: 17, color: HomeLook.danger),
              const SizedBox(width: 9),
              Expanded(
                child: Text(text,
                    style: HomeLook.text(14, color: HomeLook.ink, height: 1.3)),
              ),
            ],
          ),
        ),
      );
}

/// Where a bar floats at the foot of a page: what scrolls by thins out behind
/// it. [away] while it would only be in the way.
class FloatingFoot extends StatelessWidget {
  const FloatingFoot({
    super.key,
    required this.maxWidth,
    required this.child,
    this.away = false,
  });

  final double maxWidth;
  final Widget child;
  final bool away;

  @override
  Widget build(BuildContext context) => ToastFloor(
        child: IgnorePointer(
          ignoring: away,
          child: ExcludeFocus(
            excluding: away,
            child: AnimatedSlide(
              duration: motionDuration(context, IosMotion.release),
              curve: IosMotion.smooth,
              offset: Offset(0, away ? 1 : 0),
              child: AnimatedOpacity(
                duration: motionDuration(context, HomeLook.hover),
                opacity: away ? 0 : 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        HomeLook.background.withValues(alpha: 0),
                        HomeLook.background.withValues(alpha: .86),
                      ],
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Center(
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxWidth),
                        child: Padding(
                          padding: MediaQuery.sizeOf(context).width < 600
                              ? const EdgeInsets.fromLTRB(12, 18, 12, 10)
                              : const EdgeInsets.fromLTRB(32, 24, 32, 20),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// A button without a ground inside the capsule.
class _Icon extends StatelessWidget {
  const _Icon({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 20,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) => CalmTap(
        onTap: onTap,
        radius: 22,
        label: label,
        tooltip: label,
        builder: (context, hovered) => SizedBox(
          width: 42,
          height: size < 20 ? 40 : _ReplyBarState._height,
          child: Icon(platformIcon(context, icon),
              size: size, color: hovered ? HomeLook.ink : HomeLook.body),
        ),
      );
}
