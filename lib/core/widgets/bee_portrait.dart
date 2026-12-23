import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The bee's own colour. Each has a picture, `assets/bee/bee_<name>.webp`.
enum BeeSkin { ivory, honey, rose, coral, mint, sky, lilac, gold }

/// Its expression, `assets/bee/mood_<name>.webp`.
enum BeeMood { open, happy, wink, sleepy, wide, love, starry }

/// Something from the film world to wear or hold, `assets/bee/wear_<name>.webp`.
enum BeeProp {
  none,
  glasses3d,
  shades,
  heartGlasses,
  patch,
  beret,
  crown,
  wizardHat,
  cowboyHat,
  topHat,
  partyHat,
  headphones,
  bowTie,
  scarf,
  popcorn,
  clapper,
}

/// The light behind the bee: a gradient from the top start corner down, with a
/// glow of another colour across it.
enum BeeBackdrop {
  sunset([Color(0xFFFFC46B), Color(0xFFFF5E7A), Color(0xFF6A2C91)],
      Color(0xFFFFE9A8)),
  aurora([Color(0xFF5CF2B8), Color(0xFF2B9BC7), Color(0xFF3B1E7A)],
      Color(0xFFC8FFD8)),
  ocean([Color(0xFF6FE8FF), Color(0xFF1C8CE0), Color(0xFF0B2F7A)],
      Color(0xFFB8FFF3)),
  candy([Color(0xFFFFC1E3), Color(0xFFFF7AC1), Color(0xFF8F6BFF)],
      Color(0xFFFFF3B8)),
  neon([Color(0xFFFF3DC8), Color(0xFF6A2BFF), Color(0xFF0CC9F0)],
      Color(0xFFFF9BF0)),
  lagoon([Color(0xFFD4FFB8), Color(0xFF3CCF91), Color(0xFF0B6B6B)],
      Color(0xFFFFF7A8)),
  sage([Color(0xFF9BC7A8), Color(0xFF41604B), Color(0xFF1E3327)],
      Color(0xFFD8F0C8)),
  night([Color(0xFF4C7BD9), Color(0xFF1D2F63), Color(0xFF0B1230)],
      Color(0xFF7FE0FF)),
  velvet([Color(0xFFFF6B6B), Color(0xFFA31D34), Color(0xFF3D0A1C)],
      Color(0xFFFFB36B)),
  amber([Color(0xFFFFD36B), Color(0xFFF08A1D), Color(0xFF8A3A0B)],
      Color(0xFFFFF0B0)),
  plum([Color(0xFFC79BFF), Color(0xFF6C3FB8), Color(0xFF2A1458)],
      Color(0xFFFF9BE0)),
  ink([Color(0xFF5A5F6E), Color(0xFF24262E), Color(0xFF0B0C10)],
      Color(0xFF9FB4FF));

  const BeeBackdrop(this.colors, this.glow);

  final List<Color> colors;
  final Color glow;
}

/// Everything a person can choose about their bee.
@immutable
class BeeLook {
  const BeeLook({
    this.skin = BeeSkin.ivory,
    this.mood = BeeMood.happy,
    this.prop = BeeProp.glasses3d,
    this.backdrop = BeeBackdrop.sunset,
  });

  /// Any look but [not]; always dressed up.
  factory BeeLook.random(math.Random random, {BeeLook? not}) {
    T any<T>(List<T> from) => from[random.nextInt(from.length)];
    BeeLook look;
    do {
      look = BeeLook(
        skin: any(BeeSkin.values),
        mood: any(BeeMood.values),
        prop: any(BeeProp.values.sublist(1)),
        backdrop: any(BeeBackdrop.values),
      );
    } while (look == not);
    return look;
  }

  final BeeSkin skin;
  final BeeMood mood;
  final BeeProp prop;
  final BeeBackdrop backdrop;

  BeeLook copyWith({
    BeeSkin? skin,
    BeeMood? mood,
    BeeProp? prop,
    BeeBackdrop? backdrop,
  }) =>
      BeeLook(
        skin: skin ?? this.skin,
        mood: mood ?? this.mood,
        prop: prop ?? this.prop,
        backdrop: backdrop ?? this.backdrop,
      );

