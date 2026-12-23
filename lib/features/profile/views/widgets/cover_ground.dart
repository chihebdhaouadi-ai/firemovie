import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/widgets/bee_portrait.dart' show BeeBackdrop;
import '../../../../l10n/app_localizations.dart';

/// A cover BFilm provides: one of the gradients behind the profile bees, or
/// one plain colour.
@immutable
sealed class CoverGround {
  const CoverGround();

  static final List<CoverGround> gradients = [
    for (final backdrop in BeeBackdrop.values) GradientCover(backdrop),
  ];
  static final List<CoverGround> colors = [
    for (final color in CoverColor.values) PlainCover(color),
  ];

  String get name;
  String label(AppLocalizations l10n);
  void paint(Canvas canvas, Size size);

  /// The size it is saved at: three wide to one tall, like a cover.
  static const _saved = Size(1500, 500);

  /// The cover as a picture for the server, which keeps covers as files.
  Future<Uint8List> png() async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder), _saved);
    final picture = recorder.endRecording();
    final image =
        await picture.toImage(_saved.width.toInt(), _saved.height.toInt());
    picture.dispose();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }
}

final class GradientCover extends CoverGround {
  const GradientCover(this.backdrop);

  final BeeBackdrop backdrop;

  @override
  String get name => backdrop.name;

  @override
  String label(AppLocalizations l10n) => l10n.beeColorName(backdrop.name);

  /// The bee's gradient without its rays, which need a face in the middle.
  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    void fill(Gradient gradient) =>
        canvas.drawRect(box, Paint()..shader = gradient.createShader(box));
    fill(LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: backdrop.colors,
      stops: const [0, .5, 1],
    ));
    fill(RadialGradient(
      center: const Alignment(.55, -1),
      radius: 1.3,
      colors: [
        backdrop.glow.withValues(alpha: .4),
        backdrop.glow.withValues(alpha: 0),
      ],
    ));
  }

  @override
  bool operator ==(Object other) =>
      other is GradientCover && other.backdrop == backdrop;

  @override
  int get hashCode => backdrop.hashCode;
}

/// The plain colours, from light to dark.
enum CoverColor {
  sand(Color(0xFFE3D5BC)),
  peach(Color(0xFFF2B59B)),
  honey(Color(0xFFE8B84A)),
  sage(Color(0xFF8FB09A)),
  sky(Color(0xFF8DB8DC)),
  lilac(Color(0xFFB3A2DC)),
  brick(Color(0xFFB1503F)),
  forest(Color(0xFF2F5141)),
  navy(Color(0xFF223A5E)),
  graphite(Color(0xFF34343A));

  const CoverColor(this.color);

  final Color color;
}

final class PlainCover extends CoverGround {
  const PlainCover(this.color);

  final CoverColor color;

  @override
  String get name => 'plain-${color.name}';

  @override
  String label(AppLocalizations l10n) => l10n.coverColorName(color.name);

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawRect(Offset.zero & size, Paint()..color = color.color);

  @override
  bool operator ==(Object other) => other is PlainCover && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

class CoverGroundPainter extends CustomPainter {
  const CoverGroundPainter(this.ground);

  final CoverGround ground;

  @override
  void paint(Canvas canvas, Size size) => ground.paint(canvas, size);

  @override
  bool shouldRepaint(CoverGroundPainter old) => old.ground != ground;
}
