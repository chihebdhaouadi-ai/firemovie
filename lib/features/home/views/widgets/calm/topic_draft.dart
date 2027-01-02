import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../film_reviews/data/review_repository.dart';
import '../../../../film_reviews/domain/take.dart' show maxWords;
import '../../../../film_reviews/domain/take_tag.dart';
import '../../../../find/data/movie.dart' show FindFailure;
import '../../../../find/data/suggestion.dart';
import '../../../data/home_models.dart';

/// What a topic still needs before it can be posted, in the order it is asked
/// for.
enum TopicGap {
  title,
  film,
  details,
  subject,
  scene,
  choices,
  video;

  String say(AppLocalizations l10n) => switch (this) {
        title => l10n.composerMissingTitle,
        film => l10n.createMissingFilm,
        details => l10n.composerMissingDetails,
        subject => l10n.composerMissingSubject,
        scene => l10n.createMissingScene,
        choices => l10n.createMissingOptions,
        video => l10n.composerVideoChecking,
      };
}

/// A topic while it is written: its words, what it is about and what comes
/// with it. Both looks of the form draw this one.
class TopicDraft extends ChangeNotifier {
  TopicDraft({this.pickPhoto, this.pickVideo});

  /// Override the pickers, for tests.
  final Future<XFile?> Function()? pickPhoto;
  final Future<XFile?> Function()? pickVideo;

  /// The server's limits.
  static const titleLimit = 120;
  static const bodyLimit = maxWords;
  static const choiceLimit = 80;
  static const sceneLimit = 120;
  static const timecodeLimit = 20;
  static const minChoices = 2;
  static const maxChoices = 4;
  static const _maxVideoBytes = 50 * 1000 * 1000;
  static const _videoEndings = ['.mp4', '.mov', '.m4v', '.webm'];

  /// Takes are written on their film's page.
  static const kinds = [
    TakeTag.discussion,
    TakeTag.question,
    TakeTag.poll,
    TakeTag.scene,
  ];

  final title = TextEditingController();
  final body = TextEditingController();
  final scene = TextEditingController();
  final timecode = TextEditingController();
  final choices = [TextEditingController(), TextEditingController()];

  TakeTag _kind = TakeTag.discussion;
  Suggestion? _subject;
  XFile? _photo;
  Uint8List? _photoBytes;
  XFile? _video;
  bool _videoReady = false;
  bool _spoiler = false;
  bool _posting = false;
  bool _gone = false;
  String? _error;

  TakeTag get kind => _kind;

  /// The film or person it is about.
  Suggestion? get subject => _subject;
  Uint8List? get photoBytes => _photoBytes;
  XFile? get video => _video;
  bool get spoiler => _spoiler;
  bool get posting => _posting;

  /// What went wrong last, until something is changed.
  String? get error => _error;

  bool get isPoll => _kind == TakeTag.poll;
  bool get isScene => _kind == TakeTag.scene;

  List<String> get _filled => [
        for (final choice in choices)
          if (choice.text.trim().isNotEmpty) choice.text.trim(),
      ];

  /// How many more characters fit.
  int get left => bodyLimit - body.text.trim().length;

  /// The first thing it still needs. Polls stand on their own.
  TopicGap? get gap {
    if (title.text.trim().isEmpty) return TopicGap.title;
    if (isScene && _subject is! FilmSuggestion) return TopicGap.film;
    if (body.text.trim().isEmpty) return TopicGap.details;
    if (!isPoll && _subject == null && _video == null) return TopicGap.subject;
    if (isScene && scene.text.trim().isEmpty) return TopicGap.scene;
    if (isPoll && _filled.length < minChoices) return TopicGap.choices;
    // This browser or phone has to play the video, so that others can too.
    if (_video != null && !_videoReady) return TopicGap.video;
    return null;
  }

  bool get ready => left >= 0 && gap == null;

  /// Whether something would be lost.
  bool get dirty =>
      _subject != null ||
      _photo != null ||
      _video != null ||
      _filled.isNotEmpty ||
      [title, body, scene, timecode]
          .any((field) => field.text.trim().isNotEmpty);

