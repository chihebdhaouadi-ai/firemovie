import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter, TileMode, lerpDouble;

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OrdinalSortKey;
import 'package:flutter/services.dart' show HapticFeedback;

import '../../../../core/ios_motion.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/motion.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/bee_face.dart';
import '../../../../core/widgets/honeycomb.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../domain/film_reaction.dart';
import '../../domain/movie_review_summary.dart';
import '../reaction_labels.dart';
import 'feeling_motion.dart';

/// What a chosen feeling is filled with. Yellow is theirs alone.
abstract final class Honey {
  /// From its surface down.
  static List<Color> get full => AppPalette.current.isDark
      ? const [Color(0xFFFFD968), Color(0xFFF9BE38), Color(0xFFE59D21)]
      : const [Color(0xFFFFE28A), Color(0xFFFFCB48), Color(0xFFF3AE2C)];

  /// What other people left in a cell: deeper, so the viewer's own stands out.
  static List<Color> get trace => AppPalette.current.isDark
      ? const [Color(0xFF9A6E22), Color(0xFF7D5618), Color(0xFF5E3F10)]
      : const [Color(0xFFFDEDC2), Color(0xFFFADFA0), Color(0xFFF4CB79)];

  static const drop = Color(0xFFFFC53D);

  /// Words on it.
  static const ink = Color(0xFF2B1B04);
}

/// Asks how a film felt and answers: over the [FeelingComb], a line that says
/// how many others had the feeling just chosen.
class FeelingPicker extends StatefulWidget {
  const FeelingPicker({
    super.key,
    required this.summary,
    required this.mine,
    required this.onToggle,
    this.onSayWhy,
  });

  /// As saved on the server.
  final MovieReviewSummary summary;

  /// The viewer's feelings now, saved or not.
  final List<FilmReaction> mine;
  final ValueChanged<FilmReaction> onToggle;

  /// Writes a take about it; offered once something is chosen. Null when
  /// there is no take to write.
  final VoidCallback? onSayWhy;

  @override
  State<FeelingPicker> createState() => _FeelingPickerState();
}

class _FeelingPickerState extends State<FeelingPicker> {
  /// Chosen last: what the line is about.
  FilmReaction? _last;

  /// A fourth was tapped; said for a while.
  bool _noRoom = false;
  Timer? _again;

  void _toggle(FilmReaction feeling) {
    _again?.cancel();
    setState(() {
      _noRoom = false;
      _last = widget.mine.contains(feeling) ? null : feeling;
    });
    widget.onToggle(feeling);
  }

  void _full() {
    _again?.cancel();
    setState(() => _noRoom = true);
    _again = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _noRoom = false);
    });
  }

  @override
  void dispose() {
    _again?.cancel();
    super.dispose();
  }

  String _line(AppLocalizations l10n, Map<FilmReaction, int> counts) {
    if (_noRoom) return l10n.feelingNoRoom;
    final mine = widget.mine;
    if (mine.isEmpty) return l10n.reviewReactionTitle;
    final about = mine.contains(_last)
        ? _last!
        : mine.reduce((a, b) => counts[b]! > counts[a]! ? b : a);
    return l10n.feelingOthers(
        reactionLabel(l10n, about), math.max(0, counts[about]! - 1));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mine = widget.mine;
    final (:counts, :people) = widget.summary.felt(mine);
    final quiet = HomeLook.text(15, color: HomeLook.muted, height: 1.4);
    final line = _line(l10n, counts);
    final swap = motionDuration(context, HomeLook.open);
    final onSayWhy = mine.isEmpty ? null : widget.onSayWhy;
    Widget sayWhy({required bool expand}) => CalmPill(
          key: const ValueKey('film-say-why'),
          icon: BootstrapIcons.pencil,
          text: l10n.feelingSayWhy,
          tone: CalmPillTone.soft,
          height: expand ? 46 : 40,
          expand: expand,
          onTap: onSayWhy,
        );
    return LayoutBuilder(builder: (context, constraints) {
      // On a phone the line needs its whole width, and a thumb is at the
      // foot of the comb.
      final narrow = constraints.maxWidth < 420;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // As tall with two lines or a button as with one line, so that the
          // comb stays where it is.
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    key: const ValueKey('film-felt'),
                    liveRegion: true,
                    child: AnimatedSwitcher(
                      duration: swap,
                      layoutBuilder: (now, before) => Stack(
                        alignment: AlignmentDirectional.centerStart,
                        children: [...before, if (now != null) now],
                      ),
                      child: Text(line,
                          key: ValueKey(line),
                          style: quiet.copyWith(color: HomeLook.body)),
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: swap,
                  child: mine.isEmpty && people > 0
                      ? Padding(
                          key: const ValueKey('film-people'),
                          padding: const EdgeInsetsDirectional.only(start: 12),
                          child: Text(l10n.filmFeltBy(people), style: quiet),
                        )
                      : onSayWhy != null && !narrow
                          ? Padding(
                              padding:
                                  const EdgeInsetsDirectional.only(start: 12),
                              child: sayWhy(expand: false),
                            )
                          : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FeelingComb(
            mine: mine,
            counts: counts,
            people: people,
            onToggle: _toggle,
            onFull: _full,
          ),
          if (narrow)
            IosGrow(
              child: onSayWhy == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: sayWhy(expand: true),
                    ),
            ),
        ],
      );
    });
  }
}

