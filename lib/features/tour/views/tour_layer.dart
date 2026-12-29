import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/app_locale.dart';
import '../../../core/l10n_context.dart';
import '../../../core/motion.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/brand.dart';
import '../../../l10n/app_localizations.dart';
import '../data/tour_checks.dart';
import '../data/tour_reviews.dart';
import 'tour_bee.dart';

/// Pages the tour can open while the bee talks.
enum TourPlace { explore, inbox, profile, collections }

const _languages = {
  'en': 'English',
  'fr': 'Français',
  'de': 'Deutsch',
  'es': 'Español',
  'pt': 'Português',
  'ru': 'Русский',
  'ar': 'العربية',
  'ja': '日本語',
  'ko': '한국어',
};

const _faces = ['😴', '🙂', '😍', '🤩'];

/// Who the last task asks to be friends with.
const tourFriend =
    String.fromEnvironment('TOUR_FRIEND', defaultValue: 'camper');

/// A task the person does themself before the bee goes on.
enum _Quest { watchlist, openChallenges, join, watched, friend }

/// One thing the bee says, lighting the first of [targets] on screen.
class _Stop {
  const _Stop(this.targets, this.say, this.more,
      {this.place, this.quest, this.done, this.members = false});

  /// Names of `ValueKey`s, the most specific first.
  final List<String> targets;
  final String Function(AppLocalizations) say;

  /// The second explanation, or a task's hint.
  final String Function(AppLocalizations) more;

  /// The page to open on arrival; null stays where the person is.
  final TourPlace? place;
  final _Quest? quest;
  final String Function(AppLocalizations)? done;

  /// Only someone signed in has what it points at.
  final bool members;
}

const _searching = ['search-panel', 'tour-search'];

final _allStops = <_Stop>[
  _Stop(['tour-nav-explore'], (l) => l.tourExploreSay, (l) => l.tourExploreMore,
      place: TourPlace.explore),
  _Stop(['tour-compose'], (l) => l.tourComposeSay, (l) => l.tourComposeMore,
      members: true),
  _Stop(['tour-search'], (l) => l.tourSearchSay, (l) => l.tourSearchMore),
  _Stop(['film-watchlist', ..._searching], (l) => l.tourWatchTask,
      (l) => l.tourWatchHint,
      quest: _Quest.watchlist, done: (l) => l.tourWatchDone, members: true),
  _Stop(['calm-profile'], (l) => l.tourListsSay, (l) => l.tourListsMore,
      place: TourPlace.profile, members: true),
  _Stop(['tour-nav-collections'], (l) => l.tourOpenTask, (l) => l.tourOpenHint,
      quest: _Quest.openChallenges, done: (l) => l.tourOpenDone, members: true),
  _Stop(['challenge-join', 'tour-sagas'], (l) => l.tourJoinTask,
      (l) => l.tourJoinHint,
      place: TourPlace.collections,
      quest: _Quest.join,
      done: (l) => l.tourJoinDone,
      members: true),
  _Stop(['tour-films'], (l) => l.tourPretendTask, (l) => l.tourPretendHint,
      quest: _Quest.watched, done: (l) => l.tourPretendDone, members: true),
  _Stop(['tour-track'], (l) => l.tourTrackSay, (l) => l.tourTrackMore,
      members: true),
  _Stop(['tour-add-friend', ..._searching], (l) => l.tourFriendTask(tourFriend),
      (l) => l.tourFriendHint(tourFriend),
      place: TourPlace.explore,
      quest: _Quest.friend,
      done: (l) => l.tourFriendDone(tourFriend),
      members: true),
  _Stop(['tour-nav-inbox'], (l) => l.tourInboxSay, (l) => l.tourInboxMore,
      place: TourPlace.inbox, members: true),
  _Stop(['calm-notifications'], (l) => l.tourBellSay, (l) => l.tourBellMore,
      place: TourPlace.explore, members: true),
  _Stop(['calm-post'], (l) => l.tourPostSay, (l) => l.tourPostMore,
      members: true),
  _Stop(['calm-theme'], (l) => l.tourThemeSay, (l) => l.tourThemeMore),
  _Stop(['calm-profile'], (l) => l.tourProfileSay, (l) => l.tourProfileMore,
      members: true),
];

