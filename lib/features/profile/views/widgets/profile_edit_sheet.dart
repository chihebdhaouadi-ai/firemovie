import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../account/views/widgets/auth_shell.dart'
    show authFieldDecoration;
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/avatar_frame.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../data/profile_models.dart';

/// Changes a picture and gives back the profile as it is afterwards; null
/// when no picture was chosen. Throws when it could not be saved.
typedef ChangePicture = Future<UserProfile?> Function();

/// Photo, cover and bio in one place. Pictures are saved when they are
/// chosen, the bio with Save.
Future<void> showProfileEditSheet(
  BuildContext context, {
  required UserProfile profile,
  required ChangePicture onPhoto,
  required ChangePicture onCover,
  required Future<void> Function(String bio) onBio,
}) =>
    showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: HomeLook.background,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (_) => ProfileEditSheet(
        profile: profile,
        onPhoto: onPhoto,
        onCover: onCover,
        onBio: onBio,
      ),
    );

class ProfileEditSheet extends StatefulWidget {
  const ProfileEditSheet({
    super.key,
    required this.profile,
    required this.onPhoto,
    required this.onCover,
    required this.onBio,
  });

  final UserProfile profile;
  final ChangePicture onPhoto;
  final ChangePicture onCover;
  final Future<void> Function(String bio) onBio;

  /// What the server keeps.
  static const maxBio = 280;

  @override
  State<ProfileEditSheet> createState() => _ProfileEditSheetState();
}

enum _Busy { photo, cover, bio }

class _ProfileEditSheetState extends State<ProfileEditSheet> {
  late UserProfile _profile = widget.profile;
  late final _bio = TextEditingController(text: widget.profile.bio);
  _Busy? _busy;
  bool _failed = false;

  @override
  void dispose() {
    _bio.dispose();
    super.dispose();
  }

  Future<void> _run(_Busy what, Future<void> Function() change) async {
    if (_busy != null) return;
    setState(() {
      _busy = what;
      _failed = false;
    });
    try {
      await change();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  void _picture(_Busy what, ChangePicture change) => _run(what, () async {
        final changed = await change();
        if (changed != null && mounted) setState(() => _profile = changed);
      });

  void _save() => _run(_Busy.bio, () async {
        await widget.onBio(_bio.text.trim());
        if (mounted) Navigator.of(context).pop();
      });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cover = _profile.coverUrl;
    return SingleChildScrollView(
      key: const Key('profile-edit'),
      padding: EdgeInsets.fromLTRB(
          24, 8, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.profileEditAction,
                    style: HomeLook.text(24,
                        weight: FontWeight.w600,
                        color: HomeLook.ink,
                        tracking: -.02),
                  ),
                ),
              ),
              CalmPill(
                icon: BootstrapIcons.x_lg,
                label: MaterialLocalizations.of(context).closeButtonTooltip,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              AvatarFrame(
                size: 72,
                avatarUrl: _profile.avatarUrl,
                initial: _profile.username,
                backgroundColor: HomeLook.accent,
                framed: false,
                animate: false,
                ringWidth: 0,
              ),
              const SizedBox(width: 18),
              Flexible(
                child: _change(_Busy.photo, l10n.profileChangePhoto,
                    () => _picture(_Busy.photo, widget.onPhoto)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _label(l10n.profileCoverLabel),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 112,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: HomeLook.soft),
                  if (cover != null && cover.startsWith('http'))
                    CachedNetworkImage(
                      imageUrl: cover,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: HomeLook.background,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: _change(
                          _Busy.cover,
                          cover == null
                              ? l10n.profileAddCover
                              : l10n.profileChangeCover,
                          () => _picture(_Busy.cover, widget.onCover)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _label(l10n.profileBioLabel),
          TextField(
            key: const Key('profile-bio-field'),
            controller: _bio,
            minLines: 3,
            maxLines: 6,
            maxLength: ProfileEditSheet.maxBio,
            textCapitalization: TextCapitalization.sentences,
            style: HomeLook.text(16, color: HomeLook.ink, height: 1.45),
            decoration: authFieldDecoration(
              context,
              hint: l10n.profileBioPrompt,
              icon: BootstrapIcons.chat_left_text,
            ).copyWith(
              // Several lines: an icon in their middle says nothing.
              prefixIcon: const SizedBox.shrink(),
              prefixIconConstraints:
                  const BoxConstraints.tightFor(width: 16, height: 16),
              counterStyle: HomeLook.text(13, color: HomeLook.muted),
            ),
          ),
          if (_failed) ...[
            const SizedBox(height: 8),
            Text(l10n.profileSaveFailed,
                key: const Key('profile-edit-failed'),
                style: HomeLook.text(14, color: AppColors.error)),
          ],
          const SizedBox(height: 16),
          CalmPill(
            key: const Key('profile-save'),
            text: l10n.profileSave,
            tone: CalmPillTone.accent,
            expand: true,
            onTap: _busy == null ? _save : null,
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: HomeLook.text(15,
                weight: FontWeight.w600, color: HomeLook.ink)),
      );

  Widget _change(_Busy what, String text, VoidCallback onTap) => _busy == what
      ? const SizedBox.square(
          dimension: 44,
          child: Padding(
            padding: EdgeInsets.all(12),
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        )
      : CalmPill(
          key: Key('profile-change-${what.name}'),
          icon: BootstrapIcons.camera,
          text: text,
          tone: CalmPillTone.soft,
          onTap: _busy == null ? onTap : null,
        );
}