/// What a film did to people, as a honeycomb: a cell for every feeling, always
/// in the same place, with the more honey in it the more people had it. Tapping
/// one fills it to the top: it is the viewer's then.
///
/// The cells around it give way, and the bee beside the comb looks on.
class FeelingComb extends StatefulWidget {
  const FeelingComb({
    super.key,
    required this.mine,
    required this.onToggle,
    this.counts = const {},
    this.people = 0,
    this.named = true,
    this.onFull,
  });

  /// The viewer's own, at most [MovieReviewSummary.maxFeelings].
  final List<FilmReaction> mine;
  final ValueChanged<FilmReaction> onToggle;

  /// How many had each, the viewer with them.
  final Map<FilmReaction, int> counts;

  /// How many said anything at all.
  final int people;

  /// Off where the cells are too small for words: the faces are larger then,
  /// and whoever shows the comb says what they are called.
  final bool named;

  /// One more was tapped when there was no room for it.
  final VoidCallback? onFull;

  @override
  State<FeelingComb> createState() => _FeelingCombState();
}

class _FeelingCombState extends State<FeelingComb>
    with TickerProviderStateMixin {
  /// The honey rises once, when the comb is first seen.
  late final _arrive = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300));

  /// Goes through the comb from the cell that was tapped.
  late final _ripple = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 640));
  int? _from;

  /// Where the mouse is or the finger was last; the bee looks there.
  final _pointed = ValueNotifier<int?>(null);

  ScrollPosition? _scroll;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_arrive.value > 0 || _arrive.isAnimating) return;
    if (!motionEnabled(context)) {
      _arrive.value = 1;
      return;
    }
    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll != _scroll) {
      _scroll?.removeListener(_lookSoon);
      _scroll = scroll?..addListener(_lookSoon);
    }
    _lookSoon();
  }

  bool _looking = false;

  /// Once the page stands where it was scrolled to.
  void _lookSoon() {
    if (_looking) return;
    _looking = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _looking = false;
      _look();
    });
  }

  /// Starts the honey once the comb is in the window.
  void _look() {
    if (!mounted || _arrive.value > 0 || _arrive.isAnimating) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top > MediaQuery.sizeOf(context).height * .85) return;
    _scroll?.removeListener(_lookSoon);
    _scroll = null;
    _arrive.forward();
  }

  void _tap(int index) {
    final feeling = FilmReaction.values[index];
    _pointed.value = index;
    final mine = widget.mine.contains(feeling);
    if (!mine && widget.mine.length >= MovieReviewSummary.maxFeelings) {
      unawaited(HapticFeedback.mediumImpact());
      widget.onFull?.call();
      return;
    }
    unawaited(
        mine ? HapticFeedback.selectionClick() : HapticFeedback.lightImpact());
    if (!mine && motionEnabled(context)) {
      _from = index;
      _ripple.forward(from: 0);
    }
    widget.onToggle(feeling);
  }

  /// How full the cell is before the viewer has a say. A few people fill a
  /// little of it, whatever their share.
  double _share(FilmReaction feeling) =>
      (widget.counts[feeling] ?? 0) / (math.max(0, widget.people) + 3);

  @override
  void dispose() {
    _scroll?.removeListener(_lookSoon);
    _arrive.dispose();
    _ripple.dispose();
    _pointed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final full = widget.mine.length >= MovieReviewSummary.maxFeelings;
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(builder: (context, constraints) {
      final layout = CombLayout.fit(constraints.maxWidth,
          count: FilmReaction.values.length,
          text: scaler.scale(20) / 20,
          named: widget.named);
      final raised = {
        for (final feeling in widget.mine) feeling.index,
      };
      return FocusTraversalGroup(
        policy: WidgetOrderTraversalPolicy(),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.6,
          child: Flow.unwrapped(
            clipBehavior: Clip.none,
            delegate: _CombFlow(
              layout: layout,
              direction: direction,
              ripple: _ripple,
              from: () => _from,
              raised: raised,
              pointed: _pointed,
            ),
            children: [
              for (final (index, feeling) in FilmReaction.values.indexed)
                RepaintBoundary(
                  child: _Cell(
                    key: ValueKey('feeling-${feeling.name}'),
                    feeling: feeling,
                    count: widget.counts[feeling] ?? 0,
                    share: _share(feeling),
                    mine: widget.mine.contains(feeling),
                    full: full,
                    named: widget.named,
                    arrive: _arrive,
                    onTap: () => _tap(index),
                    onPoint: (on) {
                      if (on) {
                        _pointed.value = index;
                      } else if (_pointed.value == index) {
                        _pointed.value = null;
                      }
                    },
                  ),
                ),
              RepaintBoundary(
                child: _Bee(
                  layout: layout,
                  direction: direction,
                  pointed: _pointed,
                  filled: widget.mine.length,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

/// Puts the cells in their places, those that are bigger over the others, and
/// pushes them aside when one beside them is filled.
class _CombFlow extends FlowDelegate {
  _CombFlow({
    required this.layout,
    required this.direction,
    required this.ripple,
    required this.from,
    required this.raised,
    required this.pointed,
  }) : super(repaint: Listenable.merge([ripple, pointed]));

  final CombLayout layout;
  final TextDirection direction;
  final Animation<double> ripple;
  final int? Function() from;
  final Set<int> raised;
  final ValueListenable<int?> pointed;

  @override
  Size getSize(BoxConstraints constraints) =>
      Size(constraints.maxWidth, layout.height);

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tight(layout.cell);

  Offset _push(int i) {
    final from = this.from();
    final t = ripple.value;
    if (from == null || from == i || t == 0 || t == 1) return Offset.zero;
    final way = layout.center(i, direction) - layout.center(from, direction);
    final far = way.distance / layout.pitch;
    if (far > 2.7) return Offset.zero;
    final late = .1 * (far - 1);
    final own = ((t - late) / (1 - late)).clamp(0.0, 1.0);
    final amount = math.sin(own * math.pi * 1.7) *
        math.pow(1 - own, 1.5) *
        layout.pitch *
        .11 /
        (far * far);
    return way / way.distance * amount;
  }

  void _paint(FlowPaintingContext context, int i) {
    final at = layout.topLeft(i, direction) + _push(i);
    context.paintChild(i,
        transform: Matrix4.translationValues(at.dx, at.dy, 0));
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    final cells = layout.count;
    // First, so that the cells are in front of it.
    for (var i = cells; i < context.childCount; i++) {
      final at = _Bee.home(layout, direction) - layout.cell.center(Offset.zero);
      context.paintChild(i,
          transform: Matrix4.translationValues(at.dx, at.dy, 0));
    }
    final over = pointed.value;
    for (var i = 0; i < cells; i++) {
      if (!raised.contains(i) && i != over) _paint(context, i);
    }
    for (final i in raised) {
      if (i != over) _paint(context, i);
    }
    if (over != null) _paint(context, over);
  }

  @override
  bool shouldRelayout(_CombFlow old) => old.layout != layout;

  @override
  bool shouldRepaint(_CombFlow old) =>
      old.layout != layout ||
      old.direction != direction ||
      old.raised.length != raised.length ||
      !old.raised.containsAll(raised);
}

/// One feeling: its face, its name and how many had it, over their honey.
class _Cell extends StatefulWidget {
  const _Cell({
    super.key,
    required this.feeling,
    required this.count,
    required this.share,
    required this.mine,
    required this.full,
    required this.named,
    required this.arrive,
    required this.onTap,
    required this.onPoint,
  });

  final FilmReaction feeling;
  final int count;
  final double share;
  final bool mine;

  /// There is no room for one more.
  final bool full;
  final bool named;
  final Animation<double> arrive;
  final VoidCallback onTap;
  final ValueChanged<bool> onPoint;

  @override
  State<_Cell> createState() => _CellState();
}

class _CellState extends State<_Cell> with TickerProviderStateMixin {
  late final _fill = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
    reverseDuration: const Duration(milliseconds: 520),
    value: widget.mine ? 1 : 0,
  );

  /// The honey moves, and comes to rest.
  late final _stir = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500), value: 1);

  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;
  bool _splash = false;
  int _refused = 0;

  /// Just chosen: the face goes on moving for a moment.
  bool _lively = false;
  Timer? _rest;

  @override
  void didUpdateWidget(_Cell old) {
    super.didUpdateWidget(old);
    if (old.mine == widget.mine) return;
    if (!motionEnabled(context)) {
      _fill.value = widget.mine ? 1 : 0;
      return;
    }
    _splash = widget.mine;
    _stir.forward(from: 0);
    _rest?.cancel();
    _lively = widget.mine;
    if (widget.mine) {
      _fill.forward();
      _rest = Timer(const Duration(milliseconds: 3200), () {
        if (mounted) setState(() => _lively = false);
      });
    } else {
      _fill.reverse();
    }
  }

  void _hover(bool on) {
    if (on == _hovered) return;
    setState(() => _hovered = on);
    widget.onPoint(on);
    if (on && motionEnabled(context) && !_stir.isAnimating) {
      _splash = false;
      _stir.forward(from: .25);
    }
  }

  void _tap() {
    if (widget.full && !widget.mine) setState(() => _refused++);
    widget.onTap();
  }

  void _press(bool on) {
    if (on != _pressed) setState(() => _pressed = on);
  }

  @override
  void dispose() {
    _rest?.cancel();
    _fill.dispose();
    _stir.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = reactionLabel(l10n, widget.feeling);
    final closed = widget.full && !widget.mine;
    final up = (_hovered || _focused) && !closed;
    return Semantics(
      button: true,
      selected: widget.mine,
      sortKey: OrdinalSortKey(widget.feeling.index.toDouble()),
      label: widget.count == 0
          ? label
          : '$label, ${l10n.filmFeltBy(widget.count)}',
      onTap: _tap,
      excludeSemantics: true,
      child: IosShake(
        count: _refused,
        child: AnimatedScale(
          scale: _pressed
              ? .93
              : up
                  ? 1.06
                  : widget.mine
                      ? 1.03
                      : 1,
          duration: motionDuration(
              context, _pressed ? IosMotion.press : IosMotion.release),
          curve: _pressed ? Curves.easeOut : IosMotion.spring,
          child: ClipPath(
            clipper: const HexClipper(),
            // Only for what is tapped: the glow goes past the cell.
            clipBehavior: Clip.none,
            child: FocusableActionDetector(
              mouseCursor: SystemMouseCursors.click,
              onShowHoverHighlight: _hover,
              onShowFocusHighlight: (on) => setState(() => _focused = on),
              actions: {
                ActivateIntent:
                    CallbackAction<ActivateIntent>(onInvoke: (_) => _tap()),
                ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
                    onInvoke: (_) => _tap()),
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _tap,
                onTapDown: (_) => _press(true),
                onTapUp: (_) => _press(false),
                onTapCancel: () => _press(false),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: widget.share),
                  duration: motionDuration(
                      context, const Duration(milliseconds: 600)),
                  curve: Curves.easeInOut,
                  builder: (context, share, child) => CustomPaint(
                    painter: _HoneyPainter(
                      fill: _fill,
                      stir: _stir,
                      arrive: widget.arrive,
                      share: share,
                      index: widget.feeling.index,
                      dark: Theme.of(context).brightness == Brightness.dark,
                      hovered: up,
                    ),
                    foregroundPainter: _OverPainter(
                      stir: _stir,
                      splash: _splash,
                      focused: _focused,
                    ),
                    child: child,
                  ),
                  child: AnimatedOpacity(
                    duration: motionDuration(context, HomeLook.open),
                    opacity: closed ? .6 : 1,
                    child: _Inside(
                      feeling: widget.feeling,
                      label: label,
                      count: widget.count,
                      share: widget.share,
                      named: widget.named,
                      fill: _fill,
                      lively: _lively || (up && _hovered),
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
}

/// The face, the name and the number, each at the same height in every cell.
class _Inside extends StatelessWidget {
  const _Inside({
    required this.feeling,
    required this.label,
    required this.count,
    required this.share,
    required this.named,
    required this.fill,
    required this.lively,
  });

  final FilmReaction feeling;
  final String label;
  final int count;
  final double share;
  final bool named;
  final AnimationController fill;
  final bool lively;

  static TextStyle _name(double size, Color color) =>
      HomeLook.text(size, weight: FontWeight.w500, color: color, height: 1.12);

  /// Free beside a name. It stands where the cell is widest.
  static const _edge = 2.0;

  /// A name can go on in a second line after a space or a hyphen.
  static final _joint = RegExp(r'(?<=[\s-])');

  /// The size and the lines for a name in [width]: one line if that takes
  /// little off its size, else two, and never a word cut in half.
  static (double, int) _fitted(String label, double width, double size,
      {required TextDirection direction, required TextScaler scaler}) {
    TextPainter laid(String words, double size, {double? within}) =>
        TextPainter(
          text: TextSpan(text: words, style: _name(size, HomeLook.ink)),
          textDirection: direction,
          textScaler: scaler,
          maxLines: within == null ? 1 : 2,
        )..layout(maxWidth: within ?? double.infinity);
    double wide(String words, double size) {
      final painter = laid(words, size);
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final parts = label.split(_joint);
    for (var s = size; s >= 9.5; s -= .5) {
      if (wide(label, s) <= width && (parts.length < 2 || s > size - 1)) {
        return (s, 1);
      }
      if (parts.length < 2 || s > size - 1) continue;
      if (parts.any((part) => wide(part.trimRight(), s) > width)) continue;
      final both = laid(label, s, within: width);
      final fits = !both.didExceedMaxLines;
      both.dispose();
      if (fits) return (s, 2);
    }
    return (9.5, math.min(parts.length, 2));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final Size(:width, :height) = constraints.biggest;
          final large = width >= 96;
          final face = width *
              (!named
                  ? .54
                  : large
                      ? .43
                      : .395);
          final top =
              !named ? (height - face) / 2 : height * (large ? .105 : .11);
          // The page's own scaler never goes under 12, which the longest
          // names need in the smallest cells.
          final scaler = TextScaler.linear(
              MediaQuery.textScalerOf(context).scale(20) / 20);
          final (size, lines) = _fitted(
            label,
            width - 2 * _edge,
            large ? 15 : 13,
            direction: Directionality.of(context),
            scaler: scaler,
          );
          Widget words(Color name, Color number) => Stack(
                children: [
                  Positioned(
                    // Two lines need the room there is for the number.
                    top: top + face + height * (lines == 1 ? .035 : .018),
                    left: _edge,
                    right: _edge,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      textScaler: scaler,
                      maxLines: lines,
                      softWrap: lines > 1,
                      overflow: TextOverflow.visible,
                      style: _name(size, name),
                    ),
                  ),
                  if (count > 0)
                    Positioned(
                      bottom: height * .065,
                      left: 0,
                      right: 0,
                      child: Text(
                        '$count',
                        textAlign: TextAlign.center,
                        textScaler: scaler,
                        style: HomeLook.text(12,
                            weight: FontWeight.w500,
                            height: 1.1,
                            color: number),
                      ),
                    ),
                ],
              );
          return AnimatedBuilder(
            animation: fill,
            builder: (context, icon) {
              final t = fill.value;
              // The honey has reached the face.
              final wet = const Interval(.45, .75).transform(t);
              final grown = Curves.easeOutBack
                  .transform(const Interval(.45, 1).transform(t));
              final hop = fill.status == AnimationStatus.forward
                  ? math.sin(math.pi * const Interval(.4, .95).transform(t))
                  : 0.0;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: top,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Transform.translate(
                        offset: Offset(0, -hop * height * .1),
                        child: Transform.scale(
                          scale: 1 + .14 * grown,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              if (wet > 0)
                                _Shade(
                                    feeling: feeling, size: face, depth: wet),
                              icon!,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (named)
                    Positioned.fill(
                      child: t == 0
                          ? words(HomeLook.ink, HomeLook.body)
                          : t == 1
                              ? words(
                                  Honey.ink, Honey.ink.withValues(alpha: .75))
                              // Each letter changes where the honey is.
                              : ShaderMask(
                                  blendMode: BlendMode.srcIn,
                                  shaderCallback: (rect) {
                                    final dry =
                                        (1 - _HoneyPainter.level(t, share))
                                            .clamp(0.0, 1.0);
                                    return LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      stops: [0, dry, dry, 1],
                                      colors: [
                                        HomeLook.ink,
                                        HomeLook.ink,
                                        Honey.ink,
                                        Honey.ink,
                                      ],
                                    ).createShader(rect);
                                  },
                                  child: words(Colors.white, Colors.white70),
                                ),
                    ),
                ],
              );
            },
            child: FeelingIcon(feeling: feeling, size: face, animate: lively),
          );
        },
      );
}

/// The shadow a face throws on the honey, in its own shape. Many faces are as
/// yellow as what they stand on.
class _Shade extends StatelessWidget {
  const _Shade({
    required this.feeling,
    required this.size,
    required this.depth,
  });

  final FilmReaction feeling;
  final double size;
  final double depth;

  @override
  Widget build(BuildContext context) => Transform.translate(
        offset: Offset(0, size * .075),
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(
              sigmaX: size * .065,
              sigmaY: size * .065,
              tileMode: TileMode.decal),
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(
              const Color(0xFF8A4300).withValues(alpha: .62 * depth),
              BlendMode.srcIn,
            ),
            child: reactionIcon(feeling, size: size),
          ),
        ),
      );
}

/// An empty cell and the honey in it.
class _HoneyPainter extends CustomPainter {
  _HoneyPainter({
    required this.fill,
    required this.stir,
    required this.arrive,
    required this.share,
    required this.index,
    required this.dark,
    required this.hovered,
  }) : super(repaint: Listenable.merge([fill, stir, arrive]));

  final Animation<double> fill;
  final Animation<double> stir;
  final Animation<double> arrive;
  final double share;
  final int index;
  final bool dark;
  final bool hovered;

  /// How high [part] of a cell's honey stands in it, both from 0 to 1. Its
  /// foot is narrow.
  static double _height(double part) {
    final p = part.clamp(0.0, 1.0);
    if (p <= 1 / 6) return math.sqrt(.375 * p);
    if (p >= 5 / 6) return 1 - math.sqrt(.375 * (1 - p));
    return .25 + .75 * (p - 1 / 6);
  }

  /// How much of the way to the top is done.
  static double _rise(double fill) => Curves.easeInOutCubic.transform(fill);

  /// Where the honey stands, from the bottom (0) to over the top.
  static double level(double fill, double share) =>
      lerpDouble(_height(share * .9), 1.1, _rise(fill))!;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final cell = hexagon(size);
    final chosen = _rise(fill.value);

    if (chosen > 0) {
      canvas.drawPath(
        cell,
        Paint()
          ..color = Honey.drop.withValues(alpha: (dark ? .32 : .5) * chosen)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * .11),
      );
    }

    // Hollow: darker in the middle than at its walls.
    canvas.drawPath(
      cell,
      Paint()
        ..shader = RadialGradient(
          radius: .62,
          stops: const [.25, 1],
          colors: dark
              ? [
                  Color(hovered ? 0xFF262624 : 0xFF1C1C1A),
                  Color(hovered ? 0xFF3A3936 : 0xFF2D2C2A),
                ]
              : [
                  Color(hovered ? 0xFFFFFDF8 : 0xFFF8F6F1),
                  Color(hovered ? 0xFFEFE8D8 : 0xFFEAE5DA),
                ],
        ).createShader(rect),
    );

    // One cell after the other.
    final wait = (index % 7) * .07;
    final risen = Curves.easeOutCubic
        .transform(((arrive.value - wait) / (1 - wait)).clamp(0.0, 1.0));
    final rest = _height(share * .9) * risen;
    final level = lerpDouble(rest, 1.1, chosen)!;
    if (level <= .01) return;

    final moving = stir.value < 1;
    final energy = moving ? math.pow(1 - stir.value, 2).toDouble() : 0.0;
    final rising = arrive.value > 0 && arrive.value < 1 ? 1 - risen : 0.0;
    final swell = size.height * (.012 + .065 * energy + .03 * rising);
    final phase = index * .9 + (stir.value * 3.1 + arrive.value * 1.4);
    final top = size.height * (1 - level);
    double surface(double x) {
      final along = x / size.width * 2 * math.pi;
      return top +
          swell * math.sin(along * 1.05 + phase * 2 * math.pi) +
          swell * .5 * math.sin(along * 1.9 - phase * 1.5 * math.pi);
    }

    final line = Path()..moveTo(-2, surface(-2));
    for (var x = 2.0; x <= size.width + 2; x += 4) {
      line.lineTo(x, surface(x));
    }
    final body = Path.from(line)
      ..lineTo(size.width + 4, size.height + 4)
      ..lineTo(-4, size.height + 4)
      ..close();

    // Bright from the first moment; only its height takes time.
    final bright = const Interval(0, .28).transform(fill.value);
    final trace = Honey.trace;
    final full = Honey.full;
    canvas
      ..save()
      ..clipPath(cell)
      ..drawPath(
        body,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              for (var i = 0; i < full.length; i++)
                Color.lerp(trace[i], full[i], bright)!,
            ],
            stops: const [0, .5, 1],
          ).createShader(rect),
      )
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = const Color(0xFFFFF0BF)
              .withValues(alpha: lerpDouble(dark ? .38 : .9, .95, bright)!),
      );
    if (chosen > 0) _shine(canvas, size, cell, chosen);
    canvas.restore();
  }

  /// Full, it bulges a little: light along its upper edge, shade at its foot.
  void _shine(Canvas canvas, Size size, Path cell, double chosen) {
    final rect = Offset.zero & size;
    canvas.drawPath(
      cell,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .1
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * .035)
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: .6 * chosen),
            Colors.white.withValues(alpha: 0),
            const Color(0xFFC06E00)
                .withValues(alpha: (dark ? .45 : .22) * chosen),
          ],
          stops: const [0, .45, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_HoneyPainter old) =>
      old.share != share ||
      old.dark != dark ||
      old.hovered != hovered ||
      old.fill != fill;
}

/// What goes over a cell: drops that fly off when it is filled, and the ring
/// of the keyboard.
class _OverPainter extends CustomPainter {
  _OverPainter({
    required this.stir,
    required this.splash,
    required this.focused,
  }) : super(repaint: stir);

  final Animation<double> stir;
  final bool splash;
  final bool focused;

  /// Where each drop goes and how big it is.
  static const _drops = [
    (-1.05, .9, 1.0),
    (-.62, 1.25, .7),
    (-.28, 1.0, 1.15),
    (.1, 1.35, .75),
    (.42, 1.05, 1.0),
    (.78, 1.2, .65),
    (1.12, .85, .9),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (focused) {
      canvas.drawPath(
        hexagon(size + const Offset(7, 8)).shift(const Offset(-3.5, -4)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = HomeLook.accent,
      );
    }
    final t = ((stir.value - .2) / .5).clamp(0.0, 1.0);
    if (!splash || t <= 0 || t >= 1) return;
    final unit = size.width;
    for (final (way, speed, big) in _drops) {
      final at = Offset(
        unit / 2 + way * unit * .62 * t,
        size.height * .2 - speed * unit * .85 * t + unit * 1.15 * t * t,
      );
      canvas.drawCircle(
        at,
        unit * .04 * big * (1 - t * .55),
        Paint()..color = Honey.drop.withValues(alpha: 1 - t * t),
      );
    }
  }

  @override
  bool shouldRepaint(_OverPainter old) =>
      old.splash != splash || old.focused != focused;
}

/// The bee that lives here. It looks over the second row, from the free half
/// cell at the end of the first, at the cell one points at.
class _Bee extends StatefulWidget {
  const _Bee({
    required this.layout,
    required this.direction,
    required this.pointed,
    required this.filled,
  });

  final CombLayout layout;
  final TextDirection direction;
  final ValueListenable<int?> pointed;

  /// How many cells the viewer has; it enjoys each one.
  final int filled;

  static double _size(CombLayout layout) => layout.pitch * .47;

  /// The middle of it. Its chin is behind the cell under it.
  static Offset home(CombLayout layout, TextDirection direction) {
    final under = layout.topLeft(layout.across * 2 - 1, direction);
    final side = direction == TextDirection.ltr ? .76 : .24;
    return under +
        Offset(layout.cell.width * side,
            layout.cell.height * .125 - _size(layout) * .29);
  }

  @override
  State<_Bee> createState() => _BeeState();
}

class _BeeState extends State<_Bee> {
  bool _enjoys = false;
  Timer? _again;

  @override
  void didUpdateWidget(_Bee old) {
    super.didUpdateWidget(old);
    if (widget.filled <= old.filled) return;
    _again?.cancel();
    _enjoys = true;
    _again = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _enjoys = false);
    });
  }

  @override
  void dispose() {
    _again?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Center(
          child: IosPop(
            on: widget.filled,
            child: ValueListenableBuilder(
              valueListenable: widget.pointed,
              builder: (context, index, _) {
                final way = index == null
                    ? const Offset(-.5, .4)
                    : widget.layout.center(index, widget.direction) -
                        _Bee.home(widget.layout, widget.direction);
                return BeeFace(
                  size: _Bee._size(widget.layout),
                  color: HomeLook.ink,
                  eyeColor: HomeLook.card,
                  eyes: _enjoys ? BeeEyes.shut : BeeEyes.open,
                  look: way / math.max(1, way.distance),
                );
              },
            ),
          ),
        ),
      );
}

