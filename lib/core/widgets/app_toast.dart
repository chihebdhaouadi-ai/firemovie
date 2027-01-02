import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../ios_motion.dart';
import '../layout/window_size.dart';
import '../motion.dart';
import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/home_look.dart';
import '../theme/ios_icons.dart';
import 'ios_glass.dart';

/// What a message is about; it gives the mark its colour and, when none is
/// asked for, its icon.
enum ToastKind {
  /// Something was added, saved or sent.
  done(BootstrapIcons.check_lg),

  /// Something was taken away.
  removed(BootstrapIcons.dash_lg),

  /// Good to know; nothing changed.
  info(BootstrapIcons.info_lg),

  /// It did not work.
  failed(BootstrapIcons.exclamation_lg);

  const ToastKind(this.icon);

  final IconData icon;
}

/// The one button a message can have: Undo, Try again.
class ToastAction {
  const ToastAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
}

/// The small messages that answer an action. Each takes the place of the one
/// before it, so they never queue up.
extension AppToasts on ScaffoldMessengerState {
  /// "It is done": added, saved, sent.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> toast(
    String text, {
    ToastKind kind = ToastKind.done,
    IconData? icon,
    ToastAction? action,
  }) {
    hideCurrentSnackBar();
    return showSnackBar(appToast(text, kind: kind, icon: icon, action: action));
  }

  void toastRemoved(String text, {IconData? icon}) =>
      toast(text, kind: ToastKind.removed, icon: icon);

  void toastInfo(String text, {IconData? icon}) =>
      toast(text, kind: ToastKind.info, icon: icon);

  /// A take or a list put with the saved ones, or taken from them.
  void toastSaved(String text, {required bool saved}) => toast(text,
      kind: saved ? ToastKind.done : ToastKind.removed,
      icon: saved ? BootstrapIcons.bookmark_fill : BootstrapIcons.bookmark);

  void toastFailed(String text) => toast(text, kind: ToastKind.failed);
}

/// A capsule of glass, as wide as its words: a mark, the words and perhaps a
/// button.
SnackBar appToast(
  String text, {
  ToastKind kind = ToastKind.done,
  IconData? icon,
  ToastAction? action,
}) =>
    toastBar(
      length: action == null ? _readingTime(text) : toastActionTime,
      action: action,
      mark: ToastMark(kind: kind, icon: icon),
      child: Builder(
        builder: (context) => Text(
          text,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: HomeLook.text(15,
              weight: FontWeight.w500, color: HomeLook.ink, height: 1.3),
        ),
      ),
    );

/// How long a message with a button stays: time to read it and to change
/// one's mind.
const toastActionTime = Duration(seconds: 5);

/// Longer words stay longer.
Duration _readingTime(String text) =>
    Duration(milliseconds: (1800 + 50 * text.length).clamp(2800, 6000));

/// The message itself; [appToast] and the film's own message fill it.
///
/// It is a [SnackBar] so that it follows the person from page to page, but
/// all that is seen of it is [_ToastBody]. It keeps its own time, to wait
/// while the mouse or a finger is on it.
SnackBar toastBar({
  required Widget mark,
  required Widget child,
  required Duration length,
  ToastAction? action,
  VoidCallback? onVisible,
}) {
  final clock = _ToastClock(length);
  return SnackBar(
    content: _ToastBody(clock: clock, mark: mark, action: action, child: child),
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    elevation: 0,
    padding: EdgeInsets.zero,
    shape: const RoundedRectangleBorder(),
    // The shadow falls outside.
    clipBehavior: Clip.none,
    hitTestBehavior: HitTestBehavior.deferToChild,
    showCloseIcon: false,
    persist: true,
    onVisible: () {
      clock.start();
      onVisible?.call();
    },
  );
}

/// The time a message has left. One for all the pages that show it, since a
/// message is there on each page of the stack.
class _ToastClock extends ChangeNotifier {
  _ToastClock(this.length) : left = length;

  static const _step = Duration(milliseconds: 100);

  final Duration length;
  Duration left;
  bool started = false;
  bool _held = false;
  int _shown = 0;
  Timer? _timer;
  ScaffoldMessengerState? messenger;

  /// For those who move through the page with a screen reader: a button must
  /// not run away from them.
  bool waits = false;

  bool get running => _timer != null;

  void attach() {
    _shown++;
    _tick();
  }

  void detach() {
    _shown--;
    _tick();
  }

  void start() {
    if (started) return;
    started = true;
    _tick();
  }

  void hold(bool held) {
    if (_held == held) return;
    _held = held;
    _tick();
  }

