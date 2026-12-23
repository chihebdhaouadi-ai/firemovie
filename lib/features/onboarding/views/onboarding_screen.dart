import 'dart:typed_data';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../account/views/widgets/auth_shell.dart';
import '../../../core/l10n_context.dart';
import '../../../core/layout/window_size.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/bee_face.dart';
import '../../../l10n/app_localizations.dart';
import '../../browse/domain/browse_option.dart';
import '../../find/data/movie.dart';
import '../../home/views/widgets/calm/calm_controls.dart';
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
  final Future<Uint8List> Function({
    required Color background,
    required BeeProp prop,
  }) beePicture;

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
    if (_scroll.hasClients) _scroll.jumpTo(0);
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
          await widget.beePicture(
            background: _bee.color.value,
            prop: _bee.prop,
          ),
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
      child: Scaffold(
        backgroundColor: HomeLook.background,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    controller: _scroll,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(24, wide ? 56 : 28, 24, 32),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - (wide ? 88 : 60))
                            .clamp(0, double.infinity),
                      ),
                      child: Align(
                        alignment:
                            wide ? Alignment.center : Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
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

  Widget _question(AppLocalizations l10n, OnboardingStep step) {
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
        StepTitle(
          step: _index + 1,
          total: _steps.length,
          title: title,
          body: body,
        ),
        const SizedBox(height: 28),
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
              onRetry: () =>
                  setState(() => _genres = _repository.genres()..ignore()),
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
              onRetry: () =>
                  setState(() => _people = _repository.people()..ignore()),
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
    final ready = done ||
        switch (_steps[_index]) {
          OnboardingStep.face || OnboardingStep.people => true,
          OnboardingStep.genres => _picked.isNotEmpty,
          OnboardingStep.films => _favourites.isNotEmpty,
        };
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