/// How many of the viewer's feelings are taken: three small cells that fill
/// one after the other.
class FeelingTally extends StatelessWidget {
  const FeelingTally({super.key, required this.picked});

  final int picked;

  // No taller than the title it stands beside.
  static const _cell = Size(19, 21.94);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const most = MovieReviewSummary.maxFeelings;
    return Semantics(
      label: picked == 0
          ? l10n.filmFeelingsHint
          : l10n.filmFeelingsCount('$picked'),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < most; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            TweenAnimationBuilder<double>(
              tween: Tween(end: i < picked ? 1 : 0),
              duration:
                  motionDuration(context, const Duration(milliseconds: 620)),
              curve: Curves.easeInOutCubic,
              builder: (context, t, _) => Transform.scale(
                scale: 1 + .22 * math.sin(math.pi * t),
                child: CustomPaint(
                  size: _cell,
                  painter: _TallyPainter(
                    t,
                    dark: Theme.of(context).brightness == Brightness.dark,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TallyPainter extends CustomPainter {
  const _TallyPainter(this.level, {required this.dark});

  final double level;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = hexagon(size, corner: 4);
    canvas.drawPath(
        cell, Paint()..color = Color(dark ? 0xFF2D2C2A : 0xFFEAE5DA));
    if (level <= 0) return;
    final rect = Offset.zero & size;
    canvas
      ..save()
      ..clipPath(cell)
      ..drawRect(
        Rect.fromLTRB(0, size.height * (1 - level), size.width, size.height),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: Honey.full,
          ).createShader(rect),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_TallyPainter old) =>
      old.level != level || old.dark != dark;
}