  /// The pictures it is made of, from back to front. They share one square.
  List<String> get layers => [
        'assets/bee/bee_${skin.name}.webp',
        'assets/bee/mood_${mood.name}.webp',
        if (prop != BeeProp.none) 'assets/bee/wear_${prop.name}.webp',
      ];

  @override
  bool operator ==(Object other) =>
      other is BeeLook &&
      other.skin == skin &&
      other.mood == mood &&
      other.prop == prop &&
      other.backdrop == backdrop;

  @override
  int get hashCode => Object.hash(skin, mood, prop, backdrop);
}

/// The 3D bee of the promo on a round, lit background, as a profile picture.
/// `tool/bee_layers/` draws its layers.
class BeePortrait extends StatelessWidget {
  const BeePortrait({super.key, required this.size, required this.look});

  final double size;
  final BeeLook look;

  /// The layers are 640 pixels wide; small ones are decoded at this width.
  static const _smallWidth = 192;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipOval(
          child: SizedBox.square(
            dimension: size,
            child: CustomPaint(
              painter: BeeBackdropPainter(look.backdrop),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  for (final layer in look.layers)
                    Image.asset(
                      layer,
                      fit: BoxFit.cover,
                      cacheWidth: size <= 64 ? _smallWidth : null,
                      filterQuality: FilterQuality.medium,
                      gaplessPlayback: true,
                    ),
                ],
              ),
            ),
          ),
        ),
      );

  /// The picture as a square PNG, for the server.
  static Future<Uint8List> png(BeeLook look, {int side = 512}) async {
    final layers = [for (final layer in look.layers) await _load(layer)];
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = Size.square(side.toDouble());
    BeeBackdropPainter(look.backdrop).paint(canvas, size);
    for (final layer in layers) {
      canvas.drawImageRect(
        layer,
        Offset.zero & Size(layer.width.toDouble(), layer.height.toDouble()),
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(side, side);
    picture.dispose();
    for (final layer in layers) {
      layer.dispose();
    }
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }

  static Future<ui.Image> _load(String asset) async {
    final data = await rootBundle.load(asset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  }
}

/// The gradient, a glow, soft rays from behind the head, and darker edges.
class BeeBackdropPainter extends CustomPainter {
  const BeeBackdropPainter(this.backdrop);

  final BeeBackdrop backdrop;

  static const _rays = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final side = size.width;
    void fill(Gradient gradient) =>
        canvas.drawRect(box, Paint()..shader = gradient.createShader(box));
    Color glow(double alpha) => backdrop.glow.withValues(alpha: alpha);

    fill(LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: backdrop.colors,
      stops: const [.05, .48, .95],
    ));
    fill(RadialGradient(
      center: const Alignment(.75, -.7),
      radius: .8,
      colors: [glow(.38), glow(0)],
    ));
    fill(RadialGradient(
      center: const Alignment(-.9, .8),
      radius: .7,
      colors: [
        backdrop.colors.first.withValues(alpha: .28),
        backdrop.colors.first.withValues(alpha: 0),
      ],
    ));

    final heart = Offset(side * .5, side * .52);
    final light = Rect.fromCircle(center: heart, radius: side * .72);
    final rays = Path();
    for (var i = 0; i < _rays; i++) {
      final from = (i + .15 * math.sin(i * 2.4)) / _rays * 2 * math.pi;
      final width = math.pi / _rays * (.7 + .3 * math.cos(i * 1.7));
      rays
        ..moveTo(heart.dx, heart.dy)
        ..arcTo(light, from, width, false)
        ..close();
    }
    canvas.drawPath(
      rays,
      Paint()
        ..shader = RadialGradient(
          colors: [glow(.3), glow(0)],
        ).createShader(light),
    );
    fill(RadialGradient(
      center: const Alignment(0, .02),
      radius: .5,
      colors: [glow(.26), glow(0)],
    ));
    fill(const RadialGradient(
      radius: .72,
      colors: [Color(0x00000000), Color(0x00000000), Color(0x40000000)],
      stops: [0, .62, 1],
    ));
  }

  @override
  bool shouldRepaint(BeeBackdropPainter old) => old.backdrop != backdrop;
}