  @override
  void dispose() {
    _gone = true;
    for (final field in [title, body, scene, timecode, ...choices]) {
      field.dispose();
    }
    super.dispose();
  }

  /// Something was typed.
  void touched() => _set(() {});

  void _set(VoidCallback change, {String? error}) {
    if (_gone) return;
    change();
    _error = error;
    notifyListeners();
  }

  set kind(TakeTag kind) => _set(() {
        _kind = kind;
        // A scene is from a film, and polls take no photo or video.
        if (kind == TakeTag.scene && _subject is PersonSuggestion) {
          _subject = null;
        }
        if (kind == TakeTag.poll) {
          _dropPhoto();
          _dropVideo();
        }
      });

  set subject(Suggestion? subject) => _set(() => _subject = subject);

  set spoiler(bool spoiler) => _set(() => _spoiler = spoiler);

  void addChoice() => _set(() => choices.add(TextEditingController()));

  void removeChoice(int index) => _set(() => choices.removeAt(index).dispose());

  void _dropPhoto() {
    _photo = null;
    _photoBytes = null;
  }

  void _dropVideo() {
    _video = null;
    _videoReady = false;
  }

  void removePhoto() => _set(_dropPhoto);

  void removeVideo() => _set(_dropVideo);

  /// The video can be played here.
  void videoPlays() => _set(() => _videoReady = true);

  void videoFails(AppLocalizations l10n) =>
      _set(_dropVideo, error: l10n.composerVideoUnplayable);

  Future<void> addPhoto(AppLocalizations l10n) async {
    try {
      final file = await (pickPhoto ??
          () => ImagePicker().pickImage(
                source: ImageSource.gallery,
                maxWidth: 1600,
                imageQuality: 85,
              ))();
      final bytes = await file?.readAsBytes();
      if (file == null) return;
      _set(() {
        _dropVideo();
        _photo = file;
        _photoBytes = bytes;
      });
    } catch (_) {
      _set(() {}, error: l10n.createPhotoFailed);
    }
  }

  Future<void> addVideo(AppLocalizations l10n) async {
    try {
      final file = await (pickVideo ??
          () => ImagePicker().pickVideo(source: ImageSource.gallery))();
      if (file == null) return;
      final name = file.name.toLowerCase();
      final problem = !_videoEndings.any(name.endsWith)
          ? l10n.composerVideoKind
          : await file.length() > _maxVideoBytes
              ? l10n.composerVideoTooLarge
              : null;
      if (problem != null) return _set(() {}, error: problem);
      _set(() {
        _dropPhoto();
        _video = file;
        _videoReady = false;
      });
    } catch (_) {
      _set(() {}, error: l10n.composerVideoOpenFailed);
    }
  }

  /// A picked file as an address: browsers give one, phones a plain path.
  static String playable(String path) =>
      path.contains(':') ? path : Uri.file(path).toString();

  /// Sends it. The post as it is now there, or null with [error] set.
  Future<FeedItem?> post(
    ReviewRepository reviews,
    AppLocalizations l10n,
  ) async {
    if (!ready || _posting) return null;
    final film = switch (_subject) {
      FilmSuggestion(:final film) => film,
      _ => null,
    };
    _set(() => _posting = true);
    try {
      final saved = await reviews.postTopic(
        filmId: film?.id,
        personId: switch (_subject) {
          PersonSuggestion(:final person) => person.id,
          _ => null,
        },
        title: title.text.trim(),
        body: body.text.trim(),
        tag: _kind,
        image: _photo,
        video: _video,
        options: isPoll ? _filled : const [],
        scene: isScene ? scene.text.trim() : null,
        timecode: isScene ? timecode.text.trim() : null,
        spoiler: _spoiler,
      );
      return FeedItem(
        film: Film(
          imdbId: film?.id ?? '',
          title: film?.title,
          posterUrl: film?.posterUrl,
        ),
        take: saved,
      );
    } catch (error) {
      _set(
        () => _posting = false,
        error: error is FindFailure && error.message.isNotEmpty
            ? error.message
            : l10n.topicPostFailed,
      );
      return null;
    }
  }
}