enum _Phase { hidden, language, welcome, stop, trip, better, friend, bye }

/// The bee's guided tour over [child]. It opens by itself the first time and
/// waits as a small bee afterwards.
class TourLayer extends StatefulWidget {
  const TourLayer({
    super.key,
    required this.onOpen,
    required this.child,
    this.signedIn = true,
    this.tucked = false,
    this.address,
    this.checks,
    this.reviews,
  });

  /// Guests get the explanations only: tasks need an account.
  final bool signedIn;

  /// Keeps the waiting bee away where its corner is taken, such as by the
  /// Send button of a chat.
  final bool tucked;

  /// The address of the page open over Home, if any.
  final String? Function()? address;

  /// What tells the bee a task is done; the API when left out.
  final TourChecks? checks;

  /// Where the answers go; the API when left out.
  final TourReviews? reviews;

  /// Shows the page the next stop is about.
  final void Function(TourPlace place) onOpen;
  final Widget child;

  static const seenKey = 'tour_seen';
  static const answersKey = 'tour_answers';
  static const invitedKey = 'tour_invited';

  /// Set at start, before the app rewrites its address.
  static bool arrivedByInvite = false;

  /// Whether [link] is the one friends are sent: `?tour=invite`.
  static bool isInvite(Uri link) => link.queryParameters['tour'] == 'invite';

  @override
  State<TourLayer> createState() => _TourLayerState();
}

class _TourLayerState extends State<TourLayer> {
  _Phase _phase = _Phase.hidden;

  /// Everyone else never sees the bee.
  bool _invited = false;
  int _stop = 0;
  bool _toldMore = false;
  Rect? _hole;
  Timer? _follow;
  bool _talking = false;

  String? _trip;
  String? _friend;
  bool _copied = false;
  final _better = TextEditingController();

  /// The spotlight is measured from here.
  final _layer = GlobalKey();

  late final TourChecks _checks = widget.checks ?? ApiTourChecks();
  Timer? _watch;
  late final TourReviews _reviews = widget.reviews ?? ApiTourReviews();

  /// Null while the answers are on their way.
  bool? _sent;

  /// The task of this stop is done.
  bool _done = false;

  /// Only the bee shows, out of the way of a task.
  bool _folded = false;

  List<_Stop> get _stops => [
        for (final stop in _allStops)
          if (widget.signedIn || !stop.members) stop,
      ];

  @override
  void initState() {
    super.initState();
    unawaited(_startFirstTime());
  }