  void _tick() {
    final run = started && !_held && !waits && _shown > 0;
    if (run == running) return;
    if (run) {
      _timer = Timer.periodic(_step, (_) {
        left -= _step;
        if (left > Duration.zero) return;
        _timer?.cancel();
        _timer = null;
        messenger?.hideCurrentSnackBar(reason: SnackBarClosedReason.timeout);
      });
    } else {
      _timer?.cancel();
      _timer = null;
    }
    if (_shown > 0) notifyListeners();
  }
}

class _ToastBody extends StatefulWidget {
  const _ToastBody({
    required this.clock,
    required this.mark,
    required this.child,
    this.action,
  });

  final _ToastClock clock;
  final Widget mark;
  final Widget child;
  final ToastAction? action;

  @override
  State<_ToastBody> createState() => _ToastBodyState();
}

class _ToastBodyState extends State<_ToastBody> with TickerProviderStateMixin {
  late final _in =
      AnimationController(vsync: this, duration: IosMotion.enter, value: 1);
  late final _arrived = CurvedAnimation(parent: _in, curve: IosMotion.spring);

  /// The part of the time that is left, for the button that empties.
  late final _left = AnimationController(vsync: this, value: 1);

  bool _ready = false;
  bool _hovered = false;
  bool _touched = false;

  _ToastClock get _clock => widget.clock;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _clock.messenger = ScaffoldMessenger.maybeOf(context);
    if (_ready) return;
    _ready = true;
    _clock
      ..waits =
          widget.action != null && MediaQuery.accessibleNavigationOf(context)
      ..addListener(_follow)
      ..attach();
    // On a page opened while the message is up, it is simply there.
    if (!_clock.started && motionEnabled(context)) _in.forward(from: 0);
    _follow();
  }

  void _follow() {
    if (widget.action == null || !motionEnabled(context)) return;
    _left.value = _clock.left.inMilliseconds / _clock.length.inMilliseconds;
    if (_clock.running) {
      _left.animateTo(0, duration: _clock.left);
    }
  }

  void _hold() => _clock.hold(_hovered || _touched);

  void _close(SnackBarClosedReason reason) =>
      _clock.messenger?.hideCurrentSnackBar(reason: reason);

  @override
  void dispose() {
    _clock
      ..removeListener(_follow)
      ..detach();
    _arrived.dispose();
    _in.dispose();
    _left.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = widget.action;
    final closable = action != null &&
        (MediaQuery.sizeOf(context).width >= 640 ||
            MediaQuery.accessibleNavigationOf(context));
    return AnimatedBuilder(
      animation: _arrived,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, 22 * (1 - _arrived.value)),
        child: Transform.scale(
          scale: .92 + .08 * _arrived.value,
          child: child,
        ),
      ),
      child: Align(
        heightFactor: 1,
        child: MouseRegion(
          key: const ValueKey('app-toast'),
          onEnter: (_) {
            _hovered = true;
            _hold();
          },
          onExit: (_) {
            _hovered = false;
            _hold();
          },
          child: Listener(
            onPointerDown: (_) {
              _touched = true;
              _hold();
            },
            onPointerUp: (_) {
              _touched = false;
              _hold();
            },
            onPointerCancel: (_) {
              _touched = false;
              _hold();
            },
            child: GlassSurface(
              radius: 26,
              dense: true,
              // A shade above the cards it floats over.
              child: ColoredBox(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0x0FFFFFFF)
                    : Colors.transparent,
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                      12, 10, action == null ? 20 : (closable ? 6 : 10), 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: AnimatedBuilder(
                          animation: _in,
                          builder: (context, child) => Transform.scale(
                            scale: _pop.transform(_in.value),
                            child: child,
                          ),
                          child: widget.mark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(child: widget.child),
                      if (action != null) ...[
                        const SizedBox(width: 14),
                        _ActionButton(
                          label: action.label,
                          left: _left,
                          onPressed: () {
                            action.onPressed();
                            _close(SnackBarClosedReason.action);
                          },
                        ),
                      ],
                      if (closable)
                        IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .closeButtonTooltip,
                          onPressed: () => _close(SnackBarClosedReason.dismiss),
                          constraints:
                              const BoxConstraints(minWidth: 40, minHeight: 40),
                          padding: EdgeInsets.zero,
                          iconSize: 14,
                          color: HomeLook.muted,
                          icon: Icon(platformIcon(context, AppIcons.close)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The mark comes a little after its capsule.
  static final _pop = Tween<double>(begin: .5, end: 1).chain(CurveTween(
      curve: const Interval(.15, 1, curve: SpringCurve(bounce: .35))));
}

/// A capsule that empties while time runs out, so it is clear how long there
/// is to press it.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.left,
    required this.onPressed,
  });

  final String label;
  final Animation<double> left;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: HomeLook.fill)),
            Positioned.fill(
              child: AnimatedBuilder(
                animation: left,
                builder: (context, _) => FractionallySizedBox(
                  key: const ValueKey('app-toast-time'),
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: left.value,
                  child: ColoredBox(color: HomeLook.fill),
                ),
              ),
            ),
            TextButton(
              onPressed: onPressed,
              style: TextButton.styleFrom(
                foregroundColor: HomeLook.ink,
                minimumSize: const Size(56, 36),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.standard,
                shape: const StadiumBorder(),
                textStyle: HomeLook.text(14, weight: FontWeight.w500),
              ),
              child: Text(label, maxLines: 1),
            ),
          ],
        ),
      );
}

