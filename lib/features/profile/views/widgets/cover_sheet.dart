import 'dart:async';
import 'dart:typed_data';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/avatar_frame.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../data/profile_models.dart';
import 'cover_ground.dart';

/// Lets someone choose their cover: a gradient, a plain colour or a photo of
/// their own. True once a choice was saved.
Future<bool> showCoverSheet(
  BuildContext context, {
  required UserProfile profile,
  required Future<XFile?> Function() pickImage,
  required Future<void> Function(XFile cover) onSave,
  required Future<void> Function() onRemove,
}) async =>
    await showAppSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: HomeLook.background,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => CoverSheet(
        profile: profile,
        pickImage: pickImage,
        onSave: onSave,
        onRemove: onRemove,
      ),
    ) ??
    false;

class CoverSheet extends StatefulWidget {
  const CoverSheet({
    super.key,
    required this.profile,
    required this.pickImage,
    required this.onSave,
    required this.onRemove,
  });

  final UserProfile profile;
  final Future<XFile?> Function() pickImage;
  final Future<void> Function(XFile cover) onSave;
  final Future<void> Function() onRemove;

  @override
  State<CoverSheet> createState() => _CoverSheetState();
}

class _CoverSheetState extends State<CoverSheet> {
  /// At most one of these is chosen; neither keeps the cover as it is.
  CoverGround? _ground;
  (XFile, Uint8List)? _photo;
  bool _busy = false;
  bool _failed = false;

  bool get _hasCover => widget.profile.coverUrl?.startsWith('http') ?? false;

  Future<void> _choosePhoto() async {
    final file = await widget.pickImage();
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _photo = (file, bytes);
      _ground = null;
      _failed = false;
    });
  }

  void _choose(CoverGround ground) => setState(() {
        _ground = ground;
        _photo = null;
        _failed = false;
      });

  Future<void> _run(Future<void> Function() save) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await save();
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  Future<void> _save() => _run(() async {
        if (_photo case (final file, _)) return widget.onSave(file);
        final ground = _ground!;
        final name = 'cover-${ground.name}.png';
        await widget.onSave(XFile.fromData(
          await ground.png(),
          name: name,
          mimeType: 'image/png',
          // Phones take a file's name from its path; the server needs one.
          path: name,
        ));
      });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chosen = _ground != null || _photo != null;
    return Column(
      key: const Key('cover-sheet'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.coverChoose,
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
                onTap: _busy ? null : () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
        // Stays in view while the choices scroll.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: _preview(),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: CalmPill(
                    key: const Key('cover-photo'),
                    icon: BootstrapIcons.image,
                    text: l10n.coverUpload,
                    tone: CalmPillTone.soft,
                    onTap: _busy ? null : _choosePhoto,
                  ),
                ),
                const SizedBox(height: 20),
                _title(l10n.coverGradients),
                _grid(CoverGround.gradients, 4),
                const SizedBox(height: 20),
                _title(l10n.coverColors),
                _grid(CoverGround.colors, 5),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: HomeLook.line),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_failed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(l10n.profileSaveFailed,
                      key: const Key('cover-failed'),
                      style: HomeLook.text(14, color: AppColors.error)),
                ),
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _hasCover
                          ? CalmPill(
                              key: const Key('cover-remove'),
                              text: l10n.coverRemove,
                              onTap: _busy ? null : () => _run(widget.onRemove),
                            )
                          : null,
                    ),
                  ),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    ),
                  CalmPill(
                    key: const Key('cover-save'),
                    text: l10n.profileSave,
                    tone: CalmPillTone.accent,
                    onTap: chosen && !_busy ? _save : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The top of the profile in small, with the choice on it.
  Widget _preview() {
    const photo = 72.0;
    const over = photo * .46;
    final url = widget.profile.coverUrl;
    return LayoutBuilder(builder: (context, constraints) {
      final height = (constraints.maxWidth * .27).clamp(90.0, 140.0);
      return SizedBox(
        height: height + photo - over + 4,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: height,
              child: ClipRRect(
                key: const Key('cover-preview'),
                borderRadius: BorderRadius.circular(14),
                child: switch ((_photo, _ground)) {
                  ((_, final bytes), _) => Image.memory(
                      bytes,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      errorBuilder: (_, __, ___) =>
                          ColoredBox(color: HomeLook.soft),
                    ),
                  (_, final ground?) =>
                    CustomPaint(painter: CoverGroundPainter(ground)),
                  _ when _hasCover => CachedNetworkImage(
                      imageUrl: url!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => ColoredBox(color: HomeLook.soft),
                      errorWidget: (_, __, ___) =>
                          ColoredBox(color: HomeLook.soft),
                    ),
                  _ => ColoredBox(color: HomeLook.soft),
                },
              ),
            ),
            PositionedDirectional(
              start: 14,
              top: height - over - 4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: HomeLook.background,
                ),
                child: AvatarFrame(
                  size: photo,
                  avatarUrl: widget.profile.avatarUrl,
                  initial: widget.profile.username,
                  backgroundColor: HomeLook.accent,
                  framed: false,
                  animate: false,
                  ringWidth: 0,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(
          header: true,
          child: Text(text,
              style: HomeLook.text(15,
                  weight: FontWeight.w600, color: HomeLook.ink)),
        ),
      );

  Widget _grid(List<CoverGround> grounds, int columns) => LayoutBuilder(
        builder: (context, constraints) {
          const gap = 10.0;
          final width =
              (constraints.maxWidth - gap * (columns - 1)) / columns - .01;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final ground in grounds)
                _swatch(ground, width, (width * .56).clamp(44.0, 72.0)),
            ],
          );
        },
      );

  Widget _swatch(CoverGround ground, double width, double height) {
    final on = _ground == ground;
    final label = ground.label(context.l10n);
    return CalmTap(
      key: Key('cover-${ground.name}'),
      onTap: _busy ? null : () => _choose(ground),
      radius: 12,
      label: label,
      tooltip: label,
      selected: on,
      builder: (context, hovered) => Container(
        width: width,
        height: height,
        padding: EdgeInsets.all(on ? 3 : 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            width: 2,
            color: on
                ? HomeLook.accent
                : hovered
                    ? HomeLook.muted
                    : HomeLook.muted.withValues(alpha: 0),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(on ? 7 : 10),
          child: CustomPaint(
            painter: CoverGroundPainter(ground),
            child: on
                ? const Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0x8C000000),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(5),
                        child: Icon(BootstrapIcons.check_lg,
                            size: 13, color: Colors.white),
                      ),
                    ),
                  )
                : const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}