  Future<void> _startFirstTime() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // The tour is for invited people only; once is enough to be one.
      if (TourLayer.arrivedByInvite) {
        await prefs.setBool(TourLayer.invitedKey, true);
      }
      final invited = TourLayer.arrivedByInvite ||
          (prefs.getBool(TourLayer.invitedKey) ?? false);
      if (!invited || !mounted) return;
      setState(() => _invited = true);
      if (prefs.getBool(TourLayer.seenKey) ?? false) return;
      // Let the page arrive before the bee does.
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (mounted) _show(_Phase.language);
    } on Exception {
      // Without storage the link still brings the little bee.
      if (mounted && TourLayer.arrivedByInvite) {
        setState(() => _invited = true);
      }
    }
  }

  @override
  void dispose() {
    _follow?.cancel();
    _watch?.cancel();
    _better.dispose();
    super.dispose();
  }

  void _show(_Phase phase) {
    setState(() {
      _phase = phase;
      _copied = false;
      if (phase != _Phase.stop) _hole = null;
    });
    if (phase != _Phase.stop) {
      _follow?.cancel();
      _follow = null;
      _watch?.cancel();
    }
  }

  void _goTo(int stop) {
    final stops = _stops;
    if (stop >= stops.length) {
      widget.onOpen(TourPlace.explore);
      return _show(_Phase.trip);
    }
    if (stop < 0) return _show(_Phase.welcome);
    final place = stops[stop].place;
    if (place != null) widget.onOpen(place);
    setState(() {
      _phase = _Phase.stop;
      _stop = stop;
      _toldMore = false;
      _done = false;
      _folded = false;
    });
    Element? revealed;
    // Pages load in their own time: keep the light on the right place.
    void look() {
      if (!mounted || _phase != _Phase.stop) return;
      Element? element;
      if (!_done) {
        for (final target in stops[stop].targets) {
          element = _find(target);
          if (element != null) break;
        }
      }
      if (element != null && !identical(element, revealed)) {
        revealed = element;
        unawaited(Scrollable.ensureVisible(element,
            alignment: .35,
            duration: calmMotion(const Duration(milliseconds: 350))));
      }
      final rect = element == null ? null : _rectOf(element);
      if (rect != _hole) setState(() => _hole = rect);
    }

    _follow?.cancel();
    _follow = Timer.periodic(const Duration(milliseconds: 200), (_) => look());
    WidgetsBinding.instance.addPostFrameCallback((_) => look());
    _watchTask(stops[stop].quest);
  }

  /// Looks now and then whether the person did what was asked.
  void _watchTask(_Quest? quest) {
    _watch?.cancel();
    if (quest == null) return;
    final stop = _stop;
    bool stale() => !mounted || _phase != _Phase.stop || _stop != stop;
    Set<String>? films;
    SagaProgress? sagas;
    var busy = false;
    Future<void> check() async {
      if (busy || _done || stale()) return;
      busy = true;
      try {
        final done = switch (quest) {
          _Quest.openChallenges => switch (widget.address?.call()) {
              final at? => at.startsWith('/challenge/') || at == '/collections',
              null => false,
            },
          _Quest.watchlist => await () async {
              final now = await _checks.watchlist();
              final before = films ??= now;
              return now.difference(before).isNotEmpty;
            }(),
          _Quest.join => await () async {
              final now = await _checks.sagas();
              return now.joined > (sagas ??= now).joined;
            }(),
          _Quest.watched => await () async {
              final now = await _checks.sagas();
              return now.watched > (sagas ??= now).watched;
            }(),
          _Quest.friend => await _checks.askedToBeFriends(tourFriend),
        };
        if (done && !stale()) {
          _watch?.cancel();
          setState(() {
            _done = true;
            _folded = false;
            _toldMore = false;
            _hole = null;
          });
        }
      } on Exception {
        // Try again in a moment; the person can also skip.
      } finally {
        busy = false;
      }
    }

    _watch =
        Timer.periodic(const Duration(seconds: 2), (_) => unawaited(check()));
    unawaited(check());
  }

  /// The widget on screen keyed `ValueKey(name)`, the one on top if several.
  Element? _find(String name) {
    final key = ValueKey<String>(name);
    Element? found;
    void visit(Element element) {
      if (element.widget.key == key) found = element;
      // Skips pages and tabs that are kept alive but not shown.
      element.debugVisitOnstageChildren(visit);
    }

    context.visitChildElements(visit);
    return found;
  }

  Rect? _rectOf(Element element) {
    final box = element.findRenderObject();
    final layer = _layer.currentContext?.findRenderObject();
    if (box is! RenderBox || layer is! RenderBox || !box.hasSize) return null;
    final rect = box.localToGlobal(Offset.zero, ancestor: layer) & box.size;
    final visible = rect.inflate(8).intersect(Offset.zero & layer.size);
    return visible.width <= 0 || visible.height <= 0 ? null : visible;
  }

  Future<void> _finish() async {
    _show(_Phase.hidden);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(TourLayer.seenKey, true);
    } on Exception {
      // It will offer itself again.
    }
  }

  String _answers() => [
        'BFilm (${Localizations.localeOf(context).languageCode})',
        '${context.l10n.tourAskTrip} ${_trip ?? '-'}',
        '${context.l10n.tourAskBetter} ${_better.text.trim()}',
        '${context.l10n.tourAskFriend} ${_friend ?? '-'}',
      ].join('\n');

  Future<void> _sendAnswers() async {
    final answers = _answers();
    final language = Localizations.localeOf(context).languageCode;
    final l = context.l10n;
    final rating = _faces.indexOf(_trip ?? '') + 1;
    final invite = _friend == l.tourYes
        ? 'yes'
        : _friend == l.tourMaybe
            ? 'maybe'
            : 'not_yet';
    _sent = null;
    _show(_Phase.bye);
    var sent = true;
    try {
      await _reviews.send(
        // Someone who skipped the faces is counted as content.
        rating: rating == 0 ? 2 : rating,
        improve: _better.text.trim(),
        wouldInvite: invite,
        language: language,
      );
    } on Exception {
      sent = false;
    }
    if (mounted) setState(() => _sent = sent);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(TourLayer.answersKey, answers);
    } on Exception {
      // Copying still works.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: _layer,
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_phase != _Phase.hidden)
          _tour(context)
        else if (_invited && !widget.tucked)
          _recall(context),
      ],
    );
  }

  Widget _recall(BuildContext context) => PositionedDirectional(
        end: 18,
        // Above the phone's bottom bar.
        bottom: MediaQuery.sizeOf(context).width < 600 ? 96 : 22,
        child: Tooltip(
          message: context.l10n.tourReplay,
          child: Semantics(
            button: true,
            label: context.l10n.tourReplay,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                key: const ValueKey('tour-replay'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _show(_Phase.language),
                child: const TourBee(size: 64),
              ),
            ),
          ),
        ),
      );

  Widget _tour(BuildContext context) {
    final task = _phase == _Phase.stop && _stops[_stop].quest != null;
    return Positioned.fill(
      child: Material(
        type: MaterialType.transparency,
        child: LayoutBuilder(builder: (context, constraints) {
          final size = constraints.biggest;
          final place = _Place.around(_hole, size, task: task, done: _done);
          final duration = calmMotion(const Duration(milliseconds: 650));
          final veil = _Lights(
            hole: _hole,
            duration: duration,
            // A task needs the page: dim it less, and not at all when there
            // is nothing to point at.
            shade: !task
                ? .72
                : _hole == null
                    ? 0
                    : .5,
          );
          return Stack(
            children: [
              Positioned.fill(
                child: task
                    ? IgnorePointer(child: veil)
                    // Explaining: the page takes no taps.
                    : GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {},
                        child: veil,
                      ),
              ),
              _Hop(
                to: place.spot,
                duration: duration,
                width: place.width,
                height: place.height,
                above: place.above,
                centered: place.centered,
                bee: GestureDetector(
                  key: const ValueKey('tour-bee'),
                  onTap: _folded ? () => setState(() => _folded = false) : null,
                  child: TourBee(
                    size: _folded ? 72 : place.beeSize,
                    talking: _talking,
                    look: place.look,
                  ),
                ),
                bubble: _folded ? const SizedBox.shrink() : _bubble(context),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _bubble(BuildContext context) {
    final l = context.l10n;
    return Container(
      key: const ValueKey('tour-bubble'),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: HomeLook.background,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: HomeLook.line),
        boxShadow: const [
          BoxShadow(
              color: Color(0x55000000), blurRadius: 34, offset: Offset(0, 12)),
        ],
      ),
      child: SingleChildScrollView(
        child: DefaultTextStyle.merge(
          style: HomeLook.text(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: switch (_phase) {
              _Phase.language => [
                  _say(l.tourPick),
                  _replies([
                    for (final MapEntry(:key, :value) in _languages.entries)
                      _Reply(value, () async {
                        await AppLocale.select(Locale(key));
                        if (mounted) _show(_Phase.welcome);
                      }, id: 'tour-lang-$key'),
                  ]),
                  _replies([_Reply(l.tourSkipAll, _finish, quiet: true)]),
                ],
              _Phase.welcome => [
                  Text(l.tourWelcome,
                      style: HomeLook.text(20, weight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  _say(l.tourAbout),
                  if (!widget.signedIn) _say(l.tourGuest),
                  _replies([
                    _Reply(l.tourStart, () => _goTo(0),
                        strong: true, id: 'tour-start'),
                    _Reply(l.tourSkipAll, _finish, quiet: true),
                  ]),
                ],
              _Phase.stop => _stopWords(l),
              _Phase.trip => [
                  _say(l.tourAskTrip),
                  _replies([
                    for (final face in _faces)
                      _Reply(face, () {
                        _trip = face;
                        _show(_Phase.better);
                      }, id: 'tour-face-$face'),
                  ]),
                ],
              _Phase.better => [
                  _say(l.tourAskBetter),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(l.tourSendNote,
                        style: HomeLook.text(13, color: HomeLook.muted)),
                  ),
                  TextField(
                    controller: _better,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 800,
                    decoration: InputDecoration(hintText: l.tourAskHint),
                  ),
                  _replies([
                    _Reply(l.tourSend, () => _show(_Phase.friend),
                        strong: true, id: 'tour-send'),
                  ]),
                ],
              _Phase.friend => [
                  _say(l.tourAskFriend),
                  _replies([
                    for (final answer in [l.tourYes, l.tourMaybe, l.tourNotYet])
                      _Reply(answer, () {
                        _friend = answer;
                        unawaited(_sendAnswers());
                      }),
                  ]),
                ],
              _Phase.bye || _Phase.hidden => [
                  _say(l.tourBye),
                  if (_sent != null) ...[
                    Text(
                      _sent! ? l.tourSent : l.tourSendFailed,
                      style: HomeLook.text(13, color: HomeLook.muted),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (_copied) ...[
                    Text(l.tourCopied,
                        style: HomeLook.text(13, color: HomeLook.muted)),
                    const SizedBox(height: 8),
                  ],
                  _replies([
                    if (_sent == false) ...[
                      _Reply(l.tourRetry, () => unawaited(_sendAnswers()),
                          id: 'tour-retry'),
                      _Reply(l.tourCopy, () async {
                        await Clipboard.setData(
                            ClipboardData(text: _answers()));
                        if (mounted) setState(() => _copied = true);
                      }, id: 'tour-copy'),
                    ],
                    _Reply(l.tourStay, _finish, strong: true, id: 'tour-stay'),
                  ]),
                ],
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _stopWords(AppLocalizations l) {
    final stop = _stops[_stop];
    final task = stop.quest != null;
    return [
      Row(
        children: [
          Expanded(child: _progress()),
          if (task && !_done)
            IconButton(
              key: const ValueKey('tour-fold'),
              tooltip: l.tourHide,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.remove, size: 18),
              onPressed: () => setState(() => _folded = true),
            ),
        ],
      ),
      if (_done) _say(stop.done!(l)) else _say(stop.say(l)),
      // Your side of the chat.
      if (_toldMore && !_done) ...[
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: HomeLook.soft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(l.tourMore),
          ),
        ),
        _say(stop.more(l)),
      ],
      _replies([
        if (!_toldMore && !_done)
          _Reply(l.tourMore, () => setState(() => _toldMore = true),
              id: 'tour-more'),
        if (!task || _done)
          _Reply(l.tourNext, () => _goTo(_stop + 1),
              strong: true, id: 'tour-next'),
        if (task && !_done)
          _Reply(l.tourSkipTask, () => _goTo(_stop + 1), id: 'tour-skip-task'),
        _Reply(l.tourBack, () => _goTo(_stop - 1), quiet: true),
        _Reply(l.tourSkip, () => _goTo(_stops.length),
            quiet: true, id: 'tour-skip'),
      ]),
    ];
  }

  Widget _say(String words) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _Typed(
          key: ValueKey(words),
          words: words,
          onTalking: (talking) {
            if (mounted && talking != _talking) {
              setState(() => _talking = talking);
            }
          },
        ),
      );

  Widget _progress() => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            for (var i = 0; i < _stops.length; i++)
              Expanded(
                child: Container(
                  height: 4,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: i <= _stop ? const Color(0xFFFFB81F) : HomeLook.line,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
      );

  Widget _replies(List<_Reply> replies) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final reply in replies)
              reply.strong
                  ? FilledButton(
                      key:
                          reply.id == null ? null : ValueKey<String>(reply.id!),
                      onPressed: reply.onTap,
                      child: Text(reply.text),
                    )
                  : reply.quiet
                      ? TextButton(
                          key: reply.id == null
                              ? null
                              : ValueKey<String>(reply.id!),
                          onPressed: reply.onTap,
                          child: Text(reply.text,
                              style: HomeLook.text(13, color: HomeLook.muted)),
                        )
                      : OutlinedButton(
                          key: reply.id == null
                              ? null
                              : ValueKey<String>(reply.id!),
                          onPressed: reply.onTap,
                          child: Text(reply.text),
                        ),
          ],
        ),
      );
}

class _Reply {
  const _Reply(this.text, this.onTap,
      {this.strong = false, this.quiet = false, this.id});

  final String text;
  final VoidCallback onTap;
  final bool strong;
  final bool quiet;
  final String? id;
}

/// Words that appear as they are spoken. A tap shows them all.
class _Typed extends StatefulWidget {
  const _Typed({super.key, required this.words, required this.onTalking});

  final String words;
  final ValueChanged<bool> onTalking;

  @override
  State<_Typed> createState() => _TypedState();
}

class _TypedState extends State<_Typed> with SingleTickerProviderStateMixin {
  late final AnimationController _typing = AnimationController(
    vsync: this,
    duration:
        calmMotion(Duration(milliseconds: widget.words.characters.length * 24)),
  );

  @override
  void initState() {
    super.initState();
    _typing.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onTalking(false);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onTalking(_typing.duration != Duration.zero);
      _typing.forward();
    });
  }

  @override
  void dispose() {
    _typing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.words.characters;
    return Semantics(
      label: widget.words,
      liveRegion: true,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: () {
            _typing.value = 1;
            widget.onTalking(false);
          },
          child: AnimatedBuilder(
            animation: _typing,
            builder: (context, _) {
              final shown = (all.length * _typing.value).floor();
              // The unsaid words keep their room, so nothing jumps.
              return Text.rich(TextSpan(children: [
                TextSpan(text: all.take(shown).toString()),
                TextSpan(
                  text: all.skip(shown).toString(),
                  style: const TextStyle(color: Colors.transparent),
                ),
              ]));
            },
          ),
        ),
      ),
    );
  }
}

/// Where the bee and its bubble go: beside the lit widget, never over it.
class _Place {
  const _Place({
    required this.spot,
    required this.width,
    required this.height,
    required this.above,
    this.centered = false,
    required this.beeSize,
    required this.look,
  });

  final Offset spot;
  final double width;
  final double height;

  /// The column hangs from its bottom edge.
  final bool above;
  final bool centered;
  final double beeSize;
  final Offset look;

  factory _Place.around(
    Rect? hole,
    Size screen, {
    bool task = false,
    bool done = false,
  }) {
    const gap = 14.0;
    const edge = 12.0;
    final width = math.min(task ? 340.0 : 380.0, screen.width - 2 * edge);
    final beeSize = screen.height < 640 || task ? 90.0 : 130.0;
    final height = math.min(540.0, screen.height - 2 * edge);
    double clampX(double x) => x.clamp(edge, screen.width - width - edge);
    double clampY(double y, double h) =>
        y.clamp(edge, math.max(edge, screen.height - h - edge));
    // Beside the light if there is room, else in the far bottom corner.
    final sides = hole != null &&
        (screen.width - hole.right >= width + gap || hole.left >= width + gap);
    if (task && !done && !sides) {
      final left = hole != null && hole.center.dx > screen.width / 2;
      return _Place(
        spot: Offset(left ? edge : screen.width - width - edge,
            screen.height - height - edge),
        width: width,
        height: height,
        above: true,
        beeSize: beeSize,
        look: Offset.zero,
      );
    }

    if (hole == null) {
      return _Place(
        spot: Offset((screen.width - width) / 2, edge),
        width: width,
        height: screen.height - 2 * edge,
        above: false,
        centered: true,
        beeSize: beeSize,
        look: Offset.zero,
      );
    }
    var above = false;
    var h = height;
    Offset spot;
    if (screen.width - hole.right >= width + gap) {
      spot = Offset(hole.right + gap, clampY(hole.top - 30, h));
    } else if (hole.left >= width + gap) {
      spot = Offset(hole.left - gap - width, clampY(hole.top - 30, h));
    } else {
      final below = screen.height - hole.bottom - gap - edge;
      final over = hole.top - gap - edge;
      above = over > below;
      h = math.max(260.0, math.min(height, math.max(below, over)));
      final y = above ? hole.top - gap - h : hole.bottom + gap;
      spot = Offset(clampX(hole.center.dx - width / 2), clampY(y, h));
    }
    final from = spot + Offset(width / 2, beeSize / 2);
    final toward = hole.center - from;
    final distance = math.max(toward.distance, 1.0);
    return _Place(
      spot: spot,
      width: width,
      height: h,
      above: above,
      beeSize: beeSize,
      look: toward / distance,
    );
  }
}

/// Carries the bee to its next spot in one jump, squashing as it lands.
class _Hop extends StatefulWidget {
  const _Hop({
    required this.to,
    required this.duration,
    required this.width,
    required this.height,
    required this.above,
    required this.centered,
    required this.bee,
    required this.bubble,
  });

  final Offset to;
  final Duration duration;
  final double width;
  final double height;
  final bool above;
  final bool centered;
  final Widget bee;
  final Widget bubble;

  @override
  State<_Hop> createState() => _HopState();
}

class _HopState extends State<_Hop> with SingleTickerProviderStateMixin {
  late final AnimationController _jump =
      AnimationController(vsync: this, duration: widget.duration, value: 1);

  /// The first arrival flies in from the lower corner.
  late Offset _from = widget.to + const Offset(-260, 220);

  @override
  void initState() {
    super.initState();
    _jump.forward(from: 0);
  }

  @override
  void didUpdateWidget(_Hop old) {
    super.didUpdateWidget(old);
    _jump.duration = widget.duration;
    if (old.to != widget.to) {
      _from =
          Offset.lerp(_from, old.to, Curves.easeInOut.transform(_jump.value))!;
      _jump.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _jump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _jump,
      builder: (context, _) {
        final t = _jump.value;
        final spot =
            Offset.lerp(_from, widget.to, Curves.easeInOut.transform(t))!;
        final arc = math.sin(math.pi * t);
        final landing = t > .8 ? math.sin((t - .8) / .2 * math.pi) : 0.0;
        return Positioned(
          left: spot.dx,
          top: spot.dy,
          width: widget.width,
          height: widget.height,
          child: Column(
            mainAxisAlignment: widget.centered
                ? MainAxisAlignment.center
                : widget.above
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
            children: [
              // The head leaps higher than its words.
              Transform.translate(
                offset: Offset(0, -110 * arc),
                child: Transform(
                  alignment: Alignment.bottomCenter,
                  transform: Matrix4.diagonal3Values(
                      1 + landing * .14, 1 - landing * .16, 1),
                  child: Transform.rotate(
                    angle: arc * (widget.to.dx > _from.dx ? .35 : -.35),
                    child: widget.bee,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Flexible(child: widget.bubble),
            ],
          ),
        );
      },
    );
  }
}

/// The page in the dark, with its own light breathing on what the bee means.
class _Lights extends StatefulWidget {
  const _Lights({
    required this.hole,
    required this.duration,
    required this.shade,
  });

  final Rect? hole;
  final Duration duration;
  final double shade;

  @override
  State<_Lights> createState() => _LightsState();
}

class _LightsState extends State<_Lights> with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    if (BrandMotion.enabled && calmMotion(_breath.duration!) != Duration.zero) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Rect?>(
      tween: RectTween(
        end: widget.hole ??
            Rect.fromCenter(
                center: MediaQuery.sizeOf(context).center(Offset.zero),
                width: 0,
                height: 0),
      ),
      duration: widget.duration,
      curve: Curves.easeInOutCubic,
      builder: (context, hole, _) => AnimatedBuilder(
        animation: _breath,
        builder: (context, _) => CustomPaint(
          painter: _Spotlight(hole, widget.shade, _breath.value),
        ),
      ),
    );
  }
}

class _Spotlight extends CustomPainter {
  const _Spotlight(this.hole, this.shade, this.breath);

  final Rect? hole;
  final double shade;
  final double breath;

  @override
  void paint(Canvas canvas, Size size) {
    final veil = Path()..addRect(Offset.zero & size);
    final hole = this.hole;
    final window = hole != null && hole.width > 8
        ? RRect.fromRectAndRadius(hole, const Radius.circular(16))
        : null;
    final dark = Paint()..color = Colors.black.withValues(alpha: shade);
    if (window == null) {
      canvas.drawPath(veil, dark);
      return;
    }
    final lit = Path()..addRRect(window);
    canvas
      ..drawPath(Path.combine(PathOperation.difference, veil, lit), dark)
      // The glow spills into the dark, never over what it lights.
      ..drawRRect(
        window,
        Paint()
          ..color = const Color(0xFFFFB81F).withValues(alpha: .6 + breath * .35)
          ..maskFilter = MaskFilter.blur(BlurStyle.outer, 14 + breath * 12),
      )
      ..drawRRect(
        window,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 + breath
          ..color = const Color(0xFFFFD36B),
      );
  }

  @override
  bool shouldRepaint(_Spotlight old) =>
      old.hole != hole || old.shade != shade || old.breath != breath;
}
