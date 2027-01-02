// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get listStepFilms => 'Películas';

  @override
  String get listStepName => 'Nombre';

  @override
  String get listFilmsLead => '¿Qué va en tu lista?';

  @override
  String get listFilmsSub =>
      'Busca películas y añádelas. Todos las verán en este orden.';

  @override
  String get listSearchPrompt => 'Busca una película para añadirla';

  @override
  String get listSearchMore =>
      'Busca más películas o ponle ya nombre a tu lista';

  @override
  String get listDragToReorder => 'Arrastra para ordenar';

  @override
  String get listNameLead => 'Ponle nombre a tu lista';

  @override
  String get listNameSub => 'Un nombre corto y fácil de reconocer.';

  @override
  String get listEditFilms => 'Editar películas';

  @override
  String get listMissingFilms => 'Añade al menos una película';

  @override
  String get listMissingName => 'Ponle nombre a tu lista para publicarla';

  @override
  String get listPreviewUntitled => 'Lista sin nombre';

  @override
  String get listDiscardTitle => '¿Descartar esta lista?';

  @override
  String get listDiscardEditTitle => '¿Descartar los cambios?';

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
  String get createStepFilm => 'Película';

  @override
  String get createStepWrite => 'Escribir';

  @override
  String get createStepStyle => 'Revisar';

  @override
  String get createFilmLead => '¿De qué película se trata?';

  @override
  String get createFilmSub =>
      'Cada publicación trata de una película o una foto. Las encuestas van aparte.';

  @override
  String get createStartPoll => 'Mejor crear una encuesta';

  @override
  String get createWriteSub => 'Elige un formato y escríbelo.';

  @override
  String get createWritePollSub =>
      'Haz una pregunta y ofrece de 2 a 4 respuestas.';

  @override
  String get createStyleLead => 'Últimos toques';

  @override
  String get createStyleSub => 'Oculta los spoilers y revisa tu publicación.';

  @override
  String get createSpoilerOnHint => 'Se ve borroso hasta que lo tocan.';

  @override
  String get createSpoilerOffHint => 'Todos lo ven enseguida.';

  @override
  String get createLivePreview => 'Vista previa';

  @override
  String get createSummaryNoFilm => 'Sin película: una encuesta';

  @override
  String get createSummarySpoiler => 'Oculto tras un aviso de spoiler';

  @override
  String get createSummaryVisible => 'Visible para todos enseguida';

  @override
  String get createMissingFilm => 'Elige una película para continuar';

  @override
  String get createMissingPhoto => 'Elige una foto para continuar';

  @override
  String get createMissingText => 'Escribe algo para continuar';

  @override
  String get createMissingScene => 'Ponle nombre a la escena para continuar';

  @override
  String get createMissingFeeling => 'Elige qué te hizo sentir';

  @override
  String get createMissingOptions => 'Añade al menos dos respuestas';

  @override
  String get createBack => 'Atrás';

  @override
  String get createDiscardTitle => '¿Descartar esta publicación?';

  @override
  String get createDiscardBody => 'Lo que has escrito no se guardará.';

  @override
  String get createDiscard => 'Descartar';

  @override
  String get createKeepEditing => 'Seguir editando';

  @override
  String get createPosted => 'Publicado';

  @override
  String createStepOf(int number, int total, String name) {
    return 'Paso $number de $total: $name';
  }

  @override
  String homePointsLabel(int points) {
    return '$points Points';
  }

  @override
  String get homeTop5Title => 'Películas favoritas';

  @override
  String get homeTop5AddLabel => 'Añadir una película a tu Top 5';

  @override
  String get homeCollectionsTitle => 'Colecciones';

  @override
  String get homeTabYou => 'Tú';

  @override
  String get homeTabFriends => 'Amigos';

  @override
  String get homeTabExplore => 'Explorar';

  @override
  String get homeTabFilms => 'Films';

  @override
  String get homePopularTakesTitle => 'Opiniones populares';

  @override
  String get homeTrendingTopicsTitle => 'Temas del momento';

  @override
  String get homeTrendingEmpty =>
      'Todavía no hay preguntas ni debates esta semana.';

  @override
  String get homeLatestArticlesTitle => 'Últimos artículos';

  @override
  String get homeUpcomingThisMonthTitle => 'Próximas películas';

  @override
  String upcomingNotOutYet(String title, String date) {
    return '$title aún no se ha estrenado. Sale el $date.';
  }

  @override
  String get homePopularThisWeekTitle => 'Películas populares';

  @override
  String get homeFriendsFilmsTitle => 'Populares entre amigos';

  @override
  String get homeFriendsReviewsTitle => 'Últimas opiniones de tus amigos';

  @override
  String get homeMyTakesTitle => 'Mis opiniones';

  @override
  String get homeComingSoon => 'Próximamente';

  @override
  String get homeInboxTitle => 'Mensajes';

  @override
  String get homeInboxSoonTitle => 'En construcción';

  @override
  String get homeInboxSoonBody =>
      'Pronto verás aquí los mensajes con tus amigos.';

  @override
  String get homeFriendsReviewsEmpty =>
      'Tus amigos aún no han publicado ninguna opinión.';

  @override
  String get homeMyTakesEmpty => 'Aún no has compartido ninguna opinión.';

  @override
  String get homeUnderConstruction => 'This section is under construction.';

  @override
  String get exploreSkipStamp => 'SKIP';

  @override
  String get exploreOpenStamp => 'OPEN';

  @override
  String get exploreCaughtUp => 'Estás al día';

  @override
  String get exploreReviewButton => 'Take';

  @override
  String get exploreSubtitle =>
      'Discover takes, conversations and questions about films.';

  @override
  String get createSceneMovieHint =>
      'Your scene appears in that movie\'s discussion.';

  @override
  String get createPollQuestionHint => '¿Qué quieres preguntar?';

  @override
  String get exploreFilterAll => 'Todo';

  @override
  String get exploreFilterConversations => 'Conversations';

  @override
  String get exploreFilterPolls => 'Encuestas';

  @override
  String get exploreFilterScenes => 'Escenas';

  @override
  String get exploreFilterQuestions => 'Preguntas';

  @override
  String get exploreFilterReviews => 'Opiniones';

  @override
  String get exploreSpoilerReveal => 'Toca para verlo';

  @override
  String get topicTagPoll => 'Encuesta';

  @override
  String get topicTagScene => 'Escena';

  @override
  String get topicSpoilerLabel => 'Contiene spoilers';

  @override
  String get pollVoteHint => 'Toca una respuesta para votar';

  @override
  String get pollChangeVoteHint => 'Tap another option to change your vote';

  @override
  String pollVoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votos',
      one: '1 voto',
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
  String get createWritePollTitle => 'Escribe la pregunta de tu encuesta';

  @override
  String get createPollOptionsTitle => 'Añade las respuestas';

  @override
  String get createPollOptionsHint =>
      'Ofrece de 2 a 4 respuestas. Cada persona elige una.';

  @override
  String createPollOptionLabel(int number) {
    return 'Respuesta $number';
  }

  @override
  String get createPollAddOption => 'Añadir respuesta';

  @override
  String get createPollRemoveOption => 'Quitar respuesta';

  @override
  String get createSceneTitle => 'Describe la escena';

  @override
  String get createSceneNameLabel => 'Escena';

  @override
  String get createSceneNameHint => 'La sala de interrogatorios';

  @override
  String get createSceneTimecodeLabel => 'Minuto (opcional)';

  @override
  String get createSceneTimecodeHint => '1 h 12 min';

  @override
  String get createSceneExplainLabel => 'Por qué funciona';

  @override
  String get createSceneExplainHint => 'Di qué hace especial este momento';

  @override
  String exploreRepliesButton(int count) {
    return 'View all $count replies';
  }

  @override
  String exploreViewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver las $count respuestas',
      one: 'Ver 1 respuesta',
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
      other: '$count respuestas',
      one: '1 respuesta',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoRepliesYet => 'Aún no hay respuestas';

  @override
  String get exploreBeFirstRespond => 'Responde antes que nadie';

  @override
  String exploreReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respuestas',
      one: '1 respuesta',
      zero: 'Respuestas',
    );
    return '$_temp0';
  }

  @override
  String get exploreSortTop => 'Destacadas';

  @override
  String get exploreSortNewest => 'Recientes';

  @override
  String get exploreWriteReply => 'Escribe una respuesta…';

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
  String get exploreThanksVoting => 'Gracias por votar';

  @override
  String get exploreJoinConversation => 'Join the conversation';

  @override
  String get homeCollectionsResizeLabel => 'Resize collections';

  @override
  String get homeFeedTitle => 'Takes From Your Collections';

  @override
  String get homeFeedEmpty =>
      'Aún no hay opiniones sobre las películas de tus colecciones.';

  @override
  String get homeFeedShowAsRow => 'Show as row';

  @override
  String get homeFeedShowAsColumn => 'Show as column';

  @override
  String get homeQuickActionsLabel => 'Quick actions';

  @override
  String get homeQuickActionSearch => 'Buscar';

  @override
  String get homeQuickActionAddFilm => 'Add film';

  @override
  String get homeWatchedTitle => 'Vistas';

  @override
  String get homeWatchlistTitle => 'Por ver';

  @override
  String get homePopularTitle => 'Populares entre amigos';

  @override
  String homeFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count películas',
      one: '1 película',
    );
    return '$_temp0';
  }

  @override
  String homeAddTileLabel(String section) {
    return 'Añadir a $section';
  }

  @override
  String homeFilmTileSemantics(String title, String section) {
    return '$title, $section';
  }

  @override
  String homeRemoveFilm(String title) {
    return 'Quitar $title';
  }

  @override
  String get homeSectionEmptyTitle => 'Aún no hay nada aquí';

  @override
  String get homeSectionEmptyAction => 'Añadir una película';

  @override
  String get homeSectionErrorTitle => 'No se pudo cargar esta lista';

  @override
  String get homeSectionErrorRetry => 'Reintentar';

  @override
  String homeRemovedSnackbar(String title) {
    return 'Removed $title';
  }

  @override
  String get homeUndo => 'Deshacer';

  @override
  String get homeTop5FullSnackbar =>
      'Tu Top 5 está completo. Quita antes una película.';

  @override
  String get homeGenericErrorSnackbar => 'Algo ha fallado. Inténtalo de nuevo.';

  @override
  String get findTitleTop5 => 'Añadir al Top 5';

  @override
  String get findTitleWatched => 'Añadir a Vistas';

  @override
  String get findTitleWatchlist => 'Añadir a Por ver';

  @override
  String get findTitleSearch => 'Find a film';

  @override
  String get findBodySearch => 'All films';

  @override
  String get findSearchHint => 'Nombre de la película…';

  @override
  String get findSearchClear => 'Borrar búsqueda';

  @override
  String get findSearchSubmit => 'Search';

  @override
  String get findMinCharsTitle => 'Sigue escribiendo';

  @override
  String get findMinCharsBody => 'Escribe al menos 2 caracteres para buscar.';

  @override
  String get findLoadingTitle => 'Searching films…';

  @override
  String findEmptyTitle(String query) {
    return 'Sin resultados para «$query»';
  }

  @override
  String get findEmptyTip1 => 'Revisa la ortografía o prueba con otro título.';

  @override
  String get findEmptyTip2 =>
      'Prueba con una palabra más corta o el nombre del director.';

  @override
  String get findErrorTitle => 'Ahora no se puede buscar';

  @override
  String get findErrorRetry => 'Reintentar';

  @override
  String get findOfflineTitle => 'Estás sin conexión';

  @override
  String get findOfflineBody => 'Sin conexión no se puede buscar ni añadir.';

  @override
  String get findNoMoreResults => 'No hay más resultados';

  @override
  String get findLoadMore => 'Cargar más';

  @override
  String get findRecentTitle => 'Búsquedas recientes';

  @override
  String get findRecentClear => 'Borrar';

  @override
  String get findRecentSwipeDelete => 'Quitar búsqueda reciente';

  @override
  String get findRecentEmpty => 'No recent searches yet.';

  @override
  String get findDirectedBy => 'Dirigida por';

  @override
  String get findGenreChip => 'Genre';

  @override
  String get findAddToTop5 => 'Añadir al Top 5';

  @override
  String get findAddToWatched => 'Añadir a Vistas';

  @override
  String get findAddToWatchlist => 'Añadir a Por ver';

  @override
  String findResultSemantics(
      String title, String year, String director, String action) {
    return '$title, $year, dirigida por $director. $action';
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
    return 'Añadida a $target';
  }

  @override
  String get findUndo => 'Deshacer';

  @override
  String findRemovedSnackbar(String target) {
    return 'Quitada de $target';
  }

  @override
  String get collectionToastRemovedLabel => 'Quitada';

  @override
  String get findMovedToWatched => 'Movida a Vistas';

  @override
  String findReplaceSlotTitle(String current) {
    return '¿Reemplazar $current?';
  }

  @override
  String findReplaceSlotBody(String current, String replacement) {
    return 'Este puesto ya lo ocupa $current. ¿Reemplazarla por $replacement?';
  }

  @override
  String get findReplace => 'Reemplazar';

  @override
  String get findCancel => 'Cancelar';

  @override
  String get findTop5FullTitle => 'El Top 5 está completo';

  @override
  String get findTop5FullBody => 'Remove a film before adding to your Top 5.';

  @override
  String get findAlreadyWatchedTitle => 'Ya vista';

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
  String get findGenericErrorTitle => 'Algo ha fallado';

  @override
  String get findGenericErrorBody => 'Please try again.';

  @override
  String get findDetailsErrorTitle => 'No se pudo cargar la película';

  @override
  String get findDetailsRetry => 'Retry';

  @override
  String get findDetailsCast => 'Cast';

  @override
  String get findDetailsOverview => 'Sinopsis';

  @override
  String findDetailsRuntime(int minutes) {
    return '$minutes min';
  }

  @override
  String findDetailsVote(String value) {
    return '$value estrellas';
  }

  @override
  String get findWatchNow => 'Watch now';

  @override
  String get findAttribution =>
      'Film data and posters via TMDB. Streaming availability via JustWatch.';

  @override
  String get overviewBack => 'Atrás';

  @override
  String overviewRating(String value) {
    return '$value / 10';
  }

  @override
  String get overviewNoRating => 'No rating yet';

  @override
  String get overviewWhereToWatch => '¿Dónde verla?';

  @override
  String get overviewNoStreaming => 'No se encontró en ninguna plataforma';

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
  String get overviewActivityTitle => 'Actividad de tus amigos';

  @override
  String get overviewWantsToWatch => 'Wants to watch';

  @override
  String get overviewNoFriendActivity => 'Tus amigos aún no tienen actividad.';

  @override
  String get overviewShowMore => 'más';

  @override
  String get overviewShowLess => 'menos';

  @override
  String get overviewReviewsTitle => 'Takes';

  @override
  String get overviewAddReviewHint => 'Add a take...';

  @override
  String get overviewYourReview => 'Your Take';

  @override
  String get overviewFriendsReviews => 'Opiniones de amigos';

  @override
  String get overviewPopularReviews => 'Popular Takes';

  @override
  String get overviewSeeAll => 'Ver todo';

  @override
  String get reviewTrustedLabel => 'de gente de confianza';

  @override
  String reviewEveryoneTogether(String value) {
    return 'Todos juntos: $value';
  }

  @override
  String get reviewMostFelt => 'Lo más sentido:';

  @override
  String get reviewWhatIsTrusted => '¿Qué es «de confianza»?';

  @override
  String get reviewTrustedNote =>
      'La confianza se gana cuando a los demás les parecen bien argumentadas tus opiniones. Esos votos cuentan un poco más, para que el resultado sea justo.';

  @override
  String get reviewReactionTitle => '¿Qué te hizo sentir?';

  @override
  String get reviewReactionHint => 'Toca lo que mejor encaje.';

  @override
  String get reviewReactionLoved => 'Me encantó';

  @override
  String get reviewReactionFeelGood => 'Reconfortante';

  @override
  String get reviewReactionThrilling => 'Emocionante';

  @override
  String get reviewReactionScary => 'Aterradora';

  @override
  String get reviewReactionDisturbing => 'Perturbadora';

  @override
  String get reviewReactionBlewMind => 'Alucinante';

  @override
  String get reviewReactionMadeCry => 'Conmovedora';

  @override
  String get reviewReactionMadeLaugh => 'Divertida';

  @override
  String get reviewReactionBored => 'Aburrida';

  @override
  String get reviewReactionDisappointed => 'Decepcionante';

  @override
  String get reviewReactionMadeThink => 'Hace pensar';

  @override
  String get reviewReactionMasterpiece => 'Obra maestra';

  @override
  String get reviewReactionTapToReact => 'Toca para reaccionar';

  @override
  String get reviewReactionChange => 'Cambiar';

  @override
  String get reviewReactionPickOne => 'Elige una';

  @override
  String get reviewReactionClose => 'Cerrar';

  @override
  String get reviewWhyPrompt => '¿Quieres contar por qué? Es opcional.';

  @override
  String get reviewWhyHint => '¿Qué se te quedó grabado?';

  @override
  String get reviewShare => 'Compartir';

  @override
  String get reviewNoThanks => 'No, gracias';

  @override
  String get reviewSharedThanks => '¡Gracias por compartir tu opinión!';

  @override
  String get reviewCountedThanks => '¡Gracias! Tu reacción cuenta.';

  @override
  String get reviewReactionFailed =>
      'No se pudo guardar tu reacción. Inténtalo de nuevo.';

  @override
  String get reviewSummaryFailed => 'No se pudieron cargar las reacciones.';

  @override
  String get reviewDetailTitle => 'Opinión';

  @override
  String get reviewTakesTitle => 'Lo que dice la gente';

  @override
  String get reviewTakesHint => 'Opiniones breves de otras personas.';

  @override
  String get reviewMostHelpful => 'Opinión más útil';

  @override
  String get sageNavUnread => 'Tiene mensajes sin leer';

  @override
  String get sageNavCloseMenu => 'Close menu';

  @override
  String get reviewWriterBadge => 'Autor';

  @override
  String reviewCommentsButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comentarios $count',
      zero: 'Comentar',
    );
    return '$_temp0';
  }

  @override
  String get reviewCommentHint => 'Añade un comentario';

  @override
  String get reviewSend => 'Enviar';

  @override
  String get reviewCommentsFailed => 'No se pudieron cargar los comentarios.';

  @override
  String get reviewCommentFailed =>
      'No se pudo publicar el comentario. Inténtalo de nuevo.';

  @override
  String get reviewReply => 'Responder';

  @override
  String reviewReplyingTo(String name) {
    return 'Respondiendo a $name';
  }

  @override
  String get reviewCancelReply => 'Cancelar respuesta';

  @override
  String reviewShowReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count respuestas',
      one: 'Mostrar 1 respuesta',
    );
    return '$_temp0';
  }

  @override
  String get reviewViewAllReplies => 'Ver todas las respuestas';

  @override
  String get reviewHideReplies => 'Ocultar respuestas';

  @override
  String get reviewTimeJustNow => 'Ahora mismo';

  @override
  String reviewTimeMinutes(int count) {
    return 'hace $count min';
  }

  @override
  String reviewTimeHours(int count) {
    return 'hace $count h';
  }

  @override
  String reviewTimeDays(int count) {
    return 'hace $count d';
  }

  @override
  String get reviewVoteChangedMyMind => 'Me hizo cambiar de opinión';

  @override
  String get reviewVoteWellArgued => 'Well argued';

  @override
  String get reviewVoteDisagreeFair => 'No coincido, pero es justo';

  @override
  String get reviewVoteFailed =>
      'No se pudo cambiar el voto. Inténtalo de nuevo.';

  @override
  String get reviewTakeFailed => 'No se pudo publicar. Inténtalo de nuevo.';

  @override
  String get reviewTakesEmpty => 'Aún no hay opiniones aquí.';

  @override
  String get reviewTakesFailed => 'No se pudieron cargar las opiniones.';

  @override
  String get reviewRetry => 'Intentar de nuevo';

  @override
  String overviewReviewBy(String name, String date) {
    return 'Opinión de $name del $date';
  }

  @override
  String get homeOpenProfile => 'Open profile';

  @override
  String get profileBack => 'Atrás';

  @override
  String get profileSearchTooltip => 'Search';

  @override
  String get profileMoreTooltip => 'Más opciones';

  @override
  String get profileLogout => 'Cerrar sesión';

  @override
  String get profileFollowers => 'Seguidores';

  @override
  String get profileFollowing => 'Siguiendo';

  @override
  String get profileBioHint => 'Edit your bio…';

  @override
  String get profileChat => 'Chat';

  @override
  String get profileFollow => 'Seguir';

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
  String get profileStatReviews => 'Opiniones';

  @override
  String profileTakesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'opiniones',
      one: 'opinión',
    );
    return '$_temp0';
  }

  @override
  String get profileBlockTitle => '¿Quieres bloquear a esta persona?';

  @override
  String get profileBlockReasonHint => '¿Por qué?…';

  @override
  String get profileBlockYes => 'Sí';

  @override
  String get profileBlockNo => 'No';

  @override
  String get profileErrorTitle => 'No pudimos cargar tu perfil.';

  @override
  String get profileRetry => 'Intentar de nuevo';

  @override
  String get profileLanguageButton => 'Manage languages';

  @override
  String get profileLanguageDialogTitle => 'Idioma de la app';

  @override
  String get profileLanguageSystem => 'El del sistema';

  @override
  String get profileThemeButton => 'Appearance';

  @override
  String get profileThemeDialogTitle => 'Apariencia';

  @override
  String get profileThemeSystem => 'Igual que el sistema';

  @override
  String get profileThemeLight => 'Claro';

  @override
  String get profileThemeDark => 'Oscuro';

  @override
  String onboardingStepCounter(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingSkip => 'Omitir por ahora';

  @override
  String get onboardingSaveFailed =>
      'No se pudo guardar. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get onboardingTop5Title => 'Elige tus 5 películas favoritas';

  @override
  String get onboardingTop5Body =>
      'Tus películas favoritas, lo primero de tu perfil.';

  @override
  String onboardingTop5Progress(int count) {
    return '$count de 5 elegidas';
  }

  @override
  String get profileNotificationsTooltip => 'Notifications';

  @override
  String get profileEditPhoto => 'Editar foto';

  @override
  String get profileEditCover => 'Editar portada';

  @override
  String get profileEditBio => 'Editar biografía';

  @override
  String get profileEditBioTitle => 'Edit your bio';

  @override
  String get profileSave => 'Guardar';

  @override
  String get profileCancel => 'Cancelar';

  @override
  String get profileSaveFailed => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get profileNoConnections => 'Aún no hay nadie aquí.';

  @override
  String get friendAdd => 'Seguir';

  @override
  String get friendCancelRequest => 'Dejar de seguir';

  @override
  String get friendAccept => 'Seguir también';

  @override
  String get friendDecline => 'Quitar';

  @override
  String get friendFriends => 'Amigos';

  @override
  String get friendRequestSent => 'Solicitud de amistad enviada.';

  @override
  String get friendActionFailed => 'No se pudo cambiar. Inténtalo de nuevo.';

  @override
  String get friendRequestGone => 'Esta solicitud ya no está disponible.';

  @override
  String get friendAlreadyConnected =>
      'Ya sois amigos o hay una solicitud pendiente.';

  @override
  String get searchPeopleTitle => 'Encontrar gente';

  @override
  String get searchPeopleResults => 'Resultados';

  @override
  String get searchPeopleHint => 'Buscar por nombre de usuario';

  @override
  String get searchPeopleMinChars => 'Escribe al menos 2 caracteres.';

  @override
  String get searchPeopleEmpty => 'No se encontró a nadie.';

  @override
  String get searchPeopleFailed =>
      'Ahora no se puede buscar. Inténtalo de nuevo.';

  @override
  String get suggestMovieAction => 'Recomendar una película';

  @override
  String get suggestionTitle => 'Recomendar una película';

  @override
  String get suggestionSearchHint => 'Busca el título de una película';

  @override
  String get suggestionSearchMinChars => 'Escribe al menos 2 caracteres.';

  @override
  String get suggestionSearchEmpty => 'No se encontraron películas.';

  @override
  String get suggestionSearchFailed =>
      'Ahora no se puede buscar. Inténtalo de nuevo.';

  @override
  String get suggestionMovieSection => 'Película';

  @override
  String get suggestionPickMovie => 'Elige una película para recomendar.';

  @override
  String get suggestionChangeMovie => 'Cambiar película';

  @override
  String get suggestionRecipientsSection => 'Enviar a';

  @override
  String get suggestionSelectAll => 'Seleccionar todo';

  @override
  String get suggestionNoFriends =>
      'Añade amigos primero para enviarles recomendaciones.';

  @override
  String get suggestionFriendsFailed => 'No se pudieron cargar tus amigos.';

  @override
  String get suggestionCommentHint => 'Añade un comentario (opcional)';

  @override
  String get suggestionSend => 'Enviar recomendación';

  @override
  String get suggestionSent => 'Recomendación enviada.';

  @override
  String get suggestionFailed =>
      'No se pudo enviar la recomendación. Inténtalo de nuevo.';

  @override
  String get suggestionNotFriends =>
      'Solo puedes recomendar películas a tus amigos. Cambia la selección e inténtalo de nuevo.';

  @override
  String get notificationsTitle => 'Notificaciones';

  @override
  String get notificationsFailed => 'No se pudieron cargar las notificaciones.';

  @override
  String notificationFriendRequest(String name) {
    return '$name te sigue';
  }

  @override
  String notificationFriendAccepted(String name) {
    return '$name también te sigue';
  }

  @override
  String get angelBirdQuestion =>
      '¿Te apetece debatir sobre una de tus 5 películas favoritas? A la comunidad de BFilm le encantaría conocer tu opinión.';

  @override
  String get angelBirdYes => 'Sí, a debatir';

  @override
  String get angelBirdNotNow => 'Ahora no';

  @override
  String get angelBirdPickFilm => 'Elige una película para debatir';

  @override
  String get angelBirdEmptyTop5 =>
      'Tu Top 5 está vacío. Añade cinco películas para empezar un debate.';

  @override
  String get angelBirdLoadFailed => 'No se pudo cargar tu Top 5.';

  @override
  String get angelBirdRetry => 'Intentar de nuevo';

  @override
  String get angelBirdReviewQuestion =>
      '¿Quieres abrir un debate sobre esta opinión? Elige a alguien de la conversación.';

  @override
  String get angelBirdPickPerson => '¿Con quién quieres debatir?';

  @override
  String get angelBirdNoPeople =>
      'Aún no hay nadie con quien debatir. Espera a que alguien comente.';

  @override
  String get angelBirdPeopleFailed =>
      'No se pudo cargar la gente de esta opinión.';

  @override
  String debateWaitingTitle(String name) {
    return 'Esperando a $name';
  }

  @override
  String debateWaitingBody(String name) {
    return 'Tu invitación está enviada. El debate empieza en cuanto $name acepte.';
  }

  @override
  String debateDeclined(String name) {
    return '$name no puede debatir ahora. Prueba con otra persona de la conversación.';
  }

  @override
  String get debateInviteFailed =>
      'No se pudo enviar tu invitación. Inténtalo de nuevo.';

  @override
  String get debateLoadFailed =>
      'No se pudieron cargar las preguntas. Inténtalo de nuevo.';

  @override
  String get debateSubmitFailed =>
      'No se pudieron enviar tus respuestas. Inténtalo de nuevo.';

  @override
  String get debateRetry => 'Intentar de nuevo';

  @override
  String get debateCancel => 'Cancelar';

  @override
  String get debateDone => 'Listo';

  @override
  String debateVsTitle(String name) {
    return 'Tú contra $name';
  }

  @override
  String debateQuestionCounter(int current, int total) {
    return 'Pregunta $current de $total';
  }

  @override
  String get debateResultWon => '¡Has ganado el debate!';

  @override
  String debateResultLost(String name) {
    return '$name ha ganado esta ronda.';
  }

  @override
  String get debateResultTied => 'Es un empate.';

  @override
  String debateScoreLine(int mine, String name, int theirs) {
    return 'Tú $mine · $name $theirs';
  }

  @override
  String debateSagePointsWon(int points) {
    return '+$points puntos BFilm';
  }

  @override
  String debateSagePointsLost(int points, String name) {
    return '$points puntos BFilm para $name.';
  }

  @override
  String get authSignIn => 'Iniciar sesión';

  @override
  String get authEmail => 'Correo electrónico';

  @override
  String get authPassword => 'Contraseña';

  @override
  String get authForgotPassword => '¿Has olvidado la contraseña?';

  @override
  String get authNoAccountPrompt => '¿No tienes cuenta?';

  @override
  String get authSignUp => 'Registrarse';

  @override
  String get authCreateAccount => 'Crear cuenta';

  @override
  String get authUsername => 'Nombre de usuario';

  @override
  String get authHaveAccountPrompt => '¿Ya tienes cuenta?';

  @override
  String get authEmailRequired => 'Escribe tu correo electrónico';

  @override
  String get authEmailInvalid => 'Escribe un correo electrónico válido';

  @override
  String get authPasswordRequired => 'Escribe tu contraseña';

  @override
  String get authPasswordTooShort =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get authUsernameRequired => 'Escribe un nombre de usuario';

  @override
  String get authUsernameTooShort =>
      'El nombre de usuario debe tener al menos 6 caracteres';

  @override
  String get authHidePassword => 'Ocultar contraseña';

  @override
  String get authShowPassword => 'Mostrar contraseña';

  @override
  String get authOr => 'o';

  @override
  String get authContinueWithApple => 'Continuar con Apple';

  @override
  String get authContinueWithGoogle => 'Continuar con Google';

  @override
  String get authContinueWithReddit => 'Continuar con Reddit';

  @override
  String get authWelcomeBack => 'Te damos la bienvenida';

  @override
  String get authSignInSubtitle =>
      'Inicia sesión para seguir donde lo dejaste.';

  @override
  String get authCreateAccountSubtitle =>
      'Únete a la comunidad y comparte tus opiniones.';

  @override
  String get authMinLengthHint => 'Al menos 6 caracteres';

  @override
  String get authErrorInvalidCredentials =>
      'Correo o contraseña incorrectos. Inténtalo de nuevo.';

  @override
  String get authErrorRegisterFailed =>
      'No se pudo crear tu cuenta. Inténtalo de nuevo.';

  @override
  String get authErrorNetwork =>
      'No se pudo conectar con el servidor. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get authCaptchaPrompt =>
      'Confirma que eres una persona para continuar.';

  @override
  String get authErrorCaptcha =>
      'La comprobación de seguridad no funcionó. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get authErrorGoogle =>
      'No se pudo iniciar sesión con Google. Inténtalo de nuevo.';

  @override
  String get authErrorWrongPassword =>
      'Contraseña incorrecta. Inténtalo de nuevo.';

  @override
  String get authConnectGoogleTitle => 'Conectar Google';

  @override
  String get authConnectGoogleBody =>
      'Ya tienes una cuenta de BFilm con este correo. Escribe su contraseña una vez para entrar con Google a partir de ahora.';

  @override
  String get authConnectGoogleAction => 'Conectar';

  @override
  String get appWindowTitle => 'BFilm';

  @override
  String get navHome => 'Inicio';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navChallenges => 'Retos';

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
    return 'Abrir el perfil de $name';
  }

  @override
  String get authPromoLabel => 'Lo que puedes hacer en BFilm';

  @override
  String get authPromoPause => 'Pausar la animación';

  @override
  String get authPromoPlay => 'Reproducir la animación';

  @override
  String get authPromoTop5 => 'Crea tu Top 5';

  @override
  String get authPromoTop5Body =>
      'Elige tus cinco películas favoritas. Son lo primero de tu perfil.';

  @override
  String get authPromoCollections => 'Cada película en su sitio';

  @override
  String get authPromoCollectionsBody =>
      'Guarda lo que quieres ver. Cuando la hayas visto, pasa a Vistas.';

  @override
  String get authPromoChallenge => 'Compite con amigos en un reto';

  @override
  String get authPromoChallengeBody =>
      'Elige varias películas e invita a tus amigos, o ábrelo a todo el mundo.';

  @override
  String get authPromoTake => '¿Acabas de verla? Publica tu opinión';

  @override
  String get authPromoTakeBody => 'Di qué se te quedó y qué te hizo sentir.';

  @override
  String get authPromoChat => 'Habladlo juntos';

  @override
  String get authPromoChatBody =>
      'Escribe a amigos o grupos y comparte opiniones y temas en el chat.';

  @override
  String get authSlideshowPause => 'Pausar las fotos';

  @override
  String get authSlideshowPlay => 'Reproducir las fotos';

  @override
  String get findActionAdd => 'Añadir';

  @override
  String get findActionAdded => 'Añadida';

  @override
  String get reviewTranslate => 'Traducir';

  @override
  String get reviewShowOriginal => 'Ver original';

  @override
  String get reviewTranslateFailed => 'Ahora no se puede traducir.';

  @override
  String reviewQuote(String body) {
    return '«$body»';
  }

  @override
  String get exploreCreateButton => 'Create';

  @override
  String get topicCreateTitle => 'Create topic';

  @override
  String get createPostTitle => 'Crear publicación';

  @override
  String get createYou => 'Tú';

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
  String get topicSearchHint => 'Buscar películas';

  @override
  String get topicNoResults => 'No se encontraron películas';

  @override
  String get topicChangeMovie => 'Cambiar';

  @override
  String get topicTypeLabel => 'Type';

  @override
  String get topicTagReview => 'Opinión';

  @override
  String get topicTagQuestion => 'Pregunta';

  @override
  String get topicTagDiscussion => 'Debate';

  @override
  String get topicReviewHint =>
      'Takes are about one movie and need how it made you feel.';

  @override
  String get topicBodyHint => 'Escribe tu opinión, pregunta o debate';

  @override
  String get topicPostButton => 'Publicar';

  @override
  String get topicPostFailed => 'No se pudo publicar. Inténtalo de nuevo.';

  @override
  String get topicSearchFailed => 'La búsqueda ha fallado. Inténtalo de nuevo.';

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
  String get createWriteReviewTitle => 'Escribe tu opinión';

  @override
  String get createWriteQuestionTitle => 'Escribe tu pregunta';

  @override
  String get createWriteDiscussionTitle => 'Empieza el debate';

  @override
  String get createReviewMovieTitle => 'Which movie is it about?';

  @override
  String get createReviewMovieHint =>
      'Your take appears on that movie\'s page.';

  @override
  String get createFeelTitle => '¿Qué te hizo sentir?';

  @override
  String get createFeelHint => 'Elige una reacción. Aparece con tu opinión.';

  @override
  String get createSubjectTitle => '¿De qué trata?';

  @override
  String get createSubjectMovie => 'De una película';

  @override
  String get createSubjectPhoto => 'De una foto';

  @override
  String get createAddPhoto => 'Elegir una foto';

  @override
  String get createChangePhoto => 'Cambiar foto';

  @override
  String get createPhotoFailed =>
      'No se pudieron abrir tus fotos. Inténtalo de nuevo.';

  @override
  String get createNext => 'Siguiente';

  @override
  String get leaderboardTabLabel => 'Clasificación';

  @override
  String get leaderboardTitle => 'Mejores críticos';

  @override
  String get leaderboardSubtitle => 'Según las reacciones a sus opiniones';

  @override
  String get leaderboardHowItWorks => 'Cómo funciona';

  @override
  String get leaderboardPeriodWeek => 'Esta semana';

  @override
  String get leaderboardPeriodMonth => 'Este mes';

  @override
  String get leaderboardPeriodAll => 'Desde siempre';

  @override
  String get leaderboardReactionsLabel => 'reactions';

  @override
  String leaderboardReactionsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'reacciones',
      one: 'reacción',
    );
    return '$_temp0';
  }

  @override
  String leaderboardReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opiniones',
      one: '1 opinión',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardYouSuffix => '(tú)';

  @override
  String get leaderboardEmpty => 'Aún no hay reacciones en este periodo.';

  @override
  String get leaderboardLoadFailed => 'No pudimos cargar la clasificación.';

  @override
  String get leaderboardRetry => 'Intentar de nuevo';

  @override
  String get howRankingTitle => 'Cómo funciona la clasificación';

  @override
  String get howStep1Title => 'Escribe una opinión';

  @override
  String get howStep1Body =>
      'Comparte tu opinión sobre cualquier película. Aparece en Explorar y en Amigos.';

  @override
  String get howStep2Title => 'Consigue reacciones';

  @override
  String get howStep2Body =>
      'La gente reacciona a tu opinión. Cada reacción vale un punto.';

  @override
  String get howStep3Title => 'Sube puestos';

  @override
  String get howStep3Body =>
      'Quien más reacciones tenga en el periodo sube al podio.';

  @override
  String get howNoteReset =>
      'La semana empieza de cero cada lunes a las 00:00. El mes y el total siguen contando.';

  @override
  String get howNoteOncePerReview =>
      'Cada persona puede reaccionar una vez por opinión. Reaccionar a la tuya no cuenta.';

  @override
  String get howNoteTie =>
      'En caso de empate, va primero quien llegó antes a esa cifra.';

  @override
  String get badgeWellArguedTitle => 'Bien argumentado';

  @override
  String get badgeChangedMindTitle => 'Me hizo cambiar de opinión';

  @override
  String get badgeDisagreeTitle => 'No coincido, pero es justo';

  @override
  String get profileStatComments => 'Comentarios';

  @override
  String get profileStatReactions => 'Reacciones';

  @override
  String get topicDetailTitle => 'Topic';

  @override
  String topicCommentsHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comentarios',
      one: '1 comentario',
      zero: 'Aún no hay comentarios',
    );
    return '$_temp0';
  }

  @override
  String get topicAboutFilm => 'Sobre esta película';

  @override
  String get topicBeFirst => 'Responde antes que nadie.';

  @override
  String get authClose => 'Cerrar';

  @override
  String get authReasonSearch => 'Inicia sesión para buscar y añadir películas';

  @override
  String get authReasonProfile => 'Inicia sesión para abrir tu perfil';

  @override
  String get authReasonChallenges => 'Inicia sesión para unirte a retos';

  @override
  String get authReasonExplore =>
      'Inicia sesión para explorar opiniones y temas';

  @override
  String get authReasonNotifications =>
      'Inicia sesión para ver tus notificaciones';

  @override
  String get authReasonFilm =>
      'Inicia sesión para abrir la ficha de la película';

  @override
  String get authReasonHome =>
      'Inicia sesión para ver tus películas, amigos y opiniones';

  @override
  String get authGuestPromptTitle =>
      'Inicia sesión para ver tus películas y amigos';

  @override
  String get authGuestPromptBody =>
      'Los estrenos y las noticias están abiertos a todos. Inicia sesión para crear tus listas y unirte a la conversación.';

  @override
  String get browseSectionDiscover => 'Descubrir';

  @override
  String get browseTopTakes => 'Las 100 mejores opiniones';

  @override
  String get browsePopularFilms => 'Películas más populares';

  @override
  String get browseByYear => 'Explorar por año';

  @override
  String get browseByStreaming => 'Explorar por plataforma';

  @override
  String get browseSectionTopics => 'Temas más populares';

  @override
  String get browsePolls => 'Encuestas';

  @override
  String get browseConversations => 'Conversaciones';

  @override
  String get browseScenes => 'Escenas';

  @override
  String get browseQuestions => 'Preguntas';

  @override
  String get browseSectionFilmSage => 'BFilm';

  @override
  String get browseNewHere => '¿Es tu primera vez?';

  @override
  String get browseSocialMedia => 'Redes sociales';

  @override
  String get browseFollowUs => 'Síguenos';

  @override
  String get browseGifts => 'Regalos';

  @override
  String get browseContact => 'Contacto';

  @override
  String get browseTerms => 'Condiciones de uso / Normas de la comunidad';

  @override
  String get browseYearsTitle => 'Elige un año';

  @override
  String browseDecade(String decade) {
    return 'Década de $decade';
  }

  @override
  String get browseServicesTitle => 'Elige una plataforma';

  @override
  String get browseServicesEmpty => 'No hay plataformas disponibles.';

  @override
  String get browseFilmsEmpty => 'Aún no hay películas aquí.';

  @override
  String get browseTakesEmpty => 'Aún no se ha publicado nada aquí.';

  @override
  String get browseComingSoonTitle => 'Próximamente';

  @override
  String get browseComingSoonBody =>
      'Todavía estamos trabajando en esta página. Vuelve pronto.';

  @override
  String get browseByGenre => 'Explorar por género';

  @override
  String get browseByCountry => 'Explorar por país';

  @override
  String get browseByLanguage => 'Explorar por idioma';

  @override
  String get browseGenresTitle => 'Elige un género';

  @override
  String get browseCountriesTitle => 'Elige un país';

  @override
  String get browseCountriesHint =>
      'Películas populares en las plataformas de cada país.';

  @override
  String browseStreamingIn(String country) {
    return 'En plataformas en $country';
  }

  @override
  String get browseLanguagesTitle => 'Elige un idioma';

  @override
  String get browsePickEmpty => 'Ahora no hay nada que elegir.';

  @override
  String get browseLanguageEn => 'Inglés';

  @override
  String get browseLanguageFr => 'Francés';

  @override
  String get browseLanguageEs => 'Español';

  @override
  String get browseLanguageIt => 'Italiano';

  @override
  String get browseLanguageDe => 'Alemán';

  @override
  String get browseLanguagePt => 'Portugués';

  @override
  String get browseLanguageRu => 'Ruso';

  @override
  String get browseLanguageAr => 'Árabe';

  @override
  String get browseLanguageTr => 'Turco';

  @override
  String get browseLanguageHi => 'Hindi';

  @override
  String get browseLanguageKo => 'Coreano';

  @override
  String get browseLanguageJa => 'Japonés';

  @override
  String get browseLanguageZh => 'Chino';

  @override
  String get browseLanguageSv => 'Sueco';

  @override
  String get overviewPlayTrailer => 'Tráiler';

  @override
  String get overviewTrailerUnavailable => 'No se pudo abrir el tráiler.';

  @override
  String get overviewLoading => 'Cargando…';

  @override
  String get overviewNoCastCrew =>
      'Aún no hay información del reparto ni del equipo.';

  @override
  String get overviewOfferStream => 'Suscripción';

  @override
  String get overviewOfferFree => 'Gratis';

  @override
  String get overviewOfferTvProvider => 'Con un operador de TV';

  @override
  String get overviewOfferRent => 'Alquilar';

  @override
  String get overviewOfferBuy => 'Comprar';

  @override
  String get overviewCloseTrailer => 'Cerrar tráiler';

  @override
  String get filmToWatch => 'Por ver';

  @override
  String get filmSimilar => 'Películas similares';

  @override
  String get filmRelated => 'Películas relacionadas';

  @override
  String get filmSuggest => 'Recomendar';

  @override
  String get filmListFailed =>
      'No se pudo cambiar tu lista. Inténtalo de nuevo.';

  @override
  String get filmExperience => 'Tu experiencia';

  @override
  String get filmFeelingsHint => 'Elige hasta 3';

  @override
  String filmFeelingsCount(String count) {
    return '$count de 3 elegidos';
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
      other: '$count personas más también',
      one: '1 persona más también',
      zero: 'nadie más por ahora',
    );
    return '$feeling: $_temp0';
  }

  @override
  String get feelingNoRoom =>
      'Tres como máximo. Toca uno de los tuyos para quitarlo.';

  @override
  String get feelingSayWhy => 'Di por qué';

  @override
  String get filmAudiencePositive => 'enjoyed it';

  @override
  String get filmYourTakeTitle => 'Tu opinión';

  @override
  String filmTakeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opiniones',
      one: '1 opinión',
    );
    return '$_temp0';
  }

  @override
  String get filmTopTake => 'Opinión candente';

  @override
  String filmShowMoreTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count opiniones más',
      one: 'Mostrar 1 opinión más',
    );
    return '$_temp0';
  }

  @override
  String get filmShowLessTakes => 'Mostrar menos';

  @override
  String get filmShareYourTake => 'Comparte tu opinión';

  @override
  String get filmAddTake => 'Add take';

  @override
  String overviewFriendStoryNew(String name, String feeling) {
    return '$name, novedad: $feeling';
  }

  @override
  String overviewFriendStorySeen(String name, String feeling) {
    return '$name: $feeling';
  }

  @override
  String filmPersonFeelings(String feelings) {
    return 'Sintió: $feelings';
  }

  @override
  String filmTakeComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comentarios',
      one: '1 comentario',
      zero: 'Sin comentarios',
    );
    return '$_temp0';
  }

  @override
  String get personBiography => 'Biografía';

  @override
  String get personFilmography => 'Películas';

  @override
  String get personHeight => 'Altura';

  @override
  String get personBorn => 'Nacimiento';

  @override
  String get personDied => 'Fallecimiento';

  @override
  String get personNoFilms => 'Aún no hay películas de esta persona.';

  @override
  String get personLoadFailed => 'No se pudo cargar la página de esta persona.';

  @override
  String personAsCharacter(String character) {
    return 'como $character';
  }

  @override
  String get createScrollDown => 'Bajar';

  @override
  String get reviewAlreadyShared => 'Ya compartiste esta opinión.';

  @override
  String get reviewNeedsFeeling =>
      'Elige primero qué te hizo sentir y luego comparte tu opinión.';

  @override
  String get reviewYourTake => 'Tu opinión, los demás reaccionan a ella';

  @override
  String get reviewBeFirstComment => 'Comenta esta opinión antes que nadie.';

  @override
  String get takeMenuTooltip => 'Más opciones';

  @override
  String get takeActionShare => 'Enviar a amigos';

  @override
  String get takeActionEdit => 'Editar';

  @override
  String get takeActionDelete => 'Eliminar';

  @override
  String get takeActionReport => 'Denunciar';

  @override
  String get takeEdited => 'editado';

  @override
  String get takeCancel => 'Cancelar';

  @override
  String get takeEditTitle => 'Editar tu opinión';

  @override
  String get takeEditSave => 'Guardar';

  @override
  String get takeEditSaved => 'Tu opinión se ha actualizado.';

  @override
  String get takeEditFailed =>
      'No se pudieron guardar los cambios. Inténtalo de nuevo.';

  @override
  String get takeDeleteTitle => '¿Eliminar esta opinión?';

  @override
  String get takeDeleteBody =>
      'Se eliminará para todos, junto con sus comentarios.';

  @override
  String get takeDeleted => 'Opinión eliminada.';

  @override
  String get takeDeleteFailed => 'No se pudo eliminar. Inténtalo de nuevo.';

  @override
  String get takeReportTitle => 'Denunciar esta opinión';

  @override
  String get takeReportHint =>
      '¿Por qué la denuncias? Solo los moderadores ven las denuncias.';

  @override
  String get takeReportSpam => 'Spam';

  @override
  String get takeReportHarassment => 'Acoso o intimidación';

  @override
  String get takeReportHate => 'Discurso de odio';

  @override
  String get takeReportSpoiler => 'Spoiler sin marcar';

  @override
  String get takeReportOther => 'Otro motivo';

  @override
  String get takeReportDetailsHint => 'Añade detalles (opcional)';

  @override
  String get takeReportSend => 'Enviar denuncia';

  @override
  String get takeReportThanks => 'Gracias. Nuestro equipo la revisará.';

  @override
  String get takeReportFailed =>
      'No se pudo enviar la denuncia. Inténtalo de nuevo.';

  @override
  String get takeShareTitle => 'Enviar a amigos';

  @override
  String get takeShareMessageHint => 'Añade un mensaje (opcional)';

  @override
  String get takeShareNoFriends => 'Añade amigos para enviarles opiniones.';

  @override
  String get takeShareFriendsFailed => 'No se pudieron cargar tus amigos.';

  @override
  String get takeShareFailed => 'No se pudo enviar. Inténtalo de nuevo.';

  @override
  String get notificationTakeGone => 'Esta opinión ya no está disponible.';

  @override
  String get mentionSuggestionsLabel => 'Mencionar a un amigo';

  @override
  String takeShareSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar a $count amigos',
      one: 'Enviar a 1 amigo',
      zero: 'Enviar',
    );
    return '$_temp0';
  }

  @override
  String takeShareSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviado a $count amigos',
      one: 'Enviado a 1 amigo',
    );
    return '$_temp0';
  }

  @override
  String notificationTakeShared(String name) {
    return '$name te ha enviado una opinión';
  }

  @override
  String get reviewVoteUp => 'A favor';

  @override
  String get reviewVoteDraw => 'Empate';

  @override
  String get reviewVoteDown => 'En contra';

  @override
  String storyTake(String film) {
    return 'Ha compartido una opinión sobre $film';
  }

  @override
  String storyQuestion(String film) {
    return 'Ha preguntado sobre $film';
  }

  @override
  String storyDiscussion(String film) {
    return 'Ha abierto un debate sobre $film';
  }

  @override
  String storyPoll(String film) {
    return 'Ha hecho una encuesta sobre $film';
  }

  @override
  String storyScene(String film) {
    return 'Ha compartido una escena de $film';
  }

  @override
  String storyComment(String film) {
    return 'Ha comentado una publicación sobre $film';
  }

  @override
  String get storyUnknownFilm => 'una película';

  @override
  String get storyOpen => 'Abrir';

  @override
  String get storyClose => 'Cerrar';

  @override
  String storyRingLabel(String name) {
    return 'Historia de $name';
  }

  @override
  String get storiesTitle => 'Historias de amigos';

  @override
  String get inboxUnreadFilter => 'No leídos';

  @override
  String get chatDraft => 'Borrador';

  @override
  String get chatNewMessages => 'Mensajes nuevos';

  @override
  String get chatSearchHere => 'Buscar en este chat';

  @override
  String get chatSearchPrevious => 'Resultado anterior';

  @override
  String get chatSearchNext => 'Resultado siguiente';

  @override
  String get chatToNewest => 'Ir al último mensaje';

  @override
  String get inboxSearch => 'Buscar';

  @override
  String get inboxSearchHint => 'Buscar conversaciones';

  @override
  String get inboxCloseSearch => 'Cerrar búsqueda';

  @override
  String get inboxUnreadOnly => 'Mostrar solo no leídos';

  @override
  String get inboxAddFriend => 'Añadir amigo';

  @override
  String get inboxCreate => 'Nuevo chat';

  @override
  String get inboxNewMessage => 'Mensaje nuevo';

  @override
  String get inboxCreateGroup => 'Crear un grupo';

  @override
  String get inboxAllChats => 'Todos los chats';

  @override
  String get inboxAllFilter => 'Todo';

  @override
  String get inboxGroupsFilter => 'Grupos';

  @override
  String get inboxEmptyTitle => 'Aún no hay conversaciones';

  @override
  String get inboxEmptyBody => 'Escribe a un amigo para empezar a chatear.';

  @override
  String get inboxNoResults => 'No se encontraron conversaciones';

  @override
  String get inboxLoadFailed => 'No se pudieron cargar tus mensajes.';

  @override
  String inboxYouSaid(String text) {
    return 'Tú: $text';
  }

  @override
  String get inboxNoMessagesYet => 'Aún no hay mensajes';

  @override
  String get inboxGroupName => 'Nombre del grupo';

  @override
  String get inboxPickFriends => 'Elegir amigos';

  @override
  String get inboxPickFriend => 'Escribir a un amigo';

  @override
  String get inboxNoFriends => 'Añade amigos primero para chatear con ellos.';

  @override
  String get inboxCreateAction => 'Crear';

  @override
  String get inboxCancel => 'Cancelar';

  @override
  String get inboxCreateFailed => 'No se pudo crear. Inténtalo de nuevo.';

  @override
  String inboxMembers(int count) {
    return '$count miembros';
  }

  @override
  String get inboxGroupPhoto => 'Añadir una foto de grupo';

  @override
  String get inboxGroupDescription => 'Descripción (opcional)';

  @override
  String get inboxPhotoFailed => 'Creado, pero la foto no se subió.';

  @override
  String get chatOpenInfo => 'Información del grupo';

  @override
  String get groupInfoTitle => 'Información del grupo';

  @override
  String get groupInfoDescription => 'Descripción';

  @override
  String get groupInfoNoDescription => 'Aún no hay descripción.';

  @override
  String groupInfoMembers(int count) {
    return 'Miembros · $count';
  }

  @override
  String get groupInfoYou => 'Tú';

  @override
  String get groupInfoCreator => 'Creador';

  @override
  String inboxUnreadLabel(int count) {
    return '$count sin leer';
  }

  @override
  String get chatHint => 'Envía un mensaje';

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatStart => 'Empieza la conversación';

  @override
  String get chatSendFailed => 'Mensaje no enviado. Inténtalo de nuevo.';

  @override
  String get inboxSelectChat => 'Elige una conversación para chatear';

  @override
  String get chatMenu => 'Menú del grupo';

  @override
  String get chatReport => 'Denunciar';

  @override
  String get chatLeaveGroup => 'Salir del grupo';

  @override
  String get chatShareBody => 'Envía el grupo a una conversación.';

  @override
  String get chatReportTitle => 'Denunciar este grupo';

  @override
  String get chatReportBody =>
      'Cuéntanos qué ocurre. No se avisa a los miembros.';

  @override
  String get chatReportSpam => 'Spam o estafa';

  @override
  String get chatReportHarassment => 'Acoso';

  @override
  String get chatReportOther => 'Otro motivo';

  @override
  String get chatReportSent => 'Denuncia enviada';

  @override
  String get chatCancel => 'Cancelar';

  @override
  String get chatClose => 'Cerrar';

  @override
  String get chatBack => 'Atrás';

  @override
  String get chatActionFailed => 'No ha funcionado. Inténtalo de nuevo.';

  @override
  String get chatPinned => 'Fijado';

  @override
  String chatPinnedCount(int count) {
    return 'Fijados ($count)';
  }

  @override
  String get chatReply => 'Responder';

  @override
  String chatReplyingTo(String name) {
    return 'Respondiendo a $name';
  }

  @override
  String get chatCancelReply => 'Cancelar respuesta';

  @override
  String get chatPin => 'Fijar mensaje';

  @override
  String get chatUnpin => 'Dejar de fijar mensaje';

  @override
  String get chatMessagePinned => 'Mensaje fijado';

  @override
  String get chatMessageUnpinned => 'Mensaje ya no fijado';

  @override
  String chatMention(String name) {
    return 'Mencionar a $name';
  }

  @override
  String get chatViewProfile => 'Ver perfil';

  @override
  String get chatMoreReactions => 'Más reacciones';

  @override
  String chatNotified(String names) {
    return 'Se ha avisado a $names';
  }

  @override
  String get chatNoMatch => 'Nadie coincide';

  @override
  String get chatAdd => 'Añadir foto, vídeo, película o encuesta';

  @override
  String get chatEmojiButton => 'Emojis, GIF y stickers';

  @override
  String get chatAddTitle => 'Añadir al chat';

  @override
  String get chatPhoto => 'Foto';

  @override
  String get chatPhotoBody => 'Elige una foto de tu dispositivo.';

  @override
  String get chatVideo => 'Vídeo';

  @override
  String get chatVideoBody => 'Elige un vídeo de tu dispositivo.';

  @override
  String get chatMovie => 'Película';

  @override
  String get chatMovieBody => 'Busca una película y compártela como tarjeta.';

  @override
  String get chatPoll => 'Encuesta';

  @override
  String get chatPollBody => 'Haz una pregunta al grupo.';

  @override
  String get chatSendPhoto => 'Enviar foto';

  @override
  String get chatSendVideo => 'Enviar vídeo';

  @override
  String get chatShareMovie => 'Compartir película';

  @override
  String get chatNewPoll => 'Nueva encuesta';

  @override
  String get chatCaption => 'Añade un texto';

  @override
  String get chatPollQuestion => 'Haz una pregunta';

  @override
  String chatPollOption(int number) {
    return 'Respuesta $number';
  }

  @override
  String get chatAddOption => 'Añadir respuesta';

  @override
  String get chatAllowedReactions =>
      'Reacciones permitidas en esta publicación';

  @override
  String get chatAllowedReactionsBody =>
      'Los miembros pueden reaccionar con los emojis que elijas. Los ven al mantener pulsado un mensaje.';

  @override
  String get chatPollInvalid => 'Añade una pregunta y al menos dos respuestas';

  @override
  String get chatFileTooBig => 'Ese archivo es demasiado grande (máx. 12 MB)';

  @override
  String get chatSearchMovie => 'Buscar una película';

  @override
  String get chatSearchMovieHint => 'Título de la película';

  @override
  String get chatNoMovie => 'No se encontró ninguna película.';

  @override
  String chatVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votos',
      one: '1 voto',
    );
    return '$_temp0';
  }

  @override
  String get chatPlayVideo => 'Reproducir vídeo';

  @override
  String get chatGif => 'GIF';

  @override
  String get chatSticker => 'Sticker';

  @override
  String get chatTabEmoji => 'Emojis';

  @override
  String get chatTabGif => 'GIF';

  @override
  String get chatTabStickers => 'Stickers';

  @override
  String get chatSearchEmoji => 'Encuentra el emoji perfecto';

  @override
  String get chatSearchGif => 'Buscar GIF';

  @override
  String get chatSearchStickers => 'Buscar stickers';

  @override
  String chatNothingFound(String query) {
    return 'No se encontró nada para «$query».';
  }

  @override
  String get chatCatFrequent => 'Usados a menudo';

  @override
  String get chatCatFaces => 'Caras';

  @override
  String get chatCatHands => 'Manos';

  @override
  String get chatCatObjects => 'Objetos';

  @override
  String get chatCatSymbols => 'Símbolos';

  @override
  String get chatClosePicker => 'Cerrar selector';

  @override
  String sysPinned(String name) {
    return '$name ha fijado un mensaje';
  }

  @override
  String sysRemoved(String name, String target) {
    return '$name ha quitado a $target del grupo';
  }

  @override
  String sysLeft(String name) {
    return '$name ha salido del grupo';
  }

  @override
  String sysHeritage(String name, String target) {
    return '$name ha dejado a $target a cargo del grupo';
  }

  @override
  String sysPassed(String name, String target) {
    return '$name ha pasado el grupo a $target y ha salido';
  }

  @override
  String sysVoteStarted(String name) {
    return '$name ha abierto una votación para mantener el grupo';
  }

  @override
  String sysVoteCancelled(String name) {
    return '$name ha cancelado la votación';
  }

  @override
  String get sysVoteKeep =>
      'La mayoría ha votado mantener el grupo. Ahora elegid quién lo lleva.';

  @override
  String sysVoteOwnerWon(String target) {
    return '$target ha ganado la votación y ahora lleva el grupo';
  }

  @override
  String get voteKeepTitle => '¿Mantener este grupo?';

  @override
  String voteKeepBody(String name, String time) {
    return '$name quiere irse. Quedan $time para votar. Decide la mayoría; con empate, el grupo sigue.';
  }

  @override
  String get voteStay => 'Mantener';

  @override
  String get voteDelete => 'Eliminar';

  @override
  String voteKeepTally(int stay, int delete) {
    return 'Mantener $stay · Eliminar $delete';
  }

  @override
  String get voteOwnPoll => 'No puedes votar en tu propia votación.';

  @override
  String get voteCancel => 'Cancelar la votación y seguir como creador';

  @override
  String get voteOwnerTitle => '¿Quién debería llevar este grupo?';

  @override
  String voteOwnerBody(String time) {
    return 'El grupo sigue. Elige a otro miembro. Quedan $time.';
  }

  @override
  String get voteOwnerHint => 'Toca a un miembro para votar.';

  @override
  String get voteOwnerChange => 'Puedes cambiar tu voto hasta que termine.';

  @override
  String voteTimeLeft(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get voteRunning => 'Ya hay una votación en marcha';

  @override
  String get leaveCreatorTitle => 'Tú creaste este grupo';

  @override
  String get leaveCreatorBody => 'Antes de irte, elige qué pasa con el grupo.';

  @override
  String get leavePass => 'Pasar el grupo';

  @override
  String get leavePassBody =>
      'Elige a un miembro. Se encarga desde ese momento.';

  @override
  String get leaveVote => 'Que decida el grupo';

  @override
  String get leaveVoteBody =>
      'Los miembros votan si el grupo sigue y luego quién lo lleva. Cada votación dura 24 horas.';

  @override
  String get leavePickTitle => '¿Quién se encarga?';

  @override
  String get leavePickBody =>
      'Llevará el grupo y podrá denunciarlo, compartirlo e impulsarlo.';

  @override
  String get leaveContinue => 'Continuar';

  @override
  String leavePassConfirmTitle(String name) {
    return '¿Pasar el grupo a $name y salir?';
  }

  @override
  String leavePassConfirmBody(String name) {
    return '$name llevará el grupo desde ahora. Tú saldrás de él.';
  }

  @override
  String get leavePassConfirm => 'Pasar y salir';

  @override
  String get leaveVoteConfirmTitle => '¿Empezar la votación?';

  @override
  String get leaveVoteConfirmBody =>
      'Paso 1: los miembros votan durante 24 horas si el grupo sigue. Si gana mantenerlo, en el paso 2 eligen quién lo lleva durante otras 24 horas. Sigues siendo creador hasta el final.';

  @override
  String get leaveVoteConfirm => 'Empezar votación';

  @override
  String leaveSimpleTitle(String group) {
    return '¿Salir de $group?';
  }

  @override
  String get leaveSimpleBody => 'Dejarás de ver los mensajes de este grupo.';

  @override
  String confirmType(String name) {
    return 'Para confirmar, escribe $name';
  }

  @override
  String get groupInfoSearch => 'Buscar miembros';

  @override
  String groupInfoNoMatch(String query) {
    return 'Ningún miembro coincide con «$query».';
  }

  @override
  String get groupInfoHeritage => 'A cargo del grupo';

  @override
  String memberViewProfileBody(String name) {
    return 'Mira las películas y colecciones de $name.';
  }

  @override
  String get memberMakeHeritage => 'Dejar a cargo del grupo';

  @override
  String memberMakeHeritageBody(String name) {
    return '$name llevará el grupo. Tú pasas a ser un miembro más.';
  }

  @override
  String get memberRemove => 'Quitar del grupo';

  @override
  String memberRemoveBody(String name) {
    return '$name pierde el acceso al grupo y a sus mensajes.';
  }

  @override
  String memberMakeHeritageTitle(String name) {
    return '¿Dejar a $name a cargo?';
  }

  @override
  String memberMakeHeritageConfirmBody(String name) {
    return '$name llevará el grupo y podrá denunciarlo, compartirlo e impulsarlo. Tú sigues como un miembro más.';
  }

  @override
  String memberRemoveTitle(String name) {
    return '¿Quitar a $name?';
  }

  @override
  String memberRemoveConfirmBody(String name, String group) {
    return '$name perderá el acceso a $group y no verá los mensajes nuevos.';
  }

  @override
  String memberRemoveConfirm(String name) {
    return 'Quitar a $name';
  }

  @override
  String get chatVideoFailed => 'No se pudo reproducir este vídeo.';

  @override
  String get chatPauseVideo => 'Pausar vídeo';

  @override
  String get chatFullScreen => 'Pantalla completa';

  @override
  String get chatMute => 'Silenciar';

  @override
  String get chatUnmute => 'Activar sonido';

  @override
  String get chatMutedToast => 'Chat silenciado';

  @override
  String get chatUnmutedToast => 'Chat con sonido';

  @override
  String get chatPinChat => 'Fijar arriba';

  @override
  String get chatUnpinChat => 'Dejar de fijar';

  @override
  String get chatMarkUnread => 'Marcar como no leído';

  @override
  String get chatMarkRead => 'Marcar como leído';

  @override
  String get chatClearHistory => 'Borrar historial';

  @override
  String get chatClearTitle => '¿Borrar el historial?';

  @override
  String get chatClearBody =>
      'Desaparecen para ti todos los mensajes hasta ahora. Los demás los siguen viendo.';

  @override
  String get chatCleared => 'Historial borrado';

  @override
  String get chatDeleteChat => 'Eliminar chat';

  @override
  String get chatDeleteChatTitle => '¿Eliminar este chat?';

  @override
  String chatDeleteChatBody(String name) {
    return 'Sale de tus mensajes y se borra su historial para ti. Vuelve si $name escribe de nuevo.';
  }

  @override
  String get chatChatDeleted => 'Chat eliminado';

  @override
  String chatBlock(String name) {
    return 'Bloquear a $name';
  }

  @override
  String chatUnblock(String name) {
    return 'Desbloquear a $name';
  }

  @override
  String chatBlockTitle(String name) {
    return '¿Bloquear a $name?';
  }

  @override
  String get chatBlockBody =>
      'No podréis escribiros hasta que quites el bloqueo. No se le avisará.';

  @override
  String chatBlockedToast(String name) {
    return '$name está bloqueado';
  }

  @override
  String chatUnblockedToast(String name) {
    return '$name ya no está bloqueado';
  }

  @override
  String chatYouBlocked(String name) {
    return 'Has bloqueado a $name.';
  }

  @override
  String get chatBlockedYou => 'No puedes responder en esta conversación.';

  @override
  String get chatBlockedPeople => 'Personas bloqueadas';

  @override
  String get chatNoBlocked => 'No has bloqueado a nadie.';

  @override
  String get chatUnblockShort => 'Desbloquear';

  @override
  String get chatCopy => 'Copiar texto';

  @override
  String get chatCopied => 'Copiado';

  @override
  String get chatEdit => 'Editar';

  @override
  String get chatEditing => 'Editando mensaje';

  @override
  String get chatCancelEdit => 'Cancelar edición';

  @override
  String get chatDeleteMessage => 'Eliminar';

  @override
  String get chatDeleteMessageTitle => '¿Eliminar este mensaje?';

  @override
  String get chatDeleteMessageBody => 'Se elimina para todos en el chat.';

  @override
  String get chatMessageDeleted => 'Este mensaje se eliminó';

  @override
  String get chatEdited => 'editado';

  @override
  String get chatReportMessage => 'Denunciar mensaje';

  @override
  String get chatReportHate => 'Discurso de odio';

  @override
  String get chatReportNsfw => 'Contenido sexual';

  @override
  String get chatSeen => 'Visto';

  @override
  String get chatAddMembers => 'Añadir miembros';

  @override
  String chatAddMembersTitle(String name) {
    return 'Añadir a $name';
  }

  @override
  String get chatAddMembersNone => 'Todos tus amigos ya están aquí.';

  @override
  String get chatAddSelected => 'Añadir';

  @override
  String get chatMembersAdded => 'Miembros añadidos';

  @override
  String get chatConfirm => 'Confirm';

  @override
  String get chatViewProfileMenu => 'Ver perfil';

  @override
  String inboxChatOptions(String name) {
    return 'Options for $name';
  }

  @override
  String get inboxPinnedLabel => 'Fijado';

  @override
  String get inboxMutedLabel => 'Silenciado';

  @override
  String sysAdded(String name, String target) {
    return '$name ha añadido a $target';
  }

  @override
  String get homeTopicFirstReply => 'Responde antes que nadie';

  @override
  String get homeFriendsActivityTitle => 'Actividad de amigos';

  @override
  String get homeFriendsActivityResize =>
      'Cambiar el tamaño de la actividad de amigos';

  @override
  String get topicTitleHint => 'Título (opcional)';

  @override
  String get topicSeeMore => 'Ver más';

  @override
  String get topicCommentsExpand => 'Expand comments';

  @override
  String get topicCommentsShrink => 'Shrink comments';

  @override
  String get chatTakeShared => 'Ha compartido una opinión';

  @override
  String get chatTopicShared => 'Ha compartido un tema';

  @override
  String get chatTaggedYou => 'Te ha mencionado en un comentario';

  @override
  String get chatYouTagged => 'Le has mencionado en un comentario';

  @override
  String get chatTaggedThem => 'Mención en un comentario';

  @override
  String get chatYouSharedTopic => 'Has compartido un tema';

  @override
  String get chatYouSharedTake => 'Has compartido una opinión';

  @override
  String get commentAddPhoto => 'Añadir una foto';

  @override
  String get commentRemovePhoto => 'Quitar foto';

  @override
  String get takeFeltLabel => 'Felt';

  @override
  String homeEditList(String list) {
    return 'Editar $list';
  }

  @override
  String get homeEditListAdd => 'Añadir una película';

  @override
  String homeEditListRemove(String title) {
    return 'Quitar $title';
  }

  @override
  String get homeEditListEmpty => 'Aún no hay películas aquí.';

  @override
  String get homeEditListFull =>
      'Tu Top 5 está completo. Quita una película para añadir otra.';

  @override
  String get homeLensHint => 'Pasa el dedo por las portadas';

  @override
  String homeLensOpen(String title) {
    return 'Abrir $title';
  }

  @override
  String get homeListMore => 'Más opciones';

  @override
  String get homeListShare => 'Comparte tu lista';

  @override
  String get homeListRandom => 'Elegir al azar';

  @override
  String get homeListShuffle => 'Elegir otra';

  @override
  String homeListShareText(String list) {
    return 'Mi lista $list en BFilm:';
  }

  @override
  String get takeHeartLike => 'Me gusta';

  @override
  String takeHeartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count me gusta',
      one: '1 me gusta',
      zero: 'Sin me gusta',
    );
    return '$_temp0';
  }

  @override
  String get myListsTitle => 'Mis listas';

  @override
  String get myListsHint => 'Listas que has creado y publicado';

  @override
  String get friendsListsTitle => 'Listas de amigos';

  @override
  String get friendsListsHint => 'Lo que han reunido tus amigos';

  @override
  String get listNew => 'Crear lista';

  @override
  String get listsEmptyMine =>
      'Tu gusto, tu lista. Ponle un nombre y añade películas.';

  @override
  String get listCreateTitle => 'Crear lista';

  @override
  String get listNameLabel => 'List name';

  @override
  String get listNameHint => 'Las mejores de atracos';

  @override
  String get listSearchHint => 'Busca películas para añadir';

  @override
  String listAddFilm(String title) {
    return 'Añadir $title';
  }

  @override
  String listRemoveFilm(String title) {
    return 'Quitar $title';
  }

  @override
  String get listPost => 'Publicar lista';

  @override
  String listFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count películas',
      one: '1 película',
    );
    return '$_temp0';
  }

  @override
  String listBy(String name) {
    return 'De $name';
  }

  @override
  String get exploreCollectionTag => 'Lista';

  @override
  String get exploreCollectionOpen => 'Abrir lista';

  @override
  String get listCommentsTitle => 'Comentarios';

  @override
  String get listCommentHint => 'Add a comment';

  @override
  String get listCommentsEmpty =>
      'Aún no hay comentarios. Di qué te parece esta lista.';

  @override
  String listCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comentarios',
      one: '1 comentario',
      zero: 'Sin comentarios',
    );
    return '$_temp0';
  }

  @override
  String get listFollowAction => 'Seguir';

  @override
  String get listFollowStatusFailed =>
      'No se pudo comprobar si sigues a esta persona.';

  @override
  String get listDelete => 'Eliminar lista';

  @override
  String get listDeleteConfirm => '¿Eliminar esta lista? No se puede deshacer.';

  @override
  String get listCancel => 'Cancelar';

  @override
  String get listPostFailed =>
      'No se pudo publicar la lista. Inténtalo de nuevo.';

  @override
  String get listLoadFailed => 'No se pudieron cargar las listas.';

  @override
  String listPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count películas elegidas',
      one: '1 película elegida',
      zero: 'Aún no hay películas',
    );
    return '$_temp0';
  }

  @override
  String get listSearchEmpty => 'No se encontraron películas.';

  @override
  String get listSendFailed => 'No se pudo enviar. Inténtalo de nuevo.';

  @override
  String get takeActionSave => 'Guardar';

  @override
  String get takeActionUnsave => 'Quitar de guardados';

  @override
  String get takeSavedToast => 'Guardado en tu perfil';

  @override
  String get takeUnsavedToast => 'Quitado de tus temas guardados';

  @override
  String get takeSaveFailed => 'No se pudo guardar. Inténtalo de nuevo.';

  @override
  String get profileSavedTitle => 'Guardados';

  @override
  String get profileSavedEmpty => 'Los temas que guardes aparecen aquí.';

  @override
  String get listShare => 'Compartir';

  @override
  String listFilmSeeAllTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver las $count opiniones',
      one: 'Ver la opinión',
    );
    return '$_temp0';
  }

  @override
  String get listFilmFirstTake => 'Aún no hay opiniones. Escribe la primera.';

  @override
  String get listFilmWriteTake => 'Escribir una opinión';

  @override
  String listShareText(String name, String owner) {
    return '$name: una lista de $owner en BFilm';
  }

  @override
  String get listSave => 'Guardar';

  @override
  String get listSavedNow => 'Guardada';

  @override
  String get listUnsave => 'Quitar de guardados';

  @override
  String listSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardada por $count personas',
      one: 'Guardada por 1 persona',
      zero: 'Nadie la ha guardado aún',
    );
    return '$_temp0';
  }

  @override
  String get listSavedToast => 'Lista guardada en tu perfil';

  @override
  String get listUnsavedToast => 'Lista quitada de tus listas guardadas';

  @override
  String get listSaveFailed =>
      'No se pudo guardar la lista. Inténtalo de nuevo.';

  @override
  String get listEdit => 'Editar lista';

  @override
  String get listEditTitle => 'Editar lista';

  @override
  String get listSaveChanges => 'Guardar cambios';

  @override
  String get savedListsTitle => 'Listas guardadas';

  @override
  String get savedListsHint => 'Listas de otras personas que has guardado';

  @override
  String get listMenuTooltip => 'Más';

  @override
  String get listShareNoFriends => 'Añade amigos para enviarles listas.';

  @override
  String get chatListShared => 'Ha compartido una lista';

  @override
  String get chatYouSharedList => 'Has compartido una lista';

  @override
  String get notificationsMarkAllRead => 'Marcar todo como leído';

  @override
  String get notificationsTabAll => 'Todo';

  @override
  String get notificationsTabTakes => 'Opiniones';

  @override
  String get notificationsGroupNew => 'Nuevas';

  @override
  String get notificationsGroupEarlier => 'Anteriores';

  @override
  String get notificationsNowFriends => 'Ahora sois amigos';

  @override
  String notificationsRequestDeclined(String name) {
    return 'Solicitud de $name rechazada';
  }

  @override
  String get notificationsUndo => 'Deshacer';

  @override
  String get notificationsTimeNow => 'ahora';

  @override
  String notificationsTimeMinutes(int count) {
    return '$count min';
  }

  @override
  String notificationsTimeHours(int count) {
    return '$count h';
  }

  @override
  String get notificationsTimeYesterday => 'Ayer';

  @override
  String notificationsTimeDays(int count) {
    return '$count d';
  }

  @override
  String notificationsUnreadCount(int count) {
    return '$count sin leer';
  }

  @override
  String get profileFilterAll => 'All';

  @override
  String get profileFilterTakes => 'Opiniones';

  @override
  String get profileFilterLists => 'Listas';

  @override
  String get profileAddBio => 'Añade una biografía';

  @override
  String get profileSettingsTooltip => 'Ajustes';

  @override
  String get profileFollowersLower => 'seguidores';

  @override
  String get profileFollowingLower => 'siguiendo';

  @override
  String get challengesTitle => 'Retos de cine';

  @override
  String get challengesSearchHint => 'Search challenges or films';

  @override
  String get challengesClearSearch => 'Borrar búsqueda';

  @override
  String get challengesLoadFailed => 'No se pudieron cargar los retos.';

  @override
  String get challengesEmpty => 'No challenges match.';

  @override
  String get challengesFilterAll => 'Todos';

  @override
  String get challengesFilterInProgress => 'In progress';

  @override
  String get challengesFilterCompleted => 'Completados';

  @override
  String get challengesFilterNotStarted => 'Not started';

  @override
  String get challengesFilterTrending => 'Trending';

  @override
  String challengesJoinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
    );
    return '$_temp0';
  }

  @override
  String challengesJoinedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuevos esta semana',
      one: '1 nuevo esta semana',
    );
    return '$_temp0';
  }

  @override
  String get challengeBatmanTitle => 'La saga Batman';

  @override
  String get challengeBatmanBlurb => 'Mira todas las películas de Batman.';

  @override
  String challengeProgress(int watched, int total) {
    return '$watched de $total vistas';
  }

  @override
  String get challengeStart => 'Empezar reto';

  @override
  String challengeJoined(int count) {
    return '$count películas añadidas a Por ver';
  }

  @override
  String get challengeKeepGoing => 'Seguir viendo';

  @override
  String get challengeCompleted => '¡Reto completado!';

  @override
  String get challengeWatched => 'Vista';

  @override
  String get challengeQueued => 'En «Por ver»';

  @override
  String get challengeTodo => 'Aún sin ver';

  @override
  String get challengeLoadFailed => 'No se pudo cargar el reto.';

  @override
  String get challengeJoinFailed =>
      'No se pudo empezar el reto. Inténtalo de nuevo.';

  @override
  String get challengeWizardingTitle => 'Mundo mágico';

  @override
  String get challengeWizardingBlurb => 'Mira las 8 películas de Harry Potter.';

  @override
  String get challengeHungerGamesTitle => 'Los juegos del hambre';

  @override
  String get challengeHungerGamesBlurb =>
      'Sobrevive a las 5 películas de Los juegos del hambre.';

  @override
  String get profileConnectionsSearch => 'Buscar por nombre de usuario';

  @override
  String get profileConnectionsNoMatch => 'Nadie coincide con ese nombre.';

  @override
  String get takeActionCopyLink => 'Copiar enlace';

  @override
  String get takeLinkCopied => 'Enlace copiado';

  @override
  String get profileEditAction => 'Editar perfil';

  @override
  String get profileJoined => 'Se unió en';

  @override
  String get profileTopThree => 'Top 3';

  @override
  String get profileNothingSaved => 'Nothing saved yet';

  @override
  String get profileSavedHint =>
      'Las opiniones, temas y listas que guardes aparecen aquí.';

  @override
  String get profileTopFive => 'Películas favoritas';

  @override
  String get challengesGroupContinue => 'Continuar';

  @override
  String get challengesGroupNew => 'Start something new';

  @override
  String challengesContinueWith(String title) {
    return 'Sigue con $title';
  }

  @override
  String challengesToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'faltan $count',
      one: 'falta 1',
    );
    return '$_temp0';
  }

  @override
  String challengesMarkedWatched(String title) {
    return '$title marcada como vista';
  }

  @override
  String challengesUnmarkedWatched(String title) {
    return '$title quitada de Vistas';
  }

  @override
  String get challengesMarkFailed =>
      'No se pudieron cambiar tus películas vistas. Inténtalo de nuevo.';

  @override
  String get challengesUndo => 'Deshacer';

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
  String get proTitle => 'Hazte con BFilm Pro.';

  @override
  String get proBody => 'BFilm sin anuncios.';

  @override
  String get proPerkNoAds => 'Sin anuncios, nunca';

  @override
  String get proUpgrade => 'Pasar a Pro';

  @override
  String get proComingSoon => 'BFilm Pro llega pronto.';

  @override
  String get pricingTagPro => 'Para ver sin anuncios';

  @override
  String get pricingLeadPro => 'Todo lo del plan gratis, sin anuncios.';

  @override
  String get proOwned => 'Tienes BFilm Pro';

  @override
  String get proSignInReason => 'Inicia sesión para conseguir BFilm Pro';

  @override
  String get proPaymentPending => 'Pago recibido. Activando Pro…';

  @override
  String get proWelcome => 'Te damos la bienvenida a BFilm Pro.';

  @override
  String get proCheckoutFailed =>
      'No se pudo abrir el pago. Inténtalo de nuevo.';

  @override
  String get pricingTitleLead => 'Deja de puntuar.';

  @override
  String get pricingTitleAccent => 'Empieza a hablar.';

  @override
  String get pricingSubtitle =>
      'Ni estrellas ni notas sobre diez, ni gratis ni con Pro.';

  @override
  String get pricingYearlySaves => 'Anual: ahorra un 30 %';

  @override
  String get pricingBillingLabel => 'Periodo de facturación';

  @override
  String get pricingMonthly => 'Mensual';

  @override
  String get pricingYearly => 'Anual';

  @override
  String get pricingPlanLabel => 'Plan';

  @override
  String get pricingPlanFree => 'Gratis';

  @override
  String get pricingTagFree => 'Para encontrar tu voz';

  @override
  String get pricingLeadFree =>
      'Todo lo que necesitas para empezar a hablar de cine.';

  @override
  String get pricingPerMonth => '/mes';

  @override
  String get pricingPerYear => '/año';

  @override
  String get pricingBilledMonthly => 'se cobra cada mes';

  @override
  String get pricingBilledYearly => 'se cobra cada año';

  @override
  String get pricingNoPayment => 'sin pagar nada';

  @override
  String get pricingPanelFreeTitle => 'BFilm Free';

  @override
  String get pricingFeatNoStars => 'Sin estrellas. Hablas tú.';

  @override
  String get pricingFeatTaggedAds =>
      'Anuncios, siempre marcados como «Anuncio»';

  @override
  String get pricingFeatJoinChallenges => 'Participa en todos los retos';

  @override
  String get pricingCtaFree => 'Seguir con Free';

  @override
  String get pricingFinePrint =>
      'Precios en dólares, sin impuestos. Los planes se renuevan al precio indicado. Cancela cuando quieras antes del próximo cobro.';

  @override
  String get profileTabStats => 'Datos';

  @override
  String profileStatsWeekTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Has publicado $count opiniones esta semana.',
      one: 'Has publicado 1 opinión esta semana.',
      zero: 'Ninguna opinión esta semana.',
    );
    return '$_temp0';
  }

  @override
  String profileStatsWeekReactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reacciones hasta ahora.',
      one: '1 reacción hasta ahora.',
      zero: 'Aún sin reacciones.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsWeekEmpty =>
      'Publica una opinión y mira cómo reacciona la gente.';

  @override
  String profileStatsLastWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count la semana anterior.',
      one: '1 la semana anterior.',
      zero: 'Ninguna la semana anterior.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsTakesTitle => 'Tus opiniones';

  @override
  String get profileStatsReactions => 'Reacciones';

  @override
  String get profileStatsComments => 'Comentarios';

  @override
  String get profileStatsMostReacted => 'Tu opinión con más reacciones';

  @override
  String profileStatsReactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reacciones',
      one: '1 reacción',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsNoTakes =>
      'Aquí verás tus opiniones y cómo reacciona la gente.';

  @override
  String get profileStatsCollectionsTitle => 'Tus colecciones';

  @override
  String get profileStatsCollections => 'Colecciones';

  @override
  String get profileStatsFilms => 'Películas';

  @override
  String get profileStatsLikesAndSaves => 'Me gusta y guardados';

  @override
  String get profileStatsTrendingTop =>
      'Lo más popular ahora en tus colecciones';

  @override
  String profileStatsAddsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadida $count veces esta semana',
      one: 'Añadida 1 vez esta semana',
    );
    return '$_temp0';
  }

  @override
  String profileStatsInCollection(String name) {
    return 'En $name';
  }

  @override
  String get profileStatsTrendingMore => 'También popular en tus colecciones';

  @override
  String get profileStatsTrendingNone =>
      'Ninguna película de tus colecciones es popular esta semana.';

  @override
  String get profileStatsMostCollected => 'En la mayoría de tus colecciones';

  @override
  String profileStatsInCollections(int count) {
    return 'En $count de tus colecciones';
  }

  @override
  String get profileStatsTopCollection => 'Tu colección con más me gusta';

  @override
  String profileStatsLikesSaves(int likes, int saves) {
    return '$likes me gusta, $saves guardados';
  }

  @override
  String get profileStatsNoCollections =>
      'Crea una colección para ver cuáles de sus películas son populares.';

  @override
  String get profileStatsInboxTitle => 'Mensajes';

  @override
  String get profileStatsInboxBody =>
      'Con quién hablas más, lo rápido que respondes y qué recomendaciones gustaron.';

  @override
  String get profileStatsInboxSoon => 'Aún no disponible.';

  @override
  String get profileStatsInboxRequest => 'Pedir acceso anticipado';

  @override
  String get profileStatsInboxRequested =>
      'Estás en la lista. Te avisaremos cuando abra.';

  @override
  String get profileStatsLoadFailed => 'No se pudieron cargar tus datos.';

  @override
  String get profileStatsWatchingTitle => 'Lo que ves';

  @override
  String get profileStatsWatched => 'Vistas';

  @override
  String get profileStatsThisWeek => 'Esta semana';

  @override
  String get profileStatsLast30Days => 'Últimos 30 días';

  @override
  String profileStatsWatchlistBalance(int watched, int waiting) {
    return '$watched vistas, $waiting esperando en Por ver';
  }

  @override
  String profileStatsWatchlistAddedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count películas añadidas a Por ver esta semana.',
      one: '1 película añadida a Por ver esta semana.',
      zero: 'No has añadido nada a Por ver esta semana.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsLastWatched => 'Última vista';

  @override
  String profileStatsWatchedOn(String date) {
    return 'Vista el $date';
  }

  @override
  String get profileStatsWaitingLongest => 'La que más espera en Por ver';

  @override
  String profileStatsAddedOn(String date) {
    return 'Añadida el $date';
  }

  @override
  String get profileStatsNoWatching =>
      'Marca películas como vistas o añádelas a Por ver para ver esto.';

  @override
  String get profileStatsBiggestCollection => 'Tu colección más grande';

  @override
  String profileStatsFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count películas',
      one: '1 película',
    );
    return '$_temp0';
  }

  @override
  String get homeWhatsNew => '¿Qué película tienes en mente?';

  @override
  String get challengeFriend => 'Reta a tu amigo';

  @override
  String get challengeRemindNote =>
      'Tu amigo recibe un recordatorio cada pocos días hasta que termine o diga que no.';

  @override
  String challengeFrom(String name) {
    return '$name te reta a ver esto.';
  }

  @override
  String get challengeNoReminders => 'No, gracias';

  @override
  String get viewAsList => 'Ver como lista';

  @override
  String get viewAsCalendar => 'Ver como calendario';

  @override
  String get calendarNothing => 'Nada en este día.';

  @override
  String ageRatingNote(String code) {
    return 'Clasificada $code en Estados Unidos';
  }

  @override
  String get composerHelp => '¿Qué es esto?';

  @override
  String get composerHelpDiscussion =>
      'Abre una charla sobre una película o una persona.';

  @override
  String get composerHelpQuestion => 'Haz una pregunta que quieras resolver.';

  @override
  String get composerHelpPoll => 'Da de 2 a 4 opciones y deja que voten.';

  @override
  String get composerHelpScene =>
      'Habla de una escena concreta, con su nombre.';

  @override
  String get sagaGroupHeroes => 'Superhéroes';

  @override
  String get sagaGroupScifi => 'Ciencia ficción y fantasía';

  @override
  String get sagaGroupAction => 'Acción y aventura';

  @override
  String get sagaGroupDrama => 'Crimen y drama';

  @override
  String get challengeNoFriends => 'Ninguno de tus amigos se ha unido todavía.';

  @override
  String get challengeFriends => 'Amigos';

  @override
  String get composerThink => '¿Qué te pareció?';

  @override
  String get composerSpoilers => 'Spoilers';

  @override
  String get listNewTitle => 'Nueva lista';

  @override
  String listStepOf(int step, int count) {
    return '$step de $count';
  }

  @override
  String get listAdd => 'Añadir';

  @override
  String get listAdded => 'Añadida';

  @override
  String get listStart => 'Añade al menos una película. Prueba con «Batman».';

  @override
  String get listYourName => 'Ponle nombre a tu lista';

  @override
  String get listDescription => 'Descripción (opcional)';

  @override
  String get listCreateNow => 'Crear';

  @override
  String unfollowConfirm(String name) {
    return '¿Dejar de seguir a $name? Ya no seréis amigos.';
  }

  @override
  String get settingsAccount => 'Cuenta';

  @override
  String get settingsPhoto => 'Foto';

  @override
  String get settingsName => 'Nombre';

  @override
  String get settingsCurrentPassword => 'Contraseña actual';

  @override
  String get settingsNewPassword => 'Contraseña nueva';

  @override
  String get settingsSetPassword => 'Sin definir';

  @override
  String get settingsWrongPassword => 'Esa no es tu contraseña actual.';

  @override
  String get settingsNameTaken => 'Ese nombre ya está en uso.';

  @override
  String get settingsNameRules => 'Usa letras, números y . _ - sin espacios.';

  @override
  String get settingsEmailTaken => 'Otra cuenta usa este correo.';

  @override
  String get settingsPasswordFirst =>
      'Primero crea una contraseña. Después podrás cambiar el correo.';

  @override
  String get settingsPasswordNote =>
      'Se cerrará la sesión en tus otros dispositivos.';

  @override
  String get settingsTooMany => 'Demasiados intentos. Espera una hora.';

  @override
  String get settingsSaved => 'Guardado';

  @override
  String get randomOpen => 'Ver la película';

  @override
  String statsSeen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Has visto $count películas.',
      one: 'Has visto 1 película.',
    );
    return '$_temp0';
  }

  @override
  String statsHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Son $count horas de cine.',
      one: 'Es 1 hora de cine.',
    );
    return '$_temp0';
  }

  @override
  String statsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count más esperan en Por ver.',
      one: '1 más espera en Por ver.',
    );
    return '$_temp0';
  }

  @override
  String statsKnown(int known, int total) {
    return 'Calculado con $known de tus $total películas. Las demás cuentan cuando abres su página.';
  }

  @override
  String get statsGenres => 'Géneros';

  @override
  String get statsDirectors => 'Directores';

  @override
  String get statsDecades => 'Décadas';

  @override
  String statsDecade(int decade) {
    return '$decade';
  }

  @override
  String get statsRecords => 'Récords';

  @override
  String get statsLongest => 'La más larga';

  @override
  String get statsShortest => 'La más corta';

  @override
  String get statsOldest => 'La más antigua';

  @override
  String get statsNewest => 'La más reciente';

  @override
  String get statsPosts => 'Opiniones y listas';

  @override
  String get listReportTitle => 'Denunciar esta lista';

  @override
  String get whoToFollow => 'A quién seguir';

  @override
  String get followOn => 'Siguiendo';

  @override
  String get navLightMode => 'Modo claro';

  @override
  String get navDarkMode => 'Modo oscuro';

  @override
  String get collectionsActors => 'Actores';

  @override
  String get collectionsStudios => 'Estudios';

  @override
  String suggestionTitleFor(String title) {
    return 'Recomendar $title';
  }

  @override
  String get suggestionChange => 'Cambiar';

  @override
  String get suggestionFindFriend => 'Buscar amigos';

  @override
  String get suggestionNoFriendFound => 'Ningún amigo con ese nombre.';

  @override
  String filmTakeInvite(String title) {
    return '¿Qué te pareció $title?';
  }

  @override
  String get filmYourTake => 'Tu opinión';

  @override
  String get takeEditedMark => 'Editado';

  @override
  String get takeHistory => 'Historial de cambios';

  @override
  String get takeHistoryNow => 'Ahora';

  @override
  String get takeHistoryNone =>
      'No se guardaron versiones anteriores de esta opinión.';

  @override
  String get takeHistoryFailed =>
      'No se pudo cargar el historial. Inténtalo de nuevo.';

  @override
  String get gamesSoon => 'Aquí llegarán los juegos';

  @override
  String get gamesSoonBody =>
      'Juegos de cine para jugar con tus amigos. Aún no hay nada que jugar.';

  @override
  String get statsCountries => 'Países';

  @override
  String get statsMostDirectors => 'Directores más vistos';

  @override
  String get statsActors => 'Actores más vistos';

  @override
  String get statsSubgenres => 'Subgéneros';

  @override
  String get statsFeelings => 'Tu experiencia media';

  @override
  String get statsHabits => 'Hábitos';

  @override
  String get statsHabitsNote =>
      'Una película cuenta el día en que la marcas como vista.';

  @override
  String get statsMonths => 'Meses';

  @override
  String get statsYears => 'Años';

  @override
  String get statsStreak => 'Racha más larga';

  @override
  String get statsRewatch => 'Películas repetidas';

  @override
  String get statsFavourite => 'La más vista';

  @override
  String get statsReading =>
      'Aún se leen los detalles de tus películas. Vuelve en un minuto.';

  @override
  String statsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String statsStreakNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días ahora mismo',
      one: '1 día ahora mismo',
    );
    return '$_temp0';
  }

  @override
  String statsFelt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De $count películas valoradas',
      one: 'De 1 película valorada',
    );
    return '$_temp0';
  }

  @override
  String statsRewatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count películas vistas otra vez',
      one: '1 película vista otra vez',
      zero: 'Ninguna repetida aún',
    );
    return '$_temp0';
  }

  @override
  String get homePost => 'Publicar';

  @override
  String get homeSearchHint => 'Search films';

  @override
  String get homeThemeSwitch => 'Cambiar entre claro y oscuro';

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
      other: '$count respuestas',
      one: '1 respuesta',
      zero: 'Responder',
    );
    return '$_temp0';
  }

  @override
  String get homeAddWatchlist => 'Añadir a «Por ver»';

  @override
  String get homeOnWatchlist => 'En «Por ver»';

  @override
  String get homePeopleTalking => 'De qué habla la gente';

  @override
  String get homeSpoilerShow => 'Mostrar';

  @override
  String homeKindOnFilm(String kind, String film) {
    return '$kind sobre $film';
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
  String get homeComposerPollHint => 'Haz una pregunta';

  @override
  String homeComposerChoice(int number) {
    return 'Respuesta $number';
  }

  @override
  String get homeComposerAddChoice => 'Añadir una respuesta';

  @override
  String get homeComposerSpoilers => 'Contiene spoilers';

  @override
  String get homeComposerNewList => 'Crear una lista';

  @override
  String get homeComposerCancel => 'Cancelar';

  @override
  String get homeComposerPosting => 'Publicando';

  @override
  String get linkGone => 'Esta página ya no existe o el enlace no es correcto.';

  @override
  String get discussionWrite => 'Escribir respuesta';

  @override
  String get discussionKeys =>
      'Teclas: J y K cambian de respuesta, R responde, Esc sale del cuadro de respuesta.';

  @override
  String get discussionLike => 'Me gusta';

  @override
  String get discussionDislike => 'No me gusta';

  @override
  String get discussionPhoto => 'Abrir foto';

  @override
  String get exploreFilterLists => 'Listas';

  @override
  String get exploreFilterEmpty => 'Aún no hay nada aquí.';

  @override
  String get exploreMoreFailed =>
      'No se pudieron cargar publicaciones anteriores.';

  @override
  String get searchAllHint => 'Buscar películas, reparto, equipo y cinéfilos';

  @override
  String get searchTabFilms => 'Películas';

  @override
  String get searchTabPeople => 'Gente';

  @override
  String get searchSeeAllPeople => 'Ver toda la gente';

  @override
  String searchNoFilms(String query) {
    return 'No se encontraron películas para «$query»';
  }

  @override
  String get authReasonReact => 'Inicia sesión para dar me gusta y votar';

  @override
  String get authReasonReply => 'Inicia sesión para responder';

  @override
  String get authReasonSave => 'Inicia sesión para guardar esto';

  @override
  String get authReasonShare => 'Inicia sesión para enviar esto a un amigo';

  @override
  String get authReasonReport => 'Inicia sesión para denunciar esto';

  @override
  String get authReasonPost => 'Inicia sesión para compartir tu opinión';

  @override
  String get authReasonPeople => 'Inicia sesión para ver perfiles';

  @override
  String get authProfilesTitle => 'Los perfiles son para miembros';

  @override
  String get authProfilesBody =>
      'Inicia sesión para ver qué ve la gente, sus listas y sus opiniones.';

  @override
  String get authUsernameNotEmail =>
      'Todos ven tu nombre de usuario, así que no uses tu correo';

  @override
  String get guestIntroTitle => 'Lee lo que dice la gente sobre cine';

  @override
  String get guestIntroBody =>
      'Leer es gratis y abierto. Únete para responder, guardar películas por ver y compartir tus opiniones.';

  @override
  String get homeSeeDiscussions => 'Mira de qué habla la gente';

  @override
  String get notificationsEmptyHint =>
      'Nada por ahora. Cuando alguien te responda, te mencione o te envíe una película, aparecerá aquí.';

  @override
  String get profileFindFilm => 'Busca una película de la que hablar';

  @override
  String get challengesShowAll => 'Show all challenges';

  @override
  String get exploreFilterTopics => 'Temas';

  @override
  String get exploreFilterDiscussions => 'Debates';

  @override
  String get exploreTopicsAll => 'Todos los temas';

  @override
  String get postKindTopic => 'Tema';

  @override
  String get composerTitle => 'Título';

  @override
  String get composerSubject => 'Busca una película o a alguien del equipo';

  @override
  String get composerSubjectOptional => 'Película o persona (opcional)';

  @override
  String get composerSceneFilm => '¿De qué película es la escena?';

  @override
  String get composerSceneName => 'Nombre de la escena';

  @override
  String composerNothingFound(String query) {
    return 'No se encontró nada para «$query»';
  }

  @override
  String get composerMissingTitle => 'Añade un título';

  @override
  String get composerRemoveSubject => 'Elegir otra cosa';

  @override
  String get composerRemovePhoto => 'Quitar foto';

  @override
  String get createSubjectPhotoShort => 'Foto';

  @override
  String get jobDirector => 'Dirección';

  @override
  String get jobActor => 'Interpretación';

  @override
  String get jobWriter => 'Guion';

  @override
  String get jobProducer => 'Producción';

  @override
  String get jobCrew => 'Equipo técnico';

  @override
  String get topicAboutPerson => 'Sobre esta persona';

  @override
  String get composerDetails => 'Detalles';

  @override
  String get composerMissingDetails => 'Añade detalles';

  @override
  String get composerMissingSubject =>
      'Elige una película o una persona, o añade un vídeo';

  @override
  String get composerVideoChecking => 'Comprobando el vídeo';

  @override
  String get composerVideoKind => 'Usa un vídeo MP4, MOV o WebM.';

  @override
  String get composerVideoTooLarge => 'Los vídeos pueden ocupar hasta 50 MB.';

  @override
  String get composerVideoOpenFailed =>
      'No se pudieron abrir tus vídeos. Inténtalo de nuevo.';

  @override
  String get composerVideoUnplayable =>
      'Este vídeo no se puede reproducir aquí, así que quizá otros no lo vean. Prueba con un MP4.';

  @override
  String get composerRemoveVideo => 'Quitar vídeo';

  @override
  String get composerVideoUploading =>
      'Subiendo tu vídeo. Deja esta página abierta.';

  @override
  String get topicVideoFailed => 'No se pudo cargar este vídeo.';

  @override
  String get topicVideoMute => 'Silenciar';

  @override
  String get topicVideoUnmute => 'Activar sonido';

  @override
  String get topicVideoExitFull => 'Salir de pantalla completa';

  @override
  String get searchTabCrew => 'Reparto y equipo';

  @override
  String get searchTabMembers => 'Miembros';

  @override
  String get searchRecent => 'Recientes';

  @override
  String get searchClearRecent => 'Borrar';

  @override
  String get searchBrowseFilms => 'Explorar películas';

  @override
  String get searchPopular => 'Más populares';

  @override
  String get searchByYear => 'Por año';

  @override
  String get searchByGenre => 'Por género';

  @override
  String get searchByStreaming => 'Por plataforma';

  @override
  String get searchByCountry => 'Por país';

  @override
  String get searchByLanguage => 'Por idioma';

  @override
  String searchSeeAll(String query) {
    return 'Ver todos los resultados de «$query»';
  }

  @override
  String get authYourAccount => 'Tu cuenta';

  @override
  String get authChooseUsername => 'Elige tu nombre de usuario';

  @override
  String get authChooseUsernameBody =>
      'La gente ve este nombre junto a tus opiniones.';

  @override
  String get authEmailHint => 'Escribe tu correo electrónico';

  @override
  String get authPasswordHint => 'Escribe tu contraseña';

  @override
  String get authNewPasswordHint => 'Elige una contraseña';

  @override
  String get authUsernameHint => 'Por ejemplo, noir_fan';

  @override
  String get authEmailTaken =>
      'Ese correo ya tiene una cuenta. Inicia sesión o usa otro correo.';

  @override
  String get authUsernameTaken => 'Alguien ya usa ese nombre. Prueba con otro.';

  @override
  String get authNext => 'Siguiente';

  @override
  String get onboardingFaceTitle => 'Ponle cara a tu perfil';

  @override
  String get onboardingFaceBody => 'Viste a tu propia abeja o sube una foto.';

  @override
  String get onboardingUploadPhoto => 'Subir una foto';

  @override
  String get onboardingUseBee => 'Mejor crear una abeja';

  @override
  String get onboardingBeeMood => 'Expresión';

  @override
  String get onboardingBeeSkin => 'Abeja';

  @override
  String get onboardingBeeSurprise => 'Sorpréndeme';

  @override
  String beeMoodName(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'open': 'Tranquila',
        'happy': 'Feliz',
        'wink': 'Guiño',
        'sleepy': 'Dormida',
        'wide': 'Sorprendida',
        'love': 'Enamorada',
        'starry': 'Fascinada',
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
        'ivory': 'Marfil',
        'honey': 'Miel',
        'rose': 'Rosa',
        'coral': 'Coral',
        'mint': 'Menta',
        'sky': 'Azul',
        'lilac': 'Lila',
        'gold': 'Dorado',
        'other': '$skin',
      },
    );
    return '$_temp0';
  }

  @override
  String get onboardingBeeColor => 'Fondo';

  @override
  String get onboardingBeeProp => 'Atuendo';

  @override
  String get onboardingGenresTitle => '¿Qué te encanta ver?';

  @override
  String get onboardingGenresBody =>
      'Elige al menos uno. Lo usamos para mostrarte películas para tu Top 5.';

  @override
  String get onboardingFindFilm => 'Buscar cualquier película';

  @override
  String get onboardingNoFilms =>
      'No se encontró la película. Revisa la ortografía.';

  @override
  String get onboardingPeopleTitle => 'Encuentra gente a quien seguir';

  @override
  String get onboardingPeopleBody =>
      'Sus opiniones reciben más corazones. Seguirás a quienes elijas.';

  @override
  String get onboardingRequested => 'Solicitado';

  @override
  String get onboardingPeopleEmpty =>
      'Eres de los primeros en llegar. Podrás añadir gente después desde su perfil.';

  @override
  String get onboardingLoadFailed => 'No se pudo cargar. Revisa tu conexión.';

  @override
  String get onboardingDoneTitle => 'Ya estás dentro';

  @override
  String get onboardingDoneBody => 'Aquí hay dos formas de hablar de cine.';

  @override
  String get onboardingTakeName => 'Opinión';

  @override
  String get onboardingTakeBody => 'Lo que te hizo sentir una película.';

  @override
  String get onboardingTakeSample => 'Sigo pensando en ese último plano.';

  @override
  String get onboardingTopicName => 'Tema';

  @override
  String get onboardingTopicBody =>
      'Una pregunta o un debate que otros responden.';

  @override
  String get onboardingTopicSample =>
      '¿Qué película volverías a ver por primera vez?';

  @override
  String get onboardingStart => 'Empezar a explorar';

  @override
  String onboardingTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opiniones',
      one: '1 opinión',
    );
    return '$_temp0';
  }

  @override
  String beePropName(String prop) {
    String _temp0 = intl.Intl.selectLogic(
      prop,
      {
        'none': 'Nada',
        'glasses3d': 'Gafas 3D',
        'shades': 'Gafas de sol',
        'heartGlasses': 'Gafas de corazón',
        'patch': 'Parche',
        'beret': 'Boina',
        'crown': 'Corona',
        'wizardHat': 'Sombrero de mago',
        'cowboyHat': 'Sombrero vaquero',
        'topHat': 'Chistera',
        'partyHat': 'Gorro de fiesta',
        'headphones': 'Auriculares',
        'bowTie': 'Pajarita',
        'scarf': 'Bufanda',
        'popcorn': 'Palomitas',
        'clapper': 'Claqueta',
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
        'sunset': 'Atardecer',
        'aurora': 'Aurora boreal',
        'ocean': 'Océano',
        'candy': 'Caramelo',
        'neon': 'Neón',
        'lagoon': 'Laguna',
        'sage': 'Salvia',
        'night': 'Azul noche',
        'velvet': 'Rojo terciopelo',
        'amber': 'Ámbar',
        'plum': 'Ciruela',
        'ink': 'Negro',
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
        'g1': 'Acción',
        'g2': 'Aventura',
        'g3': 'Animación',
        'g33': 'Anime',
        'g31': 'Biografía',
        'g4': 'Comedia',
        'g5': 'Crimen',
        'g6': 'Documental',
        'g7': 'Drama',
        'g8': 'Familiar',
        'g9': 'Fantasía',
        'g10': 'Historia',
        'g11': 'Terror',
        'g12': 'Música',
        'g32': 'Musical',
        'g13': 'Misterio',
        'g14': 'Romance',
        'g15': 'Ciencia ficción',
        'g29': 'Deportes',
        'g17': 'Thriller',
        'g18': 'Bélica',
        'g19': 'Wéstern',
        'other': '$fallback',
      },
    );
    return '$_temp0';
  }

  @override
  String get filmCast => 'Reparto';

  @override
  String get filmCrew => 'Equipo';

  @override
  String get filmWatchCountry => 'Plataformas y precios de Estados Unidos.';

  @override
  String filmShowAll(int count) {
    return 'Mostrar $count';
  }

  @override
  String filmFeltBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '1 persona',
    );
    return '$_temp0';
  }

  @override
  String get collectionsEdit => 'Editar';

  @override
  String collectionsFind(int count) {
    return 'Buscar en $count películas';
  }

  @override
  String get collectionsWatchedEmpty =>
      'Aquí se guardan las películas que has visto.';

  @override
  String get collectionsWatchlistEmpty =>
      'Guarda aquí películas para esas noches en que no sabes qué ver.';

  @override
  String get challengesLead =>
      'Sagas, actores, directores y estudios para ver con amigos.';

  @override
  String get challengeNew => 'Nuevo reto';

  @override
  String get challengesFind => 'Buscar por película, actor, director, estudio';

  @override
  String get challengesFilterJoined => 'Participo';

  @override
  String get challengesFilterMine => 'Creados por ti';

  @override
  String get challengesGroupInvites => 'Te han invitado';

  @override
  String get challengesGroupPeople => 'De la gente';

  @override
  String get challengesPeopleEmpty =>
      'Aún no hay retos públicos. Crea el primero.';

  @override
  String get challengesNothingJoined =>
      'Aquí estarán las colecciones a las que te unas.';

  @override
  String get challengesNothingMine =>
      'Elige unas películas, ponle nombre e invita a tus amigos.';

  @override
  String get challengesNothingDone =>
      'Aquí estarán las colecciones que termines.';

  @override
  String challengesNothingFound(String query) {
    return 'No se encontró nada para «$query».';
  }

  @override
  String challengeNext(String title) {
    return 'Siguiente: $title';
  }

  @override
  String challengeIncludes(String title) {
    return 'Incluye $title';
  }

  @override
  String get challengeJoin => 'Unirse';

  @override
  String get challengeDecline => 'No, gracias';

  @override
  String get challengeLeave => 'Salir del reto';

  @override
  String get challengeLeaveConfirm =>
      '¿Salir de este reto? Sus películas se quedan en tus listas.';

  @override
  String get challengeInvite => 'Invitar a amigos';

  @override
  String get challengeShare => 'Compartir';

  @override
  String get challengeMenu => 'Más';

  @override
  String get challengeEdit => 'Editar reto';

  @override
  String get challengeDelete => 'Eliminar reto';

  @override
  String get challengeDeleteConfirm =>
      '¿Eliminar este reto para todos los participantes?';

  @override
  String get challengePrivate => 'Privado';

  @override
  String get challengePublic => 'Público';

  @override
  String get challengeJoinNote =>
      'Los participantes verán cuáles de sus películas ves.';

  @override
  String get challengeFilms => 'Películas';

  @override
  String get challengePeople => 'Gente';

  @override
  String get challengeActivity => 'Actividad';

  @override
  String get challengesActivityTitle => 'En tus colecciones';

  @override
  String get challengeActivityEmpty =>
      'Cuando alguien se una o vea una película, lo verás aquí.';

  @override
  String get challengeYou => 'Tú';

  @override
  String challengeEventJoined(String name) {
    return '$name se ha unido';
  }

  @override
  String challengeEventWatched(String name, String film) {
    return '$name ha visto $film';
  }

  @override
  String challengeEventFinished(String name) {
    return '$name ha visto todas las películas';
  }

  @override
  String get challengeYouJoined => 'Te has unido';

  @override
  String challengeYouWatched(String film) {
    return 'Has visto $film';
  }

  @override
  String get challengeYouFinished => 'Has visto todas las películas';

  @override
  String challengeMark(String title) {
    return 'Marcar $title como vista';
  }

  @override
  String challengeUnmark(String title) {
    return 'Marcar $title como no vista';
  }

  @override
  String get challengeFailed => 'No ha funcionado. Inténtalo de nuevo.';

  @override
  String get challengeFormName => 'Nombre';

  @override
  String get challengeFormNameHint => 'Scorsese en un mes';

  @override
  String get challengeFormAbout => 'De qué va (opcional)';

  @override
  String get challengeFormAboutHint =>
      'Dos películas por semana y luego discutimos';

  @override
  String get challengeFormWho => 'Quién puede unirse';

  @override
  String get challengeFormPublic => 'Cualquiera puede encontrarlo y unirse.';

  @override
  String get challengeFormPrivate => 'Solo lo ven los amigos que invites.';

  @override
  String get challengeFormSearch => 'Busca una película para añadir';

  @override
  String get challengeFormNeedsName => 'Ponle nombre';

  @override
  String get challengeFormNeedsFilms => 'Añade al menos 2 películas';

  @override
  String get challengeFormFull =>
      'Un reto puede tener 30 películas como máximo';

  @override
  String challengeFormRemove(String title) {
    return 'Quitar $title';
  }

  @override
  String get challengeFormCreate => 'Crear reto';

  @override
  String get challengeFormDiscard => '¿Salir sin guardar?';

  @override
  String get chatChallengeShared => 'Ha compartido un reto';

  @override
  String get chatYouSharedChallenge => 'Has compartido un reto';

  @override
  String get challengeSuggestPopular => 'Retos populares';

  @override
  String challengeSuggestIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count retos',
      one: 'En 1 reto',
    );
    return '$_temp0';
  }

  @override
  String challengeSuggestMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ha creado $count retos',
      one: 'Ha creado 1 reto',
    );
    return '$_temp0';
  }

  @override
  String get profileChangePhoto => 'Cambiar foto';

  @override
  String get profileCoverLabel => 'Portada';

  @override
  String get profileAddCover => 'Añadir una portada';

  @override
  String get profileChangeCover => 'Cambiar portada';

  @override
  String get profileBioLabel => 'Biografía';

  @override
  String get profileBioPrompt => '¿Qué te encanta ver?';

  @override
  String get profileTheirNoTakes => 'Aún no hay opiniones.';

  @override
  String get profileTheirNoFilms => 'Aún no hay películas ni listas aquí.';

  @override
  String get aboutNewHere => '¿Es tu primera vez?';

  @override
  String get aboutStory => 'Nuestra historia';

  @override
  String get aboutPrivacy => 'Privacidad';

  @override
  String get ourStoryTitle => '¿Siete sobre diez de qué?';

  @override
  String get ourStoryTenFeelings =>
      'Doce sentimientos en lugar de diez puntos.';

  @override
  String get ourStoryTalk =>
      'Somos dos tipos que aman el cine y hablan demasiado de películas. Salen los créditos, se encienden las luces y ya estamos discutiendo sobre la última escena. Discutimos al salir, de camino a casa y por mensajes al día siguiente.';

  @override
  String get ourStoryNumber =>
      'Luego uno de los dos abría una app para decir qué le había parecido, y la app pedía un número. ¿Siete? ¿Ocho? Una película podía quitarnos el sueño toda la noche y acabar con la misma nota que otra olvidada el martes.';

  @override
  String get ourStoryScore => 'Una nota te dice cuánto. Nunca te dice qué.';

  @override
  String get ourStoryQuestion =>
      'Así que empezamos a hacernos otra pregunta. No «¿es buena?», sino «¿qué te hizo?». Me rompió el corazón. Me voló la cabeza. Me reí y luego me sentí mal por reírme. De esas respuestas podíamos hablar durante horas.';

  @override
  String get ourStoryPlace =>
      'Queríamos un lugar para esa conversación. Un sitio donde los cinéfilos compartan lo que sintieron, defiendan sus opiniones, descubran películas a través de la gente, se reten y conecten por lo que todos amamos: el cine.';

  @override
  String get ourStoryBuilt =>
      'No lo encontramos, así que lo creamos. No para cambiar cómo se ven las películas, sino cómo compartimos la experiencia.';

  @override
  String get ourStoryBeeTitle => '¿Por qué una abeja?';

  @override
  String get ourStoryBee =>
      'Una abeja sale, encuentra algo bueno y vuelve para contar a las demás dónde está. Nosotros hacemos lo mismo con las películas.';

  @override
  String get ourStoryEnd => 'Menos notas.\nMás emoción.\nMás cine.';

  @override
  String get ourStorySigned => 'Los dos de BFilm';

  @override
  String get guideTitle => 'Acabas de ver una película. ¿Y ahora qué?';

  @override
  String get guideLead =>
      'BFilm es un lugar para hablar de películas sin ponerles nota. Así funciona, de los créditos al chat de grupo. Los fotogramas funcionan, pruébalos.';

  @override
  String get guideFeelTitle => 'Di qué te hizo sentir';

  @override
  String get guideFeel =>
      'Hay doce sentimientos, de «Me encantó» a «Aburrida». Elige hasta tres. La página de cada película muestra qué les hizo a los demás.';

  @override
  String get guideTakeTitle => 'Escribe una opinión';

  @override
  String get guideTake =>
      'Una opinión es lo que piensas de una película, en una línea o en una página entera. Marca los spoilers y nadie los leerá sin querer.';

  @override
  String get guideTakeSample =>
      'Sabía cómo acababa y aun así contuve la respiración.';

  @override
  String get guideTopicTitle => 'Abre un tema';

  @override
  String get guideTopic =>
      'Un tema inicia una conversación: una pregunta, un debate, una encuesta o una sola escena. Puede tratar de una película o de alguien que las hace.';

  @override
  String get guideTopicSample =>
      '¿Qué película no entendiste hasta la segunda vez?';

  @override
  String get guideTopTitle => 'Elige tu Top 5';

  @override
  String get guideTop =>
      'Quien abre tu perfil ve primero tus cinco favoritas. Las eliges en Colecciones, donde también están Vistas, Por ver y tus listas.';

  @override
  String get guideRaceTitle => 'Compite con tus amigos';

  @override
  String get guideRace =>
      'Crea un reto de 2 a 30 películas e invita a tus amigos. Todos avanzan por la tira con cada película que ven.';

  @override
  String get guideRaceNext => 'Ver una película más';

  @override
  String get guideRaceAgain => 'Empezar de nuevo';

  @override
  String get guideChatTitle => 'Comentadlo';

  @override
  String get guideChat =>
      'Chatea con un amigo o un grupo y envíales una opinión, una lista o un reto.';

  @override
  String get guideChatOne => 'Acabo de terminarla. Tengo preguntas.';

  @override
  String get guideChatTwo => '¡Por fin! Empieza por el final.';

  @override
  String get guideChatThree => 'Dame una hora para recuperarme.';

  @override
  String get guideEndGuest =>
      'Leer está abierto a todos. Para publicar, responder y chatear, crea una cuenta gratis.';

  @override
  String get guideEnd => 'Eso es todo. Lo demás son películas.';

  @override
  String get privacyTitle => 'Tu privacidad';

  @override
  String get privacyLead =>
      'Lo que publicas es público. Lo que chateas queda entre tú y la gente del chat. BFilm no tiene anuncios ni analítica, y no vendemos tus datos.';

  @override
  String get privacyWho => 'Quién puede ver qué';

  @override
  String get privacyEveryone => 'Todo el mundo';

  @override
  String get privacyEveryoneNote => 'Incluso sin cuenta';

  @override
  String get privacyEveryoneSees =>
      'Tus opiniones y temas\nTus comentarios\nTus listas\nTu nombre y tu foto junto a ellos';

  @override
  String get privacyMembers => 'Miembros';

  @override
  String get privacyMembersNote => 'Cualquiera con sesión iniciada en BFilm';

  @override
  String get privacyMembersSee =>
      'Tu portada, tu biografía y tu Top 5\nLo que has visto y tu lista Por ver\nLos retos públicos en los que estás y cuánto llevas\nCuántos días seguidos llevas llenando tu cubo de palomitas, salvo que lo ocultes';

  @override
  String get privacyChosen => 'La gente que elijas';

  @override
  String get privacyChosenNote => 'Amigos y personas que invites';

  @override
  String get privacyChosenSee =>
      'Tus chats y lo que envías en ellos\nLos retos privados, para quienes participan';

  @override
  String get privacyOnlyYou => 'Solo tú';

  @override
  String get privacyOnlyYouNote => 'No se muestra a nadie más';

  @override
  String get privacyOnlyYouSees =>
      'Tu correo electrónico\nLas publicaciones y listas que guardaste';

  @override
  String get privacyKeep => 'Qué guardamos';

  @override
  String get privacyKeepAccount =>
      'Tu cuenta: tu correo, tu nombre de usuario y tu contraseña. La contraseña se guarda cifrada, así que no podemos leerla. Si entras con Google, recibimos tu correo, tu nombre y un identificador que te reconoce la próxima vez.';

  @override
  String get privacyKeepAdded =>
      'Lo que añades: tus fotos y biografía, películas, sentimientos, opiniones, temas, comentarios, listas y retos, quiénes son tus amigos y lo que guardas.';

  @override
  String get privacyKeepChats =>
      'Tus chats se guardan en nuestro servidor para que los encuentres en todos tus dispositivos. No están cifrados de extremo a extremo. En un chat directo, la otra persona puede ver cuándo lo leíste por última vez.';

  @override
  String get privacyHelpers => 'Quién nos ayuda con BFilm';

  @override
  String get privacyHelpersLead =>
      'Cada una de estas empresas hace una tarea. Cuando tu dispositivo se conecta directamente con una de ellas, ve tu dirección IP, como cualquier web.';

  @override
  String get privacyRender => 'Aloja nuestro servidor y nuestra base de datos.';

  @override
  String get privacySupabase =>
      'Guarda las fotos y los vídeos que sube la gente.';

  @override
  String get privacyGoogle =>
      'Muestra su botón en la página de acceso e inicia tu sesión si lo eliges.';

  @override
  String get privacyYoutube => 'Reproduce los tráileres.';

  @override
  String get privacyPosters =>
      'Envían los carteles y las fotos de actores y directores.';

  @override
  String get privacyTranslate =>
      'Entrega la web a tu navegador. Pasa las peticiones de la app a nuestro servidor y traduce una publicación cuando lo pides. El traductor recibe el texto, no tu nombre. Cuando te registras o inicias sesión, comprueba que eres una persona con datos técnicos de tu navegador y tu dirección de internet.';

  @override
  String get privacyDevice => 'Qué se queda en tu dispositivo';

  @override
  String get privacyDeviceBody =>
      'BFilm recuerda ahí que has iniciado sesión, tu tema e idioma, si se muestran los spoilers, si quieres el aviso de la noche, tus búsquedas recientes y qué historias de amigos has visto. Nada de eso se usa para seguirte en otras webs.';

  @override
  String get privacyDelete => 'Cambiar y eliminar';

  @override
  String get privacyDeleteBody =>
      'Puedes editar o eliminar tus opiniones, temas, comentarios, listas, retos y mensajes, y cambiar tu perfil, cuando quieras. Un mensaje eliminado se borra para todos en el chat.';

  @override
  String get privacyDeleteAccount =>
      'Aún no hay un botón para eliminar toda tu cuenta.';

  @override
  String privacyContact(String email) {
    return 'Escribe a $email';
  }

  @override
  String get privacyChanges => 'Si esto cambia';

  @override
  String get privacyChangesBody =>
      'Cuando BFilm empiece a recoger o compartir algo nuevo, lo diremos en esta página.';

  @override
  String privacyChanged(String date) {
    return 'Último cambio el $date';
  }

  @override
  String get coverChoose => 'Elige una portada';

  @override
  String get coverUpload => 'Usar tu propia foto';

  @override
  String get coverGradients => 'Degradados';

  @override
  String get coverColors => 'Colores lisos';

  @override
  String get coverRemove => 'Quitar portada';

  @override
  String coverColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(
      color,
      {
        'sand': 'Arena',
        'peach': 'Melocotón',
        'honey': 'Miel',
        'sage': 'Salvia',
        'sky': 'Azul cielo',
        'lilac': 'Lila',
        'brick': 'Rojo ladrillo',
        'forest': 'Verde bosque',
        'navy': 'Azul marino',
        'graphite': 'Grafito',
        'other': '$color',
      },
    );
    return '$_temp0';
  }

  @override
  String get spoilerAlert => 'Aviso de spoiler';

  @override
  String get exploreFilter => 'Filtrar';

  @override
  String get exploreFilterHint => 'Película, actor o equipo';

  @override
  String get exploreFilterDone => 'Listo';

  @override
  String get jobCinematographer => 'Dirección de fotografía';

  @override
  String get jobComposer => 'Música';

  @override
  String get jobEditor => 'Montaje';

  @override
  String exploreFilterClear(String name) {
    return 'Dejar de filtrar por $name';
  }

  @override
  String exploreFilterNothing(String name) {
    return 'Aún no hay nada sobre $name.';
  }

  @override
  String get exploreFilterShowAll => 'Mostrar todo';

  @override
  String get spoilersShow => 'Mostrar spoilers';

  @override
  String get spoilersShowNote =>
      'Las publicaciones con spoilers se abren sin aviso.';

  @override
  String get postSheetTakeBody => 'Elige una película y di qué te hizo sentir';

  @override
  String get postSheetTopic => 'Tema';

  @override
  String get postSheetTopicBody =>
      'Pregunta algo, abre un debate o una encuesta';

  @override
  String get postSheetList => 'Lista';

  @override
  String get postSheetListBody => 'Películas que van juntas';

  @override
  String get postSheetChallenge => 'Reto';

  @override
  String get postSheetChallengeBody => 'Ve varias películas con tus amigos';

  @override
  String get composerPageTitle => 'Nueva publicación';

  @override
  String get shelfPopular => 'Películas populares';

  @override
  String get shelfFriends => 'Entre amigos';

  @override
  String get shelfSoon => 'Próximas';

  @override
  String shelfFriendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count amigos',
      one: '1 amigo',
    );
    return '$_temp0';
  }

  @override
  String get shelfFriendsEmpty =>
      'Aquí aparecen las películas que tus amigos ven y guardan.';

  @override
  String get shelfFindFriends => 'Encontrar amigos';

  @override
  String get shelfNext => 'Más películas';

  @override
  String get shelfBack => 'Películas anteriores';

  @override
  String get activityTab => 'Actividad';

  @override
  String get activityToday => 'Hoy';

  @override
  String activityShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Habéis visto $count películas en común',
      one: 'Habéis visto 1 película en común',
    );
    return '$_temp0';
  }

  @override
  String get activitySeenToo => 'Tú también';

  @override
  String activityWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ha visto $count películas',
      one: 'Ha visto',
    );
    return '$_temp0';
  }

  @override
  String get activityWatchlist => 'Quiere ver';

  @override
  String get activityTopFive => 'Añadida a sus cinco favoritas';

  @override
  String get activityPosted => 'Ha publicado';

  @override
  String activityReplied(String name) {
    return 'Respondió a $name';
  }

  @override
  String get activityRepliedYours => 'Te respondió';

  @override
  String get activityRepliedOwn => 'Respondió en su propia publicación';

  @override
  String activityLiked(String name) {
    return 'Le gustó una publicación de $name';
  }

  @override
  String get activityLikedYours => 'Le gustó tu publicación';

  @override
  String get activityListMade => 'Creó una lista';

  @override
  String activityListReplied(String name) {
    return 'Comentó una lista de $name';
  }

  @override
  String get activityListRepliedYours => 'Comentó tu lista';

  @override
  String get activityListRepliedOwn => 'Comentó su propia lista';

  @override
  String activityListLiked(String name) {
    return 'Le gustó una lista de $name';
  }

  @override
  String get activityListLikedYours => 'Le gustó tu lista';

  @override
  String get activityOwnNote =>
      'Esto es lo que ven tus amigos en tu perfil. Nadie más lo ve.';

  @override
  String activityEmpty(String name) {
    return 'Nada por ahora. Aquí aparecerá lo que $name vea, escriba y le guste.';
  }

  @override
  String get activityEmptyOwn =>
      'Nada por ahora. Lo que ves, escribes y te gusta aparece aquí para tus amigos.';

  @override
  String get activityOlder => 'Mostrar anteriores';

  @override
  String get translateAll => 'Traducir todo';

  @override
  String get translateAllHint =>
      'Traducir la publicación y todas las respuestas';

  @override
  String get translateAllBusy => 'Traduciendo…';

  @override
  String get translateNothing => 'Todo esto ya está en tu idioma.';

  @override
  String get translatePartly => 'Una parte no se pudo traducir.';

  @override
  String get tourPick =>
      '¡Bzzz! Soy la abeja de BFilm. ¿En qué idioma charlamos? Elige y haré como si hubiera nacido hablándolo.';

  @override
  String get tourWelcome => '¡Bienvenidos, honorables primeros usuarios!';

  @override
  String get tourAbout =>
      'BFilm es la casa de quienes aman el cine: di lo que piensas, mira lo que sintieron tus amigos, guarda tus listas y encuentra la película de esta noche. Nos hace muy felices que seas de los primeros. Hasta me pulí las antenas.';

  @override
  String get tourStart => 'Empezar el recorrido';

  @override
  String get tourNext => 'Siguiente';

  @override
  String get tourBack => 'Atrás';

  @override
  String get tourMore => 'Cuéntame más';

  @override
  String get tourSkip => 'Ir a las preguntas';

  @override
  String get tourSkipAll => 'Cerrar el recorrido';

  @override
  String get tourReplay => 'Hacer el recorrido';

  @override
  String get tourComposeSay =>
      'En esta línea empieza todo. Tócala y cuenta al mundo qué te pareció una película.';

  @override
  String get tourComposeMore =>
      'Una opinión, una pregunta, una encuesta, hasta un vídeo. Los spoilers quedan borrosos hasta que alguien se atreve. Una vez conté un final. Aún no me hablan.';

  @override
  String get tourSearchSay =>
      '¿Buscas una película? Aquí: películas, equipo y miembros en un solo sitio.';

  @override
  String get tourSearchMore =>
      'Pulsa la tecla / y salto ahí. Más rápida que yo hacia un picnic.';

  @override
  String get tourFilmsSay =>
      'Cada póster es una puerta. Detrás: historia, reparto, dónde verla y tráiler.';

  @override
  String get tourFilmsMore =>
      'En la página de una película eliges hasta 3 emociones. «Hambre» no es una. Pregunté.';

  @override
  String get tourInboxSay => 'Aquí viven tus chats, a solas o en grupo.';

  @override
  String get tourInboxMore =>
      'Manda una película al chat. «TIENES que ver esto» por fin tiene botón.';

  @override
  String get tourListsSay =>
      'Tu perfil: tus películas favoritas, vistas, por ver y tus propias listas.';

  @override
  String get tourListsMore =>
      '¿Dudas esta noche? Elige al azar de tu lista y échame la culpa.';

  @override
  String get tourChallengesSay =>
      'Retos: termina una saga entera, película a película.';

  @override
  String get tourChallengesMore =>
      'Reta a un amigo. Recibe una tarjeta y recordatorios. Palomitas no incluidas. Me las comí.';

  @override
  String get tourBellSay =>
      'La campana avisa quién respondió, quién te mencionó y quién quiere ser tu amigo.';

  @override
  String get tourBellMore => 'Un número rojo: alguien opina sobre tu opinión.';

  @override
  String get tourPostSay =>
      '¿Con prisa? Este botón abre el editor desde cualquier página.';

  @override
  String get tourPostMore =>
      'Escribe en caliente. A diferencia de la miel, las opiniones caducan.';

  @override
  String get tourThemeSay =>
      '¿Búho o abeja madrugadora? Aquí cambias entre claro y oscuro.';

  @override
  String get tourThemeMore =>
      'Oscuro para el cine, claro para fingir que trabajas.';

  @override
  String get tourProfileSay =>
      'Y este eres tú: opiniones, estadísticas y portada.';

  @override
  String get tourProfileMore =>
      '¿Cambiaste de opinión sobre una película? Edítala. Yo nunca lo necesito. Siempre tengo razón.';

  @override
  String get tourAskTrip => 'Antes de irme volando: ¿qué tal el viaje?';

  @override
  String get tourAskBetter =>
      '¿Qué debemos mejorar? Sinceridad, que tengo aguijón.';

  @override
  String get tourAskHint => 'Confuso, falta, feo, bonito…';

  @override
  String get tourAskFriend => 'La última: ¿invitarías a un amigo?';

  @override
  String get tourYes => 'Sí';

  @override
  String get tourMaybe => 'Quizá';

  @override
  String get tourNotYet => 'Todavía no';

  @override
  String get tourSend => 'Enviar';

  @override
  String get tourBye =>
      '¡Gracias! Fuiste una compañía estupenda. La app es tuya. Si me extrañas, toca la abejita. ¡Bzz-adiós!';

  @override
  String get tourCopy => 'Copiar mis respuestas';

  @override
  String get tourCopied => '¡Copiado! Pégalo en un mensaje a quien te invitó.';

  @override
  String get tourStay => 'Quedarme en la app';

  @override
  String get tourExploreSay =>
      'Esto es Explorar, la plaza del pueblo. Todo, Opiniones, Temas y Listas: elige tu sabor.';

  @override
  String get tourExploreMore =>
      'Las opiniones hablan de películas, los temas son conversaciones, las listas son películas apiladas con cariño. El filtro afina.';

  @override
  String get tourWatchTask =>
      '¡Primera misión! Busca una película, ábrela y pulsa «Por ver». Espero. Tengo aperitivos.';

  @override
  String get tourWatchHint =>
      'Haz clic en el buscador, escribe un título como Matrix, elige la película y pulsa el reloj.';

  @override
  String get tourWatchDone =>
      '¡Mírate! Guardada. Te espera en Colecciones, en Por ver, hasta la noche de cine.';

  @override
  String get tourOpenTask =>
      'Misión dos: abre Colecciones, a la izquierda. Héroes, por aquí.';

  @override
  String get tourOpenHint => 'Es el montoncito de tarjetas. Difícil no verlo.';

  @override
  String get tourOpenDone => 'Encontraste la arena. Sagas ordenadas por tipo.';

  @override
  String get tourJoinTask => 'Misión tres: elige una saga y pulsa Unirme.';

  @override
  String get tourJoinHint =>
      'Abre una tarjeta y pulsa Unirme. Sus películas caen solas en tu lista Por ver.';

  @override
  String get tourJoinDone =>
      '¡Dentro! Todas las películas de la saga están en tu lista Por ver.';

  @override
  String get tourPretendTask =>
      'Ahora hagamos como que viste una. Marca el circulito de una película.';

  @override
  String get tourPretendHint =>
      'La marca de verdad en tu cuenta. Márcala otra vez o pulsa Deshacer para quitarla.';

  @override
  String get tourPretendDone =>
      '¡Pum! Pasó a Vistas y tu cara acaba de avanzar en la cinta.';

  @override
  String get tourTrackSay =>
      'Esta cinta es la carrera. Cada cara está en su número de películas vistas: ves quién va ganando.';

  @override
  String get tourTrackMore => 'Ve todas y ganas. Si no… quedan las palomitas.';

  @override
  String tourFriendTask(String name) {
    return 'Última misión: seguir a alguien. Busca a $name, abre el perfil y pulsa Seguir.';
  }

  @override
  String tourFriendHint(String name) {
    return 'Escribe $name en el buscador, elige al miembro y pulsa Seguir.';
  }

  @override
  String tourFriendDone(String name) {
    return '¡Hecho, ya le sigues! $name estará encantado. Supongo. Yo lo estaría.';
  }

  @override
  String get tourSkipTask => 'Saltar esta misión';

  @override
  String get tourHide => 'Ocultar';

  @override
  String get tourGuest =>
      'Algunas misiones necesitan cuenta. Crea una y llámame para jugarlas todas.';

  @override
  String get tourSendNote =>
      'Tus respuestas van al equipo de BFilm, con tu nombre de usuario si has iniciado sesión.';

  @override
  String get tourSent => 'Tus respuestas llegaron al equipo. ✓';

  @override
  String get tourSendFailed =>
      'No pude enviar tus respuestas. Reinténtalo o cópialas y mándaselas a quien te invitó.';

  @override
  String get tourRetry => 'Reintentar';

  @override
  String get privacyKeepReview =>
      'Tu opinión sobre el recorrido, si la envías: tus respuestas e idioma, con tu cuenta si has iniciado sesión. Solo la lee el equipo de BFilm.';

  @override
  String get randomPick => 'Elige una película por mí';

  @override
  String get randomHint => 'Mantén pulsado, muévete y suelta para elegir';

  @override
  String get randomClose => 'Cerrar';

  @override
  String get exploreFilterPopular => 'Popular';

  @override
  String get shelfThisWeek => 'Esta semana';

  @override
  String get shelfThisMonth => 'Este mes';

  @override
  String get sideHide => 'Ocultar';

  @override
  String get sideShow => 'Mostrar';

  @override
  String get favoritesFind => 'Busca una película para añadir';

  @override
  String get challengePickTitle => '¿Qué van a ver juntos?';

  @override
  String challengePickNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continuar con $count colecciones',
      one: 'Continuar con 1 colección',
      zero: 'Elige una colección',
    );
    return '$_temp0';
  }

  @override
  String get filmLogRewatch => 'Añadir otra vez';

  @override
  String get filmWatchHistory => 'Historial';

  @override
  String get filmRemoveWatched => 'Quitar de vistas';

  @override
  String get filmRewatchLogged => 'Añadida otra vez';

  @override
  String filmLastWatched(String date) {
    return 'Vista por última vez: $date';
  }

  @override
  String get filmFirstWatch => 'Primera vez';

  @override
  String get filmRewatch => 'Otra vez';

  @override
  String get authForgotTitle => '¿Has olvidado la contraseña?';

  @override
  String get authForgotBody =>
      'Escribe tu correo. Te enviaremos un código para elegir una nueva.';

  @override
  String get authForgotSend => 'Enviar código';

  @override
  String get authCodeTitle => 'Revisa tu correo';

  @override
  String authCodeBody(String email) {
    return 'Si $email tiene una cuenta de BFilm, un código de 6 cifras está en camino. Funciona durante 15 minutos. Mira también en spam.';
  }

  @override
  String get authCodeLabel => 'Código de 6 cifras';

  @override
  String get authCodeWrong => 'El código es incorrecto o ha caducado.';

  @override
  String get authCodeAgain => 'Enviar otro código';

  @override
  String authCodeAgainIn(int seconds) {
    return 'Enviar otro código en $seconds s';
  }

  @override
  String get authNewPasswordTitle => 'Elige una contraseña nueva';

  @override
  String get authNewPasswordBody =>
      'Entrarás aquí y se cerrará la sesión en tus otros dispositivos.';

  @override
  String get authNewPasswordSave => 'Guardar y entrar';

  @override
  String get authNewPasswordDone => 'Contraseña cambiada';

  @override
  String get authResetUnavailable =>
      'Ahora no se puede restablecer la contraseña. Inténtalo más tarde.';

  @override
  String get authResetTooMany =>
      'Demasiados intentos. Espera un poco y vuelve a intentarlo.';

  @override
  String get collectionWatchAll => 'Míralas todas.';

  @override
  String filmYourTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tus opiniones',
      one: 'Tu opinión',
    );
    return '$_temp0';
  }

  @override
  String get filmOtherTakes => 'Otras opiniones';

  @override
  String get takeWriteAgain => '¿Algo más que decir?';

  @override
  String get takeMissingFeeling => 'Elige primero una emoción';

  @override
  String takeEditLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas más',
      one: '1 hora más',
    );
    return 'Puedes editarla $_temp0';
  }

  @override
  String takeEditLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos más',
      one: '1 minuto más',
    );
    return 'Puedes editarla $_temp0';
  }

  @override
  String get takeEditClosed =>
      'Una opinión se puede editar durante 24 horas. Aún puedes archivarla o eliminarla.';

  @override
  String get takeActionArchive => 'Archivar';

  @override
  String get takeActionUnarchive => 'Recuperar';

  @override
  String get takeArchived => 'Archivada. Solo tú la ves.';

  @override
  String get takeBroughtBack => 'Todos la ven de nuevo.';

  @override
  String get takeArchiveFailed => 'No se pudo. Inténtalo otra vez.';

  @override
  String takesArchived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivadas',
      one: '1 archivada',
    );
    return '$_temp0';
  }

  @override
  String get takesArchivedNote => 'Solo tú las ves.';

  @override
  String get filmNoStory => 'Aún no hay descripción.';

  @override
  String get streakTitle => 'Cubo de palomitas';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String streakInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días seguidos',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String streakRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días seguidos',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String streakDayNumber(int count) {
    return 'Día $count';
  }

  @override
  String get streakSpilled => 'Se te cayeron las palomitas.';

  @override
  String streakSpilledBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lo mantuviste $count días.',
      one: 'Lo mantuviste 1 día.',
    );
    return '$_temp0 Empieza a llenarlo otra vez hoy.';
  }

  @override
  String get streakEmpty => 'Tu cubo está vacío.';

  @override
  String get streakEmptyBody =>
      'Haz una pequeña cosa hoy y empezará a llenarse.';

  @override
  String get streakAtRisk => 'Tus palomitas están a punto de caerse.';

  @override
  String streakAtRiskBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Una pequeña cosa antes de medianoche salva tus $count días.',
      one: 'Una pequeña cosa antes de medianoche salva tu primer día.',
    );
    return '$_temp0';
  }

  @override
  String get streakNotYet => 'Haz una pequeña cosa hoy para mantenerlo.';

  @override
  String get streakFull => '¡Tu cubo está lleno!';

  @override
  String streakMoreShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count días para llenarlo',
      one: 'Falta 1 día para llenarlo',
    );
    return '$_temp0';
  }

  @override
  String get streakSafe => 'Lleno por hoy';

  @override
  String get streakReact => 'Reacciona';

  @override
  String get streakReactBody => 'a una opinión o a una película';

  @override
  String get streakComment => 'Comenta';

  @override
  String get streakCommentBody => 'en un debate';

  @override
  String get streakLog => 'Registra una película';

  @override
  String get streakLogBody => 'que viste';

  @override
  String get streakSavePicture => 'Guardar imagen';

  @override
  String streakShareText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Llevo $count días llenando mi cubo de palomitas en BFilm.',
      one: 'Llevo 1 día llenando mi cubo de palomitas en BFilm.',
    );
    return '$_temp0';
  }

  @override
  String get streakOnProfile => 'Mostrarlo junto a tu nombre';

  @override
  String get streakRemind => 'Recordármelo a las 20:00';

  @override
  String get streakRemindWeb =>
      'Funciona mientras BFilm esté abierto en tu navegador';

  @override
  String get streakRemindOff =>
      'Las notificaciones de BFilm están desactivadas. Actívalas primero en los ajustes.';

  @override
  String get guideStreakTitle => 'Ven cada día';

  @override
  String get guideStreak =>
      'Reacciona, comenta o registra una película. Una pequeña cosa al día mantiene lleno tu cubo de palomitas.';

  @override
  String get guideStreakTry => 'Tócalo para sumar un día';

  @override
  String get privacyKeepStreak =>
      'Tu cubo de palomitas: los días en que reaccionaste, comentaste, publicaste o registraste una película, y el desfase de tu reloj, para que el día termine a tu medianoche.';

  @override
  String noticeOnePerson(String name) {
    return '$name';
  }

  @override
  String noticeTwoPeople(String one, String two) {
    return '$one y $two';
  }

  @override
  String noticeManyPeople(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas más',
      one: '1 persona más',
    );
    return '$name y $_temp0';
  }

  @override
  String noticeBothSeen(String film) {
    return 'Tenéis $film en común.';
  }

  @override
  String get noticeFriendsNow =>
      'Ya sois amigos. Rompe el hielo con una película.';

  @override
  String noticePicked(String name, String film) {
    return '$name ha elegido $film para ti';
  }

  @override
  String noticeSentTake(String name, String film) {
    return '$name te ha enviado una opinión sobre $film';
  }

  @override
  String noticeWatchedYours(String name, String film) {
    return '$name ha visto $film gracias a ti';
  }

  @override
  String noticeTheyFelt(String feeling) {
    return 'Lo que sintió: $feeling';
  }

  @override
  String noticeSaving(String name) {
    return '$name se guarda tu recomendación';
  }

  @override
  String noticeOnTheirList(String film) {
    return '$film está en su lista Por ver.';
  }

  @override
  String noticeWroteAbout(String name, String film) {
    return '$name ha escrito sobre $film';
  }

  @override
  String get noticeDoYouAgree => 'Tú también la has visto. ¿Estás de acuerdo?';

  @override
  String noticeMadeList(String name, String list) {
    return '$name ha creado una lista: $list';
  }

  @override
  String noticeListSeen(String films, int seen) {
    return '$films. Has visto $seen.';
  }

  @override
  String noticeOpinion(String name) {
    return '$name quiere tu opinión';
  }

  @override
  String noticeAnsweredTake(int count, String who, String film) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who han respondido a tu opinión sobre $film',
      one: '$who ha respondido a tu opinión sobre $film',
    );
    return '$_temp0';
  }

  @override
  String noticeAnsweredPost(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who han respondido a tu publicación',
      one: '$who ha respondido a tu publicación',
    );
    return '$_temp0';
  }

  @override
  String noticeChangedMind(String name, String film) {
    return 'Has hecho cambiar de opinión a $name sobre $film';
  }

  @override
  String noticeFairPoint(String name) {
    return '$name no está de acuerdo, pero lo ve justo';
  }

  @override
  String noticeReplied(String name) {
    return '$name te ha respondido';
  }

  @override
  String noticeMentioned(String name) {
    return '$name te ha mencionado';
  }

  @override
  String noticeMentionedIn(String name, String list) {
    return '$name te ha mencionado en $list';
  }

  @override
  String noticeLikedTake(int count, String who, String film) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A $who les gusta tu opinión sobre $film',
      one: 'A $who le gusta tu opinión sobre $film',
    );
    return '$_temp0';
  }

  @override
  String noticeLikedPost(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A $who les gusta tu publicación',
      one: 'A $who le gusta tu publicación',
    );
    return '$_temp0';
  }

  @override
  String noticeLikedComment(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A $who les gusta tu comentario',
      one: 'A $who le gusta tu comentario',
    );
    return '$_temp0';
  }

  @override
  String noticeLikedList(int count, String who, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A $who les gusta $list',
      one: 'A $who le gusta $list',
    );
    return '$_temp0';
  }

  @override
  String noticeListComment(int count, String who, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who han comentado en $list',
      one: '$who ha comentado en $list',
    );
    return '$_temp0';
  }

  @override
  String get noticeFirstAnswer => 'Tu pregunta tiene su primera respuesta';

  @override
  String get noticeTopicBusy => 'Tu tema da que hablar';

  @override
  String noticeAnswersToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respuestas hoy',
      one: '1 respuesta hoy',
    );
    return '$_temp0';
  }

  @override
  String noticePollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas han votado en tu encuesta',
      one: '1 persona ha votado en tu encuesta',
    );
    return '$_temp0';
  }

  @override
  String noticeLeads(String option, int percent) {
    return '$option va en cabeza con un $percent %';
  }

  @override
  String noticeTakeSaves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas han guardado tu publicación',
      one: '1 persona ha guardado tu publicación',
    );
    return '$_temp0';
  }

  @override
  String noticeListSaves(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas han guardado $list',
      one: '1 persona ha guardado $list',
    );
    return '$_temp0';
  }

  @override
  String get noticeComeBack => 'Quieren volver a ella.';

  @override
  String get noticeNextFromYou =>
      'Su próxima película puede salir de tu lista.';

  @override
  String noticeTakeTop(String film) {
    return 'Tu opinión es la número uno sobre $film';
  }

  @override
  String get noticeMostLiked => 'Es la que más gusta.';

  @override
  String noticeFeltSame(String name, String film) {
    return '$name sintió lo mismo con $film';
  }

  @override
  String noticeBothSaid(String feeling) {
    return 'Decís lo mismo: $feeling.';
  }

  @override
  String noticeYouLoved(String film, String name) {
    return 'Te encantó $film. A $name, no.';
  }

  @override
  String noticeTheyLoved(String name, String film) {
    return 'A $name le encantó $film. A ti, no.';
  }

  @override
  String get noticeExplain => 'Alguien tiene que explicarse.';

  @override
  String noticeJustWatched(String name, String film) {
    return '$name acaba de ver $film';
  }

  @override
  String get noticeAskThem => 'Tú la has visto. Pregúntale qué le pareció.';

  @override
  String noticeFriendsWatched(int count, String film) {
    return '$count amigos han visto $film esta semana';
  }

  @override
  String get noticeNotYou => 'Solo faltas tú.';

  @override
  String noticeWatchedFromList(String name, String film) {
    return '$name ha visto $film, de tu lista Por ver';
  }

  @override
  String noticeFilmMatch(String who, String film) {
    return '$who y tú queréis ver $film';
  }

  @override
  String get noticeMovieNight => '¿Noche de peli?';

  @override
  String noticeFilmBusy(String film) {
    return 'Se está hablando de $film';
  }

  @override
  String noticeLastHour(int count) {
    return '$count respuestas en la última hora';
  }

  @override
  String noticeChallenge(String name, String title) {
    return '$name te reta: $title';
  }

  @override
  String noticeWaiting(String name) {
    return '$name te espera';
  }

  @override
  String noticeTookChallenge(String name) {
    return '$name acepta tu reto';
  }

  @override
  String noticePassed(String name) {
    return '$name te acaba de adelantar';
  }

  @override
  String get noticeOneLeft => 'Solo queda una película';

  @override
  String noticeFinishWith(String title, String film) {
    return 'Termina $title con $film.';
  }

  @override
  String noticeFinished(String name, String title) {
    return '$name ha terminado $title';
  }

  @override
  String noticeToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te quedan $count películas.',
      one: 'Te queda 1 película.',
    );
    return '$_temp0';
  }

  @override
  String get noticeLastOne => 'Han terminado todos menos tú';

  @override
  String noticeKeepSeat(String title) {
    return '$title. Te guardan el sitio.';
  }

  @override
  String noticeYouFinished(String title) {
    return 'Has terminado $title';
  }

  @override
  String get noticeBucketFull => '¡Tu cubo está lleno!';

  @override
  String noticeShowOff(int count) {
    return '$count días seguidos. Presume de ello.';
  }

  @override
  String noticeWhy(String feeling) {
    return 'Dijiste $feeling. ¿Por qué?';
  }

  @override
  String noticeStillFresh(String film) {
    return 'Aún tienes $film reciente.';
  }

  @override
  String noticeWaits(String film) {
    return '$film te sigue esperando';
  }

  @override
  String noticeWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: 'una semana',
    );
    return 'En Por ver desde hace $_temp0.';
  }

  @override
  String noticeOnService(String film, String service) {
    return '$film ya está en $service';
  }

  @override
  String get noticeItsOnYours => 'Está en tu lista Por ver.';

  @override
  String noticeOut(String film) {
    return '$film ya se ha estrenado';
  }

  @override
  String get noticeWaitedFor => 'La estabas esperando.';

  @override
  String noticeYearAgo(String film) {
    return 'Hace un año viste $film';
  }

  @override
  String noticeStillTrue(String feeling) {
    return 'Dijiste $feeling. ¿Sigue siendo así?';
  }

  @override
  String get noticeSeeAgain => '¿La ves otra vez?';

  @override
  String noticeFilmCount(int count) {
    return 'Ya van $count películas';
  }

  @override
  String noticeNumberWas(int count, String film) {
    return 'La número $count fue $film.';
  }

  @override
  String noticeTopThree(int rank) {
    return 'Fuiste número $rank la semana pasada';
  }

  @override
  String get noticeAmongLiked =>
      'Tus opiniones fueron de las que más gustaron.';

  @override
  String get noticeWeek => 'Tu semana en películas';

  @override
  String noticeWeekMostly(String films, String feeling) {
    return '$films, sobre todo $feeling.';
  }

  @override
  String noticeClosest(String name) {
    return 'Quien más coincide contigo: $name.';
  }

  @override
  String noticeFriendsAway(int count) {
    return 'Tus amigos han visto $count películas';
  }

  @override
  String get noticeWhileAway => 'Mientras no estabas.';

  @override
  String noticeCameUp(String film, int count) {
    return '$film salió $count veces.';
  }

  @override
  String get noticeBetterTogether => 'El cine es mejor con amigos';

  @override
  String get noticeTrust => 'Encuentra a alguien de cuyo gusto te fíes.';

  @override
  String get noticeEditClosing => 'Última hora para editar tu opinión';

  @override
  String noticeStaysAsIs(String film) {
    return 'Sobre $film. Después se queda como está.';
  }

  @override
  String noticeMinutesLeft(int count) {
    return 'quedan $count min';
  }

  @override
  String get noticePassword => 'Se ha cambiado tu contraseña';

  @override
  String get noticeSecure => '¿No has sido tú? Protege tu cuenta.';

  @override
  String get noticeEmail => 'Se ha cambiado tu correo';

  @override
  String noticeEmailNow(String email) {
    return 'Ahora es $email. ¿No has sido tú?';
  }

  @override
  String get noticeAddToWatch => 'Añadir a Por ver';

  @override
  String get noticeOnToWatch => 'En Por ver';

  @override
  String noticeKeptTold(String name) {
    return 'En Por ver. $name lo sabe.';
  }

  @override
  String get noticeRead => 'Leer';

  @override
  String get noticeAsk => 'Preguntar';

  @override
  String get noticeTalk => 'Hablar de ello';

  @override
  String get noticeSeeList => 'Ver la lista';

  @override
  String get noticeAnswer => 'Responder';

  @override
  String get noticeJoinIn => 'Participar';

  @override
  String get noticeSeeResult => 'Ver el resultado';

  @override
  String get noticePlan => 'Elegir una noche';

  @override
  String get noticeWatchNext => 'Ver la siguiente';

  @override
  String get noticeSeeRace => 'Ver la carrera';

  @override
  String get noticeCatchUp => 'Alcanzar';

  @override
  String get noticeCongratulate => 'Felicitar';

  @override
  String get noticeSeeIt => 'Ver';

  @override
  String get noticeStartAgain => 'Empezar de nuevo';

  @override
  String get noticeSaveBucket => 'Salvarlo';

  @override
  String get noticeSeeFilm => 'Ver la película';

  @override
  String get noticeSeeStats => 'Ver tus estadísticas';

  @override
  String get noticeSeeBoard => 'Ver la clasificación';

  @override
  String get noticeNotMe => 'No he sido yo';

  @override
  String get noticeYouReplied => 'Has respondido';

  @override
  String get noticeYouAreIn => 'Estás dentro';

  @override
  String noticeDraftAsk(String film) {
    return '¿Qué te pareció $film?';
  }

  @override
  String noticeDraftNight(String film) {
    return '¿Noche de peli con $film? ¿Qué día te va bien?';
  }

  @override
  String noticeDraftWellDone(String title) {
    return '¡Enhorabuena por $title!';
  }

  @override
  String get noticeTabAnswers => 'Respuestas';

  @override
  String get noticeTabYou => 'Tú';

  @override
  String get noticeFewer => 'Menos como esta';

  @override
  String noticeQuietNow(String part) {
    return '$part: en silencio desde ahora';
  }

  @override
  String get noticeSettingsHint =>
      'Lo que apagues sigue en la lista, sin número ni aviso.';

  @override
  String get noticeSetFriends => 'Amigos y recomendaciones';

  @override
  String get noticeSetAnswers => 'Respuestas y me gusta';

  @override
  String get noticeSetCommon => 'Películas en común';

  @override
  String get noticeSetChats => 'Chats';

  @override
  String get noticeSetMe => 'Palomitas, recordatorios y resúmenes';

  @override
  String get noticeSetMatch => 'Cuando queréis ver la misma película';

  @override
  String get noticeSetMatchBody =>
      'Os avisa cuando la misma película está en vuestras listas Por ver. Solo con amigos que también lo activen.';

  @override
  String get noticeSafetyNote =>
      'La seguridad de la cuenta está siempre activa.';

  @override
  String noticeNewMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensajes nuevos',
      one: '1 mensaje nuevo',
    );
    return '$_temp0';
  }

  @override
  String noticeAddedYou(String name, String group) {
    return '$name te ha añadido a $group';
  }

  @override
  String get noticeSayHello => 'Saludar';

  @override
  String noticeChoosing(String group) {
    return '$group está eligiendo';
  }

  @override
  String get noticeVote => 'Votar';

  @override
  String noticeReacted(String name) {
    return '$name ha reaccionado a tu mensaje';
  }

  @override
  String noticeShouldStay(String group) {
    return '¿Sigue $group?';
  }

  @override
  String get noticeOwnerLeaves =>
      'Quien lo gestiona quiere irse. Tienes 24 horas.';

  @override
  String noticeWhoOwns(String group) {
    return '¿Quién se encarga de $group?';
  }

  @override
  String get noticeGroupStays => 'El grupo sigue. Elige a alguien.';

  @override
  String noticeGroupYours(String group) {
    return 'Ahora te encargas de $group';
  }

  @override
  String get noticeHourToVote => 'Queda 1 hora para votar';

  @override
  String get topicEditTitle => 'Editar tu tema';

  @override
  String get commentEditTitle => 'Editar tu comentario';

  @override
  String get editSaved => 'Cambios guardados.';

  @override
  String get commentDeleteTitle => '¿Eliminar este comentario?';

  @override
  String get commentDeleteBody =>
      'Se eliminará para todos, junto con sus respuestas.';

  @override
  String get commentDeleted => 'Comentario eliminado.';

  @override
  String get composerCover => 'Película o persona';

  @override
  String get composerOptional => 'Opcional';

  @override
  String get composerRemoveCover => 'Quitar';

  @override
  String composerRemoveChoice(int number) {
    return 'Quitar la respuesta $number';
  }

  @override
  String get commentDeleteAlone => 'Se eliminará para todos.';

  @override
  String get editDiscardBody => 'Se quedará como estaba.';

  @override
  String get editDropped => 'Cambios descartados.';

  @override
  String get takeDiscardTitle => '¿Descartar esta opinión?';
}