/// The round mark in front of the words.
class ToastMark extends StatelessWidget {
  const ToastMark({
    super.key,
    required this.kind,
    this.icon,
    this.size = 30,
    this.edge,
  });

  final ToastKind kind;
  final IconData? icon;
  final double size;

  /// A ring around it, where it stands on a picture.
  final Color? edge;

  @override
  Widget build(BuildContext context) {
    final error = AppPalette.of(context).error;
    // On a picture nothing may shine through.
    final solid = edge != null;
    final (ground, ink) = switch (kind) {
      ToastKind.done => (HomeLook.accent, HomeLook.onAccent),
      ToastKind.failed => (error.withValues(alpha: .18), error),
      _ => (solid ? HomeLook.soft : HomeLook.fill, HomeLook.ink),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ground,
        shape: BoxShape.circle,
        border: edge == null ? null : Border.all(color: edge!, width: 2),
      ),
      child: Icon(
        platformIcon(context, icon ?? kind.icon),
        size: size * (solid ? .5 : .53),
        color: ink,
      ),
    );
  }
}

/// Where messages go: near the bottom, at a readable width on wide windows
/// and in the middle of the page, which is what is left beside a panel as wide
/// as [side]. Never on a [ToastFloor].
class ToastWidth extends StatelessWidget {
  const ToastWidth({super.key, this.side = 0, required this.child});

  final double side;
  final Widget child;

  static const _width = 480.0;

  @override
  Widget build(BuildContext context) {
    final wide = WindowSizeClass.of(context).hasSideNav;
    final page = MediaQuery.sizeOf(context).width - side;
    final gap = wide ? (page - _width).clamp(32.0, double.infinity) / 2 : 15.0;
    // The page keeps messages off the home bar by itself.
    final bar = MediaQuery.paddingOf(context).bottom;
    return ValueListenableBuilder<double>(
      valueListenable: ToastFloor._height,
      builder: (context, floor, child) => SnackBarTheme(
        data: Theme.of(context).snackBarTheme.copyWith(
              insetPadding: EdgeInsetsDirectional.fromSTEB(
                wide ? side + gap : gap,
                5,
                gap,
                (wide ? 24 : 10) + (floor - bar).clamp(0.0, double.infinity),
              ).resolve(Directionality.of(context)),
            ),
        child: child!,
      ),
      child: child,
    );
  }
}

/// What stands at the bottom of a page and has to stay free, such as the field
/// one writes in: messages go above it while it is on show.
class ToastFloor extends StatefulWidget {
  const ToastFloor({super.key, required this.child});

  final Widget child;

  static final _height = ValueNotifier<double>(0);
  static final _shown = <State, double>{};

  static void _tell(State floor, double? height) {
    if (height == null) {
      _shown.remove(floor);
    } else {
      _shown[floor] = height;
    }
    _height.value =
        _shown.values.fold(0, (most, one) => one > most ? one : most);
  }

  @override
  State<ToastFloor> createState() => _ToastFloorState();
}

class _ToastFloorState extends State<ToastFloor> {
  double _mine = 0;
  bool _visible = true;
  bool _asked = false;

  /// After the frame: whoever listens is above this, and built already.
  void _tellSoon() {
    if (_asked) return;
    _asked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _asked = false;
      if (mounted) ToastFloor._tell(this, _visible ? _mine : null);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off under a page that covers this one and in a tab that is not open.
    _visible = TickerMode.valuesOf(context).enabled;
    _tellSoon();
  }

  @override
  void dispose() {
    WidgetsBinding.instance
        .addPostFrameCallback((_) => ToastFloor._tell(this, null));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Measured(
        onHeight: (height) {
          _mine = height;
          _tellSoon();
        },
        child: widget.child,
      );
}

/// Says how tall [child] is, each time that changes.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onHeight, super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasured(onHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasured box) =>
      box.onHeight = onHeight;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this.onHeight);

  ValueChanged<double> onHeight;
  double? _last;

  @override
  void performLayout() {
    super.performLayout();
    if (size.height == _last) return;
    _last = size.height;
    onHeight(size.height);
  }
}
