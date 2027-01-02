// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get listStepFilms => 'Filme';

  @override
  String get listStepName => 'Name';

  @override
  String get listFilmsLead => 'Was kommt in deine Liste?';

  @override
  String get listFilmsSub =>
      'Suche Filme und füge sie hinzu. Alle sehen sie in dieser Reihenfolge.';

  @override
  String get listSearchPrompt => 'Suche einen Film, um ihn hinzuzufügen';

  @override
  String get listSearchMore =>
      'Suche weitere Filme oder gib deiner Liste jetzt einen Namen';

  @override
  String get listDragToReorder => 'Zum Sortieren ziehen';

  @override
  String get listNameLead => 'Benenne deine Liste';

  @override
  String get listNameSub => 'Ein kurzer Name, den man sich merkt.';

  @override
  String get listEditFilms => 'Filme bearbeiten';

  @override
  String get listMissingFilms => 'Füge mindestens einen Film hinzu';

  @override
  String get listMissingName =>
      'Gib deiner Liste einen Namen, um sie zu posten';

  @override
  String get listPreviewUntitled => 'Liste ohne Namen';

  @override
  String get listDiscardTitle => 'Diese Liste verwerfen?';

  @override
  String get listDiscardEditTitle => 'Änderungen verwerfen?';

  @override
  String get navCreate => 'Create';

  @override
  String get navCreateTake => 'Take';

  @override
  String get navCreateTakeHint => 'A take, question, poll or scene';

  @override
  String get navCreateList => 'List';

  @override
  String get navCreateListHint => 'Films you pick, in one collection';

  @override
  String get createStepFilm => 'Film';

  @override
  String get createStepWrite => 'Schreiben';

  @override
  String get createStepStyle => 'Prüfen';

  @override
  String get createFilmLead => 'Um welchen Film geht es?';

  @override
  String get createFilmSub =>
      'Jeder Beitrag dreht sich um einen Film oder ein Foto. Umfragen stehen für sich.';

  @override
  String get createStartPoll => 'Stattdessen eine Umfrage starten';

  @override
  String get createWriteSub => 'Wähle ein Format und schreib los.';

  @override
  String get createWritePollSub =>
      'Stell eine Frage und gib 2 bis 4 Antworten vor.';

  @override
  String get createStyleLead => 'Letzter Schliff';

  @override
  String get createStyleSub => 'Verdecke Spoiler und prüfe deinen Beitrag.';

  @override
  String get createSpoilerOnHint =>
      'Andere sehen es unscharf, bis sie darauf tippen.';

  @override
  String get createSpoilerOffHint => 'Alle sehen es sofort.';

  @override
  String get createLivePreview => 'Live-Vorschau';

  @override
  String get createSummaryNoFilm => 'Kein Film: eine Umfrage';

  @override
  String get createSummarySpoiler => 'Hinter einer Spoilerwarnung versteckt';

  @override
  String get createSummaryVisible => 'Sofort für alle sichtbar';

  @override
  String get createMissingFilm => 'Wähle einen Film, um fortzufahren';

  @override
  String get createMissingPhoto => 'Wähle ein Foto, um fortzufahren';

  @override
  String get createMissingText => 'Schreib etwas, um fortzufahren';

  @override
  String get createMissingScene => 'Benenne die Szene, um fortzufahren';

  @override
  String get createMissingFeeling => 'Wähle, was du gefühlt hast';

  @override
  String get createMissingOptions => 'Füge mindestens zwei Antworten hinzu';

  @override
  String get createBack => 'Zurück';

  @override
  String get createDiscardTitle => 'Diesen Beitrag verwerfen?';

  @override
  String get createDiscardBody =>
      'Was du geschrieben hast, wird nicht gespeichert.';

  @override
  String get createDiscard => 'Verwerfen';

  @override
  String get createKeepEditing => 'Weiter bearbeiten';

  @override
  String get createPosted => 'Gepostet';

  @override
  String createStepOf(int number, int total, String name) {
    return 'Schritt $number von $total: $name';
  }

  @override
  String homePointsLabel(int points) {
    return '$points Points';
  }

  @override
  String get homeTop5Title => 'Lieblingsfilme';

  @override
  String get homeTop5AddLabel => 'Einen Film zu deinen Top 5 hinzufügen';

  @override
  String get homeCollectionsTitle => 'Sammlungen';

  @override
  String get homeTabYou => 'Du';

  @override
  String get homeTabFriends => 'Freunde';

  @override
  String get homeTabExplore => 'Entdecken';

  @override
  String get homeTabFilms => 'Films';

  @override
  String get homePopularTakesTitle => 'Beliebte Meinungen';

  @override
  String get homeTrendingTopicsTitle => 'Themen im Trend';

  @override
  String get homeTrendingEmpty =>
      'Diese Woche gibt es noch keine Fragen oder Diskussionen.';

  @override
  String get homeLatestArticlesTitle => 'Neueste Artikel';

  @override
  String get homeUpcomingThisMonthTitle => 'Kommende Filme';

  @override
  String upcomingNotOutYet(String title, String date) {
    return '$title ist noch nicht erschienen. Kinostart ist am $date.';
  }

  @override
  String get homePopularThisWeekTitle => 'Beliebte Filme';

  @override
  String get homeFriendsFilmsTitle => 'Beliebt bei Freunden';

  @override
  String get homeFriendsReviewsTitle => 'Neueste Meinungen deiner Freunde';

  @override
  String get homeMyTakesTitle => 'Meine Meinungen';

  @override
  String get homeComingSoon => 'Demnächst';

  @override
  String get homeInboxTitle => 'Postfach';

  @override
  String get homeInboxSoonTitle => 'In Arbeit';

  @override
  String get homeInboxSoonBody =>
      'Hier landen bald Nachrichten mit deinen Freunden.';

  @override
  String get homeFriendsReviewsEmpty =>
      'Deine Freunde haben noch nichts gepostet.';

  @override
  String get homeMyTakesEmpty => 'Du hast noch keine Meinung geteilt.';

  @override
  String get homeUnderConstruction => 'This section is under construction.';

  @override
  String get exploreSkipStamp => 'SKIP';

  @override
  String get exploreOpenStamp => 'OPEN';

  @override
  String get exploreCaughtUp => 'Du bist auf dem neuesten Stand';

  @override
  String get exploreReviewButton => 'Take';

  @override
  String get exploreSubtitle =>
      'Discover takes, conversations and questions about films.';

  @override
  String get createSceneMovieHint =>
      'Your scene appears in that movie\'s discussion.';

  @override
  String get createPollQuestionHint => 'Was möchtest du fragen?';

  @override
  String get exploreFilterAll => 'Alle';

  @override
  String get exploreFilterConversations => 'Conversations';

  @override
  String get exploreFilterPolls => 'Umfragen';

  @override
  String get exploreFilterScenes => 'Szenen';

  @override
  String get exploreFilterQuestions => 'Fragen';

  @override
  String get exploreFilterReviews => 'Meinungen';

  @override
  String get exploreSpoilerReveal => 'Zum Anzeigen tippen';

  @override
  String get topicTagPoll => 'Umfrage';

  @override
  String get topicTagScene => 'Szene';

  @override
  String get topicSpoilerLabel => 'Enthält Spoiler';

  @override
  String get pollVoteHint => 'Tippe auf eine Antwort, um abzustimmen';

  @override
  String get pollChangeVoteHint => 'Tap another option to change your vote';

  @override
  String pollVoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stimmen',
      one: '1 Stimme',
    );
    return '$_temp0';
  }

  @override
  String get createTypePollSubtitle =>
      'Let people vote between 2 and 4 options.';

  @override
  String get createTypeSceneSubtitle =>
      'Pick one moment from a film and explain why it works.';

  @override
  String get createWritePollTitle => 'Schreib deine Umfragefrage';

  @override
  String get createPollOptionsTitle => 'Füge die Antworten hinzu';

  @override
  String get createPollOptionsHint =>
      'Gib 2 bis 4 Antworten vor. Jeder wählt eine.';

  @override
  String createPollOptionLabel(int number) {
    return 'Antwort $number';
  }

  @override
  String get createPollAddOption => 'Antwort hinzufügen';

  @override
  String get createPollRemoveOption => 'Antwort entfernen';

  @override
  String get createSceneTitle => 'Beschreibe die Szene';

  @override
  String get createSceneNameLabel => 'Szene';

  @override
  String get createSceneNameHint => 'Der Verhörraum';

  @override
  String get createSceneTimecodeLabel => 'Zeitmarke (optional)';

  @override
  String get createSceneTimecodeHint => '1 Std. 12 Min.';

  @override
  String get createSceneExplainLabel => 'Warum sie funktioniert';

  @override
  String get createSceneExplainHint => 'Sag, was diesen Moment besonders macht';

  @override
  String exploreRepliesButton(int count) {
    return 'View all $count replies';
  }

  @override
  String exploreViewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Antworten ansehen',
      one: '1 Antwort ansehen',
    );
    return '$_temp0';
  }

  @override
  String get exploreStripConversation => 'Conversation';

  @override
  String exploreRepliesShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Antworten',
      one: '1 Antwort',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoRepliesYet => 'Noch keine Antworten';

  @override
  String get exploreBeFirstRespond => 'Antworte als Erstes';

  @override
  String exploreReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Antworten',
      one: '1 Antwort',
      zero: 'Antworten',
    );
    return '$_temp0';
  }

  @override
  String get exploreSortTop => 'Top';

  @override
  String get exploreSortNewest => 'Neueste';

  @override
  String get exploreWriteReply => 'Antwort schreiben…';

  @override
  String explorePeopleTalking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people talking',
      one: '1 person talking',
    );
    return '$_temp0';
  }

  @override
  String exploreLastReply(String time) {
    return 'last reply $time';
  }

  @override
  String explorePickedBy(String name) {
    return 'picked by $name';
  }

  @override
  String get exploreThanksVoting => 'Danke fürs Abstimmen';

  @override
  String get exploreJoinConversation => 'Join the conversation';

  @override
  String get homeCollectionsResizeLabel => 'Resize collections';

  @override
  String get homeFeedTitle => 'Takes From Your Collections';

  @override
  String get homeFeedEmpty =>
      'Noch keine Meinungen zu den Filmen in deinen Sammlungen.';

  @override
  String get homeFeedShowAsRow => 'Show as row';

  @override
  String get homeFeedShowAsColumn => 'Show as column';

  @override
  String get homeQuickActionsLabel => 'Quick actions';

  @override
  String get homeQuickActionSearch => 'Suche';

  @override
  String get homeQuickActionAddFilm => 'Add film';

  @override
  String get homeWatchedTitle => 'Gesehen';

  @override
  String get homeWatchlistTitle => 'Vormerken';

  @override
  String get homePopularTitle => 'Beliebt bei Freunden';

  @override
  String homeFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Filme',
      one: '1 Film',
    );
    return '$_temp0';
  }

  @override
  String homeAddTileLabel(String section) {
    return 'Zu $section hinzufügen';
  }

  @override
  String homeFilmTileSemantics(String title, String section) {
    return '$title, $section';
  }

  @override
  String homeRemoveFilm(String title) {
    return '$title entfernen';
  }

  @override
  String get homeSectionEmptyTitle => 'Hier ist noch nichts';

  @override
  String get homeSectionEmptyAction => 'Film hinzufügen';

  @override
  String get homeSectionErrorTitle => 'Diese Liste konnte nicht geladen werden';

  @override
  String get homeSectionErrorRetry => 'Erneut versuchen';

  @override
  String homeRemovedSnackbar(String title) {
    return 'Removed $title';
  }

  @override
  String get homeUndo => 'Rückgängig';

  @override
  String get homeTop5FullSnackbar =>
      'Deine Top 5 sind voll. Entferne zuerst einen Film.';

  @override
  String get homeGenericErrorSnackbar =>
      'Etwas ist schiefgelaufen. Bitte versuch es noch einmal.';

  @override
  String get findTitleTop5 => 'Zu den Top 5 hinzufügen';

  @override
  String get findTitleWatched => 'Zu Gesehen hinzufügen';

  @override
  String get findTitleWatchlist => 'Zur Watchlist hinzufügen';

  @override
  String get findTitleSearch => 'Find a film';

  @override
  String get findBodySearch => 'All films';

  @override
  String get findSearchHint => 'Name des Films…';

  @override
  String get findSearchClear => 'Suche löschen';

  @override
  String get findSearchSubmit => 'Search';

  @override
  String get findMinCharsTitle => 'Tippe weiter';

  @override
  String get findMinCharsBody => 'Gib mindestens 2 Zeichen ein.';

  @override
  String get findLoadingTitle => 'Searching films…';

  @override
  String findEmptyTitle(String query) {
    return 'Keine Ergebnisse für „$query“';
  }

  @override
  String get findEmptyTip1 =>
      'Prüfe die Schreibweise oder versuch einen anderen Titel.';

  @override
  String get findEmptyTip2 =>
      'Versuch ein kürzeres Wort oder den Namen der Regie.';

  @override
  String get findErrorTitle => 'Die Suche geht gerade nicht';

  @override
  String get findErrorRetry => 'Erneut versuchen';

  @override
  String get findOfflineTitle => 'Du bist offline';

  @override
  String get findOfflineBody => 'Suchen und Hinzufügen geht offline nicht.';

  @override
  String get findNoMoreResults => 'Keine weiteren Ergebnisse';

  @override
  String get findLoadMore => 'Mehr laden';

  @override
  String get findRecentTitle => 'Letzte Suchen';

  @override
  String get findRecentClear => 'Löschen';

  @override
  String get findRecentSwipeDelete => 'Letzte Suche entfernen';

  @override
  String get findRecentEmpty => 'No recent searches yet.';

  @override
  String get findDirectedBy => 'Regie:';

  @override
  String get findGenreChip => 'Genre';

  @override
  String get findAddToTop5 => 'Zu den Top 5 hinzufügen';

  @override
  String get findAddToWatched => 'Zu Gesehen hinzufügen';

  @override
  String get findAddToWatchlist => 'Zur Watchlist hinzufügen';

  @override
  String findResultSemantics(
      String title, String year, String director, String action) {
    return '$title, $year, Regie: $director. $action';
  }

  @override
  String findAddedSemantics(String title, String target) {
    return '$title is already in $target';
  }

  @override
  String findResultDetailsAction(String title) {
    return 'Open details for $title';
  }

  @override
  String get findViewDetails => 'Details';

  @override
  String get findSendToFriend => 'Send to a friend';

  @override
  String findAddedSnackbar(String target) {
    return 'Zu $target hinzugefügt';
  }

  @override
  String get findUndo => 'Rückgängig';

  @override
  String findRemovedSnackbar(String target) {
    return 'Aus $target entfernt';
  }

  @override
  String get collectionToastRemovedLabel => 'Entfernt';

  @override
  String get findMovedToWatched => 'Zu Gesehen verschoben';

  @override
  String findReplaceSlotTitle(String current) {
    return '$current ersetzen?';
  }

  @override
  String findReplaceSlotBody(String current, String replacement) {
    return 'Dieser Platz gehört schon $current. Durch $replacement ersetzen?';
  }

  @override
  String get findReplace => 'Ersetzen';

  @override
  String get findCancel => 'Abbrechen';

  @override
  String get findTop5FullTitle => 'Die Top 5 sind voll';

  @override
  String get findTop5FullBody => 'Remove a film before adding to your Top 5.';

  @override
  String get findAlreadyWatchedTitle => 'Schon gesehen';

  @override
  String get findAlreadyWatchedBody =>
      'You can’t add an already-watched film to your Watchlist.';

  @override
  String get findAlreadyInListTitle => 'Already added';

  @override
  String findAlreadyInListBody(String title, String target) {
    return '$title is already in $target.';
  }

  @override
  String get findGenericErrorTitle => 'Etwas ist schiefgelaufen';

  @override
  String get findGenericErrorBody => 'Please try again.';

  @override
  String get findDetailsErrorTitle => 'Der Film konnte nicht geladen werden';

  @override
  String get findDetailsRetry => 'Retry';

  @override
  String get findDetailsCast => 'Cast';

  @override
  String get findDetailsOverview => 'Handlung';

  @override
  String findDetailsRuntime(int minutes) {
    return '$minutes Min.';
  }

  @override
  String findDetailsVote(String value) {
    return '$value Sterne';
  }

  @override
  String get findWatchNow => 'Watch now';

  @override
  String get findAttribution =>
      'Film data and posters via TMDB. Streaming availability via JustWatch.';

  @override
  String get overviewBack => 'Zurück';

  @override
  String overviewRating(String value) {
    return '$value / 10';
  }

  @override
  String get overviewNoRating => 'No rating yet';

  @override
  String get overviewWhereToWatch => 'Wo läuft er?';

  @override
  String get overviewNoStreaming => 'Keine Streaminganbieter gefunden';

  @override
  String overviewRatingsCount(int count) {
    return 'Ratings: $count BFilm';
  }

  @override
  String overviewStarsValue(String value) {
    return '$value out of 5 stars';
  }

  @override
  String get overviewTrailer => 'Trailer';

  @override
  String get overviewNoGenres => 'No genres listed';

  @override
  String get overviewTabGenres => 'GENRES';

  @override
  String get overviewTabProd => 'PROD';

  @override
  String get overviewActivityTitle => 'Aktivität von Freunden';

  @override
  String get overviewWantsToWatch => 'Wants to watch';

  @override
  String get overviewNoFriendActivity =>
      'Noch keine Aktivität von deinen Freunden.';

  @override
  String get overviewShowMore => 'mehr';

  @override
  String get overviewShowLess => 'weniger';

  @override
  String get overviewReviewsTitle => 'Takes';

  @override
  String get overviewAddReviewHint => 'Add a take...';

  @override
  String get overviewYourReview => 'Your Take';

  @override
  String get overviewFriendsReviews => 'Meinungen von Freunden';

  @override
  String get overviewPopularReviews => 'Popular Takes';

  @override
  String get overviewSeeAll => 'Alle ansehen';

  @override
  String get reviewTrustedLabel => 'von vertrauten Stimmen';

  @override
  String reviewEveryoneTogether(String value) {
    return 'Alle zusammen: $value';
  }

  @override
  String get reviewMostFelt => 'Am meisten gefühlt:';

  @override
  String get reviewWhatIsTrusted => 'Was heißt „vertraut“?';

  @override
  String get reviewTrustedNote =>
      'Vertrauen entsteht, wenn andere eine Meinung gut begründet finden. Diese Stimmen zählen etwas mehr, damit das Ergebnis fair bleibt.';

  @override
  String get reviewReactionTitle => 'Was hat er mit dir gemacht?';

  @override
  String get reviewReactionHint => 'Tippe auf das, was am besten passt.';

  @override
  String get reviewReactionLoved => 'Geliebt';

  @override
  String get reviewReactionFeelGood => 'Wohlfühlfilm';

  @override
  String get reviewReactionThrilling => 'Spannend';

  @override
  String get reviewReactionScary => 'Gruselig';

  @override
  String get reviewReactionDisturbing => 'Verstörend';

  @override
  String get reviewReactionBlewMind => 'Umwerfend';

  @override
  String get reviewReactionMadeCry => 'Bewegend';

  @override
  String get reviewReactionMadeLaugh => 'Lustig';

  @override
  String get reviewReactionBored => 'Langweilig';

  @override
  String get reviewReactionDisappointed => 'Enttäuschend';

  @override
  String get reviewReactionMadeThink => 'Nachdenklich';

  @override
  String get reviewReactionMasterpiece => 'Meisterwerk';

  @override
  String get reviewReactionTapToReact => 'Tippe, um zu reagieren';

  @override
  String get reviewReactionChange => 'Ändern';

  @override
  String get reviewReactionPickOne => 'Wähle eins';

  @override
  String get reviewReactionClose => 'Schließen';

  @override
  String get reviewWhyPrompt =>
      'Möchtest du kurz sagen, warum? Das ist freiwillig.';

  @override
  String get reviewWhyHint => 'Was ist dir geblieben?';

  @override
  String get reviewShare => 'Teilen';

  @override
  String get reviewNoThanks => 'Nein danke';

  @override
  String get reviewSharedThanks => 'Danke, dass du deine Meinung teilst!';

  @override
  String get reviewCountedThanks => 'Danke! Deine Reaktion zählt.';

  @override
  String get reviewReactionFailed =>
      'Deine Reaktion konnte nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String get reviewSummaryFailed =>
      'Die Reaktionen konnten nicht geladen werden.';

  @override
  String get reviewDetailTitle => 'Meinung';

  @override
  String get reviewTakesTitle => 'Was andere sagen';

  @override
  String get reviewTakesHint => 'Kurze Meinungen von anderen.';

  @override
  String get reviewMostHelpful => 'Hilfreichste Meinung';

  @override
  String get sageNavUnread => 'Ungelesenes vorhanden';

  @override
  String get sageNavCloseMenu => 'Close menu';

  @override
  String get reviewWriterBadge => 'Verfasst von';

  @override
  String reviewCommentsButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kommentare $count',
      zero: 'Kommentieren',
    );
    return '$_temp0';
  }

  @override
  String get reviewCommentHint => 'Kommentar hinzufügen';

  @override
  String get reviewSend => 'Senden';

  @override
  String get reviewCommentsFailed =>
      'Die Kommentare konnten nicht geladen werden.';

  @override
  String get reviewCommentFailed =>
      'Der Kommentar konnte nicht gepostet werden. Versuch es noch einmal.';

  @override
  String get reviewReply => 'Antworten';

  @override
  String reviewReplyingTo(String name) {
    return 'Antwort an $name';
  }

  @override
  String get reviewCancelReply => 'Antwort abbrechen';

  @override
  String reviewShowReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Antworten anzeigen',
      one: '1 Antwort anzeigen',
    );
    return '$_temp0';
  }

  @override
  String get reviewViewAllReplies => 'Alle Antworten ansehen';

  @override
  String get reviewHideReplies => 'Antworten ausblenden';

  @override
  String get reviewTimeJustNow => 'Gerade eben';

  @override
  String reviewTimeMinutes(int count) {
    return 'vor $count Min.';
  }

  @override
  String reviewTimeHours(int count) {
    return 'vor $count Std.';
  }

  @override
  String reviewTimeDays(int count) {
    return 'vor $count T.';
  }

  @override
  String get reviewVoteChangedMyMind => 'Hat meine Meinung geändert';

  @override
  String get reviewVoteWellArgued => 'Well argued';

  @override
  String get reviewVoteDisagreeFair => 'Anderer Meinung, aber fair';

  @override
  String get reviewVoteFailed =>
      'Die Stimme konnte nicht geändert werden. Versuch es noch einmal.';

  @override
  String get reviewTakeFailed =>
      'Das konnte nicht gepostet werden. Versuch es noch einmal.';

  @override
  String get reviewTakesEmpty => 'Hier gibt es noch keine Meinungen.';

  @override
  String get reviewTakesFailed => 'Die Meinungen konnten nicht geladen werden.';

  @override
  String get reviewRetry => 'Noch einmal versuchen';

  @override
  String overviewReviewBy(String name, String date) {
    return 'Meinung von $name am $date';
  }

  @override
  String get homeOpenProfile => 'Open profile';

  @override
  String get profileBack => 'Zurück';

  @override
  String get profileSearchTooltip => 'Search';

  @override
  String get profileMoreTooltip => 'Weitere Optionen';

  @override
  String get profileLogout => 'Abmelden';

  @override
  String get profileFollowers => 'Follower';

  @override
  String get profileFollowing => 'Gefolgt';

  @override
  String get profileBioHint => 'Edit your bio…';

  @override
  String get profileChat => 'Chat';

  @override
  String get profileFollow => 'Folgen';

  @override
  String get profileSend => 'Send';

  @override
  String get profileClaim => 'Claim';

  @override
  String get profileStatisticsTitle => 'Statistics';

  @override
  String get profileStatWatched => 'Watched';

  @override
  String get profileStatWatchlist => 'To Watch';

  @override
  String get profileStatReviews => 'Meinungen';

  @override
  String profileTakesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Meinungen',
      one: 'Meinung',
    );
    return '$_temp0';
  }

  @override
  String get profileBlockTitle => 'Möchtest du diese Person blockieren?';

  @override
  String get profileBlockReasonHint => 'Warum?…';

  @override
  String get profileBlockYes => 'Ja';

  @override
  String get profileBlockNo => 'Nein';

  @override
  String get profileErrorTitle => 'Dein Profil konnte nicht geladen werden.';

  @override
  String get profileRetry => 'Noch einmal versuchen';

  @override
  String get profileLanguageButton => 'Manage languages';

  @override
  String get profileLanguageDialogTitle => 'Sprache der App';

  @override
  String get profileLanguageSystem => 'Wie das System';

  @override
  String get profileThemeButton => 'Appearance';

  @override
  String get profileThemeDialogTitle => 'Darstellung';

  @override
  String get profileThemeSystem => 'Wie das System';

  @override
  String get profileThemeLight => 'Hell';

  @override
  String get profileThemeDark => 'Dunkel';

  @override
  String onboardingStepCounter(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get onboardingContinue => 'Weiter';

  @override
  String get onboardingSkip => 'Vorerst überspringen';

  @override
  String get onboardingSaveFailed =>
      'Das konnte nicht gespeichert werden. Prüfe deine Verbindung und versuch es noch einmal.';

  @override
  String get onboardingTop5Title => 'Wähle deine Top-5-Filme';

  @override
  String get onboardingTop5Body =>
      'Deine Lieblingsfilme, ganz oben in deinem Profil.';

  @override
  String onboardingTop5Progress(int count) {
    return '$count von 5 gewählt';
  }

  @override
  String get profileNotificationsTooltip => 'Notifications';

  @override
  String get profileEditPhoto => 'Foto bearbeiten';

  @override
  String get profileEditCover => 'Titelbild bearbeiten';

  @override
  String get profileEditBio => 'Bio bearbeiten';

  @override
  String get profileEditBioTitle => 'Edit your bio';

  @override
  String get profileSave => 'Speichern';

  @override
  String get profileCancel => 'Abbrechen';

  @override
  String get profileSaveFailed =>
      'Das konnte nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String get profileNoConnections => 'Hier ist noch niemand.';

  @override
  String get friendAdd => 'Folgen';

  @override
  String get friendCancelRequest => 'Entfolgen';

  @override
  String get friendAccept => 'Zurückfolgen';

  @override
  String get friendDecline => 'Entfernen';

  @override
  String get friendFriends => 'Freunde';

  @override
  String get friendRequestSent => 'Freundschaftsanfrage gesendet.';

  @override
  String get friendActionFailed =>
      'Das hat nicht geklappt. Versuch es noch einmal.';

  @override
  String get friendRequestGone => 'Diese Anfrage gibt es nicht mehr.';

  @override
  String get friendAlreadyConnected =>
      'Ihr seid schon befreundet oder es gibt eine offene Anfrage.';

  @override
  String get searchPeopleTitle => 'Leute finden';

  @override
  String get searchPeopleResults => 'Ergebnisse';

  @override
  String get searchPeopleHint => 'Nach Benutzernamen suchen';

  @override
  String get searchPeopleMinChars => 'Gib mindestens 2 Zeichen ein.';

  @override
  String get searchPeopleEmpty => 'Niemanden gefunden.';

  @override
  String get searchPeopleFailed =>
      'Die Suche geht gerade nicht. Versuch es noch einmal.';

  @override
  String get suggestMovieAction => 'Film empfehlen';

  @override
  String get suggestionTitle => 'Film empfehlen';

  @override
  String get suggestionSearchHint => 'Filmtitel suchen';

  @override
  String get suggestionSearchMinChars => 'Gib mindestens 2 Zeichen ein.';

  @override
  String get suggestionSearchEmpty => 'Keine Filme gefunden.';

  @override
  String get suggestionSearchFailed =>
      'Die Suche geht gerade nicht. Versuch es noch einmal.';

  @override
  String get suggestionMovieSection => 'Film';

  @override
  String get suggestionPickMovie => 'Wähle einen Film zum Empfehlen.';

  @override
  String get suggestionChangeMovie => 'Film ändern';

  @override
  String get suggestionRecipientsSection => 'Senden an';

  @override
  String get suggestionSelectAll => 'Alle auswählen';

  @override
  String get suggestionNoFriends =>
      'Füge zuerst Freunde hinzu, um ihnen etwas zu empfehlen.';

  @override
  String get suggestionFriendsFailed =>
      'Deine Freunde konnten nicht geladen werden.';

  @override
  String get suggestionCommentHint => 'Kommentar hinzufügen (optional)';

  @override
  String get suggestionSend => 'Empfehlung senden';

  @override
  String get suggestionSent => 'Empfehlung gesendet.';

  @override
  String get suggestionFailed =>
      'Die Empfehlung konnte nicht gesendet werden. Versuch es noch einmal.';

  @override
  String get suggestionNotFriends =>
      'Du kannst Filme nur Freunden empfehlen. Ändere deine Auswahl und versuch es noch einmal.';

  @override
  String get notificationsTitle => 'Mitteilungen';

  @override
  String get notificationsFailed =>
      'Die Mitteilungen konnten nicht geladen werden.';

  @override
  String notificationFriendRequest(String name) {
    return '$name folgt dir';
  }

  @override
  String notificationFriendAccepted(String name) {
    return '$name folgt dir zurück';
  }

  @override
  String get angelBirdQuestion =>
      'Lust auf eine Debatte über einen deiner Top-5-Filme? Die BFilm-Community möchte deine Meinung hören.';

  @override
  String get angelBirdYes => 'Ja, lass uns debattieren';

  @override
  String get angelBirdNotNow => 'Jetzt nicht';

  @override
  String get angelBirdPickFilm => 'Wähle einen Film für die Debatte';

  @override
  String get angelBirdEmptyTop5 =>
      'Deine Top 5 sind leer. Füge fünf Filme hinzu, um zu debattieren.';

  @override
  String get angelBirdLoadFailed => 'Deine Top 5 konnten nicht geladen werden.';

  @override
  String get angelBirdRetry => 'Noch einmal versuchen';

  @override
  String get angelBirdReviewQuestion =>
      'Möchtest du über diese Meinung debattieren? Wähle jemanden aus dem Gespräch.';

  @override
  String get angelBirdPickPerson => 'Mit wem möchtest du debattieren?';

  @override
  String get angelBirdNoPeople =>
      'Hier ist noch niemand für eine Debatte. Warte auf einen Kommentar.';

  @override
  String get angelBirdPeopleFailed =>
      'Die Leute zu dieser Meinung konnten nicht geladen werden.';

  @override
  String debateWaitingTitle(String name) {
    return 'Warten auf $name';
  }

  @override
  String debateWaitingBody(String name) {
    return 'Deine Einladung ist unterwegs. Die Debatte beginnt, sobald $name annimmt.';
  }

  @override
  String debateDeclined(String name) {
    return '$name kann gerade nicht debattieren. Frag jemand anderen aus dem Gespräch.';
  }

  @override
  String get debateInviteFailed =>
      'Deine Einladung konnte nicht gesendet werden. Versuch es noch einmal.';

  @override
  String get debateLoadFailed =>
      'Die Fragen konnten nicht geladen werden. Versuch es noch einmal.';

  @override
  String get debateSubmitFailed =>
      'Deine Antworten konnten nicht gesendet werden. Versuch es noch einmal.';

  @override
  String get debateRetry => 'Noch einmal versuchen';

  @override
  String get debateCancel => 'Abbrechen';

  @override
  String get debateDone => 'Fertig';

  @override
  String debateVsTitle(String name) {
    return 'Du gegen $name';
  }

  @override
  String debateQuestionCounter(int current, int total) {
    return 'Frage $current von $total';
  }

  @override
  String get debateResultWon => 'Du hast die Debatte gewonnen!';

  @override
  String debateResultLost(String name) {
    return '$name hat diese Runde gewonnen.';
  }

  @override
  String get debateResultTied => 'Unentschieden.';

  @override
  String debateScoreLine(int mine, String name, int theirs) {
    return 'Du $mine · $name $theirs';
  }

  @override
  String debateSagePointsWon(int points) {
    return '+$points BFilm-Punkte';
  }

  @override
  String debateSagePointsLost(int points, String name) {
    return '$points BFilm-Punkte gehen an $name.';
  }

  @override
  String get authSignIn => 'Anmelden';

  @override
  String get authEmail => 'E-Mail';

  @override
  String get authPassword => 'Passwort';

  @override
  String get authForgotPassword => 'Passwort vergessen?';

  @override
  String get authNoAccountPrompt => 'Noch kein Konto?';

  @override
  String get authSignUp => 'Registrieren';

  @override
  String get authCreateAccount => 'Konto erstellen';

  @override
  String get authUsername => 'Benutzername';

  @override
  String get authHaveAccountPrompt => 'Schon ein Konto?';

  @override
  String get authEmailRequired => 'Bitte gib deine E-Mail ein';

  @override
  String get authEmailInvalid => 'Bitte gib eine gültige E-Mail ein';

  @override
  String get authPasswordRequired => 'Bitte gib dein Passwort ein';

  @override
  String get authPasswordTooShort =>
      'Das Passwort braucht mindestens 6 Zeichen';

  @override
  String get authUsernameRequired => 'Bitte gib einen Benutzernamen ein';

  @override
  String get authUsernameTooShort =>
      'Der Benutzername braucht mindestens 6 Zeichen';

  @override
  String get authHidePassword => 'Passwort verbergen';

  @override
  String get authShowPassword => 'Passwort anzeigen';

  @override
  String get authOr => 'oder';

  @override
  String get authContinueWithApple => 'Weiter mit Apple';

  @override
  String get authContinueWithGoogle => 'Weiter mit Google';

  @override
  String get authContinueWithReddit => 'Weiter mit Reddit';

  @override
  String get authWelcomeBack => 'Willkommen zurück';

  @override
  String get authSignInSubtitle =>
      'Melde dich an und mach weiter, wo du aufgehört hast.';

  @override
  String get authCreateAccountSubtitle =>
      'Komm in die Community und teile deine Meinungen.';

  @override
  String get authMinLengthHint => 'Mindestens 6 Zeichen';

  @override
  String get authErrorInvalidCredentials =>
      'E-Mail oder Passwort ist falsch. Bitte versuch es noch einmal.';

  @override
  String get authErrorRegisterFailed =>
      'Dein Konto konnte nicht erstellt werden. Bitte versuch es noch einmal.';

  @override
  String get authErrorNetwork =>
      'Der Server ist nicht erreichbar. Prüfe deine Verbindung und versuch es noch einmal.';

  @override
  String get authCaptchaPrompt =>
      'Bestätige, dass du ein Mensch bist, um fortzufahren.';

  @override
  String get authErrorCaptcha =>
      'Die Sicherheitsprüfung hat nicht geklappt. Prüfe deine Verbindung und versuch es noch einmal.';

  @override
  String get authErrorGoogle =>
      'Die Anmeldung mit Google hat nicht geklappt. Bitte versuch es noch einmal.';

  @override
  String get authErrorWrongPassword =>
      'Falsches Passwort. Bitte versuch es noch einmal.';

  @override
  String get authConnectGoogleTitle => 'Google verbinden';

  @override
  String get authConnectGoogleBody =>
      'Du hast schon ein BFilm-Konto mit dieser E-Mail. Gib einmal dein Passwort ein, um dich künftig mit Google anzumelden.';

  @override
  String get authConnectGoogleAction => 'Verbinden';

  @override
  String get appWindowTitle => 'BFilm';

  @override
  String get navHome => 'Start';

  @override
  String get navProfile => 'Profil';

  @override
  String get navChallenges => 'Challenges';

  @override
  String youHeroFriendsWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends watched',
      one: '1 friend watched',
    );
    return '$_temp0';
  }

  @override
  String get youHeroSeeTakes => 'See their takes';

  @override
  String get youTabForYou => 'For you';

  @override
  String get youTabTrending => 'Trending';

  @override
  String exploreOpenProfile(String name) {
    return 'Profil von $name öffnen';
  }

  @override
  String get authPromoLabel => 'Was du auf BFilm machen kannst';

  @override
  String get authPromoPause => 'Animation anhalten';

  @override
  String get authPromoPlay => 'Animation abspielen';

  @override
  String get authPromoTop5 => 'Stell deine Top 5 zusammen';

  @override
  String get authPromoTop5Body =>
      'Wähle deine fünf Lieblingsfilme. Sie stehen ganz oben in deinem Profil.';

  @override
  String get authPromoCollections => 'Jeder Film an seinem Platz';

  @override
  String get authPromoCollectionsBody =>
      'Merk dir, was du sehen willst. Danach wandert er zu Gesehen.';

  @override
  String get authPromoChallenge => 'Tritt gegen Freunde an';

  @override
  String get authPromoChallengeBody =>
      'Wähle ein paar Filme und lade Freunde ein, oder öffne die Challenge für alle.';

  @override
  String get authPromoTake => 'Gerade gesehen? Schreib deine Meinung';

  @override
  String get authPromoTakeBody =>
      'Sag, was dir geblieben ist und was du gefühlt hast.';

  @override
  String get authPromoChat => 'Redet darüber';

  @override
  String get authPromoChatBody =>
      'Schreib Freunden oder Gruppen und teile Meinungen und Themen im Chat.';

  @override
  String get authSlideshowPause => 'Fotos anhalten';

  @override
  String get authSlideshowPlay => 'Fotos abspielen';

  @override
  String get findActionAdd => 'Hinzufügen';

  @override
  String get findActionAdded => 'Hinzugefügt';

  @override
  String get reviewTranslate => 'Übersetzen';

  @override
  String get reviewShowOriginal => 'Original anzeigen';

  @override
  String get reviewTranslateFailed =>
      'Das konnte gerade nicht übersetzt werden.';

  @override
  String reviewQuote(String body) {
    return '„$body“';
  }

  @override
  String get exploreCreateButton => 'Create';

  @override
  String get topicCreateTitle => 'Create topic';

  @override
  String get createPostTitle => 'Beitrag erstellen';

  @override
  String get createYou => 'Du';

  @override
  String get createAudience => 'Public · Explore';

  @override
  String get createPreviewTitle => 'Preview';

  @override
  String exploreComposerHint(String name) {
    return 'What\'s on your mind about a film, $name?';
  }

  @override
  String get exploreComposerHintGuest => 'What\'s on your mind about a film?';

  @override
  String get topicFindMovie => 'Find a movie';

  @override
  String get topicSearchHint => 'Filme suchen';

  @override
  String get topicNoResults => 'Keine Filme gefunden';

  @override
  String get topicChangeMovie => 'Ändern';

  @override
  String get topicTypeLabel => 'Type';

  @override
  String get topicTagReview => 'Meinung';

  @override
  String get topicTagQuestion => 'Frage';

  @override
  String get topicTagDiscussion => 'Diskussion';

  @override
  String get topicReviewHint =>
      'Takes are about one movie and need how it made you feel.';

  @override
  String get topicBodyHint => 'Schreib deine Meinung, Frage oder Diskussion';

  @override
  String get topicPostButton => 'Posten';

  @override
  String get topicPostFailed =>
      'Das konnte nicht gepostet werden. Bitte versuch es noch einmal.';

  @override
  String get topicSearchFailed =>
      'Die Suche hat nicht geklappt. Bitte versuch es noch einmal.';

  @override
  String get createTypeTitle => 'Choose what you want to share.';

  @override
  String get createTypeReviewSubtitle =>
      'Tell people how a movie made you feel.';

  @override
  String get createTypeQuestionSubtitle =>
      'Ask about a movie or share a photo.';

  @override
  String get createTypeDiscussionSubtitle =>
      'Start a conversation about a movie or a photo.';

  @override
  String get createWriteReviewTitle => 'Schreib deine Meinung';

  @override
  String get createWriteQuestionTitle => 'Schreib deine Frage';

  @override
  String get createWriteDiscussionTitle => 'Starte die Diskussion';

  @override
  String get createReviewMovieTitle => 'Which movie is it about?';

  @override
  String get createReviewMovieHint =>
      'Your take appears on that movie\'s page.';

  @override
  String get createFeelTitle => 'Was hat er mit dir gemacht?';

  @override
  String get createFeelHint => 'Wähle ein Gefühl. Es steht bei deiner Meinung.';

  @override
  String get createSubjectTitle => 'Worum geht es?';

  @override
  String get createSubjectMovie => 'Um einen Film';

  @override
  String get createSubjectPhoto => 'Um ein Foto';

  @override
  String get createAddPhoto => 'Foto auswählen';

  @override
  String get createChangePhoto => 'Foto ändern';

  @override
  String get createPhotoFailed =>
      'Deine Fotos konnten nicht geöffnet werden. Bitte versuch es noch einmal.';

  @override
  String get createNext => 'Weiter';

  @override
  String get leaderboardTabLabel => 'Rangliste';

  @override
  String get leaderboardTitle => 'Top-Kritiker';

  @override
  String get leaderboardSubtitle => 'Nach Reaktionen auf ihre Meinungen';

  @override
  String get leaderboardHowItWorks => 'So funktioniert es';

  @override
  String get leaderboardPeriodWeek => 'Diese Woche';

  @override
  String get leaderboardPeriodMonth => 'Dieser Monat';

  @override
  String get leaderboardPeriodAll => 'Gesamt';

  @override
  String get leaderboardReactionsLabel => 'reactions';

  @override
  String leaderboardReactionsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reaktionen',
      one: 'Reaktion',
    );
    return '$_temp0';
  }

  @override
  String leaderboardReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Meinungen',
      one: '1 Meinung',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardYouSuffix => '(du)';

  @override
  String get leaderboardEmpty =>
      'In diesem Zeitraum gibt es noch keine Reaktionen.';

  @override
  String get leaderboardLoadFailed =>
      'Die Rangliste konnte nicht geladen werden.';

  @override
  String get leaderboardRetry => 'Noch einmal versuchen';

  @override
  String get howRankingTitle => 'So entsteht die Rangliste';

  @override
  String get howStep1Title => 'Schreib eine Meinung';

  @override
  String get howStep1Body =>
      'Teile deine Meinung zu einem Film. Sie erscheint in Entdecken und bei Freunden.';

  @override
  String get howStep2Title => 'Sammle Reaktionen';

  @override
  String get howStep2Body =>
      'Andere reagieren auf deine Meinung. Jede Reaktion zählt einen Punkt.';

  @override
  String get howStep3Title => 'Steig auf';

  @override
  String get howStep3Body =>
      'Wer im Zeitraum die meisten Reaktionen hat, steht auf dem Podium.';

  @override
  String get howNoteReset =>
      'Die Woche beginnt jeden Montag um 00:00 neu. Monat und Gesamt zählen weiter.';

  @override
  String get howNoteOncePerReview =>
      'Jeder kann einmal pro Meinung reagieren. Eigene Reaktionen zählen nicht.';

  @override
  String get howNoteTie =>
      'Bei Gleichstand steht vorn, wer die Zahl zuerst erreicht hat.';

  @override
  String get badgeWellArguedTitle => 'Gut begründet';

  @override
  String get badgeChangedMindTitle => 'Hat meine Meinung geändert';

  @override
  String get badgeDisagreeTitle => 'Anderer Meinung, aber fair';

  @override
  String get profileStatComments => 'Kommentare';

  @override
  String get profileStatReactions => 'Reaktionen';

  @override
  String get topicDetailTitle => 'Topic';

  @override
  String topicCommentsHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kommentare',
      one: '1 Kommentar',
      zero: 'Noch keine Kommentare',
    );
    return '$_temp0';
  }

  @override
  String get topicAboutFilm => 'Über diesen Film';

  @override
  String get topicBeFirst => 'Antworte als Erstes.';

  @override
  String get authClose => 'Schließen';

  @override
  String get authReasonSearch =>
      'Melde dich an, um Filme zu suchen und hinzuzufügen';

  @override
  String get authReasonProfile => 'Melde dich an, um dein Profil zu öffnen';

  @override
  String get authReasonChallenges =>
      'Melde dich an, um bei Challenges mitzumachen';

  @override
  String get authReasonExplore =>
      'Melde dich an, um Meinungen und Themen zu entdecken';

  @override
  String get authReasonNotifications =>
      'Melde dich an, um deine Mitteilungen zu sehen';

  @override
  String get authReasonFilm => 'Melde dich an, um den Film zu öffnen';

  @override
  String get authReasonHome =>
      'Melde dich an, um deine Filme, Freunde und Meinungen zu sehen';

  @override
  String get authGuestPromptTitle =>
      'Melde dich an, um deine Filme und Freunde zu sehen';

  @override
  String get authGuestPromptBody =>
      'Kommende Filme und Neuigkeiten sind für alle offen. Melde dich an, um Listen anzulegen und mitzureden.';

  @override
  String get browseSectionDiscover => 'Entdecken';

  @override
  String get browseTopTakes => 'Top 100 Meinungen';

  @override
  String get browsePopularFilms => 'Beliebteste Filme';

  @override
  String get browseByYear => 'Nach Jahr';

  @override
  String get browseByStreaming => 'Nach Streamingdienst';

  @override
  String get browseSectionTopics => 'Beliebteste Themen';

  @override
  String get browsePolls => 'Umfragen';

  @override
  String get browseConversations => 'Gespräche';

  @override
  String get browseScenes => 'Szenen';

  @override
  String get browseQuestions => 'Fragen';

  @override
  String get browseSectionFilmSage => 'BFilm';

  @override
  String get browseNewHere => 'Neu hier?';

  @override
  String get browseSocialMedia => 'Soziale Medien';

  @override
  String get browseFollowUs => 'Folge uns';

  @override
  String get browseGifts => 'Geschenke';

  @override
  String get browseContact => 'Kontakt';

  @override
  String get browseTerms => 'Nutzungsbedingungen / Community-Regeln';

  @override
  String get browseYearsTitle => 'Wähle ein Jahr';

  @override
  String browseDecade(String decade) {
    return '${decade}er';
  }

  @override
  String get browseServicesTitle => 'Wähle einen Streamingdienst';

  @override
  String get browseServicesEmpty => 'Keine Streamingdienste verfügbar.';

  @override
  String get browseFilmsEmpty => 'Hier gibt es noch keine Filme.';

  @override
  String get browseTakesEmpty => 'Hier wurde noch nichts gepostet.';

  @override
  String get browseComingSoonTitle => 'Demnächst';

  @override
  String get browseComingSoonBody =>
      'Wir arbeiten noch an dieser Seite. Schau bald wieder vorbei.';

  @override
  String get browseByGenre => 'Nach Genre';

  @override
  String get browseByCountry => 'Nach Land';

  @override
  String get browseByLanguage => 'Nach Sprache';

  @override
  String get browseGenresTitle => 'Wähle ein Genre';

  @override
  String get browseCountriesTitle => 'Wähle ein Land';

  @override
  String get browseCountriesHint =>
      'Beliebte Filme im Streaming in jedem Land.';

  @override
  String browseStreamingIn(String country) {
    return 'Im Streaming in $country';
  }

  @override
  String get browseLanguagesTitle => 'Wähle eine Sprache';

  @override
  String get browsePickEmpty => 'Gerade gibt es nichts zur Auswahl.';

  @override
  String get browseLanguageEn => 'Englisch';

  @override
  String get browseLanguageFr => 'Französisch';

  @override
  String get browseLanguageEs => 'Spanisch';

  @override
  String get browseLanguageIt => 'Italienisch';

  @override
  String get browseLanguageDe => 'Deutsch';

  @override
  String get browseLanguagePt => 'Portugiesisch';

  @override
  String get browseLanguageRu => 'Russisch';

  @override
  String get browseLanguageAr => 'Arabisch';

  @override
  String get browseLanguageTr => 'Türkisch';

  @override
  String get browseLanguageHi => 'Hindi';

  @override
  String get browseLanguageKo => 'Koreanisch';

  @override
  String get browseLanguageJa => 'Japanisch';

  @override
  String get browseLanguageZh => 'Chinesisch';

  @override
  String get browseLanguageSv => 'Schwedisch';

  @override
  String get overviewPlayTrailer => 'Trailer';

  @override
  String get overviewTrailerUnavailable =>
      'Der Trailer konnte nicht geöffnet werden.';

  @override
  String get overviewLoading => 'Wird geladen…';

  @override
  String get overviewNoCastCrew => 'Noch keine Angaben zu Besetzung und Team.';

  @override
  String get overviewOfferStream => 'Streamen';

  @override
  String get overviewOfferFree => 'Kostenlos';

  @override
  String get overviewOfferTvProvider => 'Mit TV-Anbieter';

  @override
  String get overviewOfferRent => 'Leihen';

  @override
  String get overviewOfferBuy => 'Kaufen';

  @override
  String get overviewCloseTrailer => 'Trailer schließen';

  @override
  String get filmToWatch => 'Vormerken';

  @override
  String get filmSimilar => 'Ähnliche Filme';

  @override
  String get filmRelated => 'Verwandte Filme';

  @override
  String get filmSuggest => 'Empfehlen';

  @override
  String get filmListFailed =>
      'Deine Liste konnte nicht geändert werden. Versuch es noch einmal.';

  @override
  String get filmExperience => 'Dein Erlebnis';

  @override
  String get filmFeelingsHint => 'Wähle bis zu 3';

  @override
  String filmFeelingsCount(String count) {
    return '$count von 3 gewählt';
  }

  @override
  String get filmFeelingsSave => 'Save';

  @override
  String get filmFeelingsClear => 'Clear';

  @override
  String feelingOthers(String feeling, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andere auch',
      one: '1 andere Person auch',
      zero: 'du bist die erste Person',
    );
    return '$feeling: $_temp0';
  }

  @override
  String get feelingNoRoom =>
      'Drei sind das Maximum. Tippe eins von deinen an, um es zu entfernen.';

  @override
  String get feelingSayWhy => 'Sag, warum';

  @override
  String get filmAudiencePositive => 'enjoyed it';

  @override
  String get filmYourTakeTitle => 'Deine Meinung';

  @override
  String filmTakeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Meinungen',
      one: '1 Meinung',
    );
    return '$_temp0';
  }

  @override
  String get filmTopTake => 'Heiße Meinung';

  @override
  String filmShowMoreTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Meinungen anzeigen',
      one: '1 weitere Meinung anzeigen',
    );
    return '$_temp0';
  }

  @override
  String get filmShowLessTakes => 'Weniger anzeigen';

  @override
  String get filmShareYourTake => 'Teile deine Meinung';

  @override
  String get filmAddTake => 'Add take';

  @override
  String overviewFriendStoryNew(String name, String feeling) {
    return '$name, neu: $feeling';
  }

  @override
  String overviewFriendStorySeen(String name, String feeling) {
    return '$name: $feeling';
  }

  @override
  String filmPersonFeelings(String feelings) {
    return 'Gefühlt: $feelings';
  }

  @override
  String filmTakeComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kommentare',
      one: '1 Kommentar',
      zero: 'Keine Kommentare',
    );
    return '$_temp0';
  }

  @override
  String get personBiography => 'Biografie';

  @override
  String get personFilmography => 'Filme';

  @override
  String get personHeight => 'Größe';

  @override
  String get personBorn => 'Geboren';

  @override
  String get personDied => 'Gestorben';

  @override
  String get personNoFilms => 'Noch keine Filme zu dieser Person gefunden.';

  @override
  String get personLoadFailed =>
      'Die Seite dieser Person konnte nicht geladen werden.';

  @override
  String personAsCharacter(String character) {
    return 'als $character';
  }

  @override
  String get createScrollDown => 'Nach unten scrollen';

  @override
  String get reviewAlreadyShared => 'Das hast du schon geteilt.';

  @override
  String get reviewNeedsFeeling =>
      'Wähle zuerst, was du gefühlt hast, und teile dann deine Meinung.';

  @override
  String get reviewYourTake => 'Deine Meinung, andere reagieren darauf';

  @override
  String get reviewBeFirstComment => 'Kommentiere diese Meinung als Erstes.';

  @override
  String get takeMenuTooltip => 'Weitere Optionen';

  @override
  String get takeActionShare => 'An Freunde senden';

  @override
  String get takeActionEdit => 'Bearbeiten';

  @override
  String get takeActionDelete => 'Löschen';

  @override
  String get takeActionReport => 'Melden';

  @override
  String get takeEdited => 'bearbeitet';

  @override
  String get takeCancel => 'Abbrechen';

  @override
  String get takeEditTitle => 'Meinung bearbeiten';

  @override
  String get takeEditSave => 'Speichern';

  @override
  String get takeEditSaved => 'Deine Meinung wurde aktualisiert.';

  @override
  String get takeEditFailed =>
      'Deine Änderungen konnten nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String get takeDeleteTitle => 'Diese Meinung löschen?';

  @override
  String get takeDeleteBody =>
      'Sie verschwindet für alle, samt ihren Kommentaren.';

  @override
  String get takeDeleted => 'Meinung gelöscht.';

  @override
  String get takeDeleteFailed =>
      'Das konnte nicht gelöscht werden. Versuch es noch einmal.';

  @override
  String get takeReportTitle => 'Diese Meinung melden';

  @override
  String get takeReportHint =>
      'Warum meldest du sie? Nur die Moderation sieht Meldungen.';

  @override
  String get takeReportSpam => 'Spam';

  @override
  String get takeReportHarassment => 'Belästigung oder Mobbing';

  @override
  String get takeReportHate => 'Hassrede';

  @override
  String get takeReportSpoiler => 'Nicht markierter Spoiler';

  @override
  String get takeReportOther => 'Etwas anderes';

  @override
  String get takeReportDetailsHint => 'Einzelheiten hinzufügen (optional)';

  @override
  String get takeReportSend => 'Meldung senden';

  @override
  String get takeReportThanks => 'Danke. Unser Team schaut es sich an.';

  @override
  String get takeReportFailed =>
      'Die Meldung konnte nicht gesendet werden. Versuch es noch einmal.';

  @override
  String get takeShareTitle => 'An Freunde senden';

  @override
  String get takeShareMessageHint => 'Nachricht hinzufügen (optional)';

  @override
  String get takeShareNoFriends =>
      'Füge Freunde hinzu, um ihnen Meinungen zu senden.';

  @override
  String get takeShareFriendsFailed =>
      'Deine Freunde konnten nicht geladen werden.';

  @override
  String get takeShareFailed =>
      'Das konnte nicht gesendet werden. Versuch es noch einmal.';

  @override
  String get notificationTakeGone => 'Diese Meinung gibt es nicht mehr.';

  @override
  String get mentionSuggestionsLabel => 'Freund erwähnen';

  @override
  String takeShareSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'An $count Freunde senden',
      one: 'An 1 Freund senden',
      zero: 'Senden',
    );
    return '$_temp0';
  }

  @override
  String takeShareSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'An $count Freunde gesendet',
      one: 'An 1 Freund gesendet',
    );
    return '$_temp0';
  }

  @override
  String notificationTakeShared(String name) {
    return '$name hat dir eine Meinung gesendet';
  }

  @override
  String get reviewVoteUp => 'Dafür';

  @override
  String get reviewVoteDraw => 'Neutral';

  @override
  String get reviewVoteDown => 'Dagegen';

  @override
  String storyTake(String film) {
    return 'Hat eine Meinung zu $film geteilt';
  }

  @override
  String storyQuestion(String film) {
    return 'Hat etwas zu $film gefragt';
  }

  @override
  String storyDiscussion(String film) {
    return 'Hat eine Diskussion zu $film gestartet';
  }

  @override
  String storyPoll(String film) {
    return 'Hat eine Umfrage zu $film erstellt';
  }

  @override
  String storyScene(String film) {
    return 'Hat eine Szene aus $film geteilt';
  }

  @override
  String storyComment(String film) {
    return 'Hat einen Beitrag zu $film kommentiert';
  }

  @override
  String get storyUnknownFilm => 'einem Film';

  @override
  String get storyOpen => 'Öffnen';

  @override
  String get storyClose => 'Schließen';

  @override
  String storyRingLabel(String name) {
    return 'Story von $name';
  }

  @override
  String get storiesTitle => 'Storys deiner Freunde';

  @override
  String get inboxUnreadFilter => 'Ungelesen';

  @override
  String get chatDraft => 'Entwurf';

  @override
  String get chatNewMessages => 'Neue Nachrichten';

  @override
  String get chatSearchHere => 'In diesem Chat suchen';

  @override
  String get chatSearchPrevious => 'Voriges Ergebnis';

  @override
  String get chatSearchNext => 'Nächstes Ergebnis';

  @override
  String get chatToNewest => 'Zur neuesten Nachricht';

  @override
  String get inboxSearch => 'Suche';

  @override
  String get inboxSearchHint => 'Gespräche suchen';

  @override
  String get inboxCloseSearch => 'Suche schließen';

  @override
  String get inboxUnreadOnly => 'Nur Ungelesene anzeigen';

  @override
  String get inboxAddFriend => 'Freund hinzufügen';

  @override
  String get inboxCreate => 'Neuer Chat';

  @override
  String get inboxNewMessage => 'Neue Nachricht';

  @override
  String get inboxCreateGroup => 'Gruppe erstellen';

  @override
  String get inboxAllChats => 'Alle Chats';

  @override
  String get inboxAllFilter => 'Alle';

  @override
  String get inboxGroupsFilter => 'Gruppen';

  @override
  String get inboxEmptyTitle => 'Noch keine Gespräche';

  @override
  String get inboxEmptyBody => 'Schreib einem Freund, um loszulegen.';

  @override
  String get inboxNoResults => 'Keine Gespräche gefunden';

  @override
  String get inboxLoadFailed =>
      'Deine Nachrichten konnten nicht geladen werden.';

  @override
  String inboxYouSaid(String text) {
    return 'Du: $text';
  }

  @override
  String get inboxNoMessagesYet => 'Noch keine Nachrichten';

  @override
  String get inboxGroupName => 'Gruppenname';

  @override
  String get inboxPickFriends => 'Freunde auswählen';

  @override
  String get inboxPickFriend => 'Einem Freund schreiben';

  @override
  String get inboxNoFriends =>
      'Füge zuerst Freunde hinzu, um mit ihnen zu chatten.';

  @override
  String get inboxCreateAction => 'Erstellen';

  @override
  String get inboxCancel => 'Abbrechen';

  @override
  String get inboxCreateFailed =>
      'Das konnte nicht erstellt werden. Versuch es noch einmal.';

  @override
  String inboxMembers(int count) {
    return '$count Mitglieder';
  }

  @override
  String get inboxGroupPhoto => 'Gruppenfoto hinzufügen';

  @override
  String get inboxGroupDescription => 'Beschreibung (optional)';

  @override
  String get inboxPhotoFailed =>
      'Erstellt, aber das Foto wurde nicht hochgeladen.';

  @override
  String get chatOpenInfo => 'Gruppeninfo';

  @override
  String get groupInfoTitle => 'Gruppeninfo';

  @override
  String get groupInfoDescription => 'Beschreibung';

  @override
  String get groupInfoNoDescription => 'Noch keine Beschreibung.';

  @override
  String groupInfoMembers(int count) {
    return 'Mitglieder · $count';
  }

  @override
  String get groupInfoYou => 'Du';

  @override
  String get groupInfoCreator => 'Ersteller';

  @override
  String inboxUnreadLabel(int count) {
    return '$count ungelesen';
  }

  @override
  String get chatHint => 'Nachricht senden';

  @override
  String get chatSend => 'Senden';

  @override
  String get chatStart => 'Beginne das Gespräch';

  @override
  String get chatSendFailed =>
      'Nachricht nicht gesendet. Versuch es noch einmal.';

  @override
  String get inboxSelectChat => 'Wähle ein Gespräch, um zu chatten';

  @override
  String get chatMenu => 'Gruppenmenü';

  @override
  String get chatReport => 'Melden';

  @override
  String get chatLeaveGroup => 'Gruppe verlassen';

  @override
  String get chatShareBody => 'Sende die Gruppe in ein Gespräch.';

  @override
  String get chatReportTitle => 'Diese Gruppe melden';

  @override
  String get chatReportBody =>
      'Sag uns, was nicht stimmt. Mitglieder erfahren davon nichts.';

  @override
  String get chatReportSpam => 'Spam oder Betrug';

  @override
  String get chatReportHarassment => 'Belästigung';

  @override
  String get chatReportOther => 'Etwas anderes';

  @override
  String get chatReportSent => 'Meldung gesendet';

  @override
  String get chatCancel => 'Abbrechen';

  @override
  String get chatClose => 'Schließen';

  @override
  String get chatBack => 'Zurück';

  @override
  String get chatActionFailed =>
      'Das hat nicht geklappt. Versuch es noch einmal.';

  @override
  String get chatPinned => 'Angeheftet';

  @override
  String chatPinnedCount(int count) {
    return 'Angeheftet ($count)';
  }

  @override
  String get chatReply => 'Antworten';

  @override
  String chatReplyingTo(String name) {
    return 'Antwort an $name';
  }

  @override
  String get chatCancelReply => 'Antwort abbrechen';

  @override
  String get chatPin => 'Nachricht anheften';

  @override
  String get chatUnpin => 'Nachricht lösen';

  @override
  String get chatMessagePinned => 'Nachricht angeheftet';

  @override
  String get chatMessageUnpinned => 'Nachricht gelöst';

  @override
  String chatMention(String name) {
    return '$name erwähnen';
  }

  @override
  String get chatViewProfile => 'Profil ansehen';

  @override
  String get chatMoreReactions => 'Weitere Reaktionen';

  @override
  String chatNotified(String names) {
    return '$names benachrichtigt';
  }

  @override
  String get chatNoMatch => 'Keine Treffer';

  @override
  String get chatAdd => 'Foto, Video, Film oder Umfrage hinzufügen';

  @override
  String get chatEmojiButton => 'Emojis, GIFs und Sticker';

  @override
  String get chatAddTitle => 'Zum Chat hinzufügen';

  @override
  String get chatPhoto => 'Foto';

  @override
  String get chatPhotoBody => 'Wähle ein Foto von deinem Gerät.';

  @override
  String get chatVideo => 'Video';

  @override
  String get chatVideoBody => 'Wähle ein Video von deinem Gerät.';

  @override
  String get chatMovie => 'Film';

  @override
  String get chatMovieBody => 'Suche einen Film und teile ihn als Karte.';

  @override
  String get chatPoll => 'Umfrage';

  @override
  String get chatPollBody => 'Stell der Gruppe eine Frage.';

  @override
  String get chatSendPhoto => 'Foto senden';

  @override
  String get chatSendVideo => 'Video senden';

  @override
  String get chatShareMovie => 'Film teilen';

  @override
  String get chatNewPoll => 'Neue Umfrage';

  @override
  String get chatCaption => 'Bildunterschrift hinzufügen';

  @override
  String get chatPollQuestion => 'Stell eine Frage';

  @override
  String chatPollOption(int number) {
    return 'Antwort $number';
  }

  @override
  String get chatAddOption => 'Antwort hinzufügen';

  @override
  String get chatAllowedReactions => 'Erlaubte Reaktionen auf diesen Beitrag';

  @override
  String get chatAllowedReactionsBody =>
      'Mitglieder können mit den gewählten Emojis reagieren. Sie halten dafür eine Nachricht gedrückt.';

  @override
  String get chatPollInvalid =>
      'Füge eine Frage und mindestens zwei Antworten hinzu';

  @override
  String get chatFileTooBig => 'Die Datei ist zu groß (höchstens 12 MB)';

  @override
  String get chatSearchMovie => 'Film suchen';

  @override
  String get chatSearchMovieHint => 'Filmtitel';

  @override
  String get chatNoMovie => 'Kein Film gefunden.';

  @override
  String chatVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stimmen',
      one: '1 Stimme',
    );
    return '$_temp0';
  }

  @override
  String get chatPlayVideo => 'Video abspielen';

  @override
  String get chatGif => 'GIF';

  @override
  String get chatSticker => 'Sticker';

  @override
  String get chatTabEmoji => 'Emojis';

  @override
  String get chatTabGif => 'GIF';

  @override
  String get chatTabStickers => 'Sticker';

  @override
  String get chatSearchEmoji => 'Finde das perfekte Emoji';

  @override
  String get chatSearchGif => 'GIFs suchen';

  @override
  String get chatSearchStickers => 'Sticker suchen';

  @override
  String chatNothingFound(String query) {
    return 'Nichts gefunden für „$query“.';
  }

  @override
  String get chatCatFrequent => 'Oft verwendet';

  @override
  String get chatCatFaces => 'Gesichter';

  @override
  String get chatCatHands => 'Hände';

  @override
  String get chatCatObjects => 'Gegenstände';

  @override
  String get chatCatSymbols => 'Symbole';

  @override
  String get chatClosePicker => 'Auswahl schließen';

  @override
  String sysPinned(String name) {
    return '$name hat eine Nachricht angeheftet';
  }

  @override
  String sysRemoved(String name, String target) {
    return '$name hat $target aus der Gruppe entfernt';
  }

  @override
  String sysLeft(String name) {
    return '$name hat die Gruppe verlassen';
  }

  @override
  String sysHeritage(String name, String target) {
    return '$name hat $target zum Erben der Gruppe gemacht';
  }

  @override
  String sysPassed(String name, String target) {
    return '$name hat die Gruppe an $target übergeben und sie verlassen';
  }

  @override
  String sysVoteStarted(String name) {
    return '$name hat abstimmen lassen, ob die Gruppe bleibt';
  }

  @override
  String sysVoteCancelled(String name) {
    return '$name hat die Abstimmung abgebrochen';
  }

  @override
  String get sysVoteKeep =>
      'Die Mehrheit will die Gruppe behalten. Wählt jetzt, wem sie gehören soll.';

  @override
  String sysVoteOwnerWon(String target) {
    return '$target hat die Abstimmung gewonnen und führt jetzt die Gruppe';
  }

  @override
  String get voteKeepTitle => 'Diese Gruppe behalten?';

  @override
  String voteKeepBody(String name, String time) {
    return '$name möchte gehen. Die Mitglieder können noch $time abstimmen. Die Mehrheit entscheidet, bei Gleichstand bleibt die Gruppe.';
  }

  @override
  String get voteStay => 'Behalten';

  @override
  String get voteDelete => 'Löschen';

  @override
  String voteKeepTally(int stay, int delete) {
    return 'Behalten $stay · Löschen $delete';
  }

  @override
  String get voteOwnPoll =>
      'Bei deiner eigenen Abstimmung kannst du nicht mitstimmen.';

  @override
  String get voteCancel => 'Abbrechen und Ersteller bleiben';

  @override
  String get voteOwnerTitle => 'Wem soll die Gruppe gehören?';

  @override
  String voteOwnerBody(String time) {
    return 'Die Gruppe bleibt. Wähle ein anderes Mitglied. Noch $time.';
  }

  @override
  String get voteOwnerHint => 'Tippe auf ein Mitglied, um abzustimmen.';

  @override
  String get voteOwnerChange => 'Du kannst deine Stimme bis zum Ende ändern.';

  @override
  String voteTimeLeft(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String get voteRunning => 'Es läuft schon eine Abstimmung';

  @override
  String get leaveCreatorTitle => 'Du hast diese Gruppe erstellt';

  @override
  String get leaveCreatorBody =>
      'Entscheide, was mit der Gruppe passiert, bevor du gehst.';

  @override
  String get leavePass => 'Gruppe übergeben';

  @override
  String get leavePassBody => 'Wähle ein Mitglied. Es übernimmt sofort.';

  @override
  String get leaveVote => 'Die Gruppe entscheiden lassen';

  @override
  String get leaveVoteBody =>
      'Die Mitglieder stimmen ab, ob die Gruppe bleibt, und dann, wem sie gehört. Jede Abstimmung dauert 24 Stunden.';

  @override
  String get leavePickTitle => 'Wer übernimmt?';

  @override
  String get leavePickBody =>
      'Die Person führt die Gruppe und kann sie melden, teilen und boosten.';

  @override
  String get leaveContinue => 'Weiter';

  @override
  String leavePassConfirmTitle(String name) {
    return 'An $name übergeben und gehen?';
  }

  @override
  String leavePassConfirmBody(String name) {
    return '$name führt die Gruppe ab sofort. Du verlässt sie.';
  }

  @override
  String get leavePassConfirm => 'Übergeben und gehen';

  @override
  String get leaveVoteConfirmTitle => 'Abstimmung starten?';

  @override
  String get leaveVoteConfirmBody =>
      'Schritt 1: Die Mitglieder stimmen 24 Stunden lang ab, ob die Gruppe bleibt. Ist die Mehrheit dafür, wählen sie in Schritt 2 weitere 24 Stunden lang, wem sie gehört. Bis dahin bleibst du Ersteller.';

  @override
  String get leaveVoteConfirm => 'Abstimmung starten';

  @override
  String leaveSimpleTitle(String group) {
    return '$group verlassen?';
  }

  @override
  String get leaveSimpleBody =>
      'Du siehst dann keine Nachrichten dieser Gruppe mehr.';

  @override
  String confirmType(String name) {
    return 'Gib zur Bestätigung $name ein';
  }

  @override
  String get groupInfoSearch => 'Mitglieder suchen';

  @override
  String groupInfoNoMatch(String query) {
    return 'Kein Mitglied passt zu „$query“.';
  }

  @override
  String get groupInfoHeritage => 'Gruppenleitung';

  @override
  String memberViewProfileBody(String name) {
    return 'Sieh dir Filme und Sammlungen von $name an.';
  }

  @override
  String get memberMakeHeritage => 'Zur Gruppenleitung machen';

  @override
  String memberMakeHeritageBody(String name) {
    return '$name übernimmt die Gruppe. Du wirst einfaches Mitglied.';
  }

  @override
  String get memberRemove => 'Aus der Gruppe entfernen';

  @override
  String memberRemoveBody(String name) {
    return '$name verliert den Zugang zur Gruppe und ihren Nachrichten.';
  }

  @override
  String memberMakeHeritageTitle(String name) {
    return '$name die Gruppenleitung geben?';
  }

  @override
  String memberMakeHeritageConfirmBody(String name) {
    return '$name führt die Gruppe und kann sie melden, teilen und boosten. Du bleibst einfaches Mitglied.';
  }

  @override
  String memberRemoveTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String memberRemoveConfirmBody(String name, String group) {
    return '$name verliert den Zugang zu $group und sieht keine neuen Nachrichten.';
  }

  @override
  String memberRemoveConfirm(String name) {
    return '$name entfernen';
  }

  @override
  String get chatVideoFailed => 'Dieses Video konnte nicht abgespielt werden.';

  @override
  String get chatPauseVideo => 'Video anhalten';

  @override
  String get chatFullScreen => 'Vollbild';

  @override
  String get chatMute => 'Stummschalten';

  @override
  String get chatUnmute => 'Ton an';

  @override
  String get chatMutedToast => 'Chat stummgeschaltet';

  @override
  String get chatUnmutedToast => 'Chat nicht mehr stumm';

  @override
  String get chatPinChat => 'Oben anheften';

  @override
  String get chatUnpinChat => 'Nicht mehr anheften';

  @override
  String get chatMarkUnread => 'Als ungelesen markieren';

  @override
  String get chatMarkRead => 'Als gelesen markieren';

  @override
  String get chatClearHistory => 'Verlauf löschen';

  @override
  String get chatClearTitle => 'Den Verlauf löschen?';

  @override
  String get chatClearBody =>
      'Alle bisherigen Nachrichten verschwinden für dich. Die anderen sehen sie weiter.';

  @override
  String get chatCleared => 'Verlauf gelöscht';

  @override
  String get chatDeleteChat => 'Chat löschen';

  @override
  String get chatDeleteChatTitle => 'Diesen Chat löschen?';

  @override
  String chatDeleteChatBody(String name) {
    return 'Er verschwindet aus deinem Postfach, samt Verlauf für dich. Er kommt zurück, wenn $name wieder schreibt.';
  }

  @override
  String get chatChatDeleted => 'Chat gelöscht';

  @override
  String chatBlock(String name) {
    return '$name blockieren';
  }

  @override
  String chatUnblock(String name) {
    return 'Blockierung von $name aufheben';
  }

  @override
  String chatBlockTitle(String name) {
    return '$name blockieren?';
  }

  @override
  String get chatBlockBody =>
      'Ihr könnt euch nicht mehr schreiben, bis du die Blockierung aufhebst. Die Person erfährt nichts davon.';

  @override
  String chatBlockedToast(String name) {
    return '$name ist blockiert';
  }

  @override
  String chatUnblockedToast(String name) {
    return '$name ist nicht mehr blockiert';
  }

  @override
  String chatYouBlocked(String name) {
    return 'Du hast $name blockiert.';
  }

  @override
  String get chatBlockedYou => 'Du kannst in diesem Gespräch nicht antworten.';

  @override
  String get chatBlockedPeople => 'Blockierte Personen';

  @override
  String get chatNoBlocked => 'Du hast niemanden blockiert.';

  @override
  String get chatUnblockShort => 'Freigeben';

  @override
  String get chatCopy => 'Text kopieren';

  @override
  String get chatCopied => 'Kopiert';

  @override
  String get chatEdit => 'Bearbeiten';

  @override
  String get chatEditing => 'Nachricht bearbeiten';

  @override
  String get chatCancelEdit => 'Bearbeiten abbrechen';

  @override
  String get chatDeleteMessage => 'Löschen';

  @override
  String get chatDeleteMessageTitle => 'Diese Nachricht löschen?';

  @override
  String get chatDeleteMessageBody => 'Sie wird für alle im Chat gelöscht.';

  @override
  String get chatMessageDeleted => 'Diese Nachricht wurde gelöscht';

  @override
  String get chatEdited => 'bearbeitet';

  @override
  String get chatReportMessage => 'Nachricht melden';

  @override
  String get chatReportHate => 'Hassrede';

  @override
  String get chatReportNsfw => 'Sexuelle Inhalte';

  @override
  String get chatSeen => 'Gelesen';

  @override
  String get chatAddMembers => 'Mitglieder hinzufügen';

  @override
  String chatAddMembersTitle(String name) {
    return 'Zu $name hinzufügen';
  }

  @override
  String get chatAddMembersNone => 'Alle deine Freunde sind schon hier.';

  @override
  String get chatAddSelected => 'Hinzufügen';

  @override
  String get chatMembersAdded => 'Mitglieder hinzugefügt';

  @override
  String get chatConfirm => 'Confirm';

  @override
  String get chatViewProfileMenu => 'Profil ansehen';

  @override
  String inboxChatOptions(String name) {
    return 'Options for $name';
  }

  @override
  String get inboxPinnedLabel => 'Angeheftet';

  @override
  String get inboxMutedLabel => 'Stumm';

  @override
  String sysAdded(String name, String target) {
    return '$name hat $target hinzugefügt';
  }

  @override
  String get homeTopicFirstReply => 'Antworte als Erstes';

  @override
  String get homeFriendsActivityTitle => 'Aktivität von Freunden';

  @override
  String get homeFriendsActivityResize => 'Größe der Freundesaktivität ändern';

  @override
  String get topicTitleHint => 'Titel (optional)';

  @override
  String get topicSeeMore => 'Mehr anzeigen';

  @override
  String get topicCommentsExpand => 'Expand comments';

  @override
  String get topicCommentsShrink => 'Shrink comments';

  @override
  String get chatTakeShared => 'Hat eine Meinung geteilt';

  @override
  String get chatTopicShared => 'Hat ein Thema geteilt';

  @override
  String get chatTaggedYou => 'Hat dich in einem Kommentar markiert';

  @override
  String get chatYouTagged => 'Du hast die Person in einem Kommentar markiert';

  @override
  String get chatTaggedThem => 'Hat sie in einem Kommentar markiert';

  @override
  String get chatYouSharedTopic => 'Du hast ein Thema geteilt';

  @override
  String get chatYouSharedTake => 'Du hast eine Meinung geteilt';

  @override
  String get commentAddPhoto => 'Foto hinzufügen';

  @override
  String get commentRemovePhoto => 'Foto entfernen';

  @override
  String get takeFeltLabel => 'Felt';

  @override
  String homeEditList(String list) {
    return '$list bearbeiten';
  }

  @override
  String get homeEditListAdd => 'Film hinzufügen';

  @override
  String homeEditListRemove(String title) {
    return '$title entfernen';
  }

  @override
  String get homeEditListEmpty => 'Hier gibt es noch keine Filme.';

  @override
  String get homeEditListFull =>
      'Deine Top 5 sind voll. Entferne einen Film, um einen anderen hinzuzufügen.';

  @override
  String get homeLensHint => 'Zieh deinen Finger über die Cover';

  @override
  String homeLensOpen(String title) {
    return '$title öffnen';
  }

  @override
  String get homeListMore => 'Weitere Optionen';

  @override
  String get homeListShare => 'Teile deine Liste';

  @override
  String get homeListRandom => 'Zufällig auswählen';

  @override
  String get homeListShuffle => 'Einen anderen wählen';

  @override
  String homeListShareText(String list) {
    return 'Meine Liste $list auf BFilm:';
  }

  @override
  String get takeHeartLike => 'Gefällt mir';

  @override
  String takeHeartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Likes',
      one: '1 Like',
      zero: 'Keine Likes',
    );
    return '$_temp0';
  }

  @override
  String get myListsTitle => 'Meine Listen';

  @override
  String get myListsHint => 'Listen, die du erstellt und gepostet hast';

  @override
  String get friendsListsTitle => 'Listen von Freunden';

  @override
  String get friendsListsHint => 'Was deine Freunde zusammengestellt haben';

  @override
  String get listNew => 'Liste erstellen';

  @override
  String get listsEmptyMine =>
      'Dein Geschmack, deine Liste. Gib ihr einen Namen und füge Filme hinzu.';

  @override
  String get listCreateTitle => 'Liste erstellen';

  @override
  String get listNameLabel => 'List name';

  @override
  String get listNameHint => 'Die besten Heist-Filme';

  @override
  String get listSearchHint => 'Filme zum Hinzufügen suchen';

  @override
  String listAddFilm(String title) {
    return '$title hinzufügen';
  }

  @override
  String listRemoveFilm(String title) {
    return '$title entfernen';
  }

  @override
  String get listPost => 'Liste posten';

  @override
  String listFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Filme',
      one: '1 Film',
    );
    return '$_temp0';
  }

  @override
  String listBy(String name) {
    return 'Von $name';
  }

  @override
  String get exploreCollectionTag => 'Liste';

  @override
  String get exploreCollectionOpen => 'Liste öffnen';

  @override
  String get listCommentsTitle => 'Kommentare';

  @override
  String get listCommentHint => 'Add a comment';

  @override
  String get listCommentsEmpty =>
      'Noch keine Kommentare. Sag, was du von dieser Liste hältst.';

  @override
  String listCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kommentare',
      one: '1 Kommentar',
      zero: 'Keine Kommentare',
    );
    return '$_temp0';
  }

  @override
  String get listFollowAction => 'Folgen';

  @override
  String get listFollowStatusFailed =>
      'Der Folgen-Status konnte nicht geladen werden.';

  @override
  String get listDelete => 'Liste löschen';

  @override
  String get listDeleteConfirm =>
      'Diese Liste löschen? Das lässt sich nicht rückgängig machen.';

  @override
  String get listCancel => 'Abbrechen';

  @override
  String get listPostFailed =>
      'Die Liste konnte nicht gepostet werden. Versuch es noch einmal.';

  @override
  String get listLoadFailed => 'Die Listen konnten nicht geladen werden.';

  @override
  String listPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Filme gewählt',
      one: '1 Film gewählt',
      zero: 'Noch keine Filme',
    );
    return '$_temp0';
  }

  @override
  String get listSearchEmpty => 'Keine Filme gefunden.';

  @override
  String get listSendFailed =>
      'Das konnte nicht gesendet werden. Versuch es noch einmal.';

  @override
  String get takeActionSave => 'Speichern';

  @override
  String get takeActionUnsave => 'Nicht mehr merken';

  @override
  String get takeSavedToast => 'In deinem Profil gespeichert';

  @override
  String get takeUnsavedToast => 'Aus deinen gemerkten Themen entfernt';

  @override
  String get takeSaveFailed =>
      'Das konnte nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String get profileSavedTitle => 'Gemerkt';

  @override
  String get profileSavedEmpty => 'Themen, die du dir merkst, stehen hier.';

  @override
  String get listShare => 'Teilen';

  @override
  String listFilmSeeAllTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Meinungen ansehen',
      one: 'Die Meinung ansehen',
    );
    return '$_temp0';
  }

  @override
  String get listFilmFirstTake => 'Noch keine Meinungen. Schreib die erste.';

  @override
  String get listFilmWriteTake => 'Schreib eine Meinung';

  @override
  String listShareText(String name, String owner) {
    return '$name: eine Liste von $owner auf BFilm';
  }

  @override
  String get listSave => 'Speichern';

  @override
  String get listSavedNow => 'Gespeichert';

  @override
  String get listUnsave => 'Nicht mehr merken';

  @override
  String listSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Von $count Personen gemerkt',
      one: 'Von 1 Person gemerkt',
      zero: 'Noch von niemandem gemerkt',
    );
    return '$_temp0';
  }

  @override
  String get listSavedToast => 'Liste in deinem Profil gespeichert';

  @override
  String get listUnsavedToast => 'Liste aus deinen gemerkten Listen entfernt';

  @override
  String get listSaveFailed =>
      'Die Liste konnte nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String get listEdit => 'Liste bearbeiten';

  @override
  String get listEditTitle => 'Liste bearbeiten';

  @override
  String get listSaveChanges => 'Änderungen speichern';

  @override
  String get savedListsTitle => 'Gemerkte Listen';

  @override
  String get savedListsHint => 'Listen von anderen, die du behalten hast';

  @override
  String get listMenuTooltip => 'Mehr';

  @override
  String get listShareNoFriends =>
      'Füge Freunde hinzu, um ihnen Listen zu senden.';

  @override
  String get chatListShared => 'Hat eine Liste geteilt';

  @override
  String get chatYouSharedList => 'Du hast eine Liste geteilt';

  @override
  String get notificationsMarkAllRead => 'Alle als gelesen markieren';

  @override
  String get notificationsTabAll => 'Alle';

  @override
  String get notificationsTabTakes => 'Meinungen';

  @override
  String get notificationsGroupNew => 'Neu';

  @override
  String get notificationsGroupEarlier => 'Früher';

  @override
  String get notificationsNowFriends => 'Ihr seid jetzt befreundet';

  @override
  String notificationsRequestDeclined(String name) {
    return 'Anfrage von $name abgelehnt';
  }

  @override
  String get notificationsUndo => 'Rückgängig';

  @override
  String get notificationsTimeNow => 'jetzt';

  @override
  String notificationsTimeMinutes(int count) {
    return '$count Min.';
  }

  @override
  String notificationsTimeHours(int count) {
    return '$count Std.';
  }

  @override
  String get notificationsTimeYesterday => 'Gestern';

  @override
  String notificationsTimeDays(int count) {
    return '$count T.';
  }

  @override
  String notificationsUnreadCount(int count) {
    return '$count ungelesen';
  }

  @override
  String get profileFilterAll => 'All';

  @override
  String get profileFilterTakes => 'Meinungen';

  @override
  String get profileFilterLists => 'Listen';

  @override
  String get profileAddBio => 'Bio hinzufügen';

  @override
  String get profileSettingsTooltip => 'Einstellungen';

  @override
  String get profileFollowersLower => 'Follower';

  @override
  String get profileFollowingLower => 'gefolgt';

  @override
  String get challengesTitle => 'Film-Challenges';

  @override
  String get challengesSearchHint => 'Search challenges or films';

  @override
  String get challengesClearSearch => 'Suche löschen';

  @override
  String get challengesLoadFailed =>
      'Die Challenges konnten nicht geladen werden.';

  @override
  String get challengesEmpty => 'No challenges match.';

  @override
  String get challengesFilterAll => 'Alle';

  @override
  String get challengesFilterInProgress => 'In progress';

  @override
  String get challengesFilterCompleted => 'Abgeschlossen';

  @override
  String get challengesFilterNotStarted => 'Not started';

  @override
  String get challengesFilterTrending => 'Trending';

  @override
  String challengesJoinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen machen mit',
      one: '1 Person macht mit',
    );
    return '$_temp0';
  }

  @override
  String challengesJoinedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neu diese Woche',
      one: '1 neu diese Woche',
    );
    return '$_temp0';
  }

  @override
  String get challengeBatmanTitle => 'Die Batman-Saga';

  @override
  String get challengeBatmanBlurb => 'Sieh dir alle Batman-Filme an.';

  @override
  String challengeProgress(int watched, int total) {
    return '$watched von $total gesehen';
  }

  @override
  String get challengeStart => 'Challenge starten';

  @override
  String challengeJoined(int count) {
    return '$count Filme zu deiner Watchlist hinzugefügt';
  }

  @override
  String get challengeKeepGoing => 'Weiterschauen';

  @override
  String get challengeCompleted => 'Challenge geschafft!';

  @override
  String get challengeWatched => 'Gesehen';

  @override
  String get challengeQueued => 'Vorgemerkt';

  @override
  String get challengeTodo => 'Noch nicht gesehen';

  @override
  String get challengeLoadFailed =>
      'Die Challenge konnte nicht geladen werden.';

  @override
  String get challengeJoinFailed =>
      'Die Challenge konnte nicht gestartet werden. Versuch es noch einmal.';

  @override
  String get challengeWizardingTitle => 'Wizarding World';

  @override
  String get challengeWizardingBlurb =>
      'Sieh dir alle 8 Harry-Potter-Filme an.';

  @override
  String get challengeHungerGamesTitle => 'Die Tribute von Panem';

  @override
  String get challengeHungerGamesBlurb => 'Überlebe alle 5 Panem-Filme.';

  @override
  String get profileConnectionsSearch => 'Nach Benutzernamen suchen';

  @override
  String get profileConnectionsNoMatch => 'Niemand passt zu diesem Namen.';

  @override
  String get takeActionCopyLink => 'Link kopieren';

  @override
  String get takeLinkCopied => 'Link kopiert';

  @override
  String get profileEditAction => 'Profil bearbeiten';

  @override
  String get profileJoined => 'Dabei seit';

  @override
  String get profileTopThree => 'Top 3';

  @override
  String get profileNothingSaved => 'Nothing saved yet';

  @override
  String get profileSavedHint =>
      'Meinungen, Themen und Listen, die du dir merkst, stehen hier.';

  @override
  String get profileTopFive => 'Lieblingsfilme';

  @override
  String get challengesGroupContinue => 'Weiter';

  @override
  String get challengesGroupNew => 'Start something new';

  @override
  String challengesContinueWith(String title) {
    return 'Weiter mit $title';
  }

  @override
  String challengesToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'noch $count',
      one: 'noch 1',
    );
    return '$_temp0';
  }

  @override
  String challengesMarkedWatched(String title) {
    return '$title als gesehen markiert';
  }

  @override
  String challengesUnmarkedWatched(String title) {
    return '$title aus Gesehen entfernt';
  }

  @override
  String get challengesMarkFailed =>
      'Deine gesehenen Filme konnten nicht geändert werden. Versuch es noch einmal.';

  @override
  String get challengesUndo => 'Rückgängig';

  @override
  String challengesPosterLabel(String title, String status) {
    return '$title, $status';
  }

  @override
  String get challengesNoMatchHint =>
      'No challenges match. Clear the search or pick another filter.';

  @override
  String get proLabel => 'BFilm Pro';

  @override
  String get proBadge => 'PRO';

  @override
  String get proTitle => 'Hol dir BFilm Pro.';

  @override
  String get proBody => 'BFilm ohne Werbung.';

  @override
  String get proPerkNoAds => 'Nie wieder Werbung';

  @override
  String get proUpgrade => 'Auf Pro wechseln';

  @override
  String get proComingSoon => 'BFilm Pro kommt bald.';

  @override
  String get pricingTagPro => 'Zum Schauen ohne Werbung';

  @override
  String get pricingLeadPro => 'Alles aus Gratis, ohne Werbung.';

  @override
  String get proOwned => 'Du hast BFilm Pro';

  @override
  String get proSignInReason => 'Melde dich an, um BFilm Pro zu holen';

  @override
  String get proPaymentPending => 'Zahlung erhalten. Pro wird aktiviert…';

  @override
  String get proWelcome => 'Willkommen bei BFilm Pro.';

  @override
  String get proCheckoutFailed =>
      'Die Kasse ließ sich nicht öffnen. Versuch es noch einmal.';

  @override
  String get pricingTitleLead => 'Hör auf zu bewerten.';

  @override
  String get pricingTitleAccent => 'Fang an zu reden.';

  @override
  String get pricingSubtitle =>
      'Keine Sterne und keine Noten von zehn, weder gratis noch mit Pro.';

  @override
  String get pricingYearlySaves => 'Jährlich: 30 % sparen';

  @override
  String get pricingBillingLabel => 'Abrechnung';

  @override
  String get pricingMonthly => 'Monatlich';

  @override
  String get pricingYearly => 'Jährlich';

  @override
  String get pricingPlanLabel => 'Tarif';

  @override
  String get pricingPlanFree => 'Kostenlos';

  @override
  String get pricingTagFree => 'Um deine Stimme zu finden';

  @override
  String get pricingLeadFree =>
      'Alles, was du brauchst, um über Filme zu reden.';

  @override
  String get pricingPerMonth => '/Mon.';

  @override
  String get pricingPerYear => '/Jahr';

  @override
  String get pricingBilledMonthly => 'monatlich abgerechnet';

  @override
  String get pricingBilledYearly => 'jährlich abgerechnet';

  @override
  String get pricingNoPayment => 'keine Zahlung nötig';

  @override
  String get pricingPanelFreeTitle => 'BFilm Free';

  @override
  String get pricingFeatNoStars => 'Keine Sterne. Du sprichst.';

  @override
  String get pricingFeatTaggedAds => 'Werbung, immer als „Anzeige“ markiert';

  @override
  String get pricingFeatJoinChallenges => 'Bei jeder Challenge mitmachen';

  @override
  String get pricingCtaFree => 'Bei Free bleiben';

  @override
  String get pricingFinePrint =>
      'Preise in US-Dollar, ohne Umsatzsteuer. Tarife verlängern sich zum angezeigten Preis. Du kannst jederzeit vor der nächsten Abrechnung kündigen.';

  @override
  String get profileTabStats => 'Statistik';

  @override
  String profileStatsWeekTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du hast diese Woche $count Meinungen gepostet.',
      one: 'Du hast diese Woche 1 Meinung gepostet.',
      zero: 'Diese Woche keine Meinungen.',
    );
    return '$_temp0';
  }

  @override
  String profileStatsWeekReactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bisher $count Reaktionen darauf.',
      one: 'Bisher 1 Reaktion darauf.',
      zero: 'Noch keine Reaktionen darauf.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsWeekEmpty =>
      'Schreib eine Meinung und sieh, wie andere reagieren.';

  @override
  String profileStatsLastWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in der Woche davor.',
      one: '1 in der Woche davor.',
      zero: 'Keine in der Woche davor.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsTakesTitle => 'Deine Meinungen';

  @override
  String get profileStatsReactions => 'Reaktionen';

  @override
  String get profileStatsComments => 'Kommentare';

  @override
  String get profileStatsMostReacted =>
      'Deine Meinung mit den meisten Reaktionen';

  @override
  String profileStatsReactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Reaktionen',
      one: '1 Reaktion',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsNoTakes =>
      'Hier stehen deine Meinungen und die Reaktionen darauf.';

  @override
  String get profileStatsCollectionsTitle => 'Deine Sammlungen';

  @override
  String get profileStatsCollections => 'Sammlungen';

  @override
  String get profileStatsFilms => 'Filme';

  @override
  String get profileStatsLikesAndSaves => 'Likes und Merker';

  @override
  String get profileStatsTrendingTop =>
      'Gerade am beliebtesten in deinen Sammlungen';

  @override
  String profileStatsAddsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diese Woche $count-mal hinzugefügt',
      one: 'Diese Woche 1-mal hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String profileStatsInCollection(String name) {
    return 'In $name';
  }

  @override
  String get profileStatsTrendingMore => 'Auch beliebt in deinen Sammlungen';

  @override
  String get profileStatsTrendingNone =>
      'Diese Woche ist keiner deiner gesammelten Filme beliebt.';

  @override
  String get profileStatsMostCollected => 'In den meisten deiner Sammlungen';

  @override
  String profileStatsInCollections(int count) {
    return 'In $count deiner Sammlungen';
  }

  @override
  String get profileStatsTopCollection => 'Deine beliebteste Sammlung';

  @override
  String profileStatsLikesSaves(int likes, int saves) {
    return '$likes Likes, $saves-mal gemerkt';
  }

  @override
  String get profileStatsNoCollections =>
      'Erstelle eine Sammlung und sieh, welche ihrer Filme beliebt sind.';

  @override
  String get profileStatsInboxTitle => 'Postfach';

  @override
  String get profileStatsInboxBody =>
      'Mit wem du am meisten schreibst, wie schnell du antwortest und welche Tipps ankamen.';

  @override
  String get profileStatsInboxSoon => 'Noch nicht verfügbar.';

  @override
  String get profileStatsInboxRequest => 'Früher ausprobieren';

  @override
  String get profileStatsInboxRequested =>
      'Du stehst auf der Liste. Wir sagen dir, wenn es losgeht.';

  @override
  String get profileStatsLoadFailed =>
      'Deine Statistik konnte nicht geladen werden.';

  @override
  String get profileStatsWatchingTitle => 'Filme schauen';

  @override
  String get profileStatsWatched => 'Gesehen';

  @override
  String get profileStatsThisWeek => 'Diese Woche';

  @override
  String get profileStatsLast30Days => 'Letzte 30 Tage';

  @override
  String profileStatsWatchlistBalance(int watched, int waiting) {
    return '$watched gesehen, $waiting warten auf deiner Watchlist';
  }

  @override
  String profileStatsWatchlistAddedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diese Woche kamen $count Filme auf deine Watchlist.',
      one: 'Diese Woche kam 1 Film auf deine Watchlist.',
      zero: 'Diese Woche kam nichts auf deine Watchlist.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsLastWatched => 'Zuletzt gesehen';

  @override
  String profileStatsWatchedOn(String date) {
    return 'Gesehen am $date';
  }

  @override
  String get profileStatsWaitingLongest =>
      'Wartet am längsten auf deiner Watchlist';

  @override
  String profileStatsAddedOn(String date) {
    return 'Hinzugefügt am $date';
  }

  @override
  String get profileStatsNoWatching =>
      'Markiere Filme als gesehen oder setz sie auf deine Watchlist, um das hier zu sehen.';

  @override
  String get profileStatsBiggestCollection => 'Deine größte Sammlung';

  @override
  String profileStatsFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Filme',
      one: '1 Film',
    );
    return '$_temp0';
  }

  @override
  String get homeWhatsNew => 'Welcher Film beschäftigt dich?';

  @override
  String get challengeFriend => 'Fordere einen Freund heraus';

  @override
  String get challengeRemindNote =>
      'Dein Freund wird alle paar Tage erinnert, bis er fertig ist oder ablehnt.';

  @override
  String challengeFrom(String name) {
    return '$name fordert dich heraus, das zu schauen.';
  }

  @override
  String get challengeNoReminders => 'Nein danke';

  @override
  String get viewAsList => 'Als Liste zeigen';

  @override
  String get viewAsCalendar => 'Als Kalender zeigen';

  @override
  String get calendarNothing => 'Nichts an diesem Tag.';

  @override
  String ageRatingNote(String code) {
    return 'In den USA mit $code eingestuft';
  }

  @override
  String get composerHelp => 'Was ist das?';

  @override
  String get composerHelpDiscussion =>
      'Starte ein Gespräch über einen Film oder eine Person.';

  @override
  String get composerHelpQuestion =>
      'Stell eine Frage, auf die du Antworten willst.';

  @override
  String get composerHelpPoll =>
      'Gib 2 bis 4 Antworten vor und lass abstimmen.';

  @override
  String get composerHelpScene =>
      'Sprich über eine bestimmte Szene, mit ihrem Namen.';

  @override
  String get sagaGroupHeroes => 'Superhelden';

  @override
  String get sagaGroupScifi => 'Science-Fiction und Fantasy';

  @override
  String get sagaGroupAction => 'Action und Abenteuer';

  @override
  String get sagaGroupDrama => 'Krimi und Drama';

  @override
  String get challengeNoFriends => 'Noch keiner deiner Freunde macht mit.';

  @override
  String get challengeFriends => 'Freunde';

  @override
  String get composerThink => 'Wie fandest du es?';

  @override
  String get composerSpoilers => 'Spoiler';

  @override
  String get listNewTitle => 'Neue Liste';

  @override
  String listStepOf(int step, int count) {
    return '$step von $count';
  }

  @override
  String get listAdd => 'Hinzufügen';

  @override
  String get listAdded => 'Hinzugefügt';

  @override
  String get listStart =>
      'Füge mindestens einen Film hinzu. Versuch’s mit „Batman“.';

  @override
  String get listYourName => 'Gib deiner Liste einen Namen';

  @override
  String get listDescription => 'Beschreibung (optional)';

  @override
  String get listCreateNow => 'Erstellen';

  @override
  String unfollowConfirm(String name) {
    return '$name entfolgen? Ihr seid dann keine Freunde mehr.';
  }

  @override
  String get settingsAccount => 'Konto';

  @override
  String get settingsPhoto => 'Foto';

  @override
  String get settingsName => 'Name';

  @override
  String get settingsCurrentPassword => 'Aktuelles Passwort';

  @override
  String get settingsNewPassword => 'Neues Passwort';

  @override
  String get settingsSetPassword => 'Nicht festgelegt';

  @override
  String get settingsWrongPassword => 'Das ist nicht dein aktuelles Passwort.';

  @override
  String get settingsNameTaken => 'Dieser Name ist vergeben.';

  @override
  String get settingsNameRules =>
      'Buchstaben, Zahlen und . _ - ohne Leerzeichen.';

  @override
  String get settingsEmailTaken => 'Ein anderes Konto nutzt diese E-Mail.';

  @override
  String get settingsPasswordFirst =>
      'Leg zuerst ein Passwort fest. Danach kannst du die E-Mail ändern.';

  @override
  String get settingsPasswordNote => 'Deine anderen Geräte werden abgemeldet.';

  @override
  String get settingsTooMany => 'Zu viele Versuche. Warte eine Stunde.';

  @override
  String get settingsSaved => 'Gespeichert';

  @override
  String get randomOpen => 'Film ansehen';

  @override
  String statsSeen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du hast $count Filme gesehen.',
      one: 'Du hast 1 Film gesehen.',
    );
    return '$_temp0';
  }

  @override
  String statsHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Das sind $count Stunden Kino.',
      one: 'Das ist 1 Stunde Kino.',
    );
    return '$_temp0';
  }

  @override
  String statsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere warten unter Vormerken.',
      one: '1 weiterer wartet unter Vormerken.',
    );
    return '$_temp0';
  }

  @override
  String statsKnown(int known, int total) {
    return 'Berechnet aus $known deiner $total Filme. Die anderen zählen, sobald du ihre Seite öffnest.';
  }

  @override
  String get statsGenres => 'Genres';

  @override
  String get statsDirectors => 'Regie';

  @override
  String get statsDecades => 'Jahrzehnte';

  @override
  String statsDecade(int decade) {
    return '${decade}er';
  }

  @override
  String get statsRecords => 'Rekorde';

  @override
  String get statsLongest => 'Längster';

  @override
  String get statsShortest => 'Kürzester';

  @override
  String get statsOldest => 'Ältester';

  @override
  String get statsNewest => 'Neuester';

  @override
  String get statsPosts => 'Takes und Listen';

  @override
  String get listReportTitle => 'Diese Liste melden';

  @override
  String get whoToFollow => 'Wem folgen?';

  @override
  String get followOn => 'Gefolgt';

  @override
  String get navLightMode => 'Heller Modus';

  @override
  String get navDarkMode => 'Dunkler Modus';

  @override
  String get collectionsActors => 'Schauspieler';

  @override
  String get collectionsStudios => 'Studios';

  @override
  String suggestionTitleFor(String title) {
    return '$title empfehlen';
  }

  @override
  String get suggestionChange => 'Ändern';

  @override
  String get suggestionFindFriend => 'Freunde suchen';

  @override
  String get suggestionNoFriendFound => 'Kein Freund mit diesem Namen.';

  @override
  String filmTakeInvite(String title) {
    return 'Wie fandest du $title?';
  }

  @override
  String get filmYourTake => 'Deine Meinung';

  @override
  String get takeEditedMark => 'Bearbeitet';

  @override
  String get takeHistory => 'Bearbeitungsverlauf';

  @override
  String get takeHistoryNow => 'Jetzt';

  @override
  String get takeHistoryNone =>
      'Frühere Fassungen dieser Meinung wurden nicht aufbewahrt.';

  @override
  String get takeHistoryFailed =>
      'Verlauf konnte nicht geladen werden. Versuch es noch einmal.';

  @override
  String get gamesSoon => 'Hier kommen Spiele hin';

  @override
  String get gamesSoonBody =>
      'Filmspiele für dich und deine Freunde. Noch gibt es nichts zu spielen.';

  @override
  String get statsCountries => 'Länder';

  @override
  String get statsMostDirectors => 'Meistgesehene Regie';

  @override
  String get statsActors => 'Meistgesehene Schauspieler';

  @override
  String get statsSubgenres => 'Subgenres';

  @override
  String get statsFeelings => 'Dein Filmgefühl im Schnitt';

  @override
  String get statsHabits => 'Sehgewohnheiten';

  @override
  String get statsHabitsNote =>
      'Ein Film zählt an dem Tag, an dem du ihn als gesehen markierst.';

  @override
  String get statsMonths => 'Monate';

  @override
  String get statsYears => 'Jahre';

  @override
  String get statsStreak => 'Längste Serie';

  @override
  String get statsRewatch => 'Wiedersehensquote';

  @override
  String get statsFavourite => 'Am häufigsten gesehen';

  @override
  String get statsReading =>
      'Details zu deinen Filmen werden noch gelesen. Schau in einer Minute wieder vorbei.';

  @override
  String statsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String statsStreakNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gerade $count Tage',
      one: 'Gerade 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String statsFelt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aus $count bewerteten Filmen',
      one: 'Aus 1 bewerteten Film',
    );
    return '$_temp0';
  }

  @override
  String statsRewatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Filme nochmal gesehen',
      one: '1 Film nochmal gesehen',
      zero: 'Noch kein Film zweimal gesehen',
    );
    return '$_temp0';
  }

  @override
  String get homePost => 'Posten';

  @override
  String get homeSearchHint => 'Search films';

  @override
  String get homeThemeSwitch => 'Zwischen hell und dunkel wechseln';

  @override
  String homeReadReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Read all $count replies',
      one: 'Read the reply',
    );
    return '$_temp0';
  }

  @override
  String homeReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Antworten',
      one: '1 Antwort',
      zero: 'Antworten',
    );
    return '$_temp0';
  }

  @override
  String get homeAddWatchlist => 'Zu „Vormerken“ hinzufügen';

  @override
  String get homeOnWatchlist => 'Vorgemerkt';

  @override
  String get homePeopleTalking => 'Darüber wird geredet';

  @override
  String get homeSpoilerShow => 'Anzeigen';

  @override
  String homeKindOnFilm(String kind, String film) {
    return '$kind zu $film';
  }

  @override
  String homeFilmFeeling(String film, String feeling) {
    return '$film: $feeling';
  }

  @override
  String homeListDetails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'List of $count films',
      one: 'List of 1 film',
    );
    return '$_temp0';
  }

  @override
  String get homeEmptySeePopular => 'See what people are talking about';

  @override
  String get homeFeedQuiet => 'No posts yet. Write the first one.';

  @override
  String get homeComposerPollHint => 'Stell eine Frage';

  @override
  String homeComposerChoice(int number) {
    return 'Antwort $number';
  }

  @override
  String get homeComposerAddChoice => 'Antwort hinzufügen';

  @override
  String get homeComposerSpoilers => 'Enthält Spoiler';

  @override
  String get homeComposerNewList => 'Liste erstellen';

  @override
  String get homeComposerCancel => 'Abbrechen';

  @override
  String get homeComposerPosting => 'Wird gepostet';

  @override
  String get linkGone =>
      'Diese Seite gibt es nicht mehr, oder der Link ist falsch.';

  @override
  String get discussionWrite => 'Antwort schreiben';

  @override
  String get discussionKeys =>
      'Tasten: J und K wechseln zwischen Antworten, R antwortet, Esc verlässt das Antwortfeld.';

  @override
  String get discussionLike => 'Gefällt mir';

  @override
  String get discussionDislike => 'Gefällt mir nicht';

  @override
  String get discussionPhoto => 'Foto öffnen';

  @override
  String get exploreFilterLists => 'Listen';

  @override
  String get exploreFilterEmpty => 'Hier ist noch nichts.';

  @override
  String get exploreMoreFailed =>
      'Ältere Beiträge konnten nicht geladen werden.';

  @override
  String get searchAllHint => 'Filme, Cast, Crew und Filmfans suchen';

  @override
  String get searchTabFilms => 'Filme';

  @override
  String get searchTabPeople => 'Leute';

  @override
  String get searchSeeAllPeople => 'Alle Leute ansehen';

  @override
  String searchNoFilms(String query) {
    return 'Keine Filme gefunden für „$query“';
  }

  @override
  String get authReasonReact => 'Melde dich an, um zu liken und abzustimmen';

  @override
  String get authReasonReply => 'Melde dich an, um zu antworten';

  @override
  String get authReasonSave => 'Melde dich an, um dir das zu merken';

  @override
  String get authReasonShare => 'Melde dich an, um das einem Freund zu senden';

  @override
  String get authReasonReport => 'Melde dich an, um das zu melden';

  @override
  String get authReasonPost => 'Melde dich an, um deine Meinung zu teilen';

  @override
  String get authReasonPeople => 'Melde dich an, um Profile zu sehen';

  @override
  String get authProfilesTitle => 'Profile sind für Mitglieder';

  @override
  String get authProfilesBody =>
      'Melde dich an, um zu sehen, was andere schauen, ihre Listen und ihre Meinungen.';

  @override
  String get authUsernameNotEmail =>
      'Alle sehen deinen Benutzernamen, nimm also nicht deine E-Mail-Adresse';

  @override
  String get guestIntroTitle => 'Lies, was andere über Filme sagen';

  @override
  String get guestIntroBody =>
      'Lesen ist kostenlos und offen. Mach mit, um zu antworten, eine Watchlist zu führen und deine Meinung zu teilen.';

  @override
  String get homeSeeDiscussions => 'Sieh, worüber geredet wird';

  @override
  String get notificationsEmptyHint =>
      'Noch nichts. Wenn dir jemand antwortet, dich erwähnt oder dir einen Film schickt, steht es hier.';

  @override
  String get profileFindFilm => 'Finde einen Film, über den du reden willst';

  @override
  String get challengesShowAll => 'Show all challenges';

  @override
  String get exploreFilterTopics => 'Themen';

  @override
  String get exploreFilterDiscussions => 'Diskussionen';

  @override
  String get exploreTopicsAll => 'Alle Themen';

  @override
  String get postKindTopic => 'Thema';

  @override
  String get composerTitle => 'Titel';

  @override
  String get composerSubject => 'Film oder Person suchen';

  @override
  String get composerSubjectOptional => 'Film oder Person (optional)';

  @override
  String get composerSceneFilm => 'Aus welchem Film ist die Szene?';

  @override
  String get composerSceneName => 'Name der Szene';

  @override
  String composerNothingFound(String query) {
    return 'Nichts gefunden für „$query“';
  }

  @override
  String get composerMissingTitle => 'Füge einen Titel hinzu';

  @override
  String get composerRemoveSubject => 'Etwas anderes wählen';

  @override
  String get composerRemovePhoto => 'Foto entfernen';

  @override
  String get createSubjectPhotoShort => 'Foto';

  @override
  String get jobDirector => 'Regie';

  @override
  String get jobActor => 'Schauspiel';

  @override
  String get jobWriter => 'Drehbuch';

  @override
  String get jobProducer => 'Produktion';

  @override
  String get jobCrew => 'Filmteam';

  @override
  String get topicAboutPerson => 'Über diese Person';

  @override
  String get composerDetails => 'Einzelheiten';

  @override
  String get composerMissingDetails => 'Füge Einzelheiten hinzu';

  @override
  String get composerMissingSubject =>
      'Wähle einen Film oder eine Person, oder füge ein Video hinzu';

  @override
  String get composerVideoChecking => 'Video wird geprüft';

  @override
  String get composerVideoKind =>
      'Nimm ein Video im Format MP4, MOV oder WebM.';

  @override
  String get composerVideoTooLarge => 'Videos dürfen bis zu 50 MB groß sein.';

  @override
  String get composerVideoOpenFailed =>
      'Deine Videos konnten nicht geöffnet werden. Bitte versuch es noch einmal.';

  @override
  String get composerVideoUnplayable =>
      'Dieses Video lässt sich hier nicht abspielen, andere sehen es vielleicht auch nicht. Versuch ein MP4.';

  @override
  String get composerRemoveVideo => 'Video entfernen';

  @override
  String get composerVideoUploading =>
      'Dein Video wird hochgeladen. Lass diese Seite offen.';

  @override
  String get topicVideoFailed => 'Dieses Video konnte nicht geladen werden.';

  @override
  String get topicVideoMute => 'Ton aus';

  @override
  String get topicVideoUnmute => 'Ton an';

  @override
  String get topicVideoExitFull => 'Vollbild verlassen';

  @override
  String get searchTabCrew => 'Besetzung und Team';

  @override
  String get searchTabMembers => 'Mitglieder';

  @override
  String get searchRecent => 'Zuletzt';

  @override
  String get searchClearRecent => 'Löschen';

  @override
  String get searchBrowseFilms => 'Filme durchstöbern';

  @override
  String get searchPopular => 'Am beliebtesten';

  @override
  String get searchByYear => 'Nach Jahr';

  @override
  String get searchByGenre => 'Nach Genre';

  @override
  String get searchByStreaming => 'Nach Streamingdienst';

  @override
  String get searchByCountry => 'Nach Land';

  @override
  String get searchByLanguage => 'Nach Sprache';

  @override
  String searchSeeAll(String query) {
    return 'Alle Ergebnisse für „$query“ ansehen';
  }

  @override
  String get authYourAccount => 'Dein Konto';

  @override
  String get authChooseUsername => 'Wähle deinen Benutzernamen';

  @override
  String get authChooseUsernameBody =>
      'Dieser Name steht neben deinen Meinungen.';

  @override
  String get authEmailHint => 'Gib deine E-Mail-Adresse ein';

  @override
  String get authPasswordHint => 'Gib dein Passwort ein';

  @override
  String get authNewPasswordHint => 'Wähle ein Passwort';

  @override
  String get authUsernameHint => 'Zum Beispiel noir_fan';

  @override
  String get authEmailTaken =>
      'Zu dieser E-Mail gibt es schon ein Konto. Melde dich an oder nimm eine andere E-Mail.';

  @override
  String get authUsernameTaken =>
      'Diesen Namen gibt es schon. Versuch einen anderen.';

  @override
  String get authNext => 'Weiter';

  @override
  String get onboardingFaceTitle => 'Gib deinem Profil ein Gesicht';

  @override
  String get onboardingFaceBody =>
      'Kleide deine eigene Biene ein oder lade ein Foto hoch.';

  @override
  String get onboardingUploadPhoto => 'Foto hochladen';

  @override
  String get onboardingUseBee => 'Lieber eine Biene gestalten';

  @override
  String get onboardingBeeMood => 'Ausdruck';

  @override
  String get onboardingBeeSkin => 'Biene';

  @override
  String get onboardingBeeSurprise => 'Überrasch mich';

  @override
  String beeMoodName(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'open': 'Ruhig',
        'happy': 'Fröhlich',
        'wink': 'Zwinkernd',
        'sleepy': 'Müde',
        'wide': 'Überrascht',
        'love': 'Verliebt',
        'starry': 'Begeistert',
        'other': '$mood',
      },
    );
    return '$_temp0';
  }

  @override
  String beeSkinName(String skin) {
    String _temp0 = intl.Intl.selectLogic(
      skin,
      {
        'ivory': 'Elfenbein',
        'honey': 'Honig',
        'rose': 'Rosa',
        'coral': 'Koralle',
        'mint': 'Minze',
        'sky': 'Blau',
        'lilac': 'Flieder',
        'gold': 'Gold',
        'other': '$skin',
      },
    );
    return '$_temp0';
  }

  @override
  String get onboardingBeeColor => 'Hintergrund';

  @override
  String get onboardingBeeProp => 'Outfit';

  @override
  String get onboardingGenresTitle => 'Was schaust du am liebsten?';

  @override
  String get onboardingGenresBody =>
      'Wähle mindestens eins. Damit zeigen wir dir Filme für deine Top 5.';

  @override
  String get onboardingFindFilm => 'Beliebigen Film suchen';

  @override
  String get onboardingNoFilms => 'Kein Film gefunden. Prüfe die Schreibweise.';

  @override
  String get onboardingPeopleTitle => 'Finde Leute zum Folgen';

  @override
  String get onboardingPeopleBody =>
      'Ihre Meinungen bekommen die meisten Herzen. Du folgst denen, die du auswählst.';

  @override
  String get onboardingRequested => 'Angefragt';

  @override
  String get onboardingPeopleEmpty =>
      'Du bist unter den Ersten hier. Füge Leute später über ihr Profil hinzu.';

  @override
  String get onboardingLoadFailed =>
      'Das konnte nicht geladen werden. Prüfe deine Verbindung.';

  @override
  String get onboardingDoneTitle => 'Du bist dabei';

  @override
  String get onboardingDoneBody =>
      'Hier kannst du auf zwei Arten über Filme reden.';

  @override
  String get onboardingTakeName => 'Meinung';

  @override
  String get onboardingTakeBody => 'Was ein Film mit dir gemacht hat.';

  @override
  String get onboardingTakeSample =>
      'Ich denke immer noch an die letzte Einstellung.';

  @override
  String get onboardingTopicName => 'Thema';

  @override
  String get onboardingTopicBody =>
      'Eine Frage oder Debatte, auf die andere antworten.';

  @override
  String get onboardingTopicSample =>
      'Welchen Film würdest du gern noch einmal zum ersten Mal sehen?';

  @override
  String get onboardingStart => 'Los geht’s';

  @override
  String onboardingTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Meinungen',
      one: '1 Meinung',
    );
    return '$_temp0';
  }

  @override
  String beePropName(String prop) {
    String _temp0 = intl.Intl.selectLogic(
      prop,
      {
        'none': 'Nichts',
        'glasses3d': '3D-Brille',
        'shades': 'Sonnenbrille',
        'heartGlasses': 'Herzbrille',
        'patch': 'Augenklappe',
        'beret': 'Baskenmütze',
        'crown': 'Krone',
        'wizardHat': 'Zauberhut',
        'cowboyHat': 'Cowboyhut',
        'topHat': 'Zylinder',
        'partyHat': 'Partyhut',
        'headphones': 'Kopfhörer',
        'bowTie': 'Fliege',
        'scarf': 'Schal',
        'popcorn': 'Popcorn',
        'clapper': 'Filmklappe',
        'other': '$prop',
      },
    );
    return '$_temp0';
  }

  @override
  String beeColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(
      color,
      {
        'sunset': 'Sonnenuntergang',
        'aurora': 'Nordlicht',
        'ocean': 'Ozean',
        'candy': 'Bonbon',
        'neon': 'Neon',
        'lagoon': 'Lagune',
        'sage': 'Salbei',
        'night': 'Nachtblau',
        'velvet': 'Samtrot',
        'amber': 'Bernstein',
        'plum': 'Pflaume',
        'ink': 'Schwarz',
        'other': '$color',
      },
    );
    return '$_temp0';
  }

  @override
  String genreName(String genre, String fallback) {
    String _temp0 = intl.Intl.selectLogic(
      genre,
      {
        'g1': 'Action',
        'g2': 'Abenteuer',
        'g3': 'Animation',
        'g33': 'Anime',
        'g31': 'Biografie',
        'g4': 'Komödie',
        'g5': 'Krimi',
        'g6': 'Dokumentation',
        'g7': 'Drama',
        'g8': 'Familie',
        'g9': 'Fantasy',
        'g10': 'Geschichte',
        'g11': 'Horror',
        'g12': 'Musik',
        'g32': 'Musical',
        'g13': 'Mystery',
        'g14': 'Romantik',
        'g15': 'Science-Fiction',
        'g29': 'Sport',
        'g17': 'Thriller',
        'g18': 'Krieg',
        'g19': 'Western',
        'other': '$fallback',
      },
    );
    return '$_temp0';
  }

  @override
  String get filmCast => 'Besetzung';

  @override
  String get filmCrew => 'Team';

  @override
  String get filmWatchCountry => 'Dienste und Preise in den USA.';

  @override
  String filmShowAll(int count) {
    return 'Alle $count anzeigen';
  }

  @override
  String filmFeltBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen',
      one: '1 Person',
    );
    return '$_temp0';
  }

  @override
  String get collectionsEdit => 'Bearbeiten';

  @override
  String collectionsFind(int count) {
    return 'In $count Filmen suchen';
  }

  @override
  String get collectionsWatchedEmpty =>
      'Hier stehen die Filme, die du gesehen hast.';

  @override
  String get collectionsWatchlistEmpty =>
      'Merk dir hier Filme für Abende, an denen du nicht weißt, was du schauen sollst.';

  @override
  String get challengesLead =>
      'Sagas, Schauspieler, Regie und Studios zum Schauen mit Freunden.';

  @override
  String get challengeNew => 'Neue Challenge';

  @override
  String get challengesFind => 'Nach Film, Schauspieler, Regie, Studio suchen';

  @override
  String get challengesFilterJoined => 'Dabei';

  @override
  String get challengesFilterMine => 'Von dir';

  @override
  String get challengesGroupInvites => 'Du bist eingeladen';

  @override
  String get challengesGroupPeople => 'Von anderen';

  @override
  String get challengesPeopleEmpty =>
      'Noch keine öffentlichen Challenges. Erstelle die erste.';

  @override
  String get challengesNothingJoined =>
      'Hier stehen die Sammlungen, bei denen du mitmachst.';

  @override
  String get challengesNothingMine =>
      'Wähle ein paar Filme, gib der Challenge einen Namen und lade deine Freunde ein.';

  @override
  String get challengesNothingDone =>
      'Hier stehen die Sammlungen, die du geschafft hast.';

  @override
  String challengesNothingFound(String query) {
    return 'Nichts gefunden für „$query“.';
  }

  @override
  String challengeNext(String title) {
    return 'Als Nächstes: $title';
  }

  @override
  String challengeIncludes(String title) {
    return 'Mit $title';
  }

  @override
  String get challengeJoin => 'Mitmachen';

  @override
  String get challengeDecline => 'Nein danke';

  @override
  String get challengeLeave => 'Challenge verlassen';

  @override
  String get challengeLeaveConfirm =>
      'Diese Challenge verlassen? Ihre Filme bleiben auf deinen Listen.';

  @override
  String get challengeInvite => 'Freunde einladen';

  @override
  String get challengeShare => 'Teilen';

  @override
  String get challengeMenu => 'Mehr';

  @override
  String get challengeEdit => 'Challenge bearbeiten';

  @override
  String get challengeDelete => 'Challenge löschen';

  @override
  String get challengeDeleteConfirm => 'Diese Challenge für alle löschen?';

  @override
  String get challengePrivate => 'Privat';

  @override
  String get challengePublic => 'Öffentlich';

  @override
  String get challengeJoinNote =>
      'Alle in der Challenge sehen, welche ihrer Filme du schaust.';

  @override
  String get challengeFilms => 'Filme';

  @override
  String get challengePeople => 'Leute';

  @override
  String get challengeActivity => 'Aktivität';

  @override
  String get challengesActivityTitle => 'In deinen Sammlungen';

  @override
  String get challengeActivityEmpty =>
      'Wenn jemand mitmacht oder einen Film schaut, siehst du es hier.';

  @override
  String get challengeYou => 'Du';

  @override
  String challengeEventJoined(String name) {
    return '$name macht mit';
  }

  @override
  String challengeEventWatched(String name, String film) {
    return '$name hat $film gesehen';
  }

  @override
  String challengeEventFinished(String name) {
    return '$name hat alle Filme gesehen';
  }

  @override
  String get challengeYouJoined => 'Du machst mit';

  @override
  String challengeYouWatched(String film) {
    return 'Du hast $film gesehen';
  }

  @override
  String get challengeYouFinished => 'Du hast alle Filme gesehen';

  @override
  String challengeMark(String title) {
    return '$title als gesehen markieren';
  }

  @override
  String challengeUnmark(String title) {
    return '$title als nicht gesehen markieren';
  }

  @override
  String get challengeFailed =>
      'Das hat nicht geklappt. Versuch es noch einmal.';

  @override
  String get challengeFormName => 'Name';

  @override
  String get challengeFormNameHint => 'Scorsese in einem Monat';

  @override
  String get challengeFormAbout => 'Worum es geht (optional)';

  @override
  String get challengeFormAboutHint =>
      'Zwei Filme pro Woche, dann wird gestritten';

  @override
  String get challengeFormWho => 'Wer mitmachen kann';

  @override
  String get challengeFormPublic => 'Alle können sie finden und mitmachen.';

  @override
  String get challengeFormPrivate => 'Nur eingeladene Freunde sehen sie.';

  @override
  String get challengeFormSearch => 'Suche einen Film zum Hinzufügen';

  @override
  String get challengeFormNeedsName => 'Gib ihr einen Namen';

  @override
  String get challengeFormNeedsFilms => 'Füge mindestens 2 Filme hinzu';

  @override
  String get challengeFormFull =>
      'Mehr als 30 Filme passen nicht in eine Challenge';

  @override
  String challengeFormRemove(String title) {
    return '$title entfernen';
  }

  @override
  String get challengeFormCreate => 'Challenge erstellen';

  @override
  String get challengeFormDiscard => 'Ohne Speichern verlassen?';

  @override
  String get chatChallengeShared => 'Hat eine Challenge geteilt';

  @override
  String get chatYouSharedChallenge => 'Du hast eine Challenge geteilt';

  @override
  String get challengeSuggestPopular => 'Beliebte Challenges';

  @override
  String challengeSuggestIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count Challenges',
      one: 'In 1 Challenge',
    );
    return '$_temp0';
  }

  @override
  String challengeSuggestMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hat $count Challenges erstellt',
      one: 'Hat 1 Challenge erstellt',
    );
    return '$_temp0';
  }

  @override
  String get profileChangePhoto => 'Foto ändern';

  @override
  String get profileCoverLabel => 'Titelbild';

  @override
  String get profileAddCover => 'Titelbild hinzufügen';

  @override
  String get profileChangeCover => 'Titelbild ändern';

  @override
  String get profileBioLabel => 'Bio';

  @override
  String get profileBioPrompt => 'Was schaust du am liebsten?';

  @override
  String get profileTheirNoTakes => 'Noch keine Meinungen.';

  @override
  String get profileTheirNoFilms =>
      'Hier gibt es noch keine Filme oder Listen.';

  @override
  String get aboutNewHere => 'Neu hier?';

  @override
  String get aboutStory => 'Unsere Geschichte';

  @override
  String get aboutPrivacy => 'Datenschutz';

  @override
  String get ourStoryTitle => 'Sieben von zehn was?';

  @override
  String get ourStoryTenFeelings => 'Zwölf Gefühle statt zehn Punkte.';

  @override
  String get ourStoryTalk =>
      'Wir sind zwei Typen, die Kino lieben und viel zu viel über Filme reden. Der Abspann läuft, das Licht geht an, und wir streiten schon über die letzte Szene. Wir streiten beim Rausgehen, auf dem Heimweg und am nächsten Tag in Nachrichten.';

  @override
  String get ourStoryNumber =>
      'Dann öffnete einer von uns eine App, um zu sagen, was er dachte, und die App wollte eine Zahl. Sieben? Acht? Ein Film konnte uns die ganze Nacht wach halten und bekam am Ende dieselbe Note wie einer, den wir bis Dienstag vergessen hatten.';

  @override
  String get ourStoryScore =>
      'Eine Note sagt dir, wie viel. Sie sagt dir nie, was.';

  @override
  String get ourStoryQuestion =>
      'Also stellten wir uns eine andere Frage. Nicht „Wie gut war er?“, sondern „Was hat er mit dir gemacht?“ Er hat mir das Herz gebrochen. Er hat mich umgehauen. Ich habe gelacht und mich dann dafür geschämt. Über solche Antworten konnten wir stundenlang reden.';

  @override
  String get ourStoryPlace =>
      'Für dieses Gespräch wollten wir einen Ort. Einen, an dem Filmfans teilen, was sie gefühlt haben, zu ihrer Meinung stehen, Filme durch andere entdecken, sich herausfordern und zusammenfinden über das, was wir alle lieben: Kino.';

  @override
  String get ourStoryBuilt =>
      'Wir fanden ihn nicht, also haben wir ihn gebaut. Nicht, um zu ändern, wie Leute Filme schauen, sondern wie wir das Erlebnis teilen.';

  @override
  String get ourStoryBeeTitle => 'Warum eine Biene?';

  @override
  String get ourStoryBee =>
      'Eine Biene fliegt los, findet etwas Gutes und kommt zurück, um den anderen zu sagen, wo es ist. Wir machen das mit Filmen.';

  @override
  String get ourStoryEnd => 'Weniger Noten.\nMehr Gefühl.\nMehr Kino.';

  @override
  String get ourStorySigned => 'Wir zwei, BFilm';

  @override
  String get guideTitle => 'Du hast gerade einen Film gesehen. Und jetzt?';

  @override
  String get guideLead =>
      'BFilm ist ein Ort, um über Filme zu reden, ohne ihnen eine Note zu geben. So läuft es, vom Abspann bis zum Gruppenchat. Die Bilder funktionieren, probier sie aus.';

  @override
  String get guideFeelTitle => 'Sag, was du gefühlt hast';

  @override
  String get guideFeel =>
      'Es gibt zwölf Gefühle, von „Geliebt“ bis „Langweilig“. Wähle bis zu drei. Auf jeder Filmseite steht, was der Film mit anderen gemacht hat.';

  @override
  String get guideTakeTitle => 'Schreib eine Meinung';

  @override
  String get guideTake =>
      'Deine Meinung ist, was du über einen Film denkst, in einer Zeile oder auf einer ganzen Seite. Markiere Spoiler, dann liest sie niemand aus Versehen.';

  @override
  String get guideTakeSample =>
      'Ich kannte das Ende und habe trotzdem die Luft angehalten.';

  @override
  String get guideTopicTitle => 'Starte ein Thema';

  @override
  String get guideTopic =>
      'Ein Thema eröffnet ein Gespräch: eine Frage, eine Debatte, eine Umfrage oder eine einzelne Szene. Es kann um einen Film gehen oder um jemanden, der Filme macht.';

  @override
  String get guideTopicSample =>
      'Welchen Film hast du erst beim zweiten Mal verstanden?';

  @override
  String get guideTopTitle => 'Wähle deine Top 5';

  @override
  String get guideTop =>
      'Wer dein Profil öffnet, sieht zuerst deine fünf Lieblingsfilme. Du wählst sie in Sammlungen, wo auch Gesehen, deine Watchlist und deine Listen sind.';

  @override
  String get guideRaceTitle => 'Tritt gegen deine Freunde an';

  @override
  String get guideRace =>
      'Mach aus 2 bis 30 Filmen eine Challenge und lade deine Freunde ein. Mit jedem gesehenen Film rücken alle auf dem Filmstreifen vor.';

  @override
  String get guideRaceNext => 'Noch einen Film schauen';

  @override
  String get guideRaceAgain => 'Von vorn beginnen';

  @override
  String get guideChatTitle => 'Redet darüber';

  @override
  String get guideChat =>
      'Chatte mit einem Freund oder einer Gruppe und schick ihnen eine Meinung, eine Liste oder eine Challenge.';

  @override
  String get guideChatOne => 'Gerade fertig. Ich habe Fragen.';

  @override
  String get guideChatTwo => 'Endlich! Fang mit dem Ende an.';

  @override
  String get guideChatThree => 'Gib mir eine Stunde, um mich zu erholen.';

  @override
  String get guideEndGuest =>
      'Lesen können alle. Zum Posten, Antworten und Chatten erstellst du ein kostenloses Konto.';

  @override
  String get guideEnd => 'Das war schon alles. Der Rest sind Filme.';

  @override
  String get privacyTitle => 'Deine Privatsphäre';

  @override
  String get privacyLead =>
      'Was du postest, ist öffentlich. Was du chattest, bleibt zwischen dir und den Leuten im Chat. BFilm hat keine Werbung und keine Analysetools, und wir verkaufen deine Daten nicht.';

  @override
  String get privacyWho => 'Wer kann was sehen';

  @override
  String get privacyEveryone => 'Alle';

  @override
  String get privacyEveryoneNote => 'Auch ohne Konto';

  @override
  String get privacyEveryoneSees =>
      'Deine Meinungen und Themen\nDeine Kommentare\nDeine Listen\nDein Name und Foto daneben';

  @override
  String get privacyMembers => 'Mitglieder';

  @override
  String get privacyMembersNote => 'Alle, die bei BFilm angemeldet sind';

  @override
  String get privacyMembersSee =>
      'Dein Titelbild, deine Bio und deine Top 5\nWas du gesehen hast und deine Watchlist\nÖffentliche Challenges, bei denen du mitmachst, und wie weit du bist\nSeit wie vielen Tagen dein Popcorneimer gefüllt ist, außer du blendest es aus';

  @override
  String get privacyChosen => 'Leute, die du auswählst';

  @override
  String get privacyChosenNote => 'Freunde und Leute, die du einlädst';

  @override
  String get privacyChosenSee =>
      'Deine Chats und was du darin sendest\nPrivate Challenges, für alle, die dabei sind';

  @override
  String get privacyOnlyYou => 'Nur du';

  @override
  String get privacyOnlyYouNote => 'Wird niemandem sonst gezeigt';

  @override
  String get privacyOnlyYouSees =>
      'Deine E-Mail-Adresse\nBeiträge und Listen, die du dir gemerkt hast';

  @override
  String get privacyKeep => 'Was wir speichern';

  @override
  String get privacyKeepAccount =>
      'Dein Konto: deine E-Mail, dein Benutzername und dein Passwort. Das Passwort wird verschlüsselt gespeichert, wir können es nicht lesen. Wenn du dich mit Google anmeldest, erhalten wir deine E-Mail, deinen Vornamen und eine ID, die dich beim nächsten Mal erkennt.';

  @override
  String get privacyKeepAdded =>
      'Was du hinzufügst: Fotos und Bio, Filme, Gefühle, Meinungen, Themen, Kommentare, Listen und Challenges, wer deine Freunde sind und was du dir merkst.';

  @override
  String get privacyKeepChats =>
      'Deine Chats liegen auf unserem Server, damit du sie auf jedem Gerät findest. Sie sind nicht Ende-zu-Ende-verschlüsselt. In einem direkten Chat sieht die andere Person, wann du ihn zuletzt gelesen hast.';

  @override
  String get privacyHelpers => 'Wer uns hilft, BFilm zu betreiben';

  @override
  String get privacyHelpersLead =>
      'Diese Firmen haben jeweils eine Aufgabe. Wenn dein Gerät direkt mit einer von ihnen spricht, sieht sie deine IP-Adresse, wie jede Website.';

  @override
  String get privacyRender => 'Betreibt unseren Server und unsere Datenbank.';

  @override
  String get privacySupabase => 'Speichert die hochgeladenen Fotos und Videos.';

  @override
  String get privacyGoogle =>
      'Zeigt seinen Button auf der Anmeldeseite und meldet dich an, wenn du ihn wählst.';

  @override
  String get privacyYoutube => 'Spielt die Trailer ab.';

  @override
  String get privacyPosters =>
      'Liefern die Filmplakate und die Fotos von Schauspiel und Regie.';

  @override
  String get privacyTranslate =>
      'Liefert die Website an deinen Browser. Leitet die Anfragen der App an unseren Server weiter und übersetzt einen Beitrag, wenn du darum bittest. Die Übersetzung erhält den Text des Beitrags, nicht deinen Namen. Beim Registrieren und Anmelden prüft es anhand technischer Angaben deines Browsers und deiner Internetadresse, ob du ein Mensch bist.';

  @override
  String get privacyDevice => 'Was auf deinem Gerät bleibt';

  @override
  String get privacyDeviceBody =>
      'BFilm merkt sich dort, dass du angemeldet bist, dein Design und deine Sprache, ob Spoiler zu sehen sind, ob du abends erinnert wirst, deine letzten Suchen und welche Storys von Freunden du gesehen hast. Nichts davon dient dazu, dir auf anderen Websites zu folgen.';

  @override
  String get privacyDelete => 'Ändern und löschen';

  @override
  String get privacyDeleteBody =>
      'Du kannst deine Meinungen, Themen, Kommentare, Listen, Challenges und Nachrichten jederzeit bearbeiten oder löschen und dein Profil ändern. Eine gelöschte Nachricht verschwindet für alle im Chat.';

  @override
  String get privacyDeleteAccount =>
      'Es gibt noch keinen Button, um dein ganzes Konto zu löschen.';

  @override
  String privacyContact(String email) {
    return 'Schreib an $email';
  }

  @override
  String get privacyChanges => 'Wenn sich das ändert';

  @override
  String get privacyChangesBody =>
      'Wenn BFilm etwas Neues erfasst oder weitergibt, sagen wir es auf dieser Seite.';

  @override
  String privacyChanged(String date) {
    return 'Zuletzt geändert am $date';
  }

  @override
  String get coverChoose => 'Wähle ein Titelbild';

  @override
  String get coverUpload => 'Eigenes Foto verwenden';

  @override
  String get coverGradients => 'Farbverläufe';

  @override
  String get coverColors => 'Einfarbig';

  @override
  String get coverRemove => 'Titelbild entfernen';

  @override
  String coverColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(
      color,
      {
        'sand': 'Sand',
        'peach': 'Pfirsich',
        'honey': 'Honig',
        'sage': 'Salbei',
        'sky': 'Himmelblau',
        'lilac': 'Flieder',
        'brick': 'Ziegelrot',
        'forest': 'Waldgrün',
        'navy': 'Marineblau',
        'graphite': 'Graphit',
        'other': '$color',
      },
    );
    return '$_temp0';
  }

  @override
  String get spoilerAlert => 'Spoilerwarnung';

  @override
  String get exploreFilter => 'Filter';

  @override
  String get exploreFilterHint => 'Film, Schauspieler oder Crew';

  @override
  String get exploreFilterDone => 'Fertig';

  @override
  String get jobCinematographer => 'Kamera';

  @override
  String get jobComposer => 'Musik';

  @override
  String get jobEditor => 'Schnitt';

  @override
  String exploreFilterClear(String name) {
    return 'Nicht mehr nach $name filtern';
  }

  @override
  String exploreFilterNothing(String name) {
    return 'Noch nichts zu $name.';
  }

  @override
  String get exploreFilterShowAll => 'Alles anzeigen';

  @override
  String get spoilersShow => 'Spoiler anzeigen';

  @override
  String get spoilersShowNote =>
      'Beiträge mit Spoilern öffnen sich ohne Warnung.';

  @override
  String get postSheetTakeBody =>
      'Wähle einen Film und sag, was du gefühlt hast';

  @override
  String get postSheetTopic => 'Thema';

  @override
  String get postSheetTopicBody =>
      'Frag etwas, starte eine Diskussion oder Umfrage';

  @override
  String get postSheetList => 'Liste';

  @override
  String get postSheetListBody => 'Filme, die zusammengehören';

  @override
  String get postSheetChallenge => 'Challenge';

  @override
  String get postSheetChallengeBody => 'Schau ein paar Filme mit Freunden';

  @override
  String get composerPageTitle => 'Neuer Beitrag';

  @override
  String get shelfPopular => 'Beliebte Filme';

  @override
  String get shelfFriends => 'Bei Freunden';

  @override
  String get shelfSoon => 'Demnächst';

  @override
  String shelfFriendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Freunde',
      one: '1 Freund',
    );
    return '$_temp0';
  }

  @override
  String get shelfFriendsEmpty =>
      'Hier stehen Filme, die deine Freunde schauen und sich merken.';

  @override
  String get shelfFindFriends => 'Freunde finden';

  @override
  String get shelfNext => 'Weitere Filme';

  @override
  String get shelfBack => 'Vorige Filme';

  @override
  String get activityTab => 'Aktivität';

  @override
  String get activityToday => 'Heute';

  @override
  String activityShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ihr habt beide $count Filme gesehen',
      one: 'Ihr habt beide 1 Film gesehen',
    );
    return '$_temp0';
  }

  @override
  String get activitySeenToo => 'Du auch';

  @override
  String activityWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Filme gesehen',
      one: 'Gesehen',
    );
    return '$_temp0';
  }

  @override
  String get activityWatchlist => 'Möchte sehen';

  @override
  String get activityTopFive => 'Zu den fünf Lieblingen hinzugefügt';

  @override
  String get activityPosted => 'Gepostet';

  @override
  String activityReplied(String name) {
    return 'Antwort an $name';
  }

  @override
  String get activityRepliedYours => 'Hat dir geantwortet';

  @override
  String get activityRepliedOwn => 'Antwort unter eigenem Beitrag';

  @override
  String activityLiked(String name) {
    return 'Mag einen Beitrag von $name';
  }

  @override
  String get activityLikedYours => 'Mag deinen Beitrag';

  @override
  String get activityListMade => 'Hat eine Liste erstellt';

  @override
  String activityListReplied(String name) {
    return 'Hat eine Liste von $name kommentiert';
  }

  @override
  String get activityListRepliedYours => 'Hat deine Liste kommentiert';

  @override
  String get activityListRepliedOwn => 'Hat die eigene Liste kommentiert';

  @override
  String activityListLiked(String name) {
    return 'Mag eine Liste von $name';
  }

  @override
  String get activityListLikedYours => 'Mag deine Liste';

  @override
  String get activityOwnNote =>
      'Das sehen deine Freunde in deinem Profil. Sonst niemand.';

  @override
  String activityEmpty(String name) {
    return 'Noch nichts. Was $name schaut, schreibt und mag, steht dann hier.';
  }

  @override
  String get activityEmptyOwn =>
      'Noch nichts. Was du schaust, schreibst und magst, steht hier für deine Freunde.';

  @override
  String get activityOlder => 'Ältere anzeigen';

  @override
  String get translateAll => 'Alles übersetzen';

  @override
  String get translateAllHint => 'Beitrag und alle Antworten übersetzen';

  @override
  String get translateAllBusy => 'Wird übersetzt…';

  @override
  String get translateNothing => 'Hier ist schon alles in deiner Sprache.';

  @override
  String get translatePartly => 'Ein Teil konnte nicht übersetzt werden.';

  @override
  String get tourPick =>
      'Bzzz! Ich bin die BFilm-Biene. In welcher Sprache plaudern wir? Wähl eine, und ich tue so, als wäre ich damit geschlüpft.';

  @override
  String get tourWelcome => 'Willkommen, verehrte erste Nutzer!';

  @override
  String get tourAbout =>
      'BFilm ist ein Zuhause für Filmfans: Sag deine Meinung, sieh, was Freunde gefühlt haben, führe deine Listen und finde den Film für heute Abend. Wir freuen uns riesig, dass du zu den Allerersten gehörst. Ich habe sogar meine Fühler poliert.';

  @override
  String get tourStart => 'Tour starten';

  @override
  String get tourNext => 'Weiter';

  @override
  String get tourBack => 'Zurück';

  @override
  String get tourMore => 'Erzähl mehr';

  @override
  String get tourSkip => 'Zu den Fragen';

  @override
  String get tourSkipAll => 'Tour schließen';

  @override
  String get tourReplay => 'Tour starten';

  @override
  String get tourComposeSay =>
      'In dieser Zeile beginnt alles. Tipp drauf und sag der Welt, was du von einem Film hältst.';

  @override
  String get tourComposeMore =>
      'Ein Take, eine Frage, eine Umfrage, sogar ein Video. Spoiler bleiben unscharf, bis sich jemand traut. Ich habe mal ein Ende verraten. Man redet bis heute nicht mit mir.';

  @override
  String get tourSearchSay =>
      'Film gesucht? Hier findest du Filme, Crew und Mitglieder an einem Ort.';

  @override
  String get tourSearchMore =>
      'Drück die Taste / und ich springe direkt hin. Schneller als ich zum Picknick.';

  @override
  String get tourFilmsSay =>
      'Jedes Poster ist eine Tür. Dahinter: Handlung, Besetzung, wo er läuft und der Trailer.';

  @override
  String get tourFilmsMore =>
      'Auf der Filmseite wählst du bis zu 3 Gefühle. „Hunger“ ist keins. Ich habe gefragt.';

  @override
  String get tourInboxSay =>
      'Hier wohnen deine Chats, zu zweit oder in Gruppen.';

  @override
  String get tourInboxMore =>
      'Schick einen Film direkt in den Chat. „Den MUSST du sehen“ hat endlich einen Knopf.';

  @override
  String get tourListsSay =>
      'Dein Profil: Lieblingsfilme, Gesehenes, Merkliste und eigene Listen.';

  @override
  String get tourListsMore =>
      'Heute unentschlossen? Lass den Zufall wählen und gib mir die Schuld.';

  @override
  String get tourChallengesSay =>
      'Challenges: eine ganze Filmreihe zu Ende schauen, Film für Film.';

  @override
  String get tourChallengesMore =>
      'Fordere Freunde heraus. Sie bekommen eine Karte und Erinnerungen. Popcorn nicht inklusive. Ich hab\'s gegessen.';

  @override
  String get tourBellSay =>
      'Die Glocke zeigt, wer geantwortet, dich erwähnt oder angefragt hat.';

  @override
  String get tourBellMore =>
      'Eine rote Zahl heißt: Jemand hat eine Meinung zu deiner Meinung.';

  @override
  String get tourPostSay =>
      'Eilig? Dieser Knopf öffnet das Schreibfeld von jeder Seite.';

  @override
  String get tourPostMore =>
      'Schreib, solange es heiß ist. Anders als Honig werden Meinungen alt.';

  @override
  String get tourThemeSay =>
      'Nachteule oder Frühbiene? Hier wechselst du hell und dunkel.';

  @override
  String get tourThemeMore =>
      'Dunkel fürs Kino, hell, um Arbeit vorzutäuschen.';

  @override
  String get tourProfileSay =>
      'Und das bist du: Takes, Statistiken und Titelbild.';

  @override
  String get tourProfileMore =>
      'Meinung zu einem Film geändert? Bearbeite deinen Take. Ich muss das nie. Ich habe immer recht.';

  @override
  String get tourAskTrip => 'Bevor ich losschwirre: Wie war die Reise?';

  @override
  String get tourAskBetter =>
      'Was sollen wir verbessern? Bitte ehrlich, ich habe einen Stachel.';

  @override
  String get tourAskHint => 'Verwirrend, fehlt, hässlich, schön…';

  @override
  String get tourAskFriend => 'Letzte Frage: Würdest du Freunde einladen?';

  @override
  String get tourYes => 'Ja';

  @override
  String get tourMaybe => 'Vielleicht';

  @override
  String get tourNotYet => 'Noch nicht';

  @override
  String get tourSend => 'Senden';

  @override
  String get tourBye =>
      'Danke! Du warst wunderbare Gesellschaft. Die App gehört jetzt dir. Wenn du mich vermisst, tipp auf die kleine Biene. Bzz-tschüss!';

  @override
  String get tourCopy => 'Antworten kopieren';

  @override
  String get tourCopied =>
      'Kopiert! Füge sie in eine Nachricht an die Person ein, die dich eingeladen hat.';

  @override
  String get tourStay => 'In der App bleiben';

  @override
  String get tourExploreSay =>
      'Das ist Entdecken, der Marktplatz. Alles, Takes, Themen und Listen: such dir deine Sorte aus.';

  @override
  String get tourExploreMore =>
      'Takes sind Meinungen zu Filmen, Themen sind Gespräche, Listen sind liebevoll gestapelte Filme. Der Filter grenzt ein.';

  @override
  String get tourWatchTask =>
      'Deine erste Quest! Such irgendeinen Film, öffne ihn und drück „Merkliste“. Ich warte. Ich habe Snacks.';

  @override
  String get tourWatchHint =>
      'Klick ins Suchfeld, tipp einen Titel wie Matrix, wähl den Film und dann die Uhr.';

  @override
  String get tourWatchDone =>
      'Schau an! Gespeichert. Er wartet in den Sammlungen auf der Merkliste bis zum Filmabend.';

  @override
  String get tourOpenTask =>
      'Quest zwei: Öffne links die Sammlungen. Helden bitte hier entlang.';

  @override
  String get tourOpenHint => 'Der kleine Kartenstapel. Kaum zu übersehen.';

  @override
  String get tourOpenDone =>
      'Du hast die Arena gefunden. Filmreihen, nach Art sortiert.';

  @override
  String get tourJoinTask =>
      'Quest drei: Such dir eine Reihe aus und drück Mitmachen.';

  @override
  String get tourJoinHint =>
      'Öffne eine Karte und drück Mitmachen. Die Filme landen von selbst auf deiner Merkliste.';

  @override
  String get tourJoinDone =>
      'Du bist dabei! Alle Filme der Reihe stehen jetzt auf deiner Merkliste.';

  @override
  String get tourPretendTask =>
      'Tun wir so, als hättest du einen gesehen. Hak den kleinen Kreis an einem Film an.';

  @override
  String get tourPretendHint =>
      'Der Film wird wirklich in deinem Konto markiert. Nochmal antippen oder Rückgängig nimmt es zurück.';

  @override
  String get tourPretendDone =>
      'Bumm! Er ist jetzt bei Gesehen, und dein Gesicht ist auf dem Filmstreifen vorgerückt.';

  @override
  String get tourTrackSay =>
      'Dieser Streifen ist das Rennen. Jedes Gesicht steht bei seiner Zahl gesehener Filme: So siehst du, wer führt.';

  @override
  String get tourTrackMore =>
      'Schau alle Filme und du hast gewonnen. Sonst… gibt es immer noch Popcorn.';

  @override
  String tourFriendTask(String name) {
    return 'Letzte Quest: Folge jemandem. Such $name, öffne das Profil und tipp auf Folgen.';
  }

  @override
  String tourFriendHint(String name) {
    return 'Tipp $name ins Suchfeld, wähl das Mitglied und dann Folgen.';
  }

  @override
  String tourFriendDone(String name) {
    return 'Gefolgt! $name freut sich. Vermutlich. Ich würde es.';
  }

  @override
  String get tourSkipTask => 'Quest überspringen';

  @override
  String get tourHide => 'Ausblenden';

  @override
  String get tourGuest =>
      'Manche Quests brauchen ein Konto. Leg eins an und ruf mich zurück, dann spielst du alle.';

  @override
  String get tourSendNote =>
      'Deine Antworten gehen an das BFilm-Team, mit deinem Nutzernamen, wenn du angemeldet bist.';

  @override
  String get tourSent => 'Deine Antworten sind beim Team angekommen. ✓';

  @override
  String get tourSendFailed =>
      'Senden hat nicht geklappt. Versuch es erneut oder kopiere die Antworten und schick sie der Person, die dich eingeladen hat.';

  @override
  String get tourRetry => 'Erneut versuchen';

  @override
  String get privacyKeepReview =>
      'Deine Bewertung der Tour, falls du sie sendest: Antworten und Sprache, mit deinem Konto, wenn du angemeldet bist. Nur das BFilm-Team liest sie.';

  @override
  String get randomPick => 'Wähl einen Film für mich';

  @override
  String get randomHint => 'Halten, bewegen und zum Auswählen loslassen';

  @override
  String get randomClose => 'Schließen';

  @override
  String get exploreFilterPopular => 'Beliebt';

  @override
  String get shelfThisWeek => 'Diese Woche';

  @override
  String get shelfThisMonth => 'Diesen Monat';

  @override
  String get sideHide => 'Ausblenden';

  @override
  String get sideShow => 'Einblenden';

  @override
  String get favoritesFind => 'Film zum Hinzufügen suchen';

  @override
  String get challengePickTitle => 'Was schaut ihr zusammen?';

  @override
  String challengePickNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Weiter mit $count Sammlungen',
      one: 'Weiter mit 1 Sammlung',
      zero: 'Sammlung wählen',
    );
    return '$_temp0';
  }

  @override
  String get filmLogRewatch => 'Nochmal gesehen';

  @override
  String get filmWatchHistory => 'Verlauf';

  @override
  String get filmRemoveWatched => 'Aus Gesehen entfernen';

  @override
  String get filmRewatchLogged => 'Eingetragen';

  @override
  String filmLastWatched(String date) {
    return 'Zuletzt gesehen: $date';
  }

  @override
  String get filmFirstWatch => 'Zum ersten Mal';

  @override
  String get filmRewatch => 'Nochmal';

  @override
  String get authForgotTitle => 'Passwort vergessen?';

  @override
  String get authForgotBody =>
      'Gib deine E-Mail ein. Wir schicken dir einen Code, mit dem du ein neues wählst.';

  @override
  String get authForgotSend => 'Code senden';

  @override
  String get authCodeTitle => 'Sieh in deine E-Mails';

  @override
  String authCodeBody(String email) {
    return 'Wenn $email ein BFilm-Konto hat, ist ein 6-stelliger Code unterwegs. Er gilt 15 Minuten. Sieh auch im Spam nach.';
  }

  @override
  String get authCodeLabel => '6-stelliger Code';

  @override
  String get authCodeWrong => 'Der Code ist falsch oder abgelaufen.';

  @override
  String get authCodeAgain => 'Neuen Code senden';

  @override
  String authCodeAgainIn(int seconds) {
    return 'Neuer Code in $seconds s';
  }

  @override
  String get authNewPasswordTitle => 'Wähle ein neues Passwort';

  @override
  String get authNewPasswordBody =>
      'Du wirst hier angemeldet und auf deinen anderen Geräten abgemeldet.';

  @override
  String get authNewPasswordSave => 'Speichern und anmelden';

  @override
  String get authNewPasswordDone => 'Passwort geändert';

  @override
  String get authResetUnavailable =>
      'Das Zurücksetzen geht gerade nicht. Versuch es später noch einmal.';

  @override
  String get authResetTooMany =>
      'Zu viele Versuche. Warte ein wenig und versuch es dann noch einmal.';

  @override
  String get collectionWatchAll => 'Sieh sie dir alle an.';

  @override
  String filmYourTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deine Meinungen',
      one: 'Deine Meinung',
    );
    return '$_temp0';
  }

  @override
  String get filmOtherTakes => 'Andere Meinungen';

  @override
  String get takeWriteAgain => 'Noch etwas zu sagen?';

  @override
  String get takeMissingFeeling => 'Wähle zuerst ein Gefühl';

  @override
  String takeEditLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '1 Stunde',
    );
    return 'Noch $_temp0 änderbar';
  }

  @override
  String takeEditLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '1 Minute',
    );
    return 'Noch $_temp0 änderbar';
  }

  @override
  String get takeEditClosed =>
      'Eine Meinung lässt sich 24 Stunden lang ändern. Archivieren oder löschen geht weiterhin.';

  @override
  String get takeActionArchive => 'Archivieren';

  @override
  String get takeActionUnarchive => 'Zurückholen';

  @override
  String get takeArchived => 'Archiviert. Nur du siehst sie noch.';

  @override
  String get takeBroughtBack => 'Alle können sie wieder sehen.';

  @override
  String get takeArchiveFailed =>
      'Das hat nicht geklappt. Versuch es noch einmal.';

  @override
  String takesArchived(int count) {
    return '$count archiviert';
  }

  @override
  String get takesArchivedNote => 'Nur für dich sichtbar.';

  @override
  String get filmNoStory => 'Noch keine Beschreibung.';

  @override
  String get streakTitle => 'Popcorneimer';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String streakInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage in Folge',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String streakRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String streakDayNumber(int count) {
    return 'Tag $count';
  }

  @override
  String get streakSpilled => 'Dein Popcorn ist verschüttet.';

  @override
  String streakSpilledBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage hat er gehalten.',
      one: '1 Tag hat er gehalten.',
    );
    return '$_temp0 Füll ihn ab heute wieder.';
  }

  @override
  String get streakEmpty => 'Dein Eimer ist leer.';

  @override
  String get streakEmptyBody =>
      'Tu heute eine Kleinigkeit, und er beginnt sich zu füllen.';

  @override
  String get streakAtRisk => 'Dein Popcorn kippt gleich um.';

  @override
  String streakAtRiskBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eine Kleinigkeit vor Mitternacht rettet deine $count Tage.',
      one: 'Eine Kleinigkeit vor Mitternacht rettet deinen ersten Tag.',
    );
    return '$_temp0';
  }

  @override
  String get streakNotYet => 'Tu heute eine Kleinigkeit, um ihn zu behalten.';

  @override
  String get streakFull => 'Dein Eimer ist voll!';

  @override
  String streakMoreShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage, dann ist er voll',
      one: 'Noch 1 Tag, dann ist er voll',
    );
    return '$_temp0';
  }

  @override
  String get streakSafe => 'Für heute gefüllt';

  @override
  String get streakReact => 'Reagiere';

  @override
  String get streakReactBody => 'auf eine Meinung oder einen Film';

  @override
  String get streakComment => 'Kommentiere';

  @override
  String get streakCommentBody => 'eine Diskussion';

  @override
  String get streakLog => 'Film eintragen';

  @override
  String get streakLogBody => 'den du gesehen hast';

  @override
  String get streakSavePicture => 'Bild speichern';

  @override
  String streakShareText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mein Popcorneimer auf BFilm ist seit $count Tagen gefüllt.',
      one: 'Mein Popcorneimer auf BFilm ist seit 1 Tag gefüllt.',
    );
    return '$_temp0';
  }

  @override
  String get streakOnProfile => 'Neben deinem Namen zeigen';

  @override
  String get streakRemind => 'Um 20 Uhr erinnern';

  @override
  String get streakRemindWeb => 'Geht, solange BFilm im Browser offen ist';

  @override
  String get streakRemindOff =>
      'Mitteilungen sind für BFilm aus. Erlaube sie zuerst in den Einstellungen.';

  @override
  String get guideStreakTitle => 'Komm jeden Tag vorbei';

  @override
  String get guideStreak =>
      'Reagiere, kommentiere oder trage einen Film ein. Eine Kleinigkeit am Tag hält deinen Popcorneimer gefüllt.';

  @override
  String get guideStreakTry => 'Tippe ihn an für einen Tag mehr';

  @override
  String get privacyKeepStreak =>
      'Dein Popcorneimer: die Tage, an denen du reagiert, kommentiert, gepostet oder einen Film eingetragen hast, und die Zeitverschiebung deiner Uhr, damit ein Tag um deine Mitternacht endet.';

  @override
  String noticeOnePerson(String name) {
    return '$name';
  }

  @override
  String noticeTwoPeople(String one, String two) {
    return '$one und $two';
  }

  @override
  String noticeManyPeople(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere',
      one: '1 weitere Person',
    );
    return '$name und $_temp0';
  }

  @override
  String noticeBothSeen(String film) {
    return 'Ihr kennt beide $film.';
  }

  @override
  String get noticeFriendsNow =>
      'Ihr seid jetzt befreundet. Brich das Eis mit einem Film.';

  @override
  String noticePicked(String name, String film) {
    return '$name hat $film für dich ausgesucht';
  }

  @override
  String noticeSentTake(String name, String film) {
    return '$name hat dir eine Meinung zu $film gesendet';
  }

  @override
  String noticeWatchedYours(String name, String film) {
    return '$name hat $film deinetwegen geschaut';
  }

  @override
  String noticeTheyFelt(String feeling) {
    return 'Gefühl dabei: $feeling';
  }

  @override
  String noticeSaving(String name) {
    return '$name hebt sich deinen Tipp für später auf';
  }

  @override
  String noticeOnTheirList(String film) {
    return '$film ist jetzt vorgemerkt.';
  }

  @override
  String noticeWroteAbout(String name, String film) {
    return '$name hat über $film geschrieben';
  }

  @override
  String get noticeDoYouAgree => 'Du kennst ihn auch. Siehst du das genauso?';

  @override
  String noticeMadeList(String name, String list) {
    return '$name hat eine Liste erstellt: $list';
  }

  @override
  String noticeListSeen(String films, int seen) {
    return '$films. $seen davon kennst du.';
  }

  @override
  String noticeOpinion(String name) {
    return '$name möchte deine Meinung hören';
  }

  @override
  String noticeAnsweredTake(int count, String who, String film) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who haben auf deine Meinung zu $film geantwortet',
      one: '$who hat auf deine Meinung zu $film geantwortet',
    );
    return '$_temp0';
  }

  @override
  String noticeAnsweredPost(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who haben auf deinen Beitrag geantwortet',
      one: '$who hat auf deinen Beitrag geantwortet',
    );
    return '$_temp0';
  }

  @override
  String noticeChangedMind(String name, String film) {
    return 'Du hast die Meinung von $name zu $film geändert';
  }

  @override
  String noticeFairPoint(String name) {
    return '$name sieht es anders, findet es aber fair';
  }

  @override
  String noticeReplied(String name) {
    return '$name hat dir geantwortet';
  }

  @override
  String noticeMentioned(String name) {
    return '$name hat dich erwähnt';
  }

  @override
  String noticeMentionedIn(String name, String list) {
    return '$name hat dich in $list erwähnt';
  }

  @override
  String noticeLikedTake(int count, String who, String film) {
    return '$who gefällt deine Meinung zu $film';
  }

  @override
  String noticeLikedPost(int count, String who) {
    return '$who gefällt dein Beitrag';
  }

  @override
  String noticeLikedComment(int count, String who) {
    return '$who gefällt dein Kommentar';
  }

  @override
  String noticeLikedList(int count, String who, String list) {
    return '$who gefällt $list';
  }

  @override
  String noticeListComment(int count, String who, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who haben $list kommentiert',
      one: '$who hat $list kommentiert',
    );
    return '$_temp0';
  }

  @override
  String get noticeFirstAnswer => 'Deine Frage hat die erste Antwort';

  @override
  String get noticeTopicBusy => 'Dein Thema bringt alle zum Reden';

  @override
  String noticeAnswersToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Antworten heute',
      one: '1 Antwort heute',
    );
    return '$_temp0';
  }

  @override
  String noticePollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen haben in deiner Umfrage abgestimmt',
      one: '1 Person hat in deiner Umfrage abgestimmt',
    );
    return '$_temp0';
  }

  @override
  String noticeLeads(String option, int percent) {
    return '$option führt mit $percent %';
  }

  @override
  String noticeTakeSaves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen haben deinen Beitrag gespeichert',
      one: '1 Person hat deinen Beitrag gespeichert',
    );
    return '$_temp0';
  }

  @override
  String noticeListSaves(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen haben $list gespeichert',
      one: '1 Person hat $list gespeichert',
    );
    return '$_temp0';
  }

  @override
  String get noticeComeBack => 'Sie wollen darauf zurückkommen.';

  @override
  String get noticeNextFromYou => 'Ihr nächster Film kommt vielleicht von dir.';

  @override
  String noticeTakeTop(String film) {
    return 'Deine Meinung ist die Nummer eins zu $film';
  }

  @override
  String get noticeMostLiked => 'Keine andere gefällt so vielen.';

  @override
  String noticeFeltSame(String name, String film) {
    return '$name ging es bei $film genauso';
  }

  @override
  String noticeBothSaid(String feeling) {
    return 'Ihr sagt beide: $feeling.';
  }

  @override
  String noticeYouLoved(String film, String name) {
    return 'Du liebst $film. $name nicht.';
  }

  @override
  String noticeTheyLoved(String name, String film) {
    return '$name liebt $film. Du nicht.';
  }

  @override
  String get noticeExplain => 'Da gibt es was zu klären.';

  @override
  String noticeJustWatched(String name, String film) {
    return '$name hat gerade $film geschaut';
  }

  @override
  String get noticeAskThem => 'Du kennst ihn. Frag nach.';

  @override
  String noticeFriendsWatched(int count, String film) {
    return '$count Freunde haben diese Woche $film geschaut';
  }

  @override
  String get noticeNotYou => 'Nur du noch nicht.';

  @override
  String noticeWatchedFromList(String name, String film) {
    return '$name hat $film geschaut. Du hast ihn vorgemerkt';
  }

  @override
  String noticeFilmMatch(String who, String film) {
    return 'Du und $who wollt $film sehen';
  }

  @override
  String get noticeMovieNight => 'Filmabend?';

  @override
  String noticeFilmBusy(String film) {
    return 'Alle reden über $film';
  }

  @override
  String noticeLastHour(int count) {
    return '$count Antworten in der letzten Stunde';
  }

  @override
  String noticeChallenge(String name, String title) {
    return '$name fordert dich heraus: $title';
  }

  @override
  String noticeWaiting(String name) {
    return '$name wartet auf dich';
  }

  @override
  String noticeTookChallenge(String name) {
    return '$name nimmt deine Challenge an';
  }

  @override
  String noticePassed(String name) {
    return '$name hat dich gerade überholt';
  }

  @override
  String get noticeOneLeft => 'Nur noch ein Film';

  @override
  String noticeFinishWith(String title, String film) {
    return 'Beende $title mit $film.';
  }

  @override
  String noticeFinished(String name, String title) {
    return '$name hat $title geschafft';
  }

  @override
  String noticeToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dir fehlen noch $count Filme.',
      one: 'Dir fehlt noch 1 Film.',
    );
    return '$_temp0';
  }

  @override
  String get noticeLastOne => 'Alle sind fertig, nur du nicht';

  @override
  String noticeKeepSeat(String title) {
    return '$title. Dein Platz ist noch frei.';
  }

  @override
  String noticeYouFinished(String title) {
    return 'Du hast $title geschafft';
  }

  @override
  String get noticeBucketFull => 'Dein Eimer ist voll!';

  @override
  String noticeShowOff(int count) {
    return '$count Tage am Stück. Zeig es her.';
  }

  @override
  String noticeWhy(String feeling) {
    return 'Du sagst: $feeling. Warum?';
  }

  @override
  String noticeStillFresh(String film) {
    return '$film ist noch frisch.';
  }

  @override
  String noticeWaits(String film) {
    return '$film wartet noch auf dich';
  }

  @override
  String noticeWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wochen',
      one: 'einer Woche',
    );
    return 'Seit $_temp0 vorgemerkt.';
  }

  @override
  String noticeOnService(String film, String service) {
    return '$film läuft jetzt bei $service';
  }

  @override
  String get noticeItsOnYours => 'Du hast ihn vorgemerkt.';

  @override
  String noticeOut(String film) {
    return '$film ist da';
  }

  @override
  String get noticeWaitedFor => 'Du hast darauf gewartet.';

  @override
  String noticeYearAgo(String film) {
    return 'Vor einem Jahr hast du $film geschaut';
  }

  @override
  String noticeStillTrue(String feeling) {
    return 'Du sagtest: $feeling. Stimmt das noch?';
  }

  @override
  String get noticeSeeAgain => 'Zeit, ihn noch einmal zu sehen?';

  @override
  String noticeFilmCount(int count) {
    return 'Das sind $count Filme';
  }

  @override
  String noticeNumberWas(int count, String film) {
    return 'Nummer $count war $film.';
  }

  @override
  String noticeTopThree(int rank) {
    return 'Du warst letzte Woche Nummer $rank';
  }

  @override
  String get noticeAmongLiked => 'Deine Meinungen kamen besonders gut an.';

  @override
  String get noticeWeek => 'Deine Woche in Filmen';

  @override
  String noticeWeekMostly(String films, String feeling) {
    return '$films, meist $feeling.';
  }

  @override
  String noticeClosest(String name) {
    return 'Am nächsten an dir: $name.';
  }

  @override
  String noticeFriendsAway(int count) {
    return 'Deine Freunde haben $count Filme geschaut';
  }

  @override
  String get noticeWhileAway => 'Während du weg warst.';

  @override
  String noticeCameUp(String film, int count) {
    return '$film kam $count-mal vor.';
  }

  @override
  String get noticeBetterTogether => 'Filme sind mit Freunden besser';

  @override
  String get noticeTrust => 'Finde jemanden, dessen Geschmack du vertraust.';

  @override
  String get noticeEditClosing => 'Letzte Stunde, um deine Meinung zu ändern';

  @override
  String noticeStaysAsIs(String film) {
    return 'Zu $film. Danach bleibt sie so.';
  }

  @override
  String noticeMinutesLeft(int count) {
    return 'noch $count Min.';
  }

  @override
  String get noticePassword => 'Dein Passwort wurde geändert';

  @override
  String get noticeSecure => 'Das warst nicht du? Sichere dein Konto.';

  @override
  String get noticeEmail => 'Deine E-Mail-Adresse wurde geändert';

  @override
  String noticeEmailNow(String email) {
    return 'Sie lautet jetzt $email. Das warst nicht du?';
  }

  @override
  String get noticeAddToWatch => 'Vormerken';

  @override
  String get noticeOnToWatch => 'Vorgemerkt';

  @override
  String noticeKeptTold(String name) {
    return 'Vorgemerkt. $name weiß Bescheid.';
  }

  @override
  String get noticeRead => 'Lesen';

  @override
  String get noticeAsk => 'Nachfragen';

  @override
  String get noticeTalk => 'Darüber reden';

  @override
  String get noticeSeeList => 'Liste ansehen';

  @override
  String get noticeAnswer => 'Antworten';

  @override
  String get noticeJoinIn => 'Mitreden';

  @override
  String get noticeSeeResult => 'Ergebnis ansehen';

  @override
  String get noticePlan => 'Abend aussuchen';

  @override
  String get noticeWatchNext => 'Nächsten ansehen';

  @override
  String get noticeSeeRace => 'Rennen ansehen';

  @override
  String get noticeCatchUp => 'Aufholen';

  @override
  String get noticeCongratulate => 'Gratulieren';

  @override
  String get noticeSeeIt => 'Ansehen';

  @override
  String get noticeStartAgain => 'Neu anfangen';

  @override
  String get noticeSaveBucket => 'Retten';

  @override
  String get noticeSeeFilm => 'Film ansehen';

  @override
  String get noticeSeeStats => 'Statistik ansehen';

  @override
  String get noticeSeeBoard => 'Rangliste ansehen';

  @override
  String get noticeNotMe => 'Das war ich nicht';

  @override
  String get noticeYouReplied => 'Du hast geantwortet';

  @override
  String get noticeYouAreIn => 'Du bist dabei';

  @override
  String noticeDraftAsk(String film) {
    return 'Wie fandest du $film?';
  }

  @override
  String noticeDraftNight(String film) {
    return 'Filmabend mit $film? Welcher Abend passt dir?';
  }

  @override
  String noticeDraftWellDone(String title) {
    return 'Glückwunsch zu $title!';
  }

  @override
  String get noticeTabAnswers => 'Antworten';

  @override
  String get noticeTabYou => 'Du';

  @override
  String get noticeFewer => 'Weniger davon';

  @override
  String noticeQuietNow(String part) {
    return '$part: ab jetzt still';
  }

  @override
  String get noticeSettingsHint =>
      'Was aus ist, wartet still in der Liste, ohne Zahl und Banner.';

  @override
  String get noticeSetFriends => 'Freunde und Empfehlungen';

  @override
  String get noticeSetAnswers => 'Antworten und Likes';

  @override
  String get noticeSetCommon => 'Gemeinsame Filme';

  @override
  String get noticeSetChats => 'Chats';

  @override
  String get noticeSetMe => 'Popcorn, Erinnerungen und Rückblicke';

  @override
  String get noticeSetMatch => 'Wenn ihr denselben Film sehen wollt';

  @override
  String get noticeSetMatchBody =>
      'Sagt es euch beiden, wenn ihr denselben Film vorgemerkt habt. Nur, wenn die andere Person es auch einschaltet.';

  @override
  String get noticeSafetyNote => 'Kontosicherheit ist immer an.';

  @override
  String noticeNewMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Nachrichten',
      one: '1 neue Nachricht',
    );
    return '$_temp0';
  }

  @override
  String noticeAddedYou(String name, String group) {
    return '$name hat dich zu $group hinzugefügt';
  }

  @override
  String get noticeSayHello => 'Hallo sagen';

  @override
  String noticeChoosing(String group) {
    return '$group stimmt ab';
  }

  @override
  String get noticeVote => 'Abstimmen';

  @override
  String noticeReacted(String name) {
    return '$name hat auf deine Nachricht reagiert';
  }

  @override
  String noticeShouldStay(String group) {
    return 'Soll $group bleiben?';
  }

  @override
  String get noticeOwnerLeaves =>
      'Die Leitung möchte gehen. Du hast 24 Stunden.';

  @override
  String noticeWhoOwns(String group) {
    return 'Wer soll $group leiten?';
  }

  @override
  String get noticeGroupStays => 'Die Gruppe bleibt. Wähle jemanden.';

  @override
  String noticeGroupYours(String group) {
    return '$group gehört jetzt dir';
  }

  @override
  String get noticeHourToVote => 'Noch 1 Stunde zum Abstimmen';

  @override
  String get topicEditTitle => 'Thema bearbeiten';

  @override
  String get commentEditTitle => 'Kommentar bearbeiten';

  @override
  String get editSaved => 'Änderungen gespeichert.';

  @override
  String get commentDeleteTitle => 'Diesen Kommentar löschen?';

  @override
  String get commentDeleteBody =>
      'Er verschwindet für alle, samt den Antworten darauf.';

  @override
  String get commentDeleted => 'Kommentar gelöscht.';

  @override
  String get composerCover => 'Film oder Person';

  @override
  String get composerOptional => 'Optional';

  @override
  String get composerRemoveCover => 'Entfernen';

  @override
  String composerRemoveChoice(int number) {
    return 'Antwort $number entfernen';
  }

  @override
  String get commentDeleteAlone => 'Er verschwindet für alle.';

  @override
  String get editDiscardBody => 'Es bleibt, wie es war.';

  @override
  String get editDropped => 'Änderungen verworfen.';

  @override
  String get takeDiscardTitle => 'Diese Meinung verwerfen?';
}
