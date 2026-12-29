import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n_context.dart';

/// Photos behind the sign-in card on wide windows, in order.
const loginSlides = [
  'assets/login_slides/slide_1.jpg',
  'assets/login_slides/slide_2.jpg',
  'assets/login_slides/slide_3.jpg',
];

/// A full-bleed, slowly changing backdrop of film photos: each one drifts
/// in (a slow push-in) for a few seconds, then cross-fades into the next.
/// A light blur and a dark wash keep the headline and the card readable on
/// any picture.
///
/// It follows the operating system's reduce-motion setting (not the web
/// build's own no-motion policy, which would always hold it still): with
/// reduced motion it holds the first photo, nothing moves and nothing
/// changes on its own. A pause button stops it at any time.
class CinemaSlideshow extends StatefulWidget {
  const CinemaSlideshow({
    super.key,
    this.slides = loginSlides,
    this.interval = const Duration(seconds: 7),
  });

  final List<String> slides;

  /// How long each photo stays before the next fades in.
  final Duration interval;

  @override
  State<CinemaSlideshow> createState() => _CinemaSlideshowState();
}

class _CinemaSlideshowState extends State<CinemaSlideshow> {
  int _index = 0;
  Timer? _timer;
  bool _precached = false;

  /// Stopped with the pause button.
  bool _paused = false;

  /// Whether the person asked their system for less motion. Read from the
  /// platform: the web build turns animations off in its MediaQuery for
  /// everyone, which is not the person's choice.
  bool get _systemReducesMotion => View.of(context)
      .platformDispatcher
      .accessibilityFeatures
      .disableAnimations;

  bool get _moving =>
      !_systemReducesMotion && !_paused && widget.slides.length > 1;

  void _sync() {
    if (_moving && _timer == null) {
      _timer = Timer.periodic(widget.interval, (_) {
        if (mounted) {
          setState(() => _index = (_index + 1) % widget.slides.length);
        }
      });
    } else if (!_moving) {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      for (final slide in widget.slides) {
        unawaited(precacheImage(AssetImage(slide), context));
      }
    }
    // Start or stop with the reduced-motion setting.
    _sync();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moving = !_systemReducesMotion;
    final slide = widget.slides[_index];
    final photos = ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xFF0B0B0D)),
          AnimatedSwitcher(
            duration:
                moving ? const Duration(milliseconds: 1600) : Duration.zero,
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            layoutBuilder: (current, previous) => Stack(
              fit: StackFit.expand,
              children: [...previous, if (current != null) current],
            ),
            child: _Slide(
              key: ValueKey(slide),
              asset: slide,
              drift:
                  moving ? widget.interval + const Duration(seconds: 2) : null,
            ),
          ),
          // Dark wash: deepest on the start side, where the headline sits,
          // and along the bottom.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [
                  Color(0xCC000000),
                  Color(0x66000000),
                  Color(0x8C000000)
                ],
                stops: [0, .55, 1],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00000000), Color(0x99000000)],
                stops: [.55, 1],
              ),
            ),
          ),
        ],
      ),
    );
    if (widget.slides.length < 2 || _systemReducesMotion) return photos;
    final l10n = context.l10n;
    return Stack(
      fit: StackFit.expand,
      children: [
        photos,
        PositionedDirectional(
          start: 24,
          bottom: 24,
          child: SafeArea(
            child: IconButton(
              key: const ValueKey('slideshow-pause'),
              tooltip:
                  _paused ? l10n.authSlideshowPlay : l10n.authSlideshowPause,
              onPressed: _togglePause,
              style: IconButton.styleFrom(
                backgroundColor: const Color(0x59000000),
                foregroundColor: Colors.white,
                minimumSize: const Size(44, 44),
              ),
              icon: Icon(
                _paused ? BootstrapIcons.play_fill : BootstrapIcons.pause_fill,
                size: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One photo, slightly blurred, slowly pushing in over [drift] (still when
/// [drift] is null).
class _Slide extends StatelessWidget {
  const _Slide({super.key, required this.asset, this.drift});

  final String asset;
  final Duration? drift;

  @override
  Widget build(BuildContext context) {
    final image = ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: 2.5,
        sigmaY: 2.5,
        tileMode: TileMode.mirror,
      ),
      child: Image.asset(
        asset,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      ),
    );
    final drift = this.drift;
    if (drift == null) return image;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 1.08),
      duration: drift,
      curve: Curves.easeOut,
      child: image,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
    );
  }
}
