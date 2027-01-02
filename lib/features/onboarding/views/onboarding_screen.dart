import 'dart:typed_data';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../account/views/widgets/auth_parts.dart';
import '../../../account/views/widgets/auth_shell.dart';
import '../../../account/views/widgets/ios_auth_shell.dart';
import '../../../core/ios_motion.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/bee_portrait.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/ios_scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../browse/domain/browse_option.dart';
import '../../find/data/movie.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
import '../../home/views/widgets/calm/ios_parts.dart';
import '../../leaderboard/data/leaderboard_models.dart';
import '../data/onboarding_repository.dart';
import 'widgets/done_step.dart';
import 'widgets/face_step.dart';
import 'widgets/films_step.dart';
import 'widgets/genres_step.dart';
import 'widgets/people_step.dart';

enum OnboardingStep { face, genres, films, people }

/// The first steps after signing up: a face for the profile, genres, a top 5
/// and people to follow, one question at a time.
///
/// Every step can be skipped and done later from the profile page. A step is
/// saved when the person continues; the choices stay when they go back.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.repository,
    this.pickImage,
    this.beePicture = BeePortrait.png,
  });

  final OnboardingRepository? repository;
  final Future<XFile?> Function()? pickImage;

  /// Turns the bee into a picture file; tests replace it.
  final Future<Uint8List> Function(BeeLook look) beePicture;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _steps = OnboardingStep.values;
  static const _top5 = 5;

  late final _repository = widget.repository ?? OnboardingRepository();
  final _scroll = ScrollController();

  /// Past the last step once everything is answered.
  int _index = 0;
  bool _busy = false;
  bool _failed = false;

  BeeLook _bee = const BeeLook();
  XFile? _photo;
  Uint8List? _photoBytes;

  /// The face the server has, to not send it twice.
  Object? _savedFace;

  late Future<List<BrowseGenre>> _genres = _repository.genres();
  final Set<int> _picked = {};

  Future<List<Movie>>? _films;
  Set<int>? _filmsFor;
  final List<Movie> _favourites = [];
  final Set<String> _savedFavourites = {};

  late Future<List<LeaderboardEntry>> _people = _repository.people();
  final Set<int> _followed = {};

  @override
  void initState() {
    super.initState();
    // Shown on later steps; their own page reports a failure.
    _genres.ignore();
    _people.ignore();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(int index) {
    setState(() {
      _index = index;
      _failed = false;
    });
    // On iPhone once the old step has left.
    if (_scroll.hasClients && !isGlassLook(context)) _scroll.jumpTo(0);
    if (index == OnboardingStep.films.index) _loadFilms();
  }

  void _loadFilms({bool again = false}) {
    final same = _filmsFor?.length == _picked.length &&
        (_filmsFor?.containsAll(_picked) ?? false);
    if (same && !again) return;
    setState(() {
      _filmsFor = {..._picked};
      _films = _repository.films(_picked)..ignore();
    });
  }

  void _finish() =>
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);

  /// Saves this step, then moves on; a failure stays here and says so.
  Future<void> _continue() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      switch (_steps[_index]) {
        case OnboardingStep.face:
          await _saveFace();
        case OnboardingStep.films:
          await _saveFavourites();
        case OnboardingStep.genres || OnboardingStep.people:
          break;
      }
      if (!mounted) return;
      _busy = false;
      _go(_index + 1);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  Future<void> _saveFace() async {
    final face = _photo ?? _bee;
    if (face == _savedFace) return;
    final file = _photo ??
        XFile.fromData(
          await widget.beePicture(_bee),
          name: 'bee.png',
          mimeType: 'image/png',
          path: 'bee.png',
        );
    await _repository.uploadAvatar(file);
    _savedFace = face;
  }

  Future<void> _saveFavourites() async {
    final wanted = {for (final film in _favourites) film.id};
    for (final id in _savedFavourites.difference(wanted)) {
      await _repository.removeTop5(id);
      _savedFavourites.remove(id);
    }
    // One after the other: the order is the order on the profile.
    for (final film in _favourites) {
      if (_savedFavourites.contains(film.id)) continue;
      await _repository.addTop5(film.id);
      _savedFavourites.add(film.id);
    }
  }

  Future<void> _choosePhoto() async {
    final file = await (widget.pickImage ?? _defaultPickImage)();
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _photo = file;
      _photoBytes = bytes;
      _failed = false;
    });
  }

  static Future<XFile?> _defaultPickImage() => ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 85,
      );

  void _toggleFavourite(Movie film) => setState(() {
        final known = _favourites.indexWhere((other) => other.id == film.id);
        if (known >= 0) {
          _favourites.removeAt(known);
        } else if (_favourites.length < _top5) {
          _favourites.add(film);
        }
      });

  Future<bool> _follow(int userId) async {
    try {
      await _repository.follow(userId);
      if (mounted) setState(() => _followed.add(userId));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = WindowSizeClass.of(context).hasSideNav;
    final done = _index >= _steps.length;
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !_busy) _go(_index - 1);
      },
      child: isGlassLook(context)
          ? _iosPage(l10n, done: done)
          : Scaffold(
              backgroundColor: HomeLook.background,
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) =>
                            SingleChildScrollView(
                          controller: _scroll,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding:
                              EdgeInsets.fromLTRB(24, wide ? 56 : 28, 24, 32),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight:
                                  (constraints.maxHeight - (wide ? 88 : 60))
                                      .clamp(0, double.infinity),
                            ),
                            child: Align(
                              alignment:
                                  wide ? Alignment.center : Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 560),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: done
                                      ? DoneStep(
                                          film: _favourites.firstOrNull,
                                        )
                                      : _question(l10n, _steps[_index]),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Divider(height: 1, color: HomeLook.line),
                    _footer(l10n, done: done),
                  ],
                ),
              ),
            ),
    );
  }

  /// iPhone: a bar that fills on top, one question that slides in under it,
  /// and one large button in reach of the thumb.
  Widget _iosPage(AppLocalizations l10n, {required bool done}) {
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final wide = !isGlassPhone(context);
    return Scaffold(
      backgroundColor: HomeLook.background,
      body: Stack(
        children: [
          if (wide) const Positioned.fill(child: AuthLight()),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      wide ? 24 : 12, wide ? 24 : 8, wide ? 24 : 12, 4),
                  child: Center(
                    child: SizedBox(
                      height: 44,
                      width: wide ? 720 : null,
                      child: Row(
                        children: [
                          if (_index > 0 && !done)
                            GlassButton(
                              icon: AppIcons.backFor(context),
                              label: l10n.createBack,
                              onTap: () => _busy ? null : _go(_index - 1),
                            )
                          else
                            const SizedBox(width: 44),
                          const SizedBox(width: 20),
                          Expanded(
                            child: IosSteps(at: _index + 1, of: _steps.length),
                          ),
                          const SizedBox(width: 64),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(20, wide ? 56 : 16, 20, 170),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: IosStepTurn(
                          step: _index,
                          onTurn: () {
                            if (_scroll.hasClients) _scroll.jumpTo(0);
                          },
                          child: done
                              ? DoneStep(film: _favourites.firstOrNull)
                              : _question(l10n, _steps[_index]),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _iosFooter(l10n, done: done, typing: typing),
          ),
          if (done && IosMotion.on(context))
            const Positioned.fill(
              child: IgnorePointer(
                child: IosScene('ios_confetti', fit: BoxFit.cover),
              ),
            ),
        ],
      ),
    );
  }

  Widget _iosFooter(AppLocalizations l10n,
      {required bool done, required bool typing}) {
    final page = HomeLook.background;
    final maySkip = !done && _steps[_index] != OnboardingStep.people;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [page.withValues(alpha: 0), page, page],
          stops: const [0, .3, 1],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding:
              EdgeInsets.fromLTRB(20, 28, 20, isGlassPhone(context) ? 4 : 24),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      CalmPill(
                        key: const ValueKey('onboarding-continue'),
                        text: _busy
                            ? ''
                            : done
                                ? l10n.onboardingStart
                                : l10n.onboardingContinue,
                        label: _busy ? l10n.onboardingContinue : null,
                        tone: CalmPillTone.ink,
                        height: 50,
                        expand: true,
                        onTap: _busy || !_ready(done: done)
                            ? null
                            : done
                                ? _finish
                                : _continue,
                      ),
                      if (_busy)
                        const IgnorePointer(
                            child: CupertinoActivityIndicator()),
                    ],
                  ),
                  // Keeps its room, so the button stays where it is.
                  if (!typing)
                    Visibility.maintain(
                      visible: maySkip,
                      child: Center(
                        child: AuthLink(
                          text: l10n.onboardingSkip,
                          onTap:
                              _busy || !maySkip ? null : () => _go(_index + 1),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Whether there is something to go on with.
  bool _ready({required bool done}) =>
      done ||
      switch (_steps[_index]) {
        OnboardingStep.face || OnboardingStep.people => true,
        OnboardingStep.genres => _picked.isNotEmpty,
        OnboardingStep.films => _favourites.isNotEmpty,
      };

  Widget _question(AppLocalizations l10n, OnboardingStep step) {
    final ios = isGlassLook(context);
    final (title, body) = switch (step) {
      OnboardingStep.face => (
          l10n.onboardingFaceTitle,
          l10n.onboardingFaceBody
        ),
      OnboardingStep.genres => (
          l10n.onboardingGenresTitle,
          l10n.onboardingGenresBody,
        ),
      OnboardingStep.films => (
          l10n.onboardingTop5Title,
          l10n.onboardingTop5Body
        ),
      OnboardingStep.people => (
          l10n.onboardingPeopleTitle,
          l10n.onboardingPeopleBody,
        ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (ios) ...[
          IosTitle(title, centered: !isGlassPhone(context)),
          const SizedBox(height: 8),
          Text(body,
              textAlign: isGlassPhone(context) ? null : TextAlign.center,
              style: HomeLook.text(isGlassPhone(context) ? 16 : 17,
                  color: HomeLook.muted, height: 1.45)),
          SizedBox(height: isGlassPhone(context) ? 24 : 36),
        ] else ...[
          StepTitle(
            step: _index + 1,
            total: _steps.length,
            title: title,
            body: body,
          ),
          const SizedBox(height: 28),
        ],
        switch (step) {
          OnboardingStep.face => FaceStep(
              bee: _bee,
              photo: _photoBytes,
              onBee: (bee) => setState(() => _bee = bee),
              onChoosePhoto: _busy ? null : _choosePhoto,
              onUseBee: () => setState(() {
                _photo = null;
                _photoBytes = null;
              }),
            ),
          OnboardingStep.genres => GenresStep(
              genres: _genres,
              picked: _picked,
              onToggle: (id) => setState(() {
                if (!_picked.remove(id)) _picked.add(id);
              }),
              onRetry: () => setState(() {
                _genres = _repository.genres()..ignore();
              }),
            ),
          OnboardingStep.films => FilmsStep(
              films: _films!,
              favourites: _favourites,
              limit: _top5,
              onToggle: _busy ? null : _toggleFavourite,
              search: _repository.searchFilms,
              onRetry: () => _loadFilms(again: true),
            ),
          OnboardingStep.people => PeopleStep(
              people: _people,
              followed: _followed,
              onFollow: _follow,
              onRetry: () => setState(() {
                _people = _repository.people()..ignore();
              }),
            ),
        },
        if (_failed) ...[
          const SizedBox(height: 20),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.onboardingSaveFailed,
              style: HomeLook.text(15, color: AppColors.error),
            ),
          ),
        ],
      ],
    );
  }

  Widget _footer(AppLocalizations l10n, {required bool done}) {
    final ready = _ready(done: done);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Row(
            children: [
              if (_index > 0)
                CalmPill(
                  icon: Directionality.of(context) == TextDirection.ltr
                      ? BootstrapIcons.arrow_left
                      : BootstrapIcons.arrow_right,
                  label: l10n.createBack,
                  tooltip: l10n.createBack,
                  onTap: _busy ? null : () => _go(_index - 1),
                ),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    if (!done && _steps[_index] != OnboardingStep.people)
                      CalmPill(
                        text: l10n.onboardingSkip,
                        height: 48,
                        onTap: _busy ? null : () => _go(_index + 1),
                      ),
                    CalmPill(
                      key: const ValueKey('onboarding-continue'),
                      text:
                          done ? l10n.onboardingStart : l10n.onboardingContinue,
                      tone: CalmPillTone.accent,
                      height: 48,
                      onTap: _busy || !ready
                          ? null
                          : done
                              ? _finish
                              : _continue,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
