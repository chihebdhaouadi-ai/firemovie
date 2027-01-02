// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get listStepFilms => 'Films';

  @override
  String get listStepName => 'Nom';

  @override
  String get listFilmsLead => 'Que mettre dans votre liste ?';

  @override
  String get listFilmsSub =>
      'Cherchez des films et ajoutez-les. L’ordre affiché sera celui de la liste.';

  @override
  String get listSearchPrompt => 'Cherchez un film pour l’ajouter';

  @override
  String get listSearchMore =>
      'Cherchez d’autres films, ou passez au nom de votre liste';

  @override
  String get listDragToReorder => 'Glissez pour réordonner';

  @override
  String get listNameLead => 'Nommez votre liste';

  @override
  String get listNameSub => 'Un nom court et parlant.';

  @override
  String get listEditFilms => 'Modifier les films';

  @override
  String get listMissingFilms => 'Ajoutez au moins un film';

  @override
  String get listMissingName => 'Nommez votre liste pour la publier';

  @override
  String get listPreviewUntitled => 'Liste sans titre';

  @override
  String get listDiscardTitle => 'Abandonner cette liste ?';

  @override
  String get listDiscardEditTitle => 'Abandonner vos modifications ?';

  @override
  String get navCreate => 'Créer';

  @override
  String get navCreateTake => 'Avis';

  @override
  String get navCreateTakeHint =>
      'Un avis, une question, un sondage ou une scène';

  @override
  String get navCreateList => 'Liste';

  @override
  String get navCreateListHint => 'Des films de votre choix, réunis';

  @override
  String get createStepFilm => 'Film';

  @override
  String get createStepWrite => 'Écrire';

  @override
  String get createStepStyle => 'Vérifier';

  @override
  String get createFilmLead => 'De quel film s’agit-il ?';

  @override
  String get createFilmSub =>
      'Chaque post parle d’un film ou d’une photo. Les sondages se suffisent à eux-mêmes.';

  @override
  String get createStartPoll => 'Créer un sondage à la place';

  @override
  String get createWriteSub => 'Choisissez un format, puis écrivez.';

  @override
  String get createWritePollSub =>
      'Posez une question et proposez 2 à 4 choix.';

  @override
  String get createStyleLead => 'Dernières retouches';

  @override
  String get createStyleSub => 'Masquez les spoilers et vérifiez votre post.';

  @override
  String get createSpoilerOnHint =>
      'Les lecteurs le voient flouté jusqu’à ce qu’ils touchent pour l’afficher.';

  @override
  String get createSpoilerOffHint => 'Tout le monde le voit directement.';

  @override
  String get createLivePreview => 'Aperçu en direct';

  @override
  String get createSummaryNoFilm => 'Pas de film : un sondage';

  @override
  String get createSummarySpoiler =>
      'Masqué derrière un avertissement de spoiler';

  @override
  String get createSummaryVisible => 'Visible par tous directement';

  @override
  String get createMissingFilm => 'Choisissez un film pour continuer';

  @override
  String get createMissingPhoto => 'Choisissez une photo pour continuer';

  @override
  String get createMissingText => 'Écrivez quelque chose pour continuer';

  @override
  String get createMissingScene => 'Nommez la scène pour continuer';

  @override
  String get createMissingFeeling => 'Choisissez ce que vous avez ressenti';

  @override
  String get createMissingOptions => 'Ajoutez au moins deux choix';

  @override
  String get createBack => 'Retour';

  @override
  String get createDiscardTitle => 'Abandonner ce post ?';

  @override
  String get createDiscardBody =>
      'Ce que vous avez écrit ne sera pas enregistré.';

  @override
  String get createDiscard => 'Abandonner';

  @override
  String get createKeepEditing => 'Continuer';

  @override
  String get createPosted => 'Publié';

  @override
  String createStepOf(int number, int total, String name) {
    return 'Étape $number sur $total : $name';
  }

  @override
  String homePointsLabel(int points) {
    return '$points points';
  }

  @override
  String get homeTop5Title => 'Films préférés';

  @override
  String get homeTop5AddLabel => 'Ajouter un film à ton Top 5';

  @override
  String get homeCollectionsTitle => 'Collections';

  @override
  String get homeTabYou => 'Toi';

  @override
  String get homeTabFriends => 'Amis';

  @override
  String get homeTabExplore => 'Explorer';

  @override
  String get homeTabFilms => 'Films';

  @override
  String get homePopularTakesTitle => 'Critiques populaires';

  @override
  String get homeTrendingTopicsTitle => 'Sujets tendance';

  @override
  String get homeTrendingEmpty => 'No questions or discussions this week yet.';

  @override
  String get homeLatestArticlesTitle => 'Derniers articles';

  @override
  String get homeUpcomingThisMonthTitle => 'Films à venir';

  @override
  String upcomingNotOutYet(String title, String date) {
    return '$title n\'est pas encore sorti. Sortie le $date.';
  }

  @override
  String get homePopularThisWeekTitle => 'Films populaires';

  @override
  String get homeFriendsFilmsTitle => 'Populaire chez tes amis';

  @override
  String get homeFriendsReviewsTitle => 'Derniers avis de tes amis';

  @override
  String get homeMyTakesTitle => 'Mes critiques';

  @override
  String get homeComingSoon => 'Bientôt disponible';

  @override
  String get homeInboxTitle => 'Messages';

  @override
  String get homeInboxSoonTitle => 'En construction';

  @override
  String get homeInboxSoonBody =>
      'Tes messages avec tes amis arriveront ici bientôt.';

  @override
  String get homeFriendsReviewsEmpty =>
      'Tes amis n\'ont pas encore publié d\'avis.';

  @override
  String get homeMyTakesEmpty => 'Tu n\'as pas encore partagé de critique.';

  @override
  String get homeUnderConstruction => 'Cette section est en construction.';

  @override
  String get exploreSkipStamp => 'PASSER';

  @override
  String get exploreOpenStamp => 'OUVRIR';

  @override
  String get exploreCaughtUp => 'Vous avez tout vu';

  @override
  String get exploreReviewButton => 'Avis';

  @override
  String get exploreSubtitle =>
      'Découvre des avis, des discussions et des questions sur les films.';

  @override
  String get createSceneMovieHint =>
      'Ta scène apparaît dans la discussion de ce film.';

  @override
  String get createPollQuestionHint => 'Quelle question poses-tu ?';

  @override
  String get exploreFilterAll => 'Tout';

  @override
  String get exploreFilterConversations => 'Discussions';

  @override
  String get exploreFilterPolls => 'Sondages';

  @override
  String get exploreFilterScenes => 'Scènes';

  @override
  String get exploreFilterQuestions => 'Questions';

  @override
  String get exploreFilterReviews => 'Avis';

  @override
  String get exploreSpoilerReveal => 'Touche pour révéler';

  @override
  String get topicTagPoll => 'Sondage';

  @override
  String get topicTagScene => 'Scène';

  @override
  String get topicSpoilerLabel => 'Contient des spoilers';

  @override
  String get pollVoteHint => 'Touche une option pour voter';

  @override
  String get pollChangeVoteHint =>
      'Touche une autre option pour changer ton vote';

  @override
  String pollVoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '1 vote',
    );
    return '$_temp0';
  }

  @override
  String get createTypePollSubtitle =>
      'Laisse les gens voter entre 2 et 4 options.';

  @override
  String get createTypeSceneSubtitle =>
      'Choisis un moment d\'un film et explique pourquoi il marche.';

  @override
  String get createWritePollTitle => 'Écris la question du sondage';

  @override
  String get createPollOptionsTitle => 'Ajoute les options';

  @override
  String get createPollOptionsHint =>
      'Propose 2 à 4 choix. Chacun en choisit un.';

  @override
  String createPollOptionLabel(int number) {
    return 'Option $number';
  }

  @override
  String get createPollAddOption => 'Ajouter une option';

  @override
  String get createPollRemoveOption => 'Supprimer l\'option';

  @override
  String get createSceneTitle => 'Décris la scène';

  @override
  String get createSceneNameLabel => 'Scène';

  @override
  String get createSceneNameHint => 'La salle d\'interrogatoire';

  @override
  String get createSceneTimecodeLabel => 'Repère temporel (facultatif)';

  @override
  String get createSceneTimecodeHint => '1h 12min';

  @override
  String get createSceneExplainLabel => 'Pourquoi ça marche';

  @override
  String get createSceneExplainHint => 'Dis ce qui rend ce moment spécial';

  @override
  String exploreRepliesButton(int count) {
    return 'Voir les $count réponses';
  }

  @override
  String exploreViewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir les $count réponses',
      one: 'Voir la réponse',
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
      other: '$count réponses',
      one: '1 réponse',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoRepliesYet => 'Aucune réponse pour l\'instant';

  @override
  String get exploreBeFirstRespond => 'Sois le premier à répondre';

  @override
  String exploreReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réponses',
      one: '1 réponse',
      zero: 'Réponses',
    );
    return '$_temp0';
  }

  @override
  String get exploreSortTop => 'Les plus populaires';

  @override
  String get exploreSortNewest => 'Les plus récentes';

  @override
  String get exploreWriteReply => 'Écrire une réponse…';

  @override
  String explorePeopleTalking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes en parlent',
      one: '1 personne en parle',
    );
    return '$_temp0';
  }

  @override
  String exploreLastReply(String time) {
    return 'dernière réponse $time';
  }

  @override
  String explorePickedBy(String name) {
    return 'choisi par $name';
  }

  @override
  String get exploreThanksVoting => 'Merci pour ton vote';

  @override
  String get exploreJoinConversation => 'Rejoindre la conversation';

  @override
  String get homeCollectionsResizeLabel => 'Redimensionner les collections';

  @override
  String get homeFeedTitle => 'Avis de tes collections';

  @override
  String get homeFeedEmpty =>
      'Aucun avis sur les films de tes collections pour le moment.';

  @override
  String get homeFeedShowAsRow => 'Afficher en ligne';

  @override
  String get homeFeedShowAsColumn => 'Afficher en colonne';

  @override
  String get homeQuickActionsLabel => 'Actions rapides';

  @override
  String get homeQuickActionSearch => 'Rechercher';

  @override
  String get homeQuickActionAddFilm => 'Ajouter un film';

  @override
  String get homeWatchedTitle => 'Déjà vus';

  @override
  String get homeWatchlistTitle => 'À voir';

  @override
  String get homePopularTitle => 'Populaire chez tes amis';

  @override
  String homeFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count films',
      one: '1 film',
    );
    return '$_temp0';
  }

  @override
  String homeAddTileLabel(String section) {
    return 'Ajouter à $section';
  }

  @override
  String homeFilmTileSemantics(String title, String section) {
    return '$title, $section';
  }

  @override
  String homeRemoveFilm(String title) {
    return 'Retirer $title';
  }

  @override
  String get homeSectionEmptyTitle => 'Rien ici pour l’instant';

  @override
  String get homeSectionEmptyAction => 'Ajouter un film';

  @override
  String get homeSectionErrorTitle => 'Impossible de charger cette liste';

  @override
  String get homeSectionErrorRetry => 'Réessayer';

  @override
  String homeRemovedSnackbar(String title) {
    return '$title retiré';
  }

  @override
  String get homeUndo => 'Annuler';

  @override
  String get homeTop5FullSnackbar =>
      'Ton Top 5 est plein. Retire d’abord un film.';

  @override
  String get homeGenericErrorSnackbar => 'Une erreur est survenue. Réessaie.';

  @override
  String get findTitleTop5 => 'Ajouter au Top 5';

  @override
  String get findTitleWatched => 'Ajouter aux films vus';

  @override
  String get findTitleWatchlist => 'Ajouter à la liste à voir';

  @override
  String get findTitleSearch => 'Trouver un film';

  @override
  String get findBodySearch => 'Tous les films';

  @override
  String get findSearchHint => 'Titre du film…';

  @override
  String get findSearchClear => 'Effacer la recherche';

  @override
  String get findSearchSubmit => 'Rechercher';

  @override
  String get findMinCharsTitle => 'Continue de taper';

  @override
  String get findMinCharsBody =>
      'Tape au moins 2 caractères pour lancer une recherche.';

  @override
  String get findLoadingTitle => 'Recherche de films…';

  @override
  String findEmptyTitle(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get findEmptyTip1 => 'Vérifie l’orthographe ou essaie un autre titre.';

  @override
  String get findEmptyTip2 =>
      'Essaie un mot-clé plus court ou le nom d’un réalisateur.';

  @override
  String get findErrorTitle => 'Recherche impossible pour le moment';

  @override
  String get findErrorRetry => 'Réessayer';

  @override
  String get findOfflineTitle => 'Tu es hors ligne';

  @override
  String get findOfflineBody =>
      'La recherche et l’ajout sont désactivés hors ligne.';

  @override
  String get findNoMoreResults => 'Fin des résultats';

  @override
  String get findLoadMore => 'Charger plus';

  @override
  String get findRecentTitle => 'Recherches récentes';

  @override
  String get findRecentClear => 'Effacer';

  @override
  String get findRecentSwipeDelete => 'Retirer la recherche récente';

  @override
  String get findRecentEmpty => 'Aucune recherche récente pour l’instant.';

  @override
  String get findDirectedBy => 'Réalisé par';

  @override
  String get findGenreChip => 'Genre';

  @override
  String get findAddToTop5 => 'Ajouter au Top 5';

  @override
  String get findAddToWatched => 'Ajouter aux films vus';

  @override
  String get findAddToWatchlist => 'Ajouter à la liste à voir';

  @override
  String findResultSemantics(
      String title, String year, String director, String action) {
    return '$title, $year, réalisé par $director. $action';
  }

  @override
  String findAddedSemantics(String title, String target) {
    return '$title est déjà dans $target';
  }

  @override
  String findResultDetailsAction(String title) {
    return 'Ouvrir les détails de $title';
  }

  @override
  String get findViewDetails => 'Détails';

  @override
  String get findSendToFriend => 'Envoyer à un ami';

  @override
  String findAddedSnackbar(String target) {
    return 'Ajouté à $target';
  }

  @override
  String get findUndo => 'Annuler';

  @override
  String findRemovedSnackbar(String target) {
    return 'Retiré de $target';
  }

  @override
  String get collectionToastRemovedLabel => 'Retiré';

  @override
  String get findMovedToWatched => 'Déplacé dans les films vus';

  @override
  String findReplaceSlotTitle(String current) {
    return 'Remplacer $current ?';
  }

  @override
  String findReplaceSlotBody(String current, String replacement) {
    return 'Cette place est déjà prise par $current. La remplacer par $replacement ?';
  }

  @override
  String get findReplace => 'Remplacer';

  @override
  String get findCancel => 'Annuler';

  @override
  String get findTop5FullTitle => 'Le Top 5 est plein';

  @override
  String get findTop5FullBody =>
      'Retire un film avant d’en ajouter à ton Top 5.';

  @override
  String get findAlreadyWatchedTitle => 'Déjà vu';

  @override
  String get findAlreadyWatchedBody =>
      'Tu ne peux pas ajouter un film déjà vu à ta liste à voir.';

  @override
  String get findAlreadyInListTitle => 'Déjà ajouté';

  @override
  String findAlreadyInListBody(String title, String target) {
    return '$title est déjà dans $target.';
  }

  @override
  String get findGenericErrorTitle => 'Une erreur est survenue';

  @override
  String get findGenericErrorBody => 'Réessaie.';

  @override
  String get findDetailsErrorTitle => 'Impossible de charger le film';

  @override
  String get findDetailsRetry => 'Réessayer';

  @override
  String get findDetailsCast => 'Distribution';

  @override
  String get findDetailsOverview => 'Synopsis';

  @override
  String findDetailsRuntime(int minutes) {
    return '$minutes min';
  }

  @override
  String findDetailsVote(String value) {
    return '$value étoiles';
  }

  @override
  String get findWatchNow => 'Regarder maintenant';

  @override
  String get findAttribution =>
      'Données et affiches des films via TMDB. Disponibilité en streaming via JustWatch.';

  @override
  String get overviewBack => 'Retour';

  @override
  String overviewRating(String value) {
    return '$value / 10';
  }

  @override
  String get overviewNoRating => 'Pas encore de note';

  @override
  String get overviewWhereToWatch => 'Où regarder ?';

  @override
  String get overviewNoStreaming => 'Aucune plateforme de streaming trouvée';

  @override
  String overviewRatingsCount(int count) {
    return 'Notes : $count BFilm';
  }

  @override
  String overviewStarsValue(String value) {
    return '$value sur 5 étoiles';
  }

  @override
  String get overviewTrailer => 'Bande-annonce';

  @override
  String get overviewNoGenres => 'Aucun genre renseigné';

  @override
  String get overviewTabGenres => 'GENRES';

  @override
  String get overviewTabProd => 'PROD';

  @override
  String get overviewActivityTitle => 'Activité de tes amis';

  @override
  String get overviewWantsToWatch => 'Veut voir';

  @override
  String get overviewNoFriendActivity =>
      'Aucune activité de tes amis pour l’instant.';

  @override
  String get overviewShowMore => 'plus';

  @override
  String get overviewShowLess => 'moins';

  @override
  String get overviewReviewsTitle => 'Avis';

  @override
  String get overviewAddReviewHint => 'Ajoute un avis…';

  @override
  String get overviewYourReview => 'Ton avis';

  @override
  String get overviewFriendsReviews => 'Avis de tes amis';

  @override
  String get overviewPopularReviews => 'Avis populaires';

  @override
  String get overviewSeeAll => 'Tout voir';

  @override
  String get reviewTrustedLabel => 'de spectateurs de confiance';

  @override
  String reviewEveryoneTogether(String value) {
    return 'Tout le monde ensemble : $value';
  }

  @override
  String get reviewMostFelt => 'Ressenti le plus :';

  @override
  String get reviewWhatIsTrusted => 'C’est quoi « de confiance » ?';

  @override
  String get reviewTrustedNote =>
      'Les spectateurs gagnent la confiance quand leurs avis sont bien argumentés. Leurs votes comptent un peu plus, pour que le score reste juste et réfléchi.';

  @override
  String get reviewReactionTitle => 'Qu\'as-tu ressenti ?';

  @override
  String get reviewReactionHint => 'Touche celle qui te correspond le mieux.';

  @override
  String get reviewReactionLoved => 'Adoré';

  @override
  String get reviewReactionFeelGood => 'Réconfortant';

  @override
  String get reviewReactionThrilling => 'Palpitant';

  @override
  String get reviewReactionScary => 'Effrayant';

  @override
  String get reviewReactionDisturbing => 'Dérangeant';

  @override
  String get reviewReactionBlewMind => 'Époustouflant';

  @override
  String get reviewReactionMadeCry => 'Touchant';

  @override
  String get reviewReactionMadeLaugh => 'Drôle';

  @override
  String get reviewReactionBored => 'Ennuyeux';

  @override
  String get reviewReactionDisappointed => 'Décevant';

  @override
  String get reviewReactionMadeThink => 'Fait réfléchir';

  @override
  String get reviewReactionMasterpiece => 'Chef-d\'œuvre';

  @override
  String get reviewReactionTapToReact => 'Touche pour réagir';

  @override
  String get reviewReactionChange => 'Modifier';

  @override
  String get reviewReactionPickOne => 'Choisis';

  @override
  String get reviewReactionClose => 'Fermer';

  @override
  String get reviewWhyPrompt =>
      'Tu veux ajouter une ligne sur le pourquoi ? C\'est facultatif.';

  @override
  String get reviewWhyHint => 'Qu\'est-ce qui t\'est resté ?';

  @override
  String get reviewShare => 'Partager';

  @override
  String get reviewNoThanks => 'Non merci';

  @override
  String get reviewSharedThanks => 'Merci d\'avoir partagé ton avis !';

  @override
  String get reviewCountedThanks => 'Merci ! Ta réaction est comptée.';

  @override
  String get reviewReactionFailed =>
      'Impossible d\'enregistrer ta réaction. Réessaie.';

  @override
  String get reviewSummaryFailed => 'Impossible de charger les réactions.';

  @override
  String get reviewDetailTitle => 'Avis';

  @override
  String get reviewTakesTitle => 'Ce que les gens ont dit';

  @override
  String get reviewTakesHint => 'Courts avis d’autres spectateurs.';

  @override
  String get reviewMostHelpful => 'Avis le plus utile';

  @override
  String get sageNavUnread => 'Non lus';

  @override
  String get sageNavCloseMenu => 'Fermer le menu';

  @override
  String get reviewWriterBadge => 'Auteur';

  @override
  String reviewCommentsButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Commentaires $count',
      zero: 'Commentaire',
    );
    return '$_temp0';
  }

  @override
  String get reviewCommentHint => 'Ajoute un commentaire';

  @override
  String get reviewSend => 'Envoyer';

  @override
  String get reviewCommentsFailed => 'Impossible de charger les commentaires.';

  @override
  String get reviewCommentFailed =>
      'Impossible de publier ce commentaire. Réessaie.';

  @override
  String get reviewReply => 'Répondre';

  @override
  String reviewReplyingTo(String name) {
    return 'En réponse à $name';
  }

  @override
  String get reviewCancelReply => 'Annuler la réponse';

  @override
  String reviewShowReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count réponses',
      one: 'Afficher 1 réponse',
    );
    return '$_temp0';
  }

  @override
  String get reviewViewAllReplies => 'Voir toutes les réponses';

  @override
  String get reviewHideReplies => 'Masquer les réponses';

  @override
  String get reviewTimeJustNow => 'À l’instant';

  @override
  String reviewTimeMinutes(int count) {
    return 'il y a $count min';
  }

  @override
  String reviewTimeHours(int count) {
    return 'il y a $count h';
  }

  @override
  String reviewTimeDays(int count) {
    return 'il y a $count j';
  }

  @override
  String get reviewVoteChangedMyMind => 'J’ai changé d’avis';

  @override
  String get reviewVoteWellArgued => 'Bien argumenté';

  @override
  String get reviewVoteDisagreeFair => 'Pas d’accord mais juste';

  @override
  String get reviewVoteFailed =>
      'Impossible de mettre à jour ce vote. Réessaie.';

  @override
  String get reviewTakeFailed => 'Impossible de publier. Réessaie.';

  @override
  String get reviewTakesEmpty => 'Aucun avis pour l’instant.';

  @override
  String get reviewTakesFailed => 'Impossible de charger les avis.';

  @override
  String get reviewRetry => 'Réessayer';

  @override
  String overviewReviewBy(String name, String date) {
    return 'Avis de $name le $date';
  }

  @override
  String get homeOpenProfile => 'Ouvrir le profil';

  @override
  String get profileBack => 'Retour';

  @override
  String get profileSearchTooltip => 'Rechercher';

  @override
  String get profileMoreTooltip => 'Plus d’options';

  @override
  String get profileLogout => 'Se déconnecter';

  @override
  String get profileFollowers => 'Abonnés';

  @override
  String get profileFollowing => 'Abonnements';

  @override
  String get profileBioHint => 'Modifie ta bio…';

  @override
  String get profileChat => 'Discuter';

  @override
  String get profileFollow => 'Suivre';

  @override
  String get profileSend => 'Envoyer';

  @override
  String get profileClaim => 'Réclamer';

  @override
  String get profileStatisticsTitle => 'Statistiques';

  @override
  String get profileStatWatched => 'Vus';

  @override
  String get profileStatWatchlist => 'À voir';

  @override
  String get profileStatReviews => 'Avis';

  @override
  String profileTakesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'avis',
      one: 'avis',
    );
    return '$_temp0';
  }

  @override
  String get profileBlockTitle => 'Tu veux bloquer cet utilisateur ?';

  @override
  String get profileBlockReasonHint => 'Pourquoi ?…';

  @override
  String get profileBlockYes => 'Oui';

  @override
  String get profileBlockNo => 'Non';

  @override
  String get profileErrorTitle => 'Impossible de charger ton profil.';

  @override
  String get profileRetry => 'Réessayer';

  @override
  String get profileLanguageButton => 'Gérer les langues';

  @override
  String get profileLanguageDialogTitle => 'Langue de l’application';

  @override
  String get profileLanguageSystem => 'Langue du système';

  @override
  String get profileThemeButton => 'Apparence';

  @override
  String get profileThemeDialogTitle => 'Apparence';

  @override
  String get profileThemeSystem => 'Comme le système';

  @override
  String get profileThemeLight => 'Clair';

  @override
  String get profileThemeDark => 'Sombre';

  @override
  String onboardingStepCounter(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String get onboardingSkip => 'Passer pour l’instant';

  @override
  String get onboardingSaveFailed =>
      'Impossible d’enregistrer. Vérifie ta connexion et réessaie.';

  @override
  String get onboardingTop5Title => 'Choisis tes 5 films préférés';

  @override
  String get onboardingTop5Body =>
      'Tes films favoris, affichés en premier sur ton profil.';

  @override
  String onboardingTop5Progress(int count) {
    return '$count sur 5 choisis';
  }

  @override
  String get profileNotificationsTooltip => 'Notifications';

  @override
  String get profileEditPhoto => 'Modifier la photo';

  @override
  String get profileEditCover => 'Modifier la couverture';

  @override
  String get profileEditBio => 'Modifier la bio';

  @override
  String get profileEditBioTitle => 'Modifie ta bio';

  @override
  String get profileSave => 'Enregistrer';

  @override
  String get profileCancel => 'Annuler';

  @override
  String get profileSaveFailed => 'Impossible d’enregistrer. Réessaie.';

  @override
  String get profileNoConnections => 'Personne ici pour l’instant.';

  @override
  String get friendAdd => 'Suivre';

  @override
  String get friendCancelRequest => 'Ne plus suivre';

  @override
  String get friendAccept => 'Suivre en retour';

  @override
  String get friendDecline => 'Retirer';

  @override
  String get friendFriends => 'Amis';

  @override
  String get friendRequestSent => 'Demande d’ami envoyée.';

  @override
  String get friendActionFailed => 'Impossible de changer ça. Réessaie.';

  @override
  String get friendRequestGone => 'Cette demande n’est plus disponible.';

  @override
  String get friendAlreadyConnected =>
      'Tu es déjà ami avec cette personne, ou une demande est en attente.';

  @override
  String get searchPeopleTitle => 'Trouver des personnes';

  @override
  String get searchPeopleResults => 'Résultats';

  @override
  String get searchPeopleHint => 'Recherche par nom d’utilisateur';

  @override
  String get searchPeopleMinChars => 'Tape au moins 2 caractères.';

  @override
  String get searchPeopleEmpty => 'Aucun utilisateur trouvé.';

  @override
  String get searchPeopleFailed =>
      'Recherche impossible pour le moment. Réessaie.';

  @override
  String get suggestMovieAction => 'Recommander un film';

  @override
  String get suggestionTitle => 'Recommander un film';

  @override
  String get suggestionSearchHint => 'Rechercher le titre d’un film';

  @override
  String get suggestionSearchMinChars => 'Tape au moins 2 caractères.';

  @override
  String get suggestionSearchEmpty => 'Aucun film trouvé.';

  @override
  String get suggestionSearchFailed =>
      'Recherche impossible pour le moment. Réessaie.';

  @override
  String get suggestionMovieSection => 'Film';

  @override
  String get suggestionPickMovie => 'Choisis un film à recommander.';

  @override
  String get suggestionChangeMovie => 'Changer de film';

  @override
  String get suggestionRecipientsSection => 'Envoyer à';

  @override
  String get suggestionSelectAll => 'Tout sélectionner';

  @override
  String get suggestionNoFriends =>
      'Ajoute d’abord des amis pour leur envoyer des suggestions.';

  @override
  String get suggestionFriendsFailed => 'Impossible de charger tes amis.';

  @override
  String get suggestionCommentHint => 'Ajoute un commentaire (facultatif)';

  @override
  String get suggestionSend => 'Envoyer la recommandation';

  @override
  String get suggestionSent => 'Recommandation envoyée.';

  @override
  String get suggestionFailed =>
      'Impossible d’envoyer la suggestion. Réessaie.';

  @override
  String get suggestionNotFriends =>
      'Tu ne peux suggérer des films qu’à tes amis. Modifie ta sélection et réessaie.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsFailed => 'Impossible de charger les notifications.';

  @override
  String notificationFriendRequest(String name) {
    return '$name te suit';
  }

  @override
  String notificationFriendAccepted(String name) {
    return '$name te suit en retour';
  }

  @override
  String get angelBirdQuestion =>
      'Tu veux rejoindre un débat sur l\'un de tes 5 films préférés ? La communauté BFilm serait ravie d\'entendre ton avis.';

  @override
  String get angelBirdYes => 'Oui, débattons';

  @override
  String get angelBirdNotNow => 'Pas maintenant';

  @override
  String get angelBirdPickFilm => 'Choisis un film à débattre';

  @override
  String get angelBirdEmptyTop5 =>
      'Ton top 5 est vide. Ajoute cinq films pour lancer un débat.';

  @override
  String get angelBirdLoadFailed => 'Impossible de charger ton top 5.';

  @override
  String get angelBirdRetry => 'Réessayer';

  @override
  String get angelBirdReviewQuestion =>
      'Tu veux ouvrir un débat sur cet avis ? Choisis quelqu\'un de la conversation avec qui échanger.';

  @override
  String get angelBirdPickPerson => 'Avec qui veux-tu débattre ?';

  @override
  String get angelBirdNoPeople =>
      'Personne avec qui débattre pour l\'instant. Attends qu\'un commentaire arrive sur cet avis.';

  @override
  String get angelBirdPeopleFailed =>
      'Impossible de charger les personnes de cet avis.';

  @override
  String debateWaitingTitle(String name) {
    return 'En attente de $name';
  }

  @override
  String debateWaitingBody(String name) {
    return 'Ton invitation est envoyée. Le débat commence dès que $name accepte.';
  }

  @override
  String debateDeclined(String name) {
    return '$name ne peut pas débattre pour le moment. Essaie quelqu\'un d\'autre de la conversation.';
  }

  @override
  String get debateInviteFailed =>
      'Impossible d\'envoyer ton invitation. Réessaie.';

  @override
  String get debateLoadFailed =>
      'Impossible de charger les questions. Réessaie.';

  @override
  String get debateSubmitFailed =>
      'Impossible d\'envoyer tes réponses. Réessaie.';

  @override
  String get debateRetry => 'Réessayer';

  @override
  String get debateCancel => 'Annuler';

  @override
  String get debateDone => 'Terminé';

  @override
  String debateVsTitle(String name) {
    return 'Toi contre $name';
  }

  @override
  String debateQuestionCounter(int current, int total) {
    return 'Question $current sur $total';
  }

  @override
  String get debateResultWon => 'Tu as gagné le débat !';

  @override
  String debateResultLost(String name) {
    return '$name remporte cette manche.';
  }

  @override
  String get debateResultTied => 'Égalité.';

  @override
  String debateScoreLine(int mine, String name, int theirs) {
    return 'Toi $mine · $name $theirs';
  }

  @override
  String debateSagePointsWon(int points) {
    return '+$points points BFilm';
  }

  @override
  String debateSagePointsLost(int points, String name) {
    return '$points points BFilm pour $name.';
  }

  @override
  String get authSignIn => 'Se connecter';

  @override
  String get authEmail => 'E-mail';

  @override
  String get authPassword => 'Mot de passe';

  @override
  String get authForgotPassword => 'Mot de passe oublié ?';

  @override
  String get authNoAccountPrompt => 'Tu n\'as pas encore de compte ?';

  @override
  String get authSignUp => 'S\'inscrire';

  @override
  String get authCreateAccount => 'Créer un compte';

  @override
  String get authUsername => 'Nom d\'utilisateur';

  @override
  String get authHaveAccountPrompt => 'Tu as déjà un compte ?';

  @override
  String get authEmailRequired => 'Saisis ton e-mail';

  @override
  String get authEmailInvalid => 'Saisis une adresse e-mail valide';

  @override
  String get authPasswordRequired => 'Saisis ton mot de passe';

  @override
  String get authPasswordTooShort =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get authUsernameRequired => 'Saisis un nom d\'utilisateur';

  @override
  String get authUsernameTooShort =>
      'Le nom d\'utilisateur doit contenir au moins 6 caractères';

  @override
  String get authHidePassword => 'Masquer le mot de passe';

  @override
  String get authShowPassword => 'Afficher le mot de passe';

  @override
  String get authOr => 'ou';

  @override
  String get authContinueWithApple => 'Continuer avec Apple';

  @override
  String get authContinueWithGoogle => 'Continuer avec Google';

  @override
  String get authContinueWithReddit => 'Continuer avec Reddit';

  @override
  String get authWelcomeBack => 'Bon retour';

  @override
  String get authSignInSubtitle =>
      'Connecte-toi pour reprendre là où tu t\'es arrêté.';

  @override
  String get authCreateAccountSubtitle =>
      'Rejoins la communauté et partage tes avis.';

  @override
  String get authMinLengthHint => 'Au moins 6 caractères';

  @override
  String get authErrorInvalidCredentials =>
      'E-mail ou mot de passe incorrect. Réessaie.';

  @override
  String get authErrorRegisterFailed =>
      'Impossible de créer ton compte. Réessaie.';

  @override
  String get authErrorNetwork =>
      'Impossible de joindre le serveur. Vérifie ta connexion et réessaie.';

  @override
  String get authCaptchaPrompt => 'Confirme que tu es humain pour continuer.';

  @override
  String get authErrorCaptcha =>
      'La vérification de sécurité n’a pas fonctionné. Vérifie ta connexion et réessaie.';

  @override
  String get authErrorGoogle => 'Connexion avec Google impossible. Réessaie.';

  @override
  String get authErrorWrongPassword => 'Mot de passe incorrect. Réessaie.';

  @override
  String get authConnectGoogleTitle => 'Associer Google';

  @override
  String get authConnectGoogleBody =>
      'Tu as déjà un compte BFilm avec cet e-mail. Saisis son mot de passe une seule fois pour te connecter ensuite avec Google.';

  @override
  String get authConnectGoogleAction => 'Associer';

  @override
  String get appWindowTitle => 'BFilm';

  @override
  String get navHome => 'Accueil';

  @override
  String get navProfile => 'Profil';

  @override
  String get navChallenges => 'Défis';

  @override
  String youHeroFriendsWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count amis l\'ont vu',
      one: '1 ami l\'a vu',
    );
    return '$_temp0';
  }

  @override
  String get youHeroSeeTakes => 'Voir leurs avis';

  @override
  String get youTabForYou => 'Pour vous';

  @override
  String get youTabTrending => 'Tendances';

  @override
  String exploreOpenProfile(String name) {
    return 'Ouvrir le profil de $name';
  }

  @override
  String get authPromoLabel => 'Ce que vous pouvez faire sur BFilm';

  @override
  String get authPromoPause => 'Mettre l’animation en pause';

  @override
  String get authPromoPlay => 'Lire l’animation';

  @override
  String get authPromoTop5 => 'Composez votre Top 5';

  @override
  String get authPromoTop5Body =>
      'Choisissez vos cinq films préférés. Ils s’affichent en premier sur votre profil.';

  @override
  String get authPromoCollections => 'Chaque film à sa place';

  @override
  String get authPromoCollectionsBody =>
      'Gardez ce que vous voulez voir. Une fois vu, le film passe dans Vus.';

  @override
  String get authPromoChallenge => 'Défiez vos amis';

  @override
  String get authPromoChallengeBody =>
      'Choisissez des films et invitez vos amis, ou ouvrez le défi à tous.';

  @override
  String get authPromoTake => 'Film terminé ? Donnez votre avis';

  @override
  String get authPromoTakeBody =>
      'Dites ce qui vous a marqué et ce que le film vous a fait ressentir.';

  @override
  String get authPromoChat => 'Parlez-en ensemble';

  @override
  String get authPromoChatBody =>
      'Écrivez à vos amis ou à des groupes, et partagez avis et sujets dans le chat.';

  @override
  String get authSlideshowPause => 'Mettre les photos en pause';

  @override
  String get authSlideshowPlay => 'Lire les photos';

  @override
  String get findActionAdd => 'Ajouter';

  @override
  String get findActionAdded => 'Ajouté';

  @override
  String get reviewTranslate => 'Traduire';

  @override
  String get reviewShowOriginal => 'Voir l’original';

  @override
  String get reviewTranslateFailed => 'Impossible de traduire pour le moment.';

  @override
  String reviewQuote(String body) {
    return '« $body »';
  }

  @override
  String get exploreCreateButton => 'Créer';

  @override
  String get topicCreateTitle => 'Créer un sujet';

  @override
  String get createPostTitle => 'Créer une publication';

  @override
  String get createYou => 'Vous';

  @override
  String get createAudience => 'Public · Explorer';

  @override
  String get createPreviewTitle => 'Aperçu';

  @override
  String exploreComposerHint(String name) {
    return 'Un film en tête, $name ?';
  }

  @override
  String get exploreComposerHintGuest => 'Un film en tête ?';

  @override
  String get topicFindMovie => 'Trouver un film';

  @override
  String get topicSearchHint => 'Rechercher un film';

  @override
  String get topicNoResults => 'Aucun film trouvé';

  @override
  String get topicChangeMovie => 'Changer';

  @override
  String get topicTypeLabel => 'Type';

  @override
  String get topicTagReview => 'Avis';

  @override
  String get topicTagQuestion => 'Question';

  @override
  String get topicTagDiscussion => 'Discussion';

  @override
  String get topicReviewHint => 'Les avis nécessitent ta réaction au film.';

  @override
  String get topicBodyHint =>
      'Écris ton avis, ta question ou ton sujet de discussion';

  @override
  String get topicPostButton => 'Publier';

  @override
  String get topicPostFailed => 'Publication impossible. Réessaie.';

  @override
  String get topicSearchFailed => 'La recherche a échoué. Réessaie.';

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
  String get createWriteReviewTitle => 'Write your take';

  @override
  String get createWriteQuestionTitle => 'Write your question';

  @override
  String get createWriteDiscussionTitle => 'Start the discussion';

  @override
  String get createReviewMovieTitle => 'Which movie is it about?';

  @override
  String get createReviewMovieHint =>
      'Your take appears on that movie\'s page.';

  @override
  String get createFeelTitle => 'How did it make you feel?';

  @override
  String get createFeelHint => 'Pick one reaction. It shows with your take.';

  @override
  String get createSubjectTitle => 'What is it about?';

  @override
  String get createSubjectMovie => 'A movie';

  @override
  String get createSubjectPhoto => 'A photo';

  @override
  String get createAddPhoto => 'Choose a photo';

  @override
  String get createChangePhoto => 'Change photo';

  @override
  String get createPhotoFailed =>
      'Could not open your photos. Please try again.';

  @override
  String get createNext => 'Next';

  @override
  String get leaderboardTabLabel => 'Classement';

  @override
  String get leaderboardTitle => 'Meilleurs critiques';

  @override
  String get leaderboardSubtitle => 'Classés par réactions à leurs avis';

  @override
  String get leaderboardHowItWorks => 'Comment ça marche';

  @override
  String get leaderboardPeriodWeek => 'Cette semaine';

  @override
  String get leaderboardPeriodMonth => 'Ce mois-ci';

  @override
  String get leaderboardPeriodAll => 'Depuis toujours';

  @override
  String get leaderboardReactionsLabel => 'réactions';

  @override
  String leaderboardReactionsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'reactions',
      one: 'reaction',
    );
    return '$_temp0';
  }

  @override
  String leaderboardReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardYouSuffix => '(vous)';

  @override
  String get leaderboardEmpty =>
      'Aucune réaction pour l\'instant sur cette période.';

  @override
  String get leaderboardLoadFailed => 'Impossible de charger le classement.';

  @override
  String get leaderboardRetry => 'Réessayer';

  @override
  String get howRankingTitle => 'Comment fonctionne le classement';

  @override
  String get howStep1Title => 'Écrire un avis';

  @override
  String get howStep1Body =>
      'Donne ton avis sur n\'importe quel film. Il apparaît dans Explorer et Amis.';

  @override
  String get howStep2Title => 'Recevez des réactions';

  @override
  String get howStep2Body =>
      'Les lecteurs réagissent à votre avis. Chaque réaction vaut un point.';

  @override
  String get howStep3Title => 'Grimpez au classement';

  @override
  String get howStep3Body =>
      'Les critiques ayant le plus de réactions sur la période montent sur le podium.';

  @override
  String get howNoteReset =>
      'La semaine repart chaque lundi à 00h00. Ce mois-ci et Depuis toujours continuent de compter.';

  @override
  String get howNoteOncePerReview =>
      'Chaque personne ne peut réagir qu\'une fois par avis. Réagir à ton propre avis ne compte pas.';

  @override
  String get howNoteTie =>
      'En cas d\'égalité, le critique qui a atteint le total en premier est mieux classé.';

  @override
  String get badgeWellArguedTitle => 'Bien argumenté';

  @override
  String get badgeChangedMindTitle => 'J\'ai changé d\'avis';

  @override
  String get badgeDisagreeTitle => 'En désaccord mais juste';

  @override
  String get profileStatComments => 'Commentaires';

  @override
  String get profileStatReactions => 'Réactions';

  @override
  String get topicDetailTitle => 'Sujet';

  @override
  String topicCommentsHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commentaires',
      one: '1 commentaire',
      zero: 'Aucun commentaire',
    );
    return '$_temp0';
  }

  @override
  String get topicAboutFilm => 'À propos du film';

  @override
  String get topicBeFirst => 'Sois le premier à répondre.';

  @override
  String get authClose => 'Close';

  @override
  String get authReasonSearch => 'Sign in to search and add films';

  @override
  String get authReasonProfile => 'Sign in to open your profile';

  @override
  String get authReasonChallenges => 'Sign in to join watch challenges';

  @override
  String get authReasonExplore => 'Sign in to explore takes and topics';

  @override
  String get authReasonNotifications => 'Sign in to see your notifications';

  @override
  String get authReasonFilm => 'Sign in to open film details';

  @override
  String get authReasonHome => 'Sign in to see your films, friends and takes';

  @override
  String get authGuestPromptTitle => 'Sign in to see your films and friends';

  @override
  String get authGuestPromptBody =>
      'Upcoming films and news are open to everyone. Sign in to build your lists and join the conversation.';

  @override
  String get browseSectionDiscover => 'Découvrir';

  @override
  String get browseTopTakes => 'Top 100 des critiques';

  @override
  String get browsePopularFilms => 'Films les plus populaires';

  @override
  String get browseByYear => 'Parcourir par année';

  @override
  String get browseByStreaming => 'Parcourir par plateforme de streaming';

  @override
  String get browseSectionTopics => 'Sujets les plus populaires';

  @override
  String get browsePolls => 'Sondages';

  @override
  String get browseConversations => 'Conversations';

  @override
  String get browseScenes => 'Scènes';

  @override
  String get browseQuestions => 'Questions';

  @override
  String get browseSectionFilmSage => 'BFilm';

  @override
  String get browseNewHere => 'Nouveau ici ?';

  @override
  String get browseSocialMedia => 'Réseaux sociaux';

  @override
  String get browseFollowUs => 'Suivez-nous';

  @override
  String get browseGifts => 'Cadeaux';

  @override
  String get browseContact => 'Contact';

  @override
  String get browseTerms =>
      'Conditions d\'utilisation / Règles de la communauté';

  @override
  String get browseYearsTitle => 'Choisissez une année';

  @override
  String browseDecade(String decade) {
    return 'Années $decade';
  }

  @override
  String get browseServicesTitle => 'Choisissez une plateforme';

  @override
  String get browseServicesEmpty => 'Aucune plateforme disponible.';

  @override
  String get browseFilmsEmpty => 'Aucun film ici pour l\'instant.';

  @override
  String get browseTakesEmpty => 'Rien de publié ici pour l\'instant.';

  @override
  String get browseComingSoonTitle => 'Bientôt disponible';

  @override
  String get browseComingSoonBody =>
      'Nous travaillons encore sur cette page. Revenez bientôt.';

  @override
  String get browseByGenre => 'Parcourir par genre';

  @override
  String get browseByCountry => 'Parcourir par pays';

  @override
  String get browseByLanguage => 'Parcourir par langue';

  @override
  String get browseGenresTitle => 'Choisissez un genre';

  @override
  String get browseCountriesTitle => 'Choisissez un pays';

  @override
  String get browseCountriesHint =>
      'Les films populaires en streaming dans chaque pays.';

  @override
  String browseStreamingIn(String country) {
    return 'En streaming : $country';
  }

  @override
  String get browseLanguagesTitle => 'Choisissez une langue';

  @override
  String get browsePickEmpty => 'Rien à choisir pour l\'instant.';

  @override
  String get browseLanguageEn => 'Anglais';

  @override
  String get browseLanguageFr => 'Français';

  @override
  String get browseLanguageEs => 'Espagnol';

  @override
  String get browseLanguageIt => 'Italien';

  @override
  String get browseLanguageDe => 'Allemand';

  @override
  String get browseLanguagePt => 'Portugais';

  @override
  String get browseLanguageRu => 'Russe';

  @override
  String get browseLanguageAr => 'Arabe';

  @override
  String get browseLanguageTr => 'Turc';

  @override
  String get browseLanguageHi => 'Hindi';

  @override
  String get browseLanguageKo => 'Coréen';

  @override
  String get browseLanguageJa => 'Japonais';

  @override
  String get browseLanguageZh => 'Chinois';

  @override
  String get browseLanguageSv => 'Suédois';

  @override
  String get overviewPlayTrailer => 'Bande-annonce';

  @override
  String get overviewTrailerUnavailable =>
      'Impossible d\'ouvrir la bande-annonce.';

  @override
  String get overviewLoading => 'Chargement…';

  @override
  String get overviewNoCastCrew =>
      'Pas encore d\'informations sur la distribution et l\'équipe.';

  @override
  String get overviewOfferStream => 'Streaming';

  @override
  String get overviewOfferFree => 'Gratuit';

  @override
  String get overviewOfferTvProvider => 'Avec un fournisseur TV';

  @override
  String get overviewOfferRent => 'Location';

  @override
  String get overviewOfferBuy => 'Achat';

  @override
  String get overviewCloseTrailer => 'Fermer la bande-annonce';

  @override
  String get filmToWatch => 'À voir';

  @override
  String get filmSimilar => 'Films similaires';

  @override
  String get filmRelated => 'Films liés';

  @override
  String get filmSuggest => 'Recommander';

  @override
  String get filmListFailed =>
      'Impossible de mettre à jour ta liste. Réessaie.';

  @override
  String get filmExperience => 'Ton expérience';

  @override
  String get filmFeelingsHint => 'Choisis jusqu’à 3';

  @override
  String filmFeelingsCount(String count) {
    return '$count sur 3 choisies';
  }

  @override
  String get filmFeelingsSave => 'Enregistrer';

  @override
  String get filmFeelingsClear => 'Effacer';

  @override
  String feelingOthers(String feeling, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres personnes aussi',
      one: '1 autre personne aussi',
      zero: 'personne d’autre pour l’instant',
    );
    return '$feeling : $_temp0';
  }

  @override
  String get feelingNoRoom =>
      'Trois au maximum. Touche l’un des tiens pour l’enlever.';

  @override
  String get feelingSayWhy => 'Dis pourquoi';

  @override
  String get filmAudiencePositive => 'ont aimé';

  @override
  String get filmYourTakeTitle => 'Ton avis';

  @override
  String filmTakeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
    );
    return '$_temp0';
  }

  @override
  String get filmTopTake => 'Avis brûlant';

  @override
  String filmShowMoreTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir $count avis de plus',
      one: 'Voir 1 avis de plus',
    );
    return '$_temp0';
  }

  @override
  String get filmShowLessTakes => 'Voir moins';

  @override
  String get filmShareYourTake => 'Partage ton avis';

  @override
  String get filmAddTake => 'Ajouter un avis';

  @override
  String overviewFriendStoryNew(String name, String feeling) {
    return '$name, nouveau : $feeling';
  }

  @override
  String overviewFriendStorySeen(String name, String feeling) {
    return '$name : $feeling';
  }

  @override
  String filmPersonFeelings(String feelings) {
    return 'Ressenti : $feelings';
  }

  @override
  String filmTakeComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commentaires',
      one: '1 commentaire',
      zero: 'Aucun commentaire',
    );
    return '$_temp0';
  }

  @override
  String get personBiography => 'Biographie';

  @override
  String get personFilmography => 'Films';

  @override
  String get personHeight => 'Taille';

  @override
  String get personBorn => 'Né(e) le';

  @override
  String get personDied => 'Décès';

  @override
  String get personNoFilms => 'Aucun film trouvé pour cette personne.';

  @override
  String get personLoadFailed =>
      'Impossible de charger la page de cette personne.';

  @override
  String personAsCharacter(String character) {
    return 'dans le rôle de $character';
  }

  @override
  String get createScrollDown => 'Faire défiler vers le bas';

  @override
  String get reviewAlreadyShared => 'Tu as déjà partagé cet avis.';

  @override
  String get reviewNeedsFeeling =>
      'Choisis d’abord ce que le film t’a fait ressentir, puis partage ton avis.';

  @override
  String get reviewYourTake => 'Ton avis — les autres y réagissent';

  @override
  String get reviewBeFirstComment => 'Sois le premier à commenter cet avis.';

  @override
  String get takeMenuTooltip => 'Plus d’options';

  @override
  String get takeActionShare => 'Envoyer à des amis';

  @override
  String get takeActionEdit => 'Modifier';

  @override
  String get takeActionDelete => 'Supprimer';

  @override
  String get takeActionReport => 'Signaler';

  @override
  String get takeEdited => 'modifié';

  @override
  String get takeCancel => 'Annuler';

  @override
  String get takeEditTitle => 'Modifier ton avis';

  @override
  String get takeEditSave => 'Enregistrer';

  @override
  String get takeEditSaved => 'Ton avis a été mis à jour.';

  @override
  String get takeEditFailed => 'Impossible d’enregistrer. Réessaie.';

  @override
  String get takeDeleteTitle => 'Supprimer cet avis ?';

  @override
  String get takeDeleteBody =>
      'Il sera supprimé pour tout le monde, avec ses commentaires.';

  @override
  String get takeDeleted => 'Avis supprimé.';

  @override
  String get takeDeleteFailed => 'Impossible de supprimer. Réessaie.';

  @override
  String get takeReportTitle => 'Signaler cet avis';

  @override
  String get takeReportHint =>
      'Pourquoi le signales-tu ? Seuls les modérateurs voient les signalements.';

  @override
  String get takeReportSpam => 'Spam';

  @override
  String get takeReportHarassment => 'Harcèlement ou intimidation';

  @override
  String get takeReportHate => 'Discours haineux';

  @override
  String get takeReportSpoiler => 'Spoiler non signalé';

  @override
  String get takeReportOther => 'Autre chose';

  @override
  String get takeReportDetailsHint => 'Ajoute des détails (facultatif)';

  @override
  String get takeReportSend => 'Envoyer le signalement';

  @override
  String get takeReportThanks => 'Merci. Notre équipe va l’examiner.';

  @override
  String get takeReportFailed =>
      'Impossible d’envoyer le signalement. Réessaie.';

  @override
  String get takeShareTitle => 'Envoyer à des amis';

  @override
  String get takeShareMessageHint => 'Ajoute un message (facultatif)';

  @override
  String get takeShareNoFriends =>
      'Ajoute des amis pour leur envoyer des avis.';

  @override
  String get takeShareFriendsFailed => 'Impossible de charger tes amis.';

  @override
  String get takeShareFailed => 'Impossible d’envoyer. Réessaie.';

  @override
  String get notificationTakeGone => 'Cet avis n’est plus disponible.';

  @override
  String get mentionSuggestionsLabel => 'Mentionner un ami';

  @override
  String takeShareSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoyer à $count amis',
      one: 'Envoyer à 1 ami',
      zero: 'Envoyer',
    );
    return '$_temp0';
  }

  @override
  String takeShareSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoyé à $count amis',
      one: 'Envoyé à 1 ami',
    );
    return '$_temp0';
  }

  @override
  String notificationTakeShared(String name) {
    return '$name t’a envoyé un avis';
  }

  @override
  String get reviewVoteUp => 'Pour';

  @override
  String get reviewVoteDraw => 'Égalité';

  @override
  String get reviewVoteDown => 'Contre';

  @override
  String storyTake(String film) {
    return 'A partagé un avis sur $film';
  }

  @override
  String storyQuestion(String film) {
    return 'A posé une question sur $film';
  }

  @override
  String storyDiscussion(String film) {
    return 'A lancé une discussion sur $film';
  }

  @override
  String storyPoll(String film) {
    return 'A créé un sondage sur $film';
  }

  @override
  String storyScene(String film) {
    return 'A partagé une scène de $film';
  }

  @override
  String storyComment(String film) {
    return 'A commenté un post sur $film';
  }

  @override
  String get storyUnknownFilm => 'un film';

  @override
  String get storyOpen => 'Ouvrir';

  @override
  String get storyClose => 'Fermer';

  @override
  String storyRingLabel(String name) {
    return 'Story de $name';
  }

  @override
  String get storiesTitle => 'Stories de tes amis';

  @override
  String get inboxUnreadFilter => 'Non lus';

  @override
  String get chatDraft => 'Brouillon';

  @override
  String get chatNewMessages => 'Nouveaux messages';

  @override
  String get chatSearchHere => 'Chercher dans cette discussion';

  @override
  String get chatSearchPrevious => 'Résultat précédent';

  @override
  String get chatSearchNext => 'Résultat suivant';

  @override
  String get chatToNewest => 'Aller au dernier message';

  @override
  String get inboxSearch => 'Rechercher';

  @override
  String get inboxSearchHint => 'Rechercher une conversation';

  @override
  String get inboxCloseSearch => 'Fermer la recherche';

  @override
  String get inboxUnreadOnly => 'Non lus seulement';

  @override
  String get inboxAddFriend => 'Ajouter un ami';

  @override
  String get inboxCreate => 'Nouveau chat';

  @override
  String get inboxNewMessage => 'Nouveau message';

  @override
  String get inboxCreateGroup => 'Créer un groupe';

  @override
  String get inboxAllChats => 'Tous les chats';

  @override
  String get inboxAllFilter => 'Tout';

  @override
  String get inboxGroupsFilter => 'Groupes';

  @override
  String get inboxEmptyTitle => 'Aucune conversation';

  @override
  String get inboxEmptyBody => 'Écris à un ami pour commencer.';

  @override
  String get inboxNoResults => 'Aucune conversation trouvée';

  @override
  String get inboxLoadFailed => 'Impossible de charger tes messages.';

  @override
  String inboxYouSaid(String text) {
    return 'Toi : $text';
  }

  @override
  String get inboxNoMessagesYet => 'Pas encore de messages';

  @override
  String get inboxGroupName => 'Nom du groupe';

  @override
  String get inboxPickFriends => 'Choisis des amis';

  @override
  String get inboxPickFriend => 'Écrire à un ami';

  @override
  String get inboxNoFriends => 'Ajoute d\'abord des amis pour discuter.';

  @override
  String get inboxCreateAction => 'Créer';

  @override
  String get inboxCancel => 'Annuler';

  @override
  String get inboxCreateFailed => 'Impossible de le créer. Réessaie.';

  @override
  String inboxMembers(int count) {
    return '$count membres';
  }

  @override
  String get inboxGroupPhoto => 'Ajouter une photo de groupe';

  @override
  String get inboxGroupDescription => 'Description (facultative)';

  @override
  String get inboxPhotoFailed => 'Créé, mais la photo n\'a pas été envoyée.';

  @override
  String get chatOpenInfo => 'Infos du groupe';

  @override
  String get groupInfoTitle => 'Infos du groupe';

  @override
  String get groupInfoDescription => 'Description';

  @override
  String get groupInfoNoDescription => 'Pas encore de description.';

  @override
  String groupInfoMembers(int count) {
    return 'Membres · $count';
  }

  @override
  String get groupInfoYou => 'Vous';

  @override
  String get groupInfoCreator => 'Créateur';

  @override
  String inboxUnreadLabel(int count) {
    return '$count non lus';
  }

  @override
  String get chatHint => 'Écrire un message';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatStart => 'Commence la conversation';

  @override
  String get chatSendFailed => 'Message non envoyé. Réessaie.';

  @override
  String get inboxSelectChat => 'Choisis une conversation pour discuter';

  @override
  String get chatMenu => 'Menu du groupe';

  @override
  String get chatReport => 'Signaler';

  @override
  String get chatLeaveGroup => 'Quitter le groupe';

  @override
  String get chatShareBody => 'Envoyez le groupe dans une conversation.';

  @override
  String get chatReportTitle => 'Signaler ce groupe';

  @override
  String get chatReportBody =>
      'Dites-nous ce qui ne va pas. Les membres ne sont pas prévenus.';

  @override
  String get chatReportSpam => 'Spam ou arnaque';

  @override
  String get chatReportHarassment => 'Harcèlement';

  @override
  String get chatReportOther => 'Autre chose';

  @override
  String get chatReportSent => 'Signalement envoyé';

  @override
  String get chatCancel => 'Annuler';

  @override
  String get chatClose => 'Fermer';

  @override
  String get chatBack => 'Retour';

  @override
  String get chatActionFailed => 'Ça n\'a pas marché. Réessayez.';

  @override
  String get chatPinned => 'Épinglé';

  @override
  String chatPinnedCount(int count) {
    return 'Épinglés ($count)';
  }

  @override
  String get chatReply => 'Répondre';

  @override
  String chatReplyingTo(String name) {
    return 'Réponse à $name';
  }

  @override
  String get chatCancelReply => 'Annuler la réponse';

  @override
  String get chatPin => 'Épingler le message';

  @override
  String get chatUnpin => 'Désépingler le message';

  @override
  String get chatMessagePinned => 'Message épinglé';

  @override
  String get chatMessageUnpinned => 'Message désépinglé';

  @override
  String chatMention(String name) {
    return 'Mentionner $name';
  }

  @override
  String get chatViewProfile => 'Voir le profil';

  @override
  String get chatMoreReactions => 'Plus de réactions';

  @override
  String chatNotified(String names) {
    return '$names prévenu(s)';
  }

  @override
  String get chatNoMatch => 'Personne ne correspond';

  @override
  String get chatAdd => 'Ajouter une photo, une vidéo, un film ou un sondage';

  @override
  String get chatEmojiButton => 'Emoji, GIF et stickers';

  @override
  String get chatAddTitle => 'Ajouter au chat';

  @override
  String get chatPhoto => 'Photo';

  @override
  String get chatPhotoBody => 'Choisissez une photo sur votre appareil.';

  @override
  String get chatVideo => 'Vidéo';

  @override
  String get chatVideoBody => 'Choisissez une vidéo sur votre appareil.';

  @override
  String get chatMovie => 'Film';

  @override
  String get chatMovieBody => 'Cherchez un film et partagez-le en carte.';

  @override
  String get chatPoll => 'Sondage';

  @override
  String get chatPollBody => 'Posez une question au groupe.';

  @override
  String get chatSendPhoto => 'Envoyer la photo';

  @override
  String get chatSendVideo => 'Envoyer la vidéo';

  @override
  String get chatShareMovie => 'Partager le film';

  @override
  String get chatNewPoll => 'Nouveau sondage';

  @override
  String get chatCaption => 'Ajouter une légende';

  @override
  String get chatPollQuestion => 'Posez une question';

  @override
  String chatPollOption(int number) {
    return 'Option $number';
  }

  @override
  String get chatAddOption => 'Ajouter une option';

  @override
  String get chatAllowedReactions => 'Réactions autorisées sur ce post';

  @override
  String get chatAllowedReactionsBody =>
      'Les membres peuvent réagir avec les emoji choisis. Ils maintiennent un message pour les voir.';

  @override
  String get chatPollInvalid => 'Ajoutez une question et au moins deux options';

  @override
  String get chatFileTooBig => 'Ce fichier est trop lourd (12 Mo max)';

  @override
  String get chatSearchMovie => 'Chercher un film';

  @override
  String get chatSearchMovieHint => 'Titre du film';

  @override
  String get chatNoMovie => 'Aucun film trouvé.';

  @override
  String chatVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '1 vote',
    );
    return '$_temp0';
  }

  @override
  String get chatPlayVideo => 'Lire la vidéo';

  @override
  String get chatGif => 'GIF';

  @override
  String get chatSticker => 'Sticker';

  @override
  String get chatTabEmoji => 'Emoji';

  @override
  String get chatTabGif => 'GIF';

  @override
  String get chatTabStickers => 'Stickers';

  @override
  String get chatSearchEmoji => 'Trouvez l\'emoji parfait';

  @override
  String get chatSearchGif => 'Chercher des GIF';

  @override
  String get chatSearchStickers => 'Chercher des stickers';

  @override
  String chatNothingFound(String query) {
    return 'Rien trouvé pour « $query ».';
  }

  @override
  String get chatCatFrequent => 'Utilisés souvent';

  @override
  String get chatCatFaces => 'Visages';

  @override
  String get chatCatHands => 'Mains';

  @override
  String get chatCatObjects => 'Objets';

  @override
  String get chatCatSymbols => 'Symboles';

  @override
  String get chatClosePicker => 'Fermer le panneau';

  @override
  String sysPinned(String name) {
    return '$name a épinglé un message';
  }

  @override
  String sysRemoved(String name, String target) {
    return '$name a retiré $target du groupe';
  }

  @override
  String sysLeft(String name) {
    return '$name a quitté le groupe';
  }

  @override
  String sysHeritage(String name, String target) {
    return '$name a fait de $target le créateur héritier';
  }

  @override
  String sysPassed(String name, String target) {
    return '$name a passé le rôle de créateur à $target et est parti';
  }

  @override
  String sysVoteStarted(String name) {
    return '$name a lancé un vote pour garder ce groupe';
  }

  @override
  String sysVoteCancelled(String name) {
    return '$name a annulé le vote';
  }

  @override
  String get sysVoteKeep =>
      'La majorité veut garder le groupe. Choisissez maintenant un nouveau propriétaire.';

  @override
  String sysVoteOwnerWon(String target) {
    return '$target a gagné le vote et devient créateur héritier';
  }

  @override
  String get voteKeepTitle => 'Garder ce groupe ?';

  @override
  String voteKeepBody(String name, String time) {
    return '$name veut partir. Il reste $time pour voter. La majorité décide ; en cas d\'égalité, le groupe reste.';
  }

  @override
  String get voteStay => 'Garder';

  @override
  String get voteDelete => 'Supprimer';

  @override
  String voteKeepTally(int stay, int delete) {
    return 'Garder $stay · Supprimer $delete';
  }

  @override
  String get voteOwnPoll => 'Vous ne pouvez pas voter à votre propre sondage.';

  @override
  String get voteCancel => 'Annuler le vote et rester créateur';

  @override
  String get voteOwnerTitle => 'Qui doit gérer ce groupe ?';

  @override
  String voteOwnerBody(String time) {
    return 'Le groupe reste. Choisissez un autre membre que vous. Il reste $time.';
  }

  @override
  String get voteOwnerHint => 'Touchez un membre pour voter.';

  @override
  String get voteOwnerChange =>
      'Vous pouvez changer votre vote jusqu\'à la fin.';

  @override
  String voteTimeLeft(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get voteRunning => 'Un vote est déjà en cours';

  @override
  String get leaveCreatorTitle => 'Vous avez créé ce groupe';

  @override
  String get leaveCreatorBody =>
      'Avant de partir, choisissez ce que devient le groupe.';

  @override
  String get leavePass => 'Passer le rôle de créateur';

  @override
  String get leavePassBody =>
      'Choisissez un membre. Il prend la main tout de suite.';

  @override
  String get leaveVote => 'Laisser le groupe décider';

  @override
  String get leaveVoteBody =>
      'Les membres votent pour garder ou supprimer le groupe, puis pour son propriétaire. Chaque vote dure 24 heures.';

  @override
  String get leavePickTitle => 'Qui prend la relève ?';

  @override
  String get leavePickBody =>
      'Il obtient le rôle de créateur héritier et garde signaler, partager et booster.';

  @override
  String get leaveContinue => 'Continuer';

  @override
  String leavePassConfirmTitle(String name) {
    return 'Passer le rôle à $name et partir ?';
  }

  @override
  String leavePassConfirmBody(String name) {
    return '$name devient créateur héritier tout de suite. Vous quitterez le groupe.';
  }

  @override
  String get leavePassConfirm => 'Passer le rôle et partir';

  @override
  String get leaveVoteConfirmTitle => 'Lancer le vote du groupe ?';

  @override
  String get leaveVoteConfirmBody =>
      'Étape 1 : les membres votent 24 heures pour garder ou supprimer le groupe. Si la majorité garde, l\'étape 2 leur fait choisir le nouveau propriétaire pendant 24 heures. Vous restez créateur jusqu\'à la fin.';

  @override
  String get leaveVoteConfirm => 'Lancer le vote';

  @override
  String leaveSimpleTitle(String group) {
    return 'Quitter $group ?';
  }

  @override
  String get leaveSimpleBody =>
      'Vous ne verrez plus les messages de ce groupe.';

  @override
  String confirmType(String name) {
    return 'Pour confirmer, tapez $name';
  }

  @override
  String get groupInfoSearch => 'Chercher des membres';

  @override
  String groupInfoNoMatch(String query) {
    return 'Aucun membre ne correspond à « $query ».';
  }

  @override
  String get groupInfoHeritage => 'Créateur héritier';

  @override
  String memberViewProfileBody(String name) {
    return 'Voir les films et collections de $name.';
  }

  @override
  String get memberMakeHeritage => 'Nommer créateur héritier';

  @override
  String memberMakeHeritageBody(String name) {
    return '$name prend la main sur le groupe. Vous devenez un membre normal.';
  }

  @override
  String get memberRemove => 'Retirer du groupe';

  @override
  String memberRemoveBody(String name) {
    return '$name perd l\'accès au groupe et à ses messages.';
  }

  @override
  String memberMakeHeritageTitle(String name) {
    return 'Nommer $name créateur héritier ?';
  }

  @override
  String memberMakeHeritageConfirmBody(String name) {
    return '$name obtient le rôle de créateur héritier et peut signaler, partager et booster le groupe. Vous restez dans le groupe comme membre normal.';
  }

  @override
  String memberRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String memberRemoveConfirmBody(String name, String group) {
    return '$name perdra l\'accès à $group et ne verra plus les nouveaux messages.';
  }

  @override
  String memberRemoveConfirm(String name) {
    return 'Retirer $name';
  }

  @override
  String get chatVideoFailed => 'Impossible de lire cette vidéo.';

  @override
  String get chatPauseVideo => 'Mettre en pause';

  @override
  String get chatFullScreen => 'Plein écran';

  @override
  String get chatMute => 'Mettre en sourdine';

  @override
  String get chatUnmute => 'Réactiver le son';

  @override
  String get chatMutedToast => 'Discussion en sourdine';

  @override
  String get chatUnmutedToast => 'Son réactivé';

  @override
  String get chatPinChat => 'Épingler en haut';

  @override
  String get chatUnpinChat => 'Désépingler';

  @override
  String get chatMarkUnread => 'Marquer comme non lu';

  @override
  String get chatMarkRead => 'Marquer comme lu';

  @override
  String get chatClearHistory => 'Effacer l\'historique';

  @override
  String get chatClearTitle => 'Effacer l\'historique ?';

  @override
  String get chatClearBody =>
      'Tous les messages jusqu\'ici disparaissent pour vous. Les autres les voient toujours.';

  @override
  String get chatCleared => 'Historique effacé';

  @override
  String get chatDeleteChat => 'Supprimer la discussion';

  @override
  String get chatDeleteChatTitle => 'Supprimer cette discussion ?';

  @override
  String chatDeleteChatBody(String name) {
    return 'Elle quitte votre boîte et son historique est effacé pour vous. Elle revient si $name écrit à nouveau.';
  }

  @override
  String get chatChatDeleted => 'Discussion supprimée';

  @override
  String chatBlock(String name) {
    return 'Bloquer $name';
  }

  @override
  String chatUnblock(String name) {
    return 'Débloquer $name';
  }

  @override
  String chatBlockTitle(String name) {
    return 'Bloquer $name ?';
  }

  @override
  String get chatBlockBody =>
      'Aucun de vous ne pourra écrire à l\'autre tant que vous ne le débloquez pas. Il ne sera pas prévenu.';

  @override
  String chatBlockedToast(String name) {
    return '$name est bloqué';
  }

  @override
  String chatUnblockedToast(String name) {
    return '$name est débloqué';
  }

  @override
  String chatYouBlocked(String name) {
    return 'Vous avez bloqué $name.';
  }

  @override
  String get chatBlockedYou =>
      'Vous ne pouvez pas répondre à cette discussion.';

  @override
  String get chatBlockedPeople => 'Personnes bloquées';

  @override
  String get chatNoBlocked => 'Vous n\'avez bloqué personne.';

  @override
  String get chatUnblockShort => 'Débloquer';

  @override
  String get chatCopy => 'Copier le texte';

  @override
  String get chatCopied => 'Copié';

  @override
  String get chatEdit => 'Modifier';

  @override
  String get chatEditing => 'Modification du message';

  @override
  String get chatCancelEdit => 'Annuler la modification';

  @override
  String get chatDeleteMessage => 'Supprimer';

  @override
  String get chatDeleteMessageTitle => 'Supprimer ce message ?';

  @override
  String get chatDeleteMessageBody =>
      'Il est supprimé pour tout le monde dans la discussion.';

  @override
  String get chatMessageDeleted => 'Ce message a été supprimé';

  @override
  String get chatEdited => 'modifié';

  @override
  String get chatReportMessage => 'Signaler le message';

  @override
  String get chatReportHate => 'Discours haineux';

  @override
  String get chatReportNsfw => 'Contenu sexuel';

  @override
  String get chatSeen => 'Vu';

  @override
  String get chatAddMembers => 'Ajouter des membres';

  @override
  String chatAddMembersTitle(String name) {
    return 'Ajouter à $name';
  }

  @override
  String get chatAddMembersNone => 'Tous vos amis sont déjà là.';

  @override
  String get chatAddSelected => 'Ajouter';

  @override
  String get chatMembersAdded => 'Membres ajoutés';

  @override
  String get chatConfirm => 'Confirmer';

  @override
  String get chatViewProfileMenu => 'Voir le profil';

  @override
  String inboxChatOptions(String name) {
    return 'Options pour $name';
  }

  @override
  String get inboxPinnedLabel => 'Épinglée';

  @override
  String get inboxMutedLabel => 'En sourdine';

  @override
  String sysAdded(String name, String target) {
    return '$name a ajouté $target';
  }

  @override
  String get homeTopicFirstReply => 'Soyez le premier à répondre';

  @override
  String get homeFriendsActivityTitle => 'Activité des amis';

  @override
  String get homeFriendsActivityResize => 'Redimensionner l\'activité des amis';

  @override
  String get topicTitleHint => 'Titre (facultatif)';

  @override
  String get topicSeeMore => 'Voir plus';

  @override
  String get topicCommentsExpand => 'Agrandir les commentaires';

  @override
  String get topicCommentsShrink => 'Réduire les commentaires';

  @override
  String get chatTakeShared => 'A partagé un avis';

  @override
  String get chatTopicShared => 'A partagé un sujet';

  @override
  String get chatTaggedYou => 'Vous a identifié dans un commentaire';

  @override
  String get chatYouTagged => 'Vous l’avez identifié dans un commentaire';

  @override
  String get chatTaggedThem => 'L’a identifié dans un commentaire';

  @override
  String get chatYouSharedTopic => 'Vous avez partagé un sujet';

  @override
  String get chatYouSharedTake => 'Vous avez partagé un avis';

  @override
  String get commentAddPhoto => 'Ajouter une photo';

  @override
  String get commentRemovePhoto => 'Retirer la photo';

  @override
  String get takeFeltLabel => 'Ressenti';

  @override
  String homeEditList(String list) {
    return 'Modifier $list';
  }

  @override
  String get homeEditListAdd => 'Ajouter un film';

  @override
  String homeEditListRemove(String title) {
    return 'Retirer $title';
  }

  @override
  String get homeEditListEmpty => 'Aucun film pour l\'instant.';

  @override
  String get homeEditListFull =>
      'Votre Top 5 est complet. Retirez un film pour en ajouter un autre.';

  @override
  String get homeLensHint => 'Fais glisser ton doigt sur les affiches';

  @override
  String homeLensOpen(String title) {
    return 'Ouvrir $title';
  }

  @override
  String get homeListMore => 'Plus d\'options';

  @override
  String get homeListShare => 'Partager ta liste';

  @override
  String get homeListRandom => 'Choisir au hasard';

  @override
  String get homeListShuffle => 'Choisir un autre';

  @override
  String homeListShareText(String list) {
    return 'Ma liste $list sur BFilm :';
  }

  @override
  String get takeHeartLike => 'J\'aime';

  @override
  String takeHeartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count j\'aime',
      one: '1 j\'aime',
      zero: 'Aucun j\'aime',
    );
    return '$_temp0';
  }

  @override
  String get myListsTitle => 'Mes listes';

  @override
  String get myListsHint => 'Les listes que tu as créées et publiées';

  @override
  String get friendsListsTitle => 'Listes de tes amis';

  @override
  String get friendsListsHint => 'Ce que tes amis ont rassemblé';

  @override
  String get listNew => 'Créer une liste';

  @override
  String get listsEmptyMine =>
      'Tes goûts, ta liste. Donne-lui un nom et ajoute des films.';

  @override
  String get listCreateTitle => 'Créer une liste';

  @override
  String get listNameLabel => 'Nom de la liste';

  @override
  String get listNameHint => 'Meilleurs films de casse';

  @override
  String get listSearchHint => 'Cherche des films à ajouter';

  @override
  String listAddFilm(String title) {
    return 'Ajouter $title';
  }

  @override
  String listRemoveFilm(String title) {
    return 'Retirer $title';
  }

  @override
  String get listPost => 'Publier la liste';

  @override
  String listFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count films',
      one: '1 film',
    );
    return '$_temp0';
  }

  @override
  String listBy(String name) {
    return 'Par $name';
  }

  @override
  String get exploreCollectionTag => 'Liste';

  @override
  String get exploreCollectionOpen => 'Ouvrir la liste';

  @override
  String get listCommentsTitle => 'Commentaires';

  @override
  String get listCommentHint => 'Ajouter un commentaire';

  @override
  String get listCommentsEmpty =>
      'Pas encore de commentaires. Dis ce que tu penses de cette liste.';

  @override
  String listCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commentaires',
      one: '1 commentaire',
      zero: 'Aucun commentaire',
    );
    return '$_temp0';
  }

  @override
  String get listFollowAction => 'Suivre';

  @override
  String get listFollowStatusFailed => 'Impossible de charger l’état du suivi.';

  @override
  String get listDelete => 'Supprimer la liste';

  @override
  String get listDeleteConfirm => 'Supprimer cette liste ? C\'est définitif.';

  @override
  String get listCancel => 'Annuler';

  @override
  String get listPostFailed => 'Impossible de publier la liste. Réessaie.';

  @override
  String get listLoadFailed => 'Impossible de charger les listes.';

  @override
  String listPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count films choisis',
      one: '1 film choisi',
      zero: 'Aucun film pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get listSearchEmpty => 'Aucun film trouvé.';

  @override
  String get listSendFailed => 'Envoi impossible. Réessaie.';

  @override
  String get takeActionSave => 'Enregistrer';

  @override
  String get takeActionUnsave => 'Retirer des enregistrés';

  @override
  String get takeSavedToast => 'Enregistré sur ton profil';

  @override
  String get takeUnsavedToast => 'Retiré de tes sujets enregistrés';

  @override
  String get takeSaveFailed => 'Impossible d\'enregistrer. Réessaie.';

  @override
  String get profileSavedTitle => 'Enregistrés';

  @override
  String get profileSavedEmpty =>
      'Les sujets que tu enregistres apparaissent ici.';

  @override
  String get listShare => 'Partager';

  @override
  String listFilmSeeAllTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir les $count avis',
      one: 'Voir l’avis',
    );
    return '$_temp0';
  }

  @override
  String get listFilmFirstTake =>
      'Aucun avis pour l’instant. Sois le premier à donner le tien.';

  @override
  String get listFilmWriteTake => 'Donner mon avis';

  @override
  String listShareText(String name, String owner) {
    return '$name — une liste de $owner sur Film Wise';
  }

  @override
  String get listSave => 'Enregistrer';

  @override
  String get listSavedNow => 'Enregistrée';

  @override
  String get listUnsave => 'Retirer des enregistrées';

  @override
  String listSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistrée par $count personnes',
      one: 'Enregistrée par 1 personne',
      zero: 'Pas encore enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get listSavedToast => 'Liste enregistrée sur ton profil';

  @override
  String get listUnsavedToast => 'Liste retirée de tes listes enregistrées';

  @override
  String get listSaveFailed => 'Impossible d\'enregistrer la liste. Réessaie.';

  @override
  String get listEdit => 'Modifier la liste';

  @override
  String get listEditTitle => 'Modifier la liste';

  @override
  String get listSaveChanges => 'Enregistrer les modifications';

  @override
  String get savedListsTitle => 'Listes enregistrées';

  @override
  String get savedListsHint => 'Les listes des autres que tu as gardées';

  @override
  String get listMenuTooltip => 'Plus';

  @override
  String get listShareNoFriends =>
      'Ajoute des amis pour leur envoyer des listes.';

  @override
  String get chatListShared => 'A partagé une liste';

  @override
  String get chatYouSharedList => 'Tu as partagé une liste';

  @override
  String get notificationsMarkAllRead => 'Tout marquer comme lu';

  @override
  String get notificationsTabAll => 'Tout';

  @override
  String get notificationsTabTakes => 'Avis';

  @override
  String get notificationsGroupNew => 'Nouveau';

  @override
  String get notificationsGroupEarlier => 'Plus tôt';

  @override
  String get notificationsNowFriends => 'Vous êtes maintenant amis';

  @override
  String notificationsRequestDeclined(String name) {
    return 'Demande de $name refusée';
  }

  @override
  String get notificationsUndo => 'Annuler';

  @override
  String get notificationsTimeNow => 'à l\'instant';

  @override
  String notificationsTimeMinutes(int count) {
    return '$count min';
  }

  @override
  String notificationsTimeHours(int count) {
    return '$count h';
  }

  @override
  String get notificationsTimeYesterday => 'Hier';

  @override
  String notificationsTimeDays(int count) {
    return '$count j';
  }

  @override
  String notificationsUnreadCount(int count) {
    return '$count non lus';
  }

  @override
  String get profileFilterAll => 'Tout';

  @override
  String get profileFilterTakes => 'Avis';

  @override
  String get profileFilterLists => 'Listes';

  @override
  String get profileAddBio => 'Ajouter une bio';

  @override
  String get profileSettingsTooltip => 'Réglages';

  @override
  String get profileFollowersLower => 'abonnés';

  @override
  String get profileFollowingLower => 'abonnements';

  @override
  String get challengesTitle => 'Défis de visionnage';

  @override
  String get challengesSearchHint => 'Rechercher un défi ou un film';

  @override
  String get challengesClearSearch => 'Effacer la recherche';

  @override
  String get challengesLoadFailed => 'Impossible de charger les défis.';

  @override
  String get challengesEmpty => 'Aucun défi ne correspond.';

  @override
  String get challengesFilterAll => 'Tous';

  @override
  String get challengesFilterInProgress => 'En cours';

  @override
  String get challengesFilterCompleted => 'Terminés';

  @override
  String get challengesFilterNotStarted => 'Pas commencés';

  @override
  String get challengesFilterTrending => 'Tendances';

  @override
  String challengesJoinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes inscrites',
      one: '1 personne inscrite',
    );
    return '$_temp0';
  }

  @override
  String challengesJoinedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inscriptions cette semaine',
      one: '1 inscription cette semaine',
    );
    return '$_temp0';
  }

  @override
  String get challengeBatmanTitle => 'La saga Batman';

  @override
  String get challengeBatmanBlurb => 'Regardez tous les films Batman.';

  @override
  String challengeProgress(int watched, int total) {
    return '$watched sur $total vus';
  }

  @override
  String get challengeStart => 'Commencer le défi';

  @override
  String challengeJoined(int count) {
    return '$count films ajoutés à votre liste';
  }

  @override
  String get challengeKeepGoing => 'Continuer';

  @override
  String get challengeCompleted => 'Défi terminé !';

  @override
  String get challengeWatched => 'Vu';

  @override
  String get challengeQueued => 'Dans « À voir »';

  @override
  String get challengeTodo => 'Pas encore vu';

  @override
  String get challengeLoadFailed => 'Impossible de charger le défi.';

  @override
  String get challengeJoinFailed =>
      'Impossible de commencer le défi. Réessayez.';

  @override
  String get challengeWizardingTitle => 'Le monde des sorciers';

  @override
  String get challengeWizardingBlurb => 'Regardez les 8 films Harry Potter.';

  @override
  String get challengeHungerGamesTitle => 'Hunger Games';

  @override
  String get challengeHungerGamesBlurb => 'Survivez aux 5 films Hunger Games.';

  @override
  String get profileConnectionsSearch => 'Rechercher un nom d’utilisateur';

  @override
  String get profileConnectionsNoMatch => 'Aucun nom ne correspond.';

  @override
  String get takeActionCopyLink => 'Copier le lien';

  @override
  String get takeLinkCopied => 'Lien copié';

  @override
  String get profileEditAction => 'Modifier le profil';

  @override
  String get profileJoined => 'Inscrit en';

  @override
  String get profileTopThree => 'Top 3';

  @override
  String get profileNothingSaved => 'Rien de sauvegardé';

  @override
  String get profileSavedHint =>
      'Les avis, sujets et listes sauvegardés apparaissent ici.';

  @override
  String get profileTopFive => 'Films préférés';

  @override
  String get challengesGroupContinue => 'Continuer';

  @override
  String get challengesGroupNew => 'Commencer autre chose';

  @override
  String challengesContinueWith(String title) {
    return 'Continuer avec $title';
  }

  @override
  String challengesToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'encore $count',
      one: 'encore 1',
    );
    return '$_temp0';
  }

  @override
  String challengesMarkedWatched(String title) {
    return '$title marqué comme vu';
  }

  @override
  String challengesUnmarkedWatched(String title) {
    return '$title retiré des films vus';
  }

  @override
  String get challengesMarkFailed =>
      'Impossible de mettre à jour tes films vus. Réessaie.';

  @override
  String get challengesUndo => 'Annuler';

  @override
  String challengesPosterLabel(String title, String status) {
    return '$title, $status';
  }

  @override
  String get challengesNoMatchHint =>
      'Aucun défi ne correspond. Efface la recherche ou choisis un autre filtre.';

  @override
  String get proLabel => 'BFilm Pro';

  @override
  String get proBadge => 'PRO';

  @override
  String get proTitle => 'Passe à BFilm Pro.';

  @override
  String get proBody => 'BFilm sans publicité.';

  @override
  String get proPerkNoAds => 'Jamais de pub';

  @override
  String get proUpgrade => 'Passer à Pro';

  @override
  String get proComingSoon => 'BFilm Pro arrive bientôt.';

  @override
  String get pricingTagPro => 'Pour regarder sans publicité';

  @override
  String get pricingLeadPro =>
      'Tout ce qu’offre la formule gratuite, sans publicité.';

  @override
  String get proOwned => 'Vous avez BFilm Pro';

  @override
  String get proSignInReason => 'Connectez-vous pour obtenir BFilm Pro';

  @override
  String get proPaymentPending => 'Paiement reçu. Activation de Pro…';

  @override
  String get proWelcome => 'Bienvenue dans BFilm Pro.';

  @override
  String get proCheckoutFailed => 'Impossible d’ouvrir le paiement. Réessayez.';

  @override
  String get pricingTitleLead => 'Arrêtez de noter.';

  @override
  String get pricingTitleAccent => 'Commencez à parler.';

  @override
  String get pricingSubtitle =>
      'Ni étoiles ni notes sur dix, en gratuit comme en Pro.';

  @override
  String get pricingYearlySaves => 'À l’année : 30 % d’économie';

  @override
  String get pricingBillingLabel => 'Période de facturation';

  @override
  String get pricingMonthly => 'Mensuel';

  @override
  String get pricingYearly => 'Annuel';

  @override
  String get pricingPlanLabel => 'Formule';

  @override
  String get pricingPlanFree => 'Gratuit';

  @override
  String get pricingTagFree => 'Pour trouver votre voix';

  @override
  String get pricingLeadFree =>
      'Tout ce qu\'il faut pour commencer à parler de cinéma.';

  @override
  String get pricingPerMonth => '/mois';

  @override
  String get pricingPerYear => '/an';

  @override
  String get pricingBilledMonthly => 'facturé chaque mois';

  @override
  String get pricingBilledYearly => 'facturé chaque année';

  @override
  String get pricingNoPayment => 'aucun paiement';

  @override
  String get pricingPanelFreeTitle => 'BFilm Gratuit';

  @override
  String get pricingFeatNoStars => 'Pas d\'étoiles. Vous parlez.';

  @override
  String get pricingFeatTaggedAds => 'Des publicités, chacune marquée « Pub »';

  @override
  String get pricingFeatJoinChallenges => 'Participez à tous les défis';

  @override
  String get pricingCtaFree => 'Rester en Gratuit';

  @override
  String get pricingFinePrint =>
      'Prix en dollars américains, hors taxes. Les formules se renouvellent au prix affiché. Résiliez à tout moment avant la prochaine facturation.';

  @override
  String get profileTabStats => 'Stats';

  @override
  String profileStatsWeekTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez publié $count avis cette semaine.',
      one: 'Vous avez publié 1 avis cette semaine.',
      zero: 'Aucun avis cette semaine.',
    );
    return '$_temp0';
  }

  @override
  String profileStatsWeekReactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réactions pour l\'instant.',
      one: '1 réaction pour l\'instant.',
      zero: 'Pas encore de réaction.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsWeekEmpty =>
      'Publiez un avis et voyez comment les gens réagissent.';

  @override
  String profileStatsLastWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count la semaine d\'avant.',
      one: '1 la semaine d\'avant.',
      zero: 'Aucun la semaine d\'avant.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsTakesTitle => 'Vos avis';

  @override
  String get profileStatsReactions => 'Réactions';

  @override
  String get profileStatsComments => 'Commentaires';

  @override
  String get profileStatsMostReacted => 'Votre avis le plus commenté';

  @override
  String profileStatsReactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réactions',
      one: '1 réaction',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsNoTakes =>
      'Vos avis et les réactions qu\'ils suscitent apparaîtront ici.';

  @override
  String get profileStatsCollectionsTitle => 'Vos collections';

  @override
  String get profileStatsCollections => 'Collections';

  @override
  String get profileStatsFilms => 'Films';

  @override
  String get profileStatsLikesAndSaves => 'J\'aime et enregistrements';

  @override
  String get profileStatsTrendingTop =>
      'Le plus populaire en ce moment dans vos collections';

  @override
  String profileStatsAddsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouté $count fois cette semaine',
      one: 'Ajouté une fois cette semaine',
    );
    return '$_temp0';
  }

  @override
  String profileStatsInCollection(String name) {
    return 'Dans $name';
  }

  @override
  String get profileStatsTrendingMore => 'Aussi tendance dans vos collections';

  @override
  String get profileStatsTrendingNone =>
      'Aucun film de vos collections n\'est populaire cette semaine.';

  @override
  String get profileStatsMostCollected => 'Dans le plus de vos collections';

  @override
  String profileStatsInCollections(int count) {
    return 'Dans $count de vos collections';
  }

  @override
  String get profileStatsTopCollection => 'Votre collection la plus aimée';

  @override
  String profileStatsLikesSaves(int likes, int saves) {
    return '$likes j\'aime, $saves enregistrements';
  }

  @override
  String get profileStatsNoCollections =>
      'Créez une collection pour voir lesquels de ses films sont tendance.';

  @override
  String get profileStatsInboxTitle => 'Messagerie';

  @override
  String get profileStatsInboxBody =>
      'Avec qui vous parlez le plus, à quelle vitesse vous répondez et quelles suggestions ont plu.';

  @override
  String get profileStatsInboxSoon => 'Pas encore disponible.';

  @override
  String get profileStatsInboxRequest => 'Demander un accès anticipé';

  @override
  String get profileStatsInboxRequested =>
      'Vous êtes sur la liste. Nous vous préviendrons à l\'ouverture.';

  @override
  String get profileStatsLoadFailed =>
      'Impossible de charger vos statistiques.';

  @override
  String get profileStatsWatchingTitle => 'Visionnage';

  @override
  String get profileStatsWatched => 'Vus';

  @override
  String get profileStatsThisWeek => 'Cette semaine';

  @override
  String get profileStatsLast30Days => '30 derniers jours';

  @override
  String profileStatsWatchlistBalance(int watched, int waiting) {
    return '$watched vus, $waiting en attente dans votre liste';
  }

  @override
  String profileStatsWatchlistAddedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count films ajoutés à votre liste cette semaine.',
      one: '1 film ajouté à votre liste cette semaine.',
      zero: 'Rien ajouté à votre liste cette semaine.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsLastWatched => 'Dernier film vu';

  @override
  String profileStatsWatchedOn(String date) {
    return 'Vu le $date';
  }

  @override
  String get profileStatsWaitingLongest =>
      'En attente depuis le plus longtemps';

  @override
  String profileStatsAddedOn(String date) {
    return 'Ajouté le $date';
  }

  @override
  String get profileStatsNoWatching =>
      'Marquez des films comme vus ou ajoutez-les à votre liste pour voir ceci.';

  @override
  String get profileStatsBiggestCollection => 'Votre plus grande collection';

  @override
  String profileStatsFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count films',
      one: '1 film',
    );
    return '$_temp0';
  }

  @override
  String get homeWhatsNew => 'Quel film as-tu en tête ?';

  @override
  String get challengeFriend => 'Défie ton ami';

  @override
  String get challengeRemindNote =>
      'Ton ami reçoit un rappel tous les quelques jours, jusqu’à ce qu’il finisse ou refuse.';

  @override
  String challengeFrom(String name) {
    return '$name te défie de regarder ça.';
  }

  @override
  String get challengeNoReminders => 'Non merci';

  @override
  String get viewAsList => 'Afficher en liste';

  @override
  String get viewAsCalendar => 'Afficher en calendrier';

  @override
  String get calendarNothing => 'Rien ce jour-là.';

  @override
  String ageRatingNote(String code) {
    return 'Classé $code aux États-Unis';
  }

  @override
  String get composerHelp => 'C’est quoi ?';

  @override
  String get composerHelpDiscussion =>
      'Lance une discussion sur un film ou une personne.';

  @override
  String get composerHelpQuestion =>
      'Pose une question et attends des réponses.';

  @override
  String get composerHelpPoll =>
      'Propose 2 à 4 choix et laisse les gens voter.';

  @override
  String get composerHelpScene => 'Parle d’une scène précise, avec son nom.';

  @override
  String get sagaGroupHeroes => 'Super-héros';

  @override
  String get sagaGroupScifi => 'Science-fiction et fantasy';

  @override
  String get sagaGroupAction => 'Action et aventure';

  @override
  String get sagaGroupDrama => 'Policier et drame';

  @override
  String get challengeNoFriends => 'Aucun de tes amis ne participe encore.';

  @override
  String get challengeFriends => 'Amis';

  @override
  String get composerThink => 'Qu’en as-tu pensé ?';

  @override
  String get composerSpoilers => 'Spoilers';

  @override
  String get listNewTitle => 'Nouvelle liste';

  @override
  String listStepOf(int step, int count) {
    return '$step sur $count';
  }

  @override
  String get listAdd => 'Ajouter';

  @override
  String get listAdded => 'Ajouté';

  @override
  String get listStart => 'Ajoute au moins un film. Essaie « Batman ».';

  @override
  String get listYourName => 'Nomme ta liste';

  @override
  String get listDescription => 'Description (facultatif)';

  @override
  String get listCreateNow => 'Créer';

  @override
  String unfollowConfirm(String name) {
    return 'Ne plus suivre $name ? Vous ne serez plus amis.';
  }

  @override
  String get settingsAccount => 'Compte';

  @override
  String get settingsPhoto => 'Photo';

  @override
  String get settingsName => 'Nom';

  @override
  String get settingsCurrentPassword => 'Mot de passe actuel';

  @override
  String get settingsNewPassword => 'Nouveau mot de passe';

  @override
  String get settingsSetPassword => 'Non défini';

  @override
  String get settingsWrongPassword => 'Ce n’est pas ton mot de passe actuel.';

  @override
  String get settingsNameTaken => 'Ce nom est déjà pris.';

  @override
  String get settingsNameRules => 'Lettres, chiffres et . _ - sans espaces.';

  @override
  String get settingsEmailTaken => 'Un autre compte utilise cet e-mail.';

  @override
  String get settingsPasswordFirst =>
      'Définis d’abord un mot de passe. Tu pourras ensuite changer d’e-mail.';

  @override
  String get settingsPasswordNote => 'Tes autres appareils seront déconnectés.';

  @override
  String get settingsTooMany => 'Trop d’essais. Attends une heure.';

  @override
  String get settingsSaved => 'Enregistré';

  @override
  String get randomOpen => 'Voir le film';

  @override
  String statsSeen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez vu $count films.',
      one: 'Vous avez vu 1 film.',
    );
    return '$_temp0';
  }

  @override
  String statsHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cela fait $count heures de cinéma.',
      one: 'Cela fait 1 heure de cinéma.',
    );
    return '$_temp0';
  }

  @override
  String statsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres attendent dans À voir.',
      one: '1 autre attend dans À voir.',
    );
    return '$_temp0';
  }

  @override
  String statsKnown(int known, int total) {
    return 'Calculé sur $known de vos $total films. Les autres comptent dès que vous ouvrez leur page.';
  }

  @override
  String get statsGenres => 'Genres';

  @override
  String get statsDirectors => 'Réalisateurs';

  @override
  String get statsDecades => 'Décennies';

  @override
  String statsDecade(int decade) {
    return '$decade';
  }

  @override
  String get statsRecords => 'Records';

  @override
  String get statsLongest => 'Le plus long';

  @override
  String get statsShortest => 'Le plus court';

  @override
  String get statsOldest => 'Le plus ancien';

  @override
  String get statsNewest => 'Le plus récent';

  @override
  String get statsPosts => 'Avis et listes';

  @override
  String get listReportTitle => 'Signaler cette liste';

  @override
  String get whoToFollow => 'À suivre';

  @override
  String get followOn => 'Suivi';

  @override
  String get navLightMode => 'Mode clair';

  @override
  String get navDarkMode => 'Mode sombre';

  @override
  String get collectionsActors => 'Acteurs';

  @override
  String get collectionsStudios => 'Studios';

  @override
  String suggestionTitleFor(String title) {
    return 'Recommander $title';
  }

  @override
  String get suggestionChange => 'Changer';

  @override
  String get suggestionFindFriend => 'Chercher un ami';

  @override
  String get suggestionNoFriendFound => 'Aucun ami à ce nom.';

  @override
  String filmTakeInvite(String title) {
    return 'Qu’as-tu pensé de $title ?';
  }

  @override
  String get filmYourTake => 'Ton avis';

  @override
  String get takeEditedMark => 'Modifié';

  @override
  String get takeHistory => 'Historique des modifications';

  @override
  String get takeHistoryNow => 'Maintenant';

  @override
  String get takeHistoryNone =>
      'Les anciennes versions de cet avis n’ont pas été gardées.';

  @override
  String get takeHistoryFailed =>
      'Impossible de charger l’historique. Réessaie.';

  @override
  String get gamesSoon => 'Les jeux arrivent ici';

  @override
  String get gamesSoonBody =>
      'Des jeux de cinéma à jouer entre amis. Rien à jouer pour l’instant.';

  @override
  String get statsCountries => 'Pays';

  @override
  String get statsMostDirectors => 'Cinéastes les plus vus';

  @override
  String get statsActors => 'Acteurs les plus vus';

  @override
  String get statsSubgenres => 'Sous-genres';

  @override
  String get statsFeelings => 'Ton expérience moyenne';

  @override
  String get statsHabits => 'Habitudes';

  @override
  String get statsHabitsNote =>
      'Un film compte le jour où tu le marques comme vu.';

  @override
  String get statsMonths => 'Mois';

  @override
  String get statsYears => 'Années';

  @override
  String get statsStreak => 'Plus longue série';

  @override
  String get statsRewatch => 'Films revus';

  @override
  String get statsFavourite => 'Le plus revu';

  @override
  String get statsReading =>
      'Lecture des détails de tes films en cours. Reviens dans une minute.';

  @override
  String statsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String statsStreakNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours en ce moment',
      one: '1 jour en ce moment',
    );
    return '$_temp0';
  }

  @override
  String statsFelt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'D’après $count films notés',
      one: 'D’après 1 film noté',
    );
    return '$_temp0';
  }

  @override
  String statsRewatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count films revus',
      one: '1 film revu',
      zero: 'Aucun film revu pour l’instant',
    );
    return '$_temp0';
  }

  @override
  String get homePost => 'Publier';

  @override
  String get homeSearchHint => 'Rechercher des films';

  @override
  String get homeThemeSwitch => 'Basculer entre clair et sombre';

  @override
  String homeReadReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lire les $count réponses',
      one: 'Lire la réponse',
    );
    return '$_temp0';
  }

  @override
  String homeReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réponses',
      one: '1 réponse',
      zero: 'Répondre',
    );
    return '$_temp0';
  }

  @override
  String get homeAddWatchlist => 'Ajouter à « À voir »';

  @override
  String get homeOnWatchlist => 'Dans « À voir »';

  @override
  String get homePeopleTalking => 'On en parle';

  @override
  String get homeSpoilerShow => 'Afficher';

  @override
  String homeKindOnFilm(String kind, String film) {
    return '$kind sur $film';
  }

  @override
  String homeFilmFeeling(String film, String feeling) {
    return '$film : $feeling';
  }

  @override
  String homeListDetails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Liste de $count films',
      one: 'Liste de 1 film',
    );
    return '$_temp0';
  }

  @override
  String get homeEmptySeePopular => 'Voir de quoi on parle';

  @override
  String get homeFeedQuiet => 'Aucune publication. Écrivez la première.';

  @override
  String get homeComposerPollHint => 'Posez une question';

  @override
  String homeComposerChoice(int number) {
    return 'Choix $number';
  }

  @override
  String get homeComposerAddChoice => 'Ajouter un choix';

  @override
  String get homeComposerSpoilers => 'Contient des spoilers';

  @override
  String get homeComposerNewList => 'Créer une liste';

  @override
  String get homeComposerCancel => 'Annuler';

  @override
  String get homeComposerPosting => 'Publication en cours';

  @override
  String get linkGone => 'Cette page n’existe plus, ou le lien est incorrect.';

  @override
  String get discussionWrite => 'Répondre';

  @override
  String get discussionKeys =>
      'Touches : J et K passent d’une réponse à l’autre, R répond, Échap quitte le champ de réponse.';

  @override
  String get discussionLike => 'J’aime';

  @override
  String get discussionDislike => 'Je n’aime pas';

  @override
  String get discussionPhoto => 'Ouvrir la photo';

  @override
  String get exploreFilterLists => 'Listes';

  @override
  String get exploreFilterEmpty => 'Rien ici pour le moment.';

  @override
  String get exploreMoreFailed =>
      'Impossible de charger les publications plus anciennes.';

  @override
  String get searchAllHint =>
      'Rechercher films, acteurs, équipes et cinéphiles';

  @override
  String get searchTabFilms => 'Films';

  @override
  String get searchTabPeople => 'Personnes';

  @override
  String get searchSeeAllPeople => 'Voir toutes les personnes';

  @override
  String searchNoFilms(String query) {
    return 'Aucun film trouvé pour « $query »';
  }

  @override
  String get authReasonReact => 'Connectez-vous pour aimer et voter';

  @override
  String get authReasonReply => 'Connectez-vous pour répondre';

  @override
  String get authReasonSave => 'Connectez-vous pour enregistrer ceci';

  @override
  String get authReasonShare => 'Connectez-vous pour envoyer ceci à un ami';

  @override
  String get authReasonReport => 'Connectez-vous pour signaler ceci';

  @override
  String get authReasonPost => 'Connectez-vous pour partager votre avis';

  @override
  String get authReasonPeople => 'Connectez-vous pour voir les profils';

  @override
  String get authProfilesTitle => 'Les profils sont réservés aux membres';

  @override
  String get authProfilesBody =>
      'Connectez-vous pour voir ce que les gens regardent, leurs listes et leurs avis.';

  @override
  String get authUsernameNotEmail =>
      'Tout le monde voit votre nom d\'utilisateur : n\'utilisez pas votre adresse e-mail';

  @override
  String get guestIntroTitle => 'Lisez ce que les gens disent des films';

  @override
  String get guestIntroBody =>
      'La lecture est libre et ouverte. Inscrivez-vous pour répondre, tenir une liste de films à voir et partager vos avis.';

  @override
  String get homeSeeDiscussions => 'Voir les discussions';

  @override
  String get notificationsEmptyHint =>
      'Rien pour le moment. Les réponses, les mentions et les films qu\'on vous envoie apparaîtront ici.';

  @override
  String get profileFindFilm => 'Trouver un film dont parler';

  @override
  String get challengesShowAll => 'Voir tous les défis';

  @override
  String get exploreFilterTopics => 'Sujets';

  @override
  String get exploreFilterDiscussions => 'Discussions';

  @override
  String get exploreTopicsAll => 'Tous les sujets';

  @override
  String get postKindTopic => 'Sujet';

  @override
  String get composerTitle => 'Titre';

  @override
  String get composerSubject => 'Cherche un film ou un membre de l’équipe';

  @override
  String get composerSubjectOptional => 'Film ou personne (facultatif)';

  @override
  String get composerSceneFilm => 'De quel film vient la scène ?';

  @override
  String get composerSceneName => 'Nom de la scène';

  @override
  String composerNothingFound(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get composerMissingTitle => 'Ajoutez un titre';

  @override
  String get composerRemoveSubject => 'Choisir autre chose';

  @override
  String get composerRemovePhoto => 'Retirer la photo';

  @override
  String get createSubjectPhotoShort => 'Photo';

  @override
  String get jobDirector => 'Réalisation';

  @override
  String get jobActor => 'Interprétation';

  @override
  String get jobWriter => 'Scénario';

  @override
  String get jobProducer => 'Production';

  @override
  String get jobCrew => 'Équipe du film';

  @override
  String get topicAboutPerson => 'À propos de cette personne';

  @override
  String get composerDetails => 'Détails';

  @override
  String get composerMissingDetails => 'Ajoutez des détails';

  @override
  String get composerMissingSubject =>
      'Choisissez un film ou une personne, ou ajoutez une vidéo';

  @override
  String get composerVideoChecking => 'Vérification de la vidéo';

  @override
  String get composerVideoKind => 'Utilisez une vidéo MP4, MOV ou WebM.';

  @override
  String get composerVideoTooLarge =>
      'Les vidéos peuvent faire jusqu\'à 50 Mo.';

  @override
  String get composerVideoOpenFailed =>
      'Impossible d\'ouvrir vos vidéos. Réessayez.';

  @override
  String get composerVideoUnplayable =>
      'Cette vidéo ne peut pas être lue ici, d\'autres risquent de ne pas la voir. Essayez un MP4.';

  @override
  String get composerRemoveVideo => 'Retirer la vidéo';

  @override
  String get composerVideoUploading =>
      'Envoi de votre vidéo. Gardez cette page ouverte.';

  @override
  String get topicVideoFailed => 'Impossible de charger cette vidéo.';

  @override
  String get topicVideoMute => 'Couper le son';

  @override
  String get topicVideoUnmute => 'Activer le son';

  @override
  String get topicVideoExitFull => 'Quitter le plein écran';

  @override
  String get searchTabCrew => 'Acteurs et équipe';

  @override
  String get searchTabMembers => 'Membres';

  @override
  String get searchRecent => 'Récent';

  @override
  String get searchClearRecent => 'Effacer';

  @override
  String get searchBrowseFilms => 'Parcourir les films';

  @override
  String get searchPopular => 'Les plus populaires';

  @override
  String get searchByYear => 'Par année';

  @override
  String get searchByGenre => 'Par genre';

  @override
  String get searchByStreaming => 'Par plateforme';

  @override
  String get searchByCountry => 'Par pays';

  @override
  String get searchByLanguage => 'Par langue';

  @override
  String searchSeeAll(String query) {
    return 'Voir tous les résultats pour « $query »';
  }

  @override
  String get authYourAccount => 'Votre compte';

  @override
  String get authChooseUsername => 'Choisissez votre pseudo';

  @override
  String get authChooseUsernameBody => 'Ce nom apparaît à côté de vos avis.';

  @override
  String get authEmailHint => 'Entrez votre adresse e-mail';

  @override
  String get authPasswordHint => 'Entrez votre mot de passe';

  @override
  String get authNewPasswordHint => 'Choisissez un mot de passe';

  @override
  String get authUsernameHint => 'Par exemple noir_fan';

  @override
  String get authEmailTaken =>
      'Cet e-mail a déjà un compte. Connectez-vous ou utilisez un autre e-mail.';

  @override
  String get authUsernameTaken =>
      'Ce pseudo est déjà pris. Essayez-en un autre.';

  @override
  String get authNext => 'Suivant';

  @override
  String get onboardingFaceTitle => 'Donnez un visage à votre profil';

  @override
  String get onboardingFaceBody =>
      'Habillez votre abeille ou importez une photo.';

  @override
  String get onboardingUploadPhoto => 'Importer une photo';

  @override
  String get onboardingUseBee => 'Créer une abeille à la place';

  @override
  String get onboardingBeeMood => 'Expression';

  @override
  String get onboardingBeeSkin => 'Abeille';

  @override
  String get onboardingBeeSurprise => 'Au hasard';

  @override
  String beeMoodName(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'open': 'Calme',
        'happy': 'Joyeuse',
        'wink': 'Clin d’œil',
        'sleepy': 'Endormie',
        'wide': 'Surprise',
        'love': 'Amoureuse',
        'starry': 'Émerveillée',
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
        'ivory': 'Ivoire',
        'honey': 'Miel',
        'rose': 'Rose',
        'coral': 'Corail',
        'mint': 'Menthe',
        'sky': 'Bleu',
        'lilac': 'Lilas',
        'gold': 'Or',
        'other': '$skin',
      },
    );
    return '$_temp0';
  }

  @override
  String get onboardingBeeColor => 'Fond';

  @override
  String get onboardingBeeProp => 'Tenue';

  @override
  String get onboardingGenresTitle => 'Qu’aimez-vous regarder ?';

  @override
  String get onboardingGenresBody =>
      'Choisissez-en au moins un. Nous vous montrerons des films pour votre top 5.';

  @override
  String get onboardingFindFilm => 'Rechercher un film';

  @override
  String get onboardingNoFilms => 'Aucun film trouvé. Vérifiez l’orthographe.';

  @override
  String get onboardingPeopleTitle => 'Trouvez des gens à suivre';

  @override
  String get onboardingPeopleBody =>
      'Leurs avis reçoivent le plus de cœurs. Tu suivras les personnes choisies.';

  @override
  String get onboardingRequested => 'Demande envoyée';

  @override
  String get onboardingPeopleEmpty =>
      'Vous êtes parmi les premiers ici. Ajoutez des gens plus tard depuis leur profil.';

  @override
  String get onboardingLoadFailed =>
      'Chargement impossible. Vérifiez votre connexion.';

  @override
  String get onboardingDoneTitle => 'Bienvenue';

  @override
  String get onboardingDoneBody =>
      'Ici, il y a deux façons de parler de films.';

  @override
  String get onboardingTakeName => 'Avis';

  @override
  String get onboardingTakeBody => 'Ce qu’un film vous a fait ressentir.';

  @override
  String get onboardingTakeSample => 'Je pense encore à ce dernier plan.';

  @override
  String get onboardingTopicName => 'Sujet';

  @override
  String get onboardingTopicBody =>
      'Une question ou un débat auquel les autres répondent.';

  @override
  String get onboardingTopicSample =>
      'Quel film aimeriez-vous revoir pour la première fois ?';

  @override
  String get onboardingStart => 'Commencer à explorer';

  @override
  String onboardingTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
    );
    return '$_temp0';
  }

  @override
  String beePropName(String prop) {
    String _temp0 = intl.Intl.selectLogic(
      prop,
      {
        'none': 'Rien',
        'glasses3d': 'Lunettes 3D',
        'shades': 'Lunettes de soleil',
        'heartGlasses': 'Lunettes cœur',
        'patch': 'Cache-œil',
        'beret': 'Béret',
        'crown': 'Couronne',
        'wizardHat': 'Chapeau de sorcier',
        'cowboyHat': 'Chapeau de cow-boy',
        'topHat': 'Haut-de-forme',
        'partyHat': 'Chapeau de fête',
        'headphones': 'Casque audio',
        'bowTie': 'Nœud papillon',
        'scarf': 'Écharpe',
        'popcorn': 'Pop-corn',
        'clapper': 'Clap',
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
        'sunset': 'Coucher de soleil',
        'aurora': 'Aurore boréale',
        'ocean': 'Océan',
        'candy': 'Bonbon',
        'neon': 'Néon',
        'lagoon': 'Lagon',
        'sage': 'Sauge',
        'night': 'Bleu nuit',
        'velvet': 'Rouge velours',
        'amber': 'Ambre',
        'plum': 'Prune',
        'ink': 'Noir',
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
        'g2': 'Aventure',
        'g3': 'Animation',
        'g33': 'Anime',
        'g31': 'Biographie',
        'g4': 'Comédie',
        'g5': 'Policier',
        'g6': 'Documentaire',
        'g7': 'Drame',
        'g8': 'Famille',
        'g9': 'Fantastique',
        'g10': 'Histoire',
        'g11': 'Horreur',
        'g12': 'Musique',
        'g32': 'Comédie musicale',
        'g13': 'Mystère',
        'g14': 'Romance',
        'g15': 'Science-fiction',
        'g29': 'Sport',
        'g17': 'Thriller',
        'g18': 'Guerre',
        'g19': 'Western',
        'other': '$fallback',
      },
    );
    return '$_temp0';
  }

  @override
  String get filmCast => 'Distribution';

  @override
  String get filmCrew => 'Équipe';

  @override
  String get filmWatchCountry => 'Services et prix aux États-Unis.';

  @override
  String filmShowAll(int count) {
    return 'Tout afficher ($count)';
  }

  @override
  String filmFeltBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String get collectionsEdit => 'Modifier';

  @override
  String collectionsFind(int count) {
    return 'Chercher parmi $count films';
  }

  @override
  String get collectionsWatchedEmpty =>
      'Les films que vous avez vus sont gardés ici.';

  @override
  String get collectionsWatchlistEmpty =>
      'Gardez ici des films pour les soirs où vous ne savez pas quoi regarder.';

  @override
  String get challengesLead =>
      'Sagas, acteurs, cinéastes et studios à regarder entre amis.';

  @override
  String get challengeNew => 'Nouveau défi';

  @override
  String get challengesFind => 'Chercher par film, acteur, réalisateur, studio';

  @override
  String get challengesFilterJoined => 'Rejoints';

  @override
  String get challengesFilterMine => 'Créés par toi';

  @override
  String get challengesGroupInvites => 'Tu es invité·e';

  @override
  String get challengesGroupPeople => 'Créés par les membres';

  @override
  String get challengesPeopleEmpty =>
      'Aucun défi public à rejoindre pour l’instant. Crée le premier.';

  @override
  String get challengesNothingJoined =>
      'Les collections que tu rejoins seront ici.';

  @override
  String get challengesNothingMine =>
      'Choisis quelques films, donne-lui un nom et invite tes amis.';

  @override
  String get challengesNothingDone =>
      'Les collections que tu termines seront ici.';

  @override
  String challengesNothingFound(String query) {
    return 'Rien trouvé pour « $query ».';
  }

  @override
  String challengeNext(String title) {
    return 'Ensuite : $title';
  }

  @override
  String challengeIncludes(String title) {
    return 'Avec $title';
  }

  @override
  String get challengeJoin => 'Rejoindre';

  @override
  String get challengeDecline => 'Non merci';

  @override
  String get challengeLeave => 'Quitter le défi';

  @override
  String get challengeLeaveConfirm =>
      'Quitter ce défi ? Ses films restent dans tes listes.';

  @override
  String get challengeInvite => 'Inviter des amis';

  @override
  String get challengeShare => 'Partager';

  @override
  String get challengeMenu => 'Plus';

  @override
  String get challengeEdit => 'Modifier le défi';

  @override
  String get challengeDelete => 'Supprimer le défi';

  @override
  String get challengeDeleteConfirm =>
      'Supprimer ce défi pour tous ses participants ?';

  @override
  String get challengePrivate => 'Privé';

  @override
  String get challengePublic => 'Public';

  @override
  String get challengeJoinNote =>
      'Les participants verront lesquels de ses films tu regardes.';

  @override
  String get challengeFilms => 'Films';

  @override
  String get challengePeople => 'Participants';

  @override
  String get challengeActivity => 'Activité';

  @override
  String get challengesActivityTitle => 'Dans tes collections';

  @override
  String get challengeActivityEmpty =>
      'Quand quelqu’un rejoint le défi ou regarde un film, tu le verras ici.';

  @override
  String get challengeYou => 'Toi';

  @override
  String challengeEventJoined(String name) {
    return '$name participe';
  }

  @override
  String challengeEventWatched(String name, String film) {
    return '$name a vu $film';
  }

  @override
  String challengeEventFinished(String name) {
    return '$name a vu tous les films';
  }

  @override
  String get challengeYouJoined => 'Tu participes';

  @override
  String challengeYouWatched(String film) {
    return 'Tu as vu $film';
  }

  @override
  String get challengeYouFinished => 'Tu as vu tous les films';

  @override
  String challengeMark(String title) {
    return 'Marquer $title comme vu';
  }

  @override
  String challengeUnmark(String title) {
    return 'Marquer $title comme non vu';
  }

  @override
  String get challengeFailed => 'Ça n’a pas marché. Réessaie.';

  @override
  String get challengeFormName => 'Nom';

  @override
  String get challengeFormNameHint => 'Scorsese en un mois';

  @override
  String get challengeFormAbout => 'De quoi il s’agit (facultatif)';

  @override
  String get challengeFormAboutHint => 'Deux films par semaine, puis on débat';

  @override
  String get challengeFormWho => 'Qui peut participer';

  @override
  String get challengeFormPublic =>
      'Tout le monde peut le trouver et participer.';

  @override
  String get challengeFormPrivate => 'Seuls les amis que tu invites le voient.';

  @override
  String get challengeFormSearch => 'Cherche un film à ajouter';

  @override
  String get challengeFormNeedsName => 'Donne-lui un nom';

  @override
  String get challengeFormNeedsFilms => 'Ajoute au moins 2 films';

  @override
  String get challengeFormFull => 'Un défi contient 30 films au maximum';

  @override
  String challengeFormRemove(String title) {
    return 'Retirer $title';
  }

  @override
  String get challengeFormCreate => 'Créer le défi';

  @override
  String get challengeFormDiscard => 'Quitter sans enregistrer ?';

  @override
  String get chatChallengeShared => 'A partagé un défi';

  @override
  String get chatYouSharedChallenge => 'Tu as partagé un défi';

  @override
  String get challengeSuggestPopular => 'Défis populaires';

  @override
  String challengeSuggestIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count défis',
      one: 'Dans 1 défi',
    );
    return '$_temp0';
  }

  @override
  String challengeSuggestMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A créé $count défis',
      one: 'A créé 1 défi',
    );
    return '$_temp0';
  }

  @override
  String get profileChangePhoto => 'Changer la photo';

  @override
  String get profileCoverLabel => 'Couverture';

  @override
  String get profileAddCover => 'Ajouter une couverture';

  @override
  String get profileChangeCover => 'Changer la couverture';

  @override
  String get profileBioLabel => 'Bio';

  @override
  String get profileBioPrompt => 'Qu’aimez-vous regarder ?';

  @override
  String get profileTheirNoTakes => 'Aucun avis pour l’instant.';

  @override
  String get profileTheirNoFilms => 'Aucun film ni liste ici pour l’instant.';

  @override
  String get aboutNewHere => 'Nouveau ?';

  @override
  String get aboutStory => 'Notre histoire';

  @override
  String get aboutPrivacy => 'Vie privée';

  @override
  String get ourStoryTitle => 'Sept sur dix, mais de quoi ?';

  @override
  String get ourStoryTenFeelings => 'Douze émotions au lieu de dix points.';

  @override
  String get ourStoryTalk =>
      'Nous sommes deux gars qui aiment le cinéma et qui parlent beaucoup trop de films. Le générique défile, la lumière revient, et nous débattons déjà de la dernière scène. Nous en débattons en sortant, sur le chemin du retour, puis par messages le lendemain.';

  @override
  String get ourStoryNumber =>
      'Ensuite, l’un de nous ouvrait une appli pour dire ce qu’il en pensait, et l’appli lui demandait un chiffre. Sept ? Huit ? Un film pouvait nous empêcher de dormir et finir avec la même note qu’un autre, oublié dès le mardi.';

  @override
  String get ourStoryScore => 'Une note dit combien. Elle ne dit jamais quoi.';

  @override
  String get ourStoryQuestion =>
      'Alors nous nous sommes posé une autre question. Non pas « c’était bien ? », mais « qu’est-ce que ça t’a fait ? ». Ça m’a brisé le cœur. Ça m’a retourné. J’ai ri, puis j’ai eu honte d’avoir ri. De ces réponses-là, on pouvait parler pendant des heures.';

  @override
  String get ourStoryPlace =>
      'Nous voulions un lieu pour cette conversation. Un endroit où les cinéphiles partagent ce qu’ils ont ressenti, défendent leurs avis, découvrent des films grâce aux autres, se lancent des défis et se retrouvent autour de ce que nous aimons tous : le cinéma.';

  @override
  String get ourStoryBuilt =>
      'Nous ne l’avons pas trouvé, alors nous l’avons construit. Pas pour changer la façon de regarder des films, mais pour changer la façon de partager l’expérience.';

  @override
  String get ourStoryBeeTitle => 'Pourquoi une abeille ?';

  @override
  String get ourStoryBee =>
      'Une abeille part, trouve quelque chose de bon, et revient dire aux autres où c’est. Nous faisons pareil avec les films.';

  @override
  String get ourStoryEnd =>
      'Moins de notes.\nPlus d’émotions.\nPlus de cinéma.';

  @override
  String get ourStorySigned => 'Nous deux, BFilm';

  @override
  String get guideTitle => 'Vous venez de voir un film. Et maintenant ?';

  @override
  String get guideLead =>
      'BFilm est un lieu pour parler de films sans leur donner de note. Voici comment ça se passe, du générique de fin à la discussion de groupe. Les images fonctionnent, essayez-les.';

  @override
  String get guideFeelTitle => 'Dites ce que vous avez ressenti';

  @override
  String get guideFeel =>
      'Il y a douze émotions, de l’amour à l’ennui. Choisissez-en jusqu’à trois. La page de chaque film montre ce qu’il a fait aux autres.';

  @override
  String get guideTakeTitle => 'Écrivez un avis';

  @override
  String get guideTake =>
      'Un avis, c’est ce que vous pensez d’un film, en une ligne ou en une page. Signalez vos spoilers, et personne ne les lira par accident.';

  @override
  String get guideTakeSample =>
      'Je connaissais la fin et j’ai quand même retenu mon souffle.';

  @override
  String get guideTopicTitle => 'Ouvrez un sujet';

  @override
  String get guideTopic =>
      'Un sujet lance une conversation : une question, un débat, un sondage ou une seule scène. Il peut porter sur un film ou sur quelqu’un qui en fait.';

  @override
  String get guideTopicSample =>
      'Quel film n’avez-vous compris qu’à la deuxième fois ?';

  @override
  String get guideTopTitle => 'Choisissez votre top 5';

  @override
  String get guideTop =>
      'Ceux qui ouvrent votre profil voient d’abord vos cinq films préférés. Vous les choisissez dans Collections, avec « Déjà vus », « À voir » et vos listes.';

  @override
  String get guideRaceTitle => 'Faites la course avec vos amis';

  @override
  String get guideRace =>
      'Créez un défi de 2 à 30 films et invitez vos amis. Chacun avance sur la pellicule à chaque film regardé.';

  @override
  String get guideRaceNext => 'Regarder un film de plus';

  @override
  String get guideRaceAgain => 'Recommencer';

  @override
  String get guideChatTitle => 'Parlez-en';

  @override
  String get guideChat =>
      'Discutez avec un ami ou un groupe, et envoyez-leur un avis, une liste ou un défi.';

  @override
  String get guideChatOne => 'Je viens de le finir. J’ai des questions.';

  @override
  String get guideChatTwo => 'Enfin ! Commence par la fin.';

  @override
  String get guideChatThree => 'Laisse-moi une heure pour m’en remettre.';

  @override
  String get guideEndGuest =>
      'La lecture est ouverte à tous. Pour publier, répondre et discuter, créez un compte gratuit.';

  @override
  String get guideEnd => 'C’est tout. Le reste, ce sont des films.';

  @override
  String get privacyTitle => 'Votre vie privée';

  @override
  String get privacyLead =>
      'Ce que vous publiez est public. Vos discussions restent entre vous et les personnes qui y participent. BFilm n’a ni publicité ni outil d’analyse, et nous ne vendons pas vos données.';

  @override
  String get privacyWho => 'Qui voit quoi';

  @override
  String get privacyEveryone => 'Tout le monde';

  @override
  String get privacyEveryoneNote => 'Même sans compte';

  @override
  String get privacyEveryoneSees =>
      'Vos avis et sujets\nVos commentaires\nVos listes\nVotre nom et votre photo à côté';

  @override
  String get privacyMembers => 'Les membres';

  @override
  String get privacyMembersNote => 'Toute personne connectée à BFilm';

  @override
  String get privacyMembersSee =>
      'Votre couverture, votre bio et votre top 5\nVos films déjà vus et à voir\nVos défis publics et où vous en êtes\nDepuis combien de jours votre seau de popcorn est rempli, sauf si vous le masquez';

  @override
  String get privacyChosen => 'Les personnes choisies';

  @override
  String get privacyChosenNote => 'Vos amis et ceux que vous invitez';

  @override
  String get privacyChosenSee =>
      'Vos discussions et ce que vous y envoyez\nLes défis privés, pour ceux qui y participent';

  @override
  String get privacyOnlyYou => 'Vous seul';

  @override
  String get privacyOnlyYouNote => 'Montré à personne d’autre';

  @override
  String get privacyOnlyYouSees =>
      'Votre adresse e-mail\nLes publications et listes enregistrées';

  @override
  String get privacyKeep => 'Ce que nous gardons';

  @override
  String get privacyKeepAccount =>
      'Votre compte : votre e-mail, votre nom d’utilisateur et votre mot de passe. Le mot de passe est stocké sous forme brouillée, nous ne pouvons pas le lire. Si vous vous connectez avec Google, nous recevons votre e-mail, votre prénom et un identifiant qui vous reconnaît la fois suivante.';

  @override
  String get privacyKeepAdded =>
      'Ce que vous ajoutez : vos photos et votre bio, vos films, émotions, avis, sujets, commentaires, listes et défis, qui sont vos amis, et ce que vous enregistrez.';

  @override
  String get privacyKeepChats =>
      'Vos discussions sont stockées sur notre serveur, pour que vous les retrouviez sur chaque appareil. Elles ne sont pas chiffrées de bout en bout. Dans une discussion à deux, l’autre personne voit quand vous l’avez lue pour la dernière fois.';

  @override
  String get privacyHelpers => 'Qui nous aide à faire tourner BFilm';

  @override
  String get privacyHelpersLead =>
      'Chacune de ces entreprises a une seule tâche. Quand votre appareil s’adresse directement à l’une d’elles, elle voit votre adresse IP, comme n’importe quel site.';

  @override
  String get privacyRender =>
      'Fait tourner notre serveur et notre base de données.';

  @override
  String get privacySupabase => 'Stocke les photos et vidéos envoyées.';

  @override
  String get privacyGoogle =>
      'Affiche son bouton sur la page de connexion, et vous connecte si vous le choisissez.';

  @override
  String get privacyYoutube => 'Lit les bandes-annonces.';

  @override
  String get privacyPosters =>
      'Envoient les affiches des films et les photos des acteurs et réalisateurs.';

  @override
  String get privacyTranslate =>
      'Livre le site à votre navigateur. Transmet les demandes de l’app à notre serveur et traduit une publication quand vous le demandez. Le traducteur reçoit le texte, pas votre nom. Quand vous vous inscrivez ou vous connectez, il vérifie que vous êtes une personne, à partir de détails techniques de votre navigateur et de votre adresse internet.';

  @override
  String get privacyDevice => 'Ce qui reste sur votre appareil';

  @override
  String get privacyDeviceBody =>
      'BFilm y retient que vous êtes connecté, votre thème et votre langue, l’affichage des spoilers, le rappel du soir, vos recherches récentes et les stories d’amis déjà vues. Rien de cela ne sert à vous suivre sur d’autres sites.';

  @override
  String get privacyDelete => 'Modifier et supprimer';

  @override
  String get privacyDeleteBody =>
      'Vous pouvez modifier ou supprimer vos avis, sujets, commentaires, listes, défis et messages, et changer votre profil, quand vous voulez. Un message supprimé est effacé pour tous les participants.';

  @override
  String get privacyDeleteAccount =>
      'Il n’y a pas encore de bouton pour supprimer votre compte entier.';

  @override
  String privacyContact(String email) {
    return 'Écrire à $email';
  }

  @override
  String get privacyChanges => 'Si cela change';

  @override
  String get privacyChangesBody =>
      'Quand BFilm commencera à collecter ou à partager quelque chose de nouveau, nous le dirons sur cette page.';

  @override
  String privacyChanged(String date) {
    return 'Dernière modification le $date';
  }

  @override
  String get coverChoose => 'Choisir une couverture';

  @override
  String get coverUpload => 'Utiliser votre photo';

  @override
  String get coverGradients => 'Dégradés';

  @override
  String get coverColors => 'Couleurs unies';

  @override
  String get coverRemove => 'Retirer la couverture';

  @override
  String coverColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(
      color,
      {
        'sand': 'Sable',
        'peach': 'Pêche',
        'honey': 'Miel',
        'sage': 'Sauge',
        'sky': 'Bleu ciel',
        'lilac': 'Lilas',
        'brick': 'Rouge brique',
        'forest': 'Vert forêt',
        'navy': 'Bleu marine',
        'graphite': 'Graphite',
        'other': '$color',
      },
    );
    return '$_temp0';
  }

  @override
  String get spoilerAlert => 'Alerte spoiler';

  @override
  String get exploreFilter => 'Filtrer';

  @override
  String get exploreFilterHint => 'Film, acteur ou membre de l’équipe';

  @override
  String get exploreFilterDone => 'OK';

  @override
  String get jobCinematographer => 'Direction de la photographie';

  @override
  String get jobComposer => 'Musique';

  @override
  String get jobEditor => 'Montage';

  @override
  String exploreFilterClear(String name) {
    return 'Ne plus filtrer par $name';
  }

  @override
  String exploreFilterNothing(String name) {
    return 'Rien sur $name pour l’instant.';
  }

  @override
  String get exploreFilterShowAll => 'Tout afficher';

  @override
  String get spoilersShow => 'Afficher les spoilers';

  @override
  String get spoilersShowNote =>
      'Les publications avec spoilers s\'ouvrent sans avertissement.';

  @override
  String get postSheetTakeBody => 'Choisis un film et dis ce qu’il t’a fait';

  @override
  String get postSheetTopic => 'Sujet';

  @override
  String get postSheetTopicBody =>
      'Pose une question, lance une discussion ou un sondage';

  @override
  String get postSheetList => 'Liste';

  @override
  String get postSheetListBody => 'Des films qui vont ensemble';

  @override
  String get postSheetChallenge => 'Défi';

  @override
  String get postSheetChallengeBody => 'Regarde une série de films entre amis';

  @override
  String get composerPageTitle => 'Nouvelle publication';

  @override
  String get shelfPopular => 'Films populaires';

  @override
  String get shelfFriends => 'Entre amis';

  @override
  String get shelfSoon => 'À venir';

  @override
  String shelfFriendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count amis',
      one: '1 ami',
    );
    return '$_temp0';
  }

  @override
  String get shelfFriendsEmpty =>
      'Les films que tes amis regardent et gardent s’affichent ici.';

  @override
  String get shelfFindFriends => 'Trouver des amis';

  @override
  String get shelfNext => 'Plus de films';

  @override
  String get shelfBack => 'Films précédents';

  @override
  String get activityTab => 'Activité';

  @override
  String get activityToday => 'Aujourd’hui';

  @override
  String activityShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez vu $count films tous les deux',
      one: 'Vous avez vu 1 film tous les deux',
    );
    return '$_temp0';
  }

  @override
  String get activitySeenToo => 'Toi aussi';

  @override
  String activityWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A vu $count films',
      one: 'A vu',
    );
    return '$_temp0';
  }

  @override
  String get activityWatchlist => 'Veut voir';

  @override
  String get activityTopFive => 'Ajouté à ses cinq préférés';

  @override
  String get activityPosted => 'A publié';

  @override
  String activityReplied(String name) {
    return 'A répondu à $name';
  }

  @override
  String get activityRepliedYours => 'T’a répondu';

  @override
  String get activityRepliedOwn => 'A répondu sous sa propre publication';

  @override
  String activityLiked(String name) {
    return 'A aimé une publication de $name';
  }

  @override
  String get activityLikedYours => 'A aimé ta publication';

  @override
  String get activityListMade => 'A créé une liste';

  @override
  String activityListReplied(String name) {
    return 'A commenté une liste de $name';
  }

  @override
  String get activityListRepliedYours => 'A commenté ta liste';

  @override
  String get activityListRepliedOwn => 'A commenté sa propre liste';

  @override
  String activityListLiked(String name) {
    return 'A aimé une liste de $name';
  }

  @override
  String get activityListLikedYours => 'A aimé ta liste';

  @override
  String get activityOwnNote =>
      'Voici ce que tes amis voient sur ton profil. Personne d’autre ne le voit.';

  @override
  String activityEmpty(String name) {
    return 'Rien pour l’instant. Ce que $name regarde, écrit et aime s’affichera ici.';
  }

  @override
  String get activityEmptyOwn =>
      'Rien pour l’instant. Ce que tu regardes, écris et aimes s’affiche ici pour tes amis.';

  @override
  String get activityOlder => 'Voir plus ancien';

  @override
  String get translateAll => 'Tout traduire';

  @override
  String get translateAllHint =>
      'Traduire la publication et toutes les réponses';

  @override
  String get translateAllBusy => 'Traduction…';

  @override
  String get translateNothing => 'Tout est déjà dans ta langue.';

  @override
  String get translatePartly => 'Une partie n’a pas pu être traduite.';

  @override
  String get tourPick =>
      'Bzzz ! Je suis l\'abeille BFilm. Dans quelle langue on papote ? Choisissez, et je ferai comme si je l\'avais toujours parlée.';

  @override
  String get tourWelcome => 'Bienvenue, chers tout premiers utilisateurs !';

  @override
  String get tourAbout =>
      'BFilm, c\'est la maison des amoureux du cinéma : dites ce que vous pensez, voyez ce que vos amis ont ressenti, gardez vos listes et trouvez le film de ce soir. Nous sommes si heureux que vous soyez les premiers. J\'ai même lustré mes antennes.';

  @override
  String get tourStart => 'Commencer la visite';

  @override
  String get tourNext => 'Suivant';

  @override
  String get tourBack => 'Retour';

  @override
  String get tourMore => 'Dis-m\'en plus';

  @override
  String get tourSkip => 'Aller aux questions';

  @override
  String get tourSkipAll => 'Fermer la visite';

  @override
  String get tourReplay => 'Faire la visite';

  @override
  String get tourComposeSay =>
      'Tout commence sur cette ligne. Touchez-la et dites au monde ce que vous avez pensé d\'un film.';

  @override
  String get tourComposeMore =>
      'Un avis, une question, un sondage, même une vidéo. Les spoilers restent flous jusqu\'au clic. J\'ai spoilé une fin un jour. On ne me parle toujours pas.';

  @override
  String get tourSearchSay =>
      'Un film introuvable ? Cherchez ici : films, équipes et membres au même endroit.';

  @override
  String get tourSearchMore =>
      'Appuyez sur la touche / et j\'y saute. Plus vite que moi vers un pique-nique.';

  @override
  String get tourFilmsSay =>
      'Chaque affiche est une porte. Derrière : l\'histoire, les acteurs, où le voir et la bande-annonce.';

  @override
  String get tourFilmsMore =>
      'Sur la page d\'un film, choisissez jusqu\'à 3 émotions. « Faim » n\'en est pas une. J\'ai demandé.';

  @override
  String get tourInboxSay => 'Vos discussions sont ici, à deux ou en groupe.';

  @override
  String get tourInboxMore =>
      'Envoyez un film dans la discussion. « Tu DOIS voir ça » a enfin son bouton.';

  @override
  String get tourListsSay =>
      'Votre profil : vos films préférés, vus, à voir, et vos listes.';

  @override
  String get tourListsMore =>
      'Indécis ce soir ? Tirez au sort dans votre liste et accusez-moi.';

  @override
  String get tourChallengesSay =>
      'Les défis : finissez toute une saga, film après film.';

  @override
  String get tourChallengesMore =>
      'Défiez un ami. Il reçoit une carte, puis des rappels. Pop-corn non inclus. Je l\'ai mangé.';

  @override
  String get tourBellSay =>
      'La cloche vous dit qui a répondu, qui vous a mentionné et qui veut être votre ami.';

  @override
  String get tourBellMore =>
      'Un chiffre rouge : quelqu\'un a un avis sur votre avis.';

  @override
  String get tourPostSay =>
      'Pressé ? Ce bouton ouvre la publication depuis n\'importe quelle page.';

  @override
  String get tourPostMore =>
      'Écrivez à chaud. Contrairement au miel, un avis rassit.';

  @override
  String get tourThemeSay =>
      'Oiseau de nuit ou abeille du matin ? Ici, clair ou sombre.';

  @override
  String get tourThemeMore =>
      'Sombre pour le cinéma, clair pour faire semblant de travailler.';

  @override
  String get tourProfileSay =>
      'Et voici vous : avis, statistiques et couverture.';

  @override
  String get tourProfileMore =>
      'Vous avez changé d\'avis sur un film ? Modifiez-le. Moi, jamais. J\'ai toujours raison.';

  @override
  String get tourAskTrip => 'Avant de m\'envoler : comment était le voyage ?';

  @override
  String get tourAskBetter =>
      'Que devons-nous améliorer ? Soyez francs, j\'ai un dard.';

  @override
  String get tourAskHint => 'Confus, manquant, moche, adorable…';

  @override
  String get tourAskFriend => 'Dernière : inviteriez-vous un ami ?';

  @override
  String get tourYes => 'Oui';

  @override
  String get tourMaybe => 'Peut-être';

  @override
  String get tourNotYet => 'Pas encore';

  @override
  String get tourSend => 'Envoyer';

  @override
  String get tourBye =>
      'Merci ! Votre compagnie était merveilleuse. L\'appli est à vous. Si je vous manque, touchez la petite abeille. Bzz-bye !';

  @override
  String get tourCopy => 'Copier mes réponses';

  @override
  String get tourCopied =>
      'Copié ! Collez-le dans un message à la personne qui vous a invité.';

  @override
  String get tourStay => 'Rester dans l\'appli';

  @override
  String get tourExploreSay =>
      'Voici Explorer, la grand-place. Tout, Avis, Sujets et Listes : choisissez votre parfum.';

  @override
  String get tourExploreMore =>
      'Les avis parlent des films, les sujets sont des discussions, les listes sont des films empilés avec amour. Le filtre affine tout.';

  @override
  String get tourWatchTask =>
      'Première quête ! Trouvez un film avec la recherche, ouvrez-le et appuyez sur « À voir ». J\'attends. J\'ai des snacks.';

  @override
  String get tourWatchHint =>
      'Cliquez sur la recherche, tapez un titre comme Matrix, choisissez le film, puis l\'horloge.';

  @override
  String get tourWatchDone =>
      'Bravo ! C\'est gardé. Il attend dans Collections, sous À voir, jusqu\'à la soirée ciné.';

  @override
  String get tourOpenTask =>
      'Deuxième quête : ouvrez les Collections, à gauche. Les héros, par ici.';

  @override
  String get tourOpenHint =>
      'C\'est la petite pile de cartes. Difficile à rater.';

  @override
  String get tourOpenDone =>
      'Vous avez trouvé l\'arène. Des sagas classées par genre.';

  @override
  String get tourJoinTask =>
      'Troisième quête : choisissez une saga et appuyez sur Rejoindre.';

  @override
  String get tourJoinHint =>
      'Ouvrez une carte puis Rejoindre. Ses films vont tout seuls dans votre liste À voir.';

  @override
  String get tourJoinDone =>
      'Vous y êtes ! Tous les films de la saga sont dans votre liste À voir.';

  @override
  String get tourPretendTask =>
      'Maintenant, faisons comme si vous en aviez vu un. Cochez le petit rond d\'un film.';

  @override
  String get tourPretendHint =>
      'Le film est vraiment marqué sur votre compte. Recochez, ou Annuler, pour revenir en arrière.';

  @override
  String get tourPretendDone =>
      'Boum ! Il passe dans Vus, et votre visage vient d\'avancer sur la pellicule.';

  @override
  String get tourTrackSay =>
      'Cette pellicule, c\'est la course. Chaque visage est au nombre de films vus : on voit qui mène.';

  @override
  String get tourTrackMore =>
      'Voyez tous les films et c\'est gagné. Sinon… il reste le pop-corn.';

  @override
  String tourFriendTask(String name) {
    return 'Dernière quête : suivre quelqu’un. Cherchez $name, ouvrez le profil et appuyez sur Suivre.';
  }

  @override
  String tourFriendHint(String name) {
    return 'Tapez $name dans la recherche, choisissez le membre, puis Suivre.';
  }

  @override
  String tourFriendDone(String name) {
    return 'C’est suivi ! $name sera ravi. Sûrement. Moi je le serais.';
  }

  @override
  String get tourSkipTask => 'Passer cette quête';

  @override
  String get tourHide => 'Masquer';

  @override
  String get tourGuest =>
      'Certaines quêtes demandent un compte. Créez-en un et rappelez-moi pour tout jouer.';

  @override
  String get tourSendNote =>
      'Vos réponses vont à l\'équipe BFilm, avec votre pseudo si vous êtes connecté.';

  @override
  String get tourSent => 'Vos réponses sont bien arrivées à l\'équipe. ✓';

  @override
  String get tourSendFailed =>
      'Envoi impossible. Réessayez, ou copiez vos réponses et envoyez-les à la personne qui vous a invité.';

  @override
  String get tourRetry => 'Réessayer';

  @override
  String get privacyKeepReview =>
      'Votre avis sur la visite guidée, si vous l\'envoyez : vos réponses et votre langue, avec votre compte si vous êtes connecté. Seule l\'équipe BFilm le lit.';

  @override
  String get randomPick => 'Choisis un film pour moi';

  @override
  String get randomHint => 'Maintenez, déplacez, puis relâchez pour choisir';

  @override
  String get randomClose => 'Fermer';

  @override
  String get exploreFilterPopular => 'Populaire';

  @override
  String get shelfThisWeek => 'Cette semaine';

  @override
  String get shelfThisMonth => 'Ce mois-ci';

  @override
  String get sideHide => 'Masquer';

  @override
  String get sideShow => 'Afficher';

  @override
  String get favoritesFind => 'Cherche un film à ajouter';

  @override
  String get challengePickTitle => 'Vous regardez quoi ensemble ?';

  @override
  String challengePickNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continuer avec $count collections',
      one: 'Continuer avec 1 collection',
      zero: 'Choisis une collection',
    );
    return '$_temp0';
  }

  @override
  String get filmLogRewatch => 'Ajouter un revisionnage';

  @override
  String get filmWatchHistory => 'Historique';

  @override
  String get filmRemoveWatched => 'Retirer des films vus';

  @override
  String get filmRewatchLogged => 'Revisionnage ajouté';

  @override
  String filmLastWatched(String date) {
    return 'Vu la dernière fois le $date';
  }

  @override
  String get filmFirstWatch => 'Première fois';

  @override
  String get filmRewatch => 'Revisionnage';

  @override
  String get authForgotTitle => 'Mot de passe oublié ?';

  @override
  String get authForgotBody =>
      'Saisissez votre e-mail. Nous vous enverrons un code pour en choisir un nouveau.';

  @override
  String get authForgotSend => 'Envoyer le code';

  @override
  String get authCodeTitle => 'Consultez vos e-mails';

  @override
  String authCodeBody(String email) {
    return 'Si $email a un compte BFilm, un code à 6 chiffres est en route. Il est valable 15 minutes. Regardez aussi dans les spams.';
  }

  @override
  String get authCodeLabel => 'Code à 6 chiffres';

  @override
  String get authCodeWrong => 'Ce code est incorrect ou a expiré.';

  @override
  String get authCodeAgain => 'Envoyer un nouveau code';

  @override
  String authCodeAgainIn(int seconds) {
    return 'Nouveau code dans $seconds s';
  }

  @override
  String get authNewPasswordTitle => 'Choisissez un nouveau mot de passe';

  @override
  String get authNewPasswordBody =>
      'Vous serez connecté ici et déconnecté de vos autres appareils.';

  @override
  String get authNewPasswordSave => 'Enregistrer et se connecter';

  @override
  String get authNewPasswordDone => 'Mot de passe modifié';

  @override
  String get authResetUnavailable =>
      'La réinitialisation n’est pas disponible pour le moment. Réessayez plus tard.';

  @override
  String get authResetTooMany =>
      'Trop d’essais. Patientez un peu, puis réessayez.';

  @override
  String get collectionWatchAll => 'Regarde-les tous.';

  @override
  String filmYourTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tes avis',
      one: 'Ton avis',
    );
    return '$_temp0';
  }

  @override
  String get filmOtherTakes => 'Les autres avis';

  @override
  String get takeWriteAgain => 'Autre chose à dire ?';

  @override
  String get takeMissingFeeling => 'Choisis d’abord un ressenti';

  @override
  String takeEditLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '1 heure',
    );
    return 'Modifiable encore $_temp0';
  }

  @override
  String takeEditLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return 'Modifiable encore $_temp0';
  }

  @override
  String get takeEditClosed =>
      'Un avis se modifie pendant 24 heures. Tu peux encore l’archiver ou le supprimer.';

  @override
  String get takeActionArchive => 'Archiver';

  @override
  String get takeActionUnarchive => 'Remettre';

  @override
  String get takeArchived => 'Archivé. Il n’est visible que pour toi.';

  @override
  String get takeBroughtBack => 'Tout le monde le voit à nouveau.';

  @override
  String get takeArchiveFailed => 'Ça n’a pas marché. Réessaie.';

  @override
  String takesArchived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivés',
      one: '1 archivé',
    );
    return '$_temp0';
  }

  @override
  String get takesArchivedNote => 'Visibles seulement par toi.';

  @override
  String get filmNoStory => 'Pas encore de description.';

  @override
  String get streakTitle => 'Seau de popcorn';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String streakInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours de suite',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String streakRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de suite',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String streakDayNumber(int count) {
    return 'Jour $count';
  }

  @override
  String get streakSpilled => 'Ton popcorn s’est renversé.';

  @override
  String streakSpilledBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tu l’as gardé $count jours.',
      one: 'Tu l’as gardé 1 jour.',
    );
    return '$_temp0 Recommence à le remplir aujourd’hui.';
  }

  @override
  String get streakEmpty => 'Ton seau est vide.';

  @override
  String get streakEmptyBody =>
      'Fais une petite chose aujourd’hui et il commence à se remplir.';

  @override
  String get streakAtRisk => 'Ton popcorn va se renverser.';

  @override
  String streakAtRiskBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Une petite chose avant minuit sauve tes $count jours.',
      one: 'Une petite chose avant minuit sauve ton premier jour.',
    );
    return '$_temp0';
  }

  @override
  String get streakNotYet =>
      'Fais une petite chose aujourd’hui pour le garder.';

  @override
  String get streakFull => 'Ton seau est plein !';

  @override
  String streakMoreShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count jours et il est plein',
      one: 'Encore 1 jour et il est plein',
    );
    return '$_temp0';
  }

  @override
  String get streakSafe => 'Rempli pour aujourd’hui';

  @override
  String get streakReact => 'Réagis';

  @override
  String get streakReactBody => 'à un avis ou à un film';

  @override
  String get streakComment => 'Commente';

  @override
  String get streakCommentBody => 'une discussion';

  @override
  String get streakLog => 'Ajoute un film';

  @override
  String get streakLogBody => 'que tu as vu';

  @override
  String get streakSavePicture => 'Enregistrer l’image';

  @override
  String streakShareText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mon seau de popcorn est rempli depuis $count jours sur BFilm.',
      one: 'Mon seau de popcorn est rempli depuis 1 jour sur BFilm.',
    );
    return '$_temp0';
  }

  @override
  String get streakOnProfile => 'L’afficher à côté de ton nom';

  @override
  String get streakRemind => 'Me le rappeler à 20 h';

  @override
  String get streakRemindWeb =>
      'Fonctionne tant que BFilm est ouvert dans ton navigateur';

  @override
  String get streakRemindOff =>
      'Les notifications sont désactivées pour BFilm. Autorise-les d’abord dans tes réglages.';

  @override
  String get guideStreakTitle => 'Reviens chaque jour';

  @override
  String get guideStreak =>
      'Réagis, commente ou ajoute un film. Une petite chose par jour garde ton seau de popcorn rempli.';

  @override
  String get guideStreakTry => 'Touche-le pour ajouter un jour';

  @override
  String get privacyKeepStreak =>
      'Votre seau de popcorn : les jours où vous avez réagi, commenté, publié ou ajouté un film, et le décalage de votre horloge, pour qu’un jour se termine à votre minuit.';

  @override
  String noticeOnePerson(String name) {
    return '$name';
  }

  @override
  String noticeTwoPeople(String one, String two) {
    return '$one et $two';
  }

  @override
  String noticeManyPeople(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres',
      one: '1 autre personne',
    );
    return '$name et $_temp0';
  }

  @override
  String noticeBothSeen(String film) {
    return 'Vous avez $film en commun.';
  }

  @override
  String get noticeFriendsNow => 'Vous êtes amis. Brise la glace avec un film.';

  @override
  String noticePicked(String name, String film) {
    return '$name a choisi $film pour toi';
  }

  @override
  String noticeSentTake(String name, String film) {
    return '$name t’a envoyé un avis sur $film';
  }

  @override
  String noticeWatchedYours(String name, String film) {
    return '$name a regardé $film grâce à toi';
  }

  @override
  String noticeTheyFelt(String feeling) {
    return 'Son ressenti : $feeling';
  }

  @override
  String noticeSaving(String name) {
    return '$name garde ton conseil pour plus tard';
  }

  @override
  String noticeOnTheirList(String film) {
    return '$film est dans ses films à voir.';
  }

  @override
  String noticeWroteAbout(String name, String film) {
    return '$name a écrit sur $film';
  }

  @override
  String get noticeDoYouAgree => 'Tu l’as vu aussi. Tu partages cet avis ?';

  @override
  String noticeMadeList(String name, String list) {
    return '$name a créé une liste : $list';
  }

  @override
  String noticeListSeen(String films, int seen) {
    return '$films. Tu en as vu $seen.';
  }

  @override
  String noticeOpinion(String name) {
    return '$name veut ton avis';
  }

  @override
  String noticeAnsweredTake(int count, String who, String film) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who ont répondu à ton avis sur $film',
      one: '$who a répondu à ton avis sur $film',
    );
    return '$_temp0';
  }

  @override
  String noticeAnsweredPost(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who ont répondu à ta publication',
      one: '$who a répondu à ta publication',
    );
    return '$_temp0';
  }

  @override
  String noticeChangedMind(String name, String film) {
    return 'Tu as fait changer $name d’avis sur $film';
  }

  @override
  String noticeFairPoint(String name) {
    return '$name n’est pas d’accord, mais trouve ça juste';
  }

  @override
  String noticeReplied(String name) {
    return '$name t’a répondu';
  }

  @override
  String noticeMentioned(String name) {
    return '$name t’a mentionné';
  }

  @override
  String noticeMentionedIn(String name, String list) {
    return '$name t’a mentionné dans $list';
  }

  @override
  String noticeLikedTake(int count, String who, String film) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who ont aimé ton avis sur $film',
      one: '$who a aimé ton avis sur $film',
    );
    return '$_temp0';
  }

  @override
  String noticeLikedPost(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who ont aimé ta publication',
      one: '$who a aimé ta publication',
    );
    return '$_temp0';
  }

  @override
  String noticeLikedComment(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who ont aimé ton commentaire',
      one: '$who a aimé ton commentaire',
    );
    return '$_temp0';
  }

  @override
  String noticeLikedList(int count, String who, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who ont aimé $list',
      one: '$who a aimé $list',
    );
    return '$_temp0';
  }

  @override
  String noticeListComment(int count, String who, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who ont commenté $list',
      one: '$who a commenté $list',
    );
    return '$_temp0';
  }

  @override
  String get noticeFirstAnswer => 'Première réponse à ta question';

  @override
  String get noticeTopicBusy => 'Ton sujet fait parler';

  @override
  String noticeAnswersToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réponses aujourd’hui',
      one: '1 réponse aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String noticePollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes ont voté dans ton sondage',
      one: '1 personne a voté dans ton sondage',
    );
    return '$_temp0';
  }

  @override
  String noticeLeads(String option, int percent) {
    return '$option mène avec $percent %';
  }

  @override
  String noticeTakeSaves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes ont enregistré ta publication',
      one: '1 personne a enregistré ta publication',
    );
    return '$_temp0';
  }

  @override
  String noticeListSaves(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes ont enregistré $list',
      one: '1 personne a enregistré $list',
    );
    return '$_temp0';
  }

  @override
  String get noticeComeBack => 'Pour y revenir plus tard.';

  @override
  String get noticeNextFromYou =>
      'Leur prochain film viendra peut-être de toi.';

  @override
  String noticeTakeTop(String film) {
    return 'Ton avis est numéro un sur $film';
  }

  @override
  String get noticeMostLiked => 'C’est l’avis le plus aimé.';

  @override
  String noticeFeltSame(String name, String film) {
    return '$name a ressenti la même chose devant $film';
  }

  @override
  String noticeBothSaid(String feeling) {
    return 'Vous dites la même chose : $feeling.';
  }

  @override
  String noticeYouLoved(String film, String name) {
    return 'Tu as adoré $film. Pas $name.';
  }

  @override
  String noticeTheyLoved(String name, String film) {
    return '$name a adoré $film. Pas toi.';
  }

  @override
  String get noticeExplain => 'L’un de vous doit s’expliquer.';

  @override
  String noticeJustWatched(String name, String film) {
    return '$name vient de regarder $film';
  }

  @override
  String get noticeAskThem => 'Tu l’as vu. Demande-lui son avis.';

  @override
  String noticeFriendsWatched(int count, String film) {
    return '$count amis ont vu $film cette semaine';
  }

  @override
  String get noticeNotYou => 'Il ne manque plus que toi.';

  @override
  String noticeWatchedFromList(String name, String film) {
    return '$name a vu $film, de ta liste À voir';
  }

  @override
  String noticeFilmMatch(String who, String film) {
    return '$who et toi voulez voir $film';
  }

  @override
  String get noticeMovieNight => 'Soirée ciné ?';

  @override
  String noticeFilmBusy(String film) {
    return 'On parle de $film';
  }

  @override
  String noticeLastHour(int count) {
    return '$count réponses en une heure';
  }

  @override
  String noticeChallenge(String name, String title) {
    return '$name te défie : $title';
  }

  @override
  String noticeWaiting(String name) {
    return '$name t’attend';
  }

  @override
  String noticeTookChallenge(String name) {
    return '$name relève ton défi';
  }

  @override
  String noticePassed(String name) {
    return '$name vient de te dépasser';
  }

  @override
  String get noticeOneLeft => 'Plus qu’un film';

  @override
  String noticeFinishWith(String title, String film) {
    return 'Termine $title avec $film.';
  }

  @override
  String noticeFinished(String name, String title) {
    return '$name a terminé $title';
  }

  @override
  String noticeToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il te reste $count films.',
      one: 'Il te reste 1 film.',
    );
    return '$_temp0';
  }

  @override
  String get noticeLastOne => 'Tout le monde a fini, sauf toi';

  @override
  String noticeKeepSeat(String title) {
    return '$title. On te garde une place.';
  }

  @override
  String noticeYouFinished(String title) {
    return 'Tu as terminé $title';
  }

  @override
  String get noticeBucketFull => 'Ton seau est plein !';

  @override
  String noticeShowOff(int count) {
    return '$count jours de suite. Montre-le.';
  }

  @override
  String noticeWhy(String feeling) {
    return 'Tu as dit $feeling. Pourquoi ?';
  }

  @override
  String noticeStillFresh(String film) {
    return '$film est encore tout frais.';
  }

  @override
  String noticeWaits(String film) {
    return '$film t’attend toujours';
  }

  @override
  String noticeWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines',
      one: 'une semaine',
    );
    return 'Dans À voir depuis $_temp0.';
  }

  @override
  String noticeOnService(String film, String service) {
    return '$film est maintenant sur $service';
  }

  @override
  String get noticeItsOnYours => 'Il est dans tes films à voir.';

  @override
  String noticeOut(String film) {
    return '$film est sorti';
  }

  @override
  String get noticeWaitedFor => 'Tu l’attendais.';

  @override
  String noticeYearAgo(String film) {
    return 'Il y a un an, tu regardais $film';
  }

  @override
  String noticeStillTrue(String feeling) {
    return 'Tu avais dit $feeling. Toujours vrai ?';
  }

  @override
  String get noticeSeeAgain => 'Envie de le revoir ?';

  @override
  String noticeFilmCount(int count) {
    return 'Et de $count films !';
  }

  @override
  String noticeNumberWas(int count, String film) {
    return 'Le numéro $count : $film.';
  }

  @override
  String noticeTopThree(int rank) {
    return 'Tu étais numéro $rank la semaine dernière';
  }

  @override
  String get noticeAmongLiked => 'Tes avis ont été parmi les plus aimés.';

  @override
  String get noticeWeek => 'Ta semaine en films';

  @override
  String noticeWeekMostly(String films, String feeling) {
    return '$films, surtout $feeling.';
  }

  @override
  String noticeClosest(String name) {
    return 'Même goût que toi : $name.';
  }

  @override
  String noticeFriendsAway(int count) {
    return 'Tes amis ont vu $count films';
  }

  @override
  String get noticeWhileAway => 'Pendant ton absence.';

  @override
  String noticeCameUp(String film, int count) {
    return '$film est revenu $count fois.';
  }

  @override
  String get noticeBetterTogether => 'Le cinéma, c’est mieux entre amis';

  @override
  String get noticeTrust => 'Trouve quelqu’un dont tu partages les goûts.';

  @override
  String get noticeEditClosing => 'Dernière heure pour modifier ton avis';

  @override
  String noticeStaysAsIs(String film) {
    return 'Sur $film. Après, il reste tel quel.';
  }

  @override
  String noticeMinutesLeft(int count) {
    return 'encore $count min';
  }

  @override
  String get noticePassword => 'Ton mot de passe a été modifié';

  @override
  String get noticeSecure => 'Ce n’était pas toi ? Sécurise ton compte.';

  @override
  String get noticeEmail => 'Ton e-mail a été modifié';

  @override
  String noticeEmailNow(String email) {
    return 'C’est maintenant $email. Ce n’était pas toi ?';
  }

  @override
  String get noticeAddToWatch => 'Ajouter à À voir';

  @override
  String get noticeOnToWatch => 'Dans À voir';

  @override
  String noticeKeptTold(String name) {
    return 'Dans À voir. $name le sait.';
  }

  @override
  String get noticeRead => 'Lire';

  @override
  String get noticeAsk => 'Lui demander';

  @override
  String get noticeTalk => 'En parler';

  @override
  String get noticeSeeList => 'Voir la liste';

  @override
  String get noticeAnswer => 'Répondre';

  @override
  String get noticeJoinIn => 'Participer';

  @override
  String get noticeSeeResult => 'Voir le résultat';

  @override
  String get noticePlan => 'Choisir un soir';

  @override
  String get noticeWatchNext => 'Voir le suivant';

  @override
  String get noticeSeeRace => 'Voir la course';

  @override
  String get noticeCatchUp => 'Rattraper';

  @override
  String get noticeCongratulate => 'Féliciter';

  @override
  String get noticeSeeIt => 'Voir';

  @override
  String get noticeStartAgain => 'Recommencer';

  @override
  String get noticeSaveBucket => 'Le sauver';

  @override
  String get noticeSeeFilm => 'Voir le film';

  @override
  String get noticeSeeStats => 'Voir tes stats';

  @override
  String get noticeSeeBoard => 'Voir le classement';

  @override
  String get noticeNotMe => 'Ce n’était pas moi';

  @override
  String get noticeYouReplied => 'Tu as répondu';

  @override
  String get noticeYouAreIn => 'Tu participes';

  @override
  String noticeDraftAsk(String film) {
    return 'Tu as pensé quoi de $film ?';
  }

  @override
  String noticeDraftNight(String film) {
    return 'Soirée ciné pour $film ? Quel soir te va ?';
  }

  @override
  String noticeDraftWellDone(String title) {
    return 'Bravo pour $title !';
  }

  @override
  String get noticeTabAnswers => 'Réponses';

  @override
  String get noticeTabYou => 'Toi';

  @override
  String get noticeFewer => 'En voir moins';

  @override
  String noticeQuietNow(String part) {
    return '$part : en silence désormais';
  }

  @override
  String get noticeSettingsHint =>
      'Ce qui est désactivé attend dans la liste, sans chiffre ni bannière.';

  @override
  String get noticeSetFriends => 'Amis et conseils de films';

  @override
  String get noticeSetAnswers => 'Réponses et j’aime';

  @override
  String get noticeSetCommon => 'Films en commun';

  @override
  String get noticeSetChats => 'Messages';

  @override
  String get noticeSetMe => 'Popcorn, rappels et bilans';

  @override
  String get noticeSetMatch => 'Quand vous voulez voir le même film';

  @override
  String get noticeSetMatchBody =>
      'Te prévient, toi et un ami, quand le même film est dans vos deux listes À voir. Seulement avec les amis qui l’activent aussi.';

  @override
  String get noticeSafetyNote => 'La sécurité du compte reste toujours active.';

  @override
  String noticeNewMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux messages',
      one: '1 nouveau message',
    );
    return '$_temp0';
  }

  @override
  String noticeAddedYou(String name, String group) {
    return '$name t’a ajouté à $group';
  }

  @override
  String get noticeSayHello => 'Dire bonjour';

  @override
  String noticeChoosing(String group) {
    return '$group choisit';
  }

  @override
  String get noticeVote => 'Voter';

  @override
  String noticeReacted(String name) {
    return '$name a réagi à ton message';
  }

  @override
  String noticeShouldStay(String group) {
    return '$group : on continue ?';
  }

  @override
  String get noticeOwnerLeaves =>
      'Le responsable veut partir. Tu as 24 heures.';

  @override
  String noticeWhoOwns(String group) {
    return 'Qui s’occupe de $group ?';
  }

  @override
  String get noticeGroupStays => 'Le groupe reste. Choisis quelqu’un.';

  @override
  String noticeGroupYours(String group) {
    return '$group est à toi maintenant';
  }

  @override
  String get noticeHourToVote => 'Plus qu’une heure pour voter';

  @override
  String get topicEditTitle => 'Modifier ton sujet';

  @override
  String get commentEditTitle => 'Modifier ton commentaire';

  @override
  String get editSaved => 'Modifications enregistrées.';

  @override
  String get commentDeleteTitle => 'Supprimer ce commentaire ?';

  @override
  String get commentDeleteBody =>
      'Il sera supprimé pour tout le monde, avec ses réponses.';

  @override
  String get commentDeleted => 'Commentaire supprimé.';

  @override
  String get composerCover => 'Film ou personne';

  @override
  String get composerOptional => 'Facultatif';

  @override
  String get composerRemoveCover => 'Retirer';

  @override
  String composerRemoveChoice(int number) {
    return 'Retirer le choix $number';
  }

  @override
  String get commentDeleteAlone => 'Il sera supprimé pour tout le monde.';

  @override
  String get editDiscardBody => 'Rien ne changera.';

  @override
  String get editDropped => 'Modifications abandonnées.';

  @override
  String get takeDiscardTitle => 'Abandonner cet avis ?';
}
