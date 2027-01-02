// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get listStepFilms => 'Filmes';

  @override
  String get listStepName => 'Nome';

  @override
  String get listFilmsLead => 'O que entra na sua lista?';

  @override
  String get listFilmsSub =>
      'Procure filmes e adicione. Todos vão ver nesta ordem.';

  @override
  String get listSearchPrompt => 'Procure um filme para adicionar';

  @override
  String get listSearchMore => 'Procure mais filmes ou já dê um nome à lista';

  @override
  String get listDragToReorder => 'Arraste para ordenar';

  @override
  String get listNameLead => 'Dê um nome à sua lista';

  @override
  String get listNameSub => 'Um nome curto e fácil de reconhecer.';

  @override
  String get listEditFilms => 'Editar filmes';

  @override
  String get listMissingFilms => 'Adicione pelo menos um filme';

  @override
  String get listMissingName => 'Dê um nome à lista para publicar';

  @override
  String get listPreviewUntitled => 'Lista sem nome';

  @override
  String get listDiscardTitle => 'Descartar esta lista?';

  @override
  String get listDiscardEditTitle => 'Descartar as alterações?';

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
  String get createStepFilm => 'Filme';

  @override
  String get createStepWrite => 'Escrever';

  @override
  String get createStepStyle => 'Conferir';

  @override
  String get createFilmLead => 'É sobre qual filme?';

  @override
  String get createFilmSub =>
      'Toda publicação é sobre um filme ou uma foto. Enquetes são à parte.';

  @override
  String get createStartPoll => 'Criar uma enquete';

  @override
  String get createWriteSub => 'Escolha um formato e escreva.';

  @override
  String get createWritePollSub =>
      'Faça uma pergunta e ofereça de 2 a 4 respostas.';

  @override
  String get createStyleLead => 'Últimos retoques';

  @override
  String get createStyleSub => 'Esconda spoilers e confira sua publicação.';

  @override
  String get createSpoilerOnHint => 'Fica borrado até a pessoa tocar.';

  @override
  String get createSpoilerOffHint => 'Todos veem na hora.';

  @override
  String get createLivePreview => 'Prévia';

  @override
  String get createSummaryNoFilm => 'Sem filme: uma enquete';

  @override
  String get createSummarySpoiler => 'Escondido por um aviso de spoiler';

  @override
  String get createSummaryVisible => 'Visível para todos na hora';

  @override
  String get createMissingFilm => 'Escolha um filme para continuar';

  @override
  String get createMissingPhoto => 'Escolha uma foto para continuar';

  @override
  String get createMissingText => 'Escreva algo para continuar';

  @override
  String get createMissingScene => 'Dê um nome à cena para continuar';

  @override
  String get createMissingFeeling => 'Escolha o que você sentiu';

  @override
  String get createMissingOptions => 'Adicione pelo menos duas respostas';

  @override
  String get createBack => 'Voltar';

  @override
  String get createDiscardTitle => 'Descartar esta publicação?';

  @override
  String get createDiscardBody => 'O que você escreveu não será salvo.';

  @override
  String get createDiscard => 'Descartar';

  @override
  String get createKeepEditing => 'Continuar editando';

  @override
  String get createPosted => 'Publicado';

  @override
  String createStepOf(int number, int total, String name) {
    return 'Etapa $number de $total: $name';
  }

  @override
  String homePointsLabel(int points) {
    return '$points Points';
  }

  @override
  String get homeTop5Title => 'Filmes favoritos';

  @override
  String get homeTop5AddLabel => 'Adicionar um filme ao seu Top 5';

  @override
  String get homeCollectionsTitle => 'Coleções';

  @override
  String get homeTabYou => 'Você';

  @override
  String get homeTabFriends => 'Amigos';

  @override
  String get homeTabExplore => 'Explorar';

  @override
  String get homeTabFilms => 'Films';

  @override
  String get homePopularTakesTitle => 'Opiniões populares';

  @override
  String get homeTrendingTopicsTitle => 'Tópicos em alta';

  @override
  String get homeTrendingEmpty =>
      'Ainda não há perguntas nem debates esta semana.';

  @override
  String get homeLatestArticlesTitle => 'Últimos artigos';

  @override
  String get homeUpcomingThisMonthTitle => 'Próximos filmes';

  @override
  String upcomingNotOutYet(String title, String date) {
    return '$title ainda não estreou. Chega em $date.';
  }

  @override
  String get homePopularThisWeekTitle => 'Filmes populares';

  @override
  String get homeFriendsFilmsTitle => 'Populares entre amigos';

  @override
  String get homeFriendsReviewsTitle => 'Últimas opiniões dos seus amigos';

  @override
  String get homeMyTakesTitle => 'Minhas opiniões';

  @override
  String get homeComingSoon => 'Em breve';

  @override
  String get homeInboxTitle => 'Mensagens';

  @override
  String get homeInboxSoonTitle => 'Em construção';

  @override
  String get homeInboxSoonBody =>
      'Em breve, as mensagens com seus amigos vão aparecer aqui.';

  @override
  String get homeFriendsReviewsEmpty =>
      'Seus amigos ainda não publicaram opiniões.';

  @override
  String get homeMyTakesEmpty => 'Você ainda não compartilhou nenhuma opinião.';

  @override
  String get homeUnderConstruction => 'This section is under construction.';

  @override
  String get exploreSkipStamp => 'SKIP';

  @override
  String get exploreOpenStamp => 'OPEN';

  @override
  String get exploreCaughtUp => 'Você está em dia';

  @override
  String get exploreReviewButton => 'Take';

  @override
  String get exploreSubtitle =>
      'Discover takes, conversations and questions about films.';

  @override
  String get createSceneMovieHint =>
      'Your scene appears in that movie\'s discussion.';

  @override
  String get createPollQuestionHint => 'O que você quer perguntar?';

  @override
  String get exploreFilterAll => 'Tudo';

  @override
  String get exploreFilterConversations => 'Conversations';

  @override
  String get exploreFilterPolls => 'Enquetes';

  @override
  String get exploreFilterScenes => 'Cenas';

  @override
  String get exploreFilterQuestions => 'Perguntas';

  @override
  String get exploreFilterReviews => 'Opiniões';

  @override
  String get exploreSpoilerReveal => 'Toque para ver';

  @override
  String get topicTagPoll => 'Enquete';

  @override
  String get topicTagScene => 'Cena';

  @override
  String get topicSpoilerLabel => 'Contém spoilers';

  @override
  String get pollVoteHint => 'Toque em uma resposta para votar';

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
  String get createWritePollTitle => 'Escreva a pergunta da enquete';

  @override
  String get createPollOptionsTitle => 'Adicione as respostas';

  @override
  String get createPollOptionsHint =>
      'Ofereça de 2 a 4 respostas. Cada pessoa escolhe uma.';

  @override
  String createPollOptionLabel(int number) {
    return 'Resposta $number';
  }

  @override
  String get createPollAddOption => 'Adicionar resposta';

  @override
  String get createPollRemoveOption => 'Remover resposta';

  @override
  String get createSceneTitle => 'Descreva a cena';

  @override
  String get createSceneNameLabel => 'Cena';

  @override
  String get createSceneNameHint => 'A sala de interrogatório';

  @override
  String get createSceneTimecodeLabel => 'Minuto (opcional)';

  @override
  String get createSceneTimecodeHint => '1h 12min';

  @override
  String get createSceneExplainLabel => 'Por que funciona';

  @override
  String get createSceneExplainHint => 'Diga o que torna este momento especial';

  @override
  String exploreRepliesButton(int count) {
    return 'View all $count replies';
  }

  @override
  String exploreViewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver todas as $count respostas',
      one: 'Ver 1 resposta',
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
      other: '$count respostas',
      one: '1 resposta',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoRepliesYet => 'Ainda não há respostas';

  @override
  String get exploreBeFirstRespond => 'Responda antes de todo mundo';

  @override
  String exploreReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respostas',
      one: '1 resposta',
      zero: 'Respostas',
    );
    return '$_temp0';
  }

  @override
  String get exploreSortTop => 'Destaques';

  @override
  String get exploreSortNewest => 'Recentes';

  @override
  String get exploreWriteReply => 'Escreva uma resposta…';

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
  String get exploreThanksVoting => 'Obrigado por votar';

  @override
  String get exploreJoinConversation => 'Join the conversation';

  @override
  String get homeCollectionsResizeLabel => 'Resize collections';

  @override
  String get homeFeedTitle => 'Takes From Your Collections';

  @override
  String get homeFeedEmpty =>
      'Ainda não há opiniões sobre os filmes das suas coleções.';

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
  String get homeWatchedTitle => 'Vistos';

  @override
  String get homeWatchlistTitle => 'Quero ver';

  @override
  String get homePopularTitle => 'Populares entre amigos';

  @override
  String homeFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filmes',
      one: '1 filme',
    );
    return '$_temp0';
  }

  @override
  String homeAddTileLabel(String section) {
    return 'Adicionar a $section';
  }

  @override
  String homeFilmTileSemantics(String title, String section) {
    return '$title, $section';
  }

  @override
  String homeRemoveFilm(String title) {
    return 'Remover $title';
  }

  @override
  String get homeSectionEmptyTitle => 'Ainda não há nada aqui';

  @override
  String get homeSectionEmptyAction => 'Adicionar um filme';

  @override
  String get homeSectionErrorTitle => 'Não foi possível carregar esta lista';

  @override
  String get homeSectionErrorRetry => 'Tentar de novo';

  @override
  String homeRemovedSnackbar(String title) {
    return 'Removed $title';
  }

  @override
  String get homeUndo => 'Desfazer';

  @override
  String get homeTop5FullSnackbar =>
      'Seu Top 5 está cheio. Remova um filme antes.';

  @override
  String get homeGenericErrorSnackbar => 'Algo deu errado. Tente de novo.';

  @override
  String get findTitleTop5 => 'Adicionar ao Top 5';

  @override
  String get findTitleWatched => 'Adicionar a Vistos';

  @override
  String get findTitleWatchlist => 'Adicionar a Quero ver';

  @override
  String get findTitleSearch => 'Find a film';

  @override
  String get findBodySearch => 'All films';

  @override
  String get findSearchHint => 'Nome do filme…';

  @override
  String get findSearchClear => 'Limpar busca';

  @override
  String get findSearchSubmit => 'Search';

  @override
  String get findMinCharsTitle => 'Continue digitando';

  @override
  String get findMinCharsBody => 'Digite pelo menos 2 caracteres para buscar.';

  @override
  String get findLoadingTitle => 'Searching films…';

  @override
  String findEmptyTitle(String query) {
    return 'Nenhum resultado para “$query”';
  }

  @override
  String get findEmptyTip1 => 'Confira a escrita ou tente outro título.';

  @override
  String get findEmptyTip2 =>
      'Tente uma palavra mais curta ou o nome da direção.';

  @override
  String get findErrorTitle => 'Não é possível buscar agora';

  @override
  String get findErrorRetry => 'Tentar de novo';

  @override
  String get findOfflineTitle => 'Você está sem internet';

  @override
  String get findOfflineBody =>
      'Sem internet, não dá para buscar nem adicionar.';

  @override
  String get findNoMoreResults => 'Fim dos resultados';

  @override
  String get findLoadMore => 'Carregar mais';

  @override
  String get findRecentTitle => 'Buscas recentes';

  @override
  String get findRecentClear => 'Limpar';

  @override
  String get findRecentSwipeDelete => 'Remover busca recente';

  @override
  String get findRecentEmpty => 'No recent searches yet.';

  @override
  String get findDirectedBy => 'Direção de';

  @override
  String get findGenreChip => 'Genre';

  @override
  String get findAddToTop5 => 'Adicionar ao Top 5';

  @override
  String get findAddToWatched => 'Adicionar a Vistos';

  @override
  String get findAddToWatchlist => 'Adicionar a Quero ver';

  @override
  String findResultSemantics(
      String title, String year, String director, String action) {
    return '$title, $year, direção de $director. $action';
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
    return 'Adicionado a $target';
  }

  @override
  String get findUndo => 'Desfazer';

  @override
  String findRemovedSnackbar(String target) {
    return 'Removido de $target';
  }

  @override
  String get collectionToastRemovedLabel => 'Removido';

  @override
  String get findMovedToWatched => 'Movido para Vistos';

  @override
  String findReplaceSlotTitle(String current) {
    return 'Substituir $current?';
  }

  @override
  String findReplaceSlotBody(String current, String replacement) {
    return 'Este lugar já é de $current. Substituir por $replacement?';
  }

  @override
  String get findReplace => 'Substituir';

  @override
  String get findCancel => 'Cancelar';

  @override
  String get findTop5FullTitle => 'O Top 5 está cheio';

  @override
  String get findTop5FullBody => 'Remove a film before adding to your Top 5.';

  @override
  String get findAlreadyWatchedTitle => 'Já visto';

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
  String get findGenericErrorTitle => 'Algo deu errado';

  @override
  String get findGenericErrorBody => 'Please try again.';

  @override
  String get findDetailsErrorTitle => 'Não foi possível carregar o filme';

  @override
  String get findDetailsRetry => 'Retry';

  @override
  String get findDetailsCast => 'Cast';

  @override
  String get findDetailsOverview => 'Sinopse';

  @override
  String findDetailsRuntime(int minutes) {
    return '$minutes min';
  }

  @override
  String findDetailsVote(String value) {
    return '$value estrelas';
  }

  @override
  String get findWatchNow => 'Watch now';

  @override
  String get findAttribution =>
      'Film data and posters via TMDB. Streaming availability via JustWatch.';

  @override
  String get overviewBack => 'Voltar';

  @override
  String overviewRating(String value) {
    return '$value / 10';
  }

  @override
  String get overviewNoRating => 'No rating yet';

  @override
  String get overviewWhereToWatch => 'Onde assistir?';

  @override
  String get overviewNoStreaming => 'Nenhum streaming encontrado';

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
  String get overviewActivityTitle => 'Atividade dos amigos';

  @override
  String get overviewWantsToWatch => 'Wants to watch';

  @override
  String get overviewNoFriendActivity => 'Seus amigos ainda não têm atividade.';

  @override
  String get overviewShowMore => 'mais';

  @override
  String get overviewShowLess => 'menos';

  @override
  String get overviewReviewsTitle => 'Takes';

  @override
  String get overviewAddReviewHint => 'Add a take...';

  @override
  String get overviewYourReview => 'Your Take';

  @override
  String get overviewFriendsReviews => 'Opiniões de amigos';

  @override
  String get overviewPopularReviews => 'Popular Takes';

  @override
  String get overviewSeeAll => 'Ver tudo';

  @override
  String get reviewTrustedLabel => 'de pessoas de confiança';

  @override
  String reviewEveryoneTogether(String value) {
    return 'Todos juntos: $value';
  }

  @override
  String get reviewMostFelt => 'Mais sentido:';

  @override
  String get reviewWhatIsTrusted => 'O que é “de confiança”?';

  @override
  String get reviewTrustedNote =>
      'A confiança vem quando os outros acham uma opinião bem argumentada. Esses votos contam um pouco mais, para o resultado ser justo.';

  @override
  String get reviewReactionTitle => 'O que ele fez você sentir?';

  @override
  String get reviewReactionHint => 'Toque no que combina melhor.';

  @override
  String get reviewReactionLoved => 'Amei';

  @override
  String get reviewReactionFeelGood => 'Reconfortante';

  @override
  String get reviewReactionThrilling => 'Eletrizante';

  @override
  String get reviewReactionScary => 'Assustador';

  @override
  String get reviewReactionDisturbing => 'Perturbador';

  @override
  String get reviewReactionBlewMind => 'Alucinante';

  @override
  String get reviewReactionMadeCry => 'Comovente';

  @override
  String get reviewReactionMadeLaugh => 'Engraçado';

  @override
  String get reviewReactionBored => 'Chato';

  @override
  String get reviewReactionDisappointed => 'Decepcionante';

  @override
  String get reviewReactionMadeThink => 'Faz pensar';

  @override
  String get reviewReactionMasterpiece => 'Obra-prima';

  @override
  String get reviewReactionTapToReact => 'Toque para reagir';

  @override
  String get reviewReactionChange => 'Mudar';

  @override
  String get reviewReactionPickOne => 'Escolha uma';

  @override
  String get reviewReactionClose => 'Fechar';

  @override
  String get reviewWhyPrompt => 'Quer contar por quê? É opcional.';

  @override
  String get reviewWhyHint => 'O que ficou com você?';

  @override
  String get reviewShare => 'Compartilhar';

  @override
  String get reviewNoThanks => 'Não, obrigado';

  @override
  String get reviewSharedThanks => 'Obrigado por compartilhar sua opinião!';

  @override
  String get reviewCountedThanks => 'Obrigado! Sua reação conta.';

  @override
  String get reviewReactionFailed =>
      'Não foi possível salvar sua reação. Tente de novo.';

  @override
  String get reviewSummaryFailed => 'Não foi possível carregar as reações.';

  @override
  String get reviewDetailTitle => 'Opinião';

  @override
  String get reviewTakesTitle => 'O que as pessoas disseram';

  @override
  String get reviewTakesHint => 'Opiniões curtas de outras pessoas.';

  @override
  String get reviewMostHelpful => 'Opinião mais útil';

  @override
  String get sageNavUnread => 'Tem mensagens não lidas';

  @override
  String get sageNavCloseMenu => 'Close menu';

  @override
  String get reviewWriterBadge => 'Autor';

  @override
  String reviewCommentsButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comentários $count',
      zero: 'Comentar',
    );
    return '$_temp0';
  }

  @override
  String get reviewCommentHint => 'Adicione um comentário';

  @override
  String get reviewSend => 'Enviar';

  @override
  String get reviewCommentsFailed =>
      'Não foi possível carregar os comentários.';

  @override
  String get reviewCommentFailed =>
      'Não foi possível publicar o comentário. Tente de novo.';

  @override
  String get reviewReply => 'Responder';

  @override
  String reviewReplyingTo(String name) {
    return 'Respondendo a $name';
  }

  @override
  String get reviewCancelReply => 'Cancelar resposta';

  @override
  String reviewShowReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count respostas',
      one: 'Mostrar 1 resposta',
    );
    return '$_temp0';
  }

  @override
  String get reviewViewAllReplies => 'Ver todas as respostas';

  @override
  String get reviewHideReplies => 'Esconder respostas';

  @override
  String get reviewTimeJustNow => 'Agora mesmo';

  @override
  String reviewTimeMinutes(int count) {
    return 'há $count min';
  }

  @override
  String reviewTimeHours(int count) {
    return 'há $count h';
  }

  @override
  String reviewTimeDays(int count) {
    return 'há $count d';
  }

  @override
  String get reviewVoteChangedMyMind => 'Mudou minha opinião';

  @override
  String get reviewVoteWellArgued => 'Well argued';

  @override
  String get reviewVoteDisagreeFair => 'Discordo, mas é justo';

  @override
  String get reviewVoteFailed =>
      'Não foi possível mudar o voto. Tente de novo.';

  @override
  String get reviewTakeFailed => 'Não foi possível publicar. Tente de novo.';

  @override
  String get reviewTakesEmpty => 'Ainda não há opiniões aqui.';

  @override
  String get reviewTakesFailed => 'Não foi possível carregar as opiniões.';

  @override
  String get reviewRetry => 'Tentar de novo';

  @override
  String overviewReviewBy(String name, String date) {
    return 'Opinião de $name em $date';
  }

  @override
  String get homeOpenProfile => 'Open profile';

  @override
  String get profileBack => 'Voltar';

  @override
  String get profileSearchTooltip => 'Search';

  @override
  String get profileMoreTooltip => 'Mais opções';

  @override
  String get profileLogout => 'Sair';

  @override
  String get profileFollowers => 'Seguidores';

  @override
  String get profileFollowing => 'Seguindo';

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
  String get profileStatReviews => 'Opiniões';

  @override
  String profileTakesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'opiniões',
      one: 'opinião',
    );
    return '$_temp0';
  }

  @override
  String get profileBlockTitle => 'Quer bloquear esta pessoa?';

  @override
  String get profileBlockReasonHint => 'Por quê?…';

  @override
  String get profileBlockYes => 'Sim';

  @override
  String get profileBlockNo => 'Não';

  @override
  String get profileErrorTitle => 'Não conseguimos carregar seu perfil.';

  @override
  String get profileRetry => 'Tentar de novo';

  @override
  String get profileLanguageButton => 'Manage languages';

  @override
  String get profileLanguageDialogTitle => 'Idioma do app';

  @override
  String get profileLanguageSystem => 'Padrão do sistema';

  @override
  String get profileThemeButton => 'Appearance';

  @override
  String get profileThemeDialogTitle => 'Aparência';

  @override
  String get profileThemeSystem => 'Igual ao sistema';

  @override
  String get profileThemeLight => 'Claro';

  @override
  String get profileThemeDark => 'Escuro';

  @override
  String onboardingStepCounter(int current, int total) {
    return 'Etapa $current de $total';
  }

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingSkip => 'Pular por enquanto';

  @override
  String get onboardingSaveFailed =>
      'Não foi possível salvar. Confira sua conexão e tente de novo.';

  @override
  String get onboardingTop5Title => 'Escolha seus 5 filmes favoritos';

  @override
  String get onboardingTop5Body =>
      'Seus filmes favoritos, em primeiro lugar no perfil.';

  @override
  String onboardingTop5Progress(int count) {
    return '$count de 5 escolhidos';
  }

  @override
  String get profileNotificationsTooltip => 'Notifications';

  @override
  String get profileEditPhoto => 'Editar foto';

  @override
  String get profileEditCover => 'Editar capa';

  @override
  String get profileEditBio => 'Editar bio';

  @override
  String get profileEditBioTitle => 'Edit your bio';

  @override
  String get profileSave => 'Salvar';

  @override
  String get profileCancel => 'Cancelar';

  @override
  String get profileSaveFailed => 'Não foi possível salvar. Tente de novo.';

  @override
  String get profileNoConnections => 'Ainda não há ninguém aqui.';

  @override
  String get friendAdd => 'Seguir';

  @override
  String get friendCancelRequest => 'Deixar de seguir';

  @override
  String get friendAccept => 'Seguir de volta';

  @override
  String get friendDecline => 'Remover';

  @override
  String get friendFriends => 'Amigos';

  @override
  String get friendRequestSent => 'Pedido de amizade enviado.';

  @override
  String get friendActionFailed =>
      'Não foi possível mudar isso. Tente de novo.';

  @override
  String get friendRequestGone => 'Este pedido não está mais disponível.';

  @override
  String get friendAlreadyConnected =>
      'Vocês já são amigos ou há um pedido pendente.';

  @override
  String get searchPeopleTitle => 'Encontrar pessoas';

  @override
  String get searchPeopleResults => 'Resultados';

  @override
  String get searchPeopleHint => 'Buscar por nome de usuário';

  @override
  String get searchPeopleMinChars => 'Digite pelo menos 2 caracteres.';

  @override
  String get searchPeopleEmpty => 'Ninguém encontrado.';

  @override
  String get searchPeopleFailed =>
      'Não é possível buscar agora. Tente de novo.';

  @override
  String get suggestMovieAction => 'Indicar um filme';

  @override
  String get suggestionTitle => 'Indicar um filme';

  @override
  String get suggestionSearchHint => 'Busque o título de um filme';

  @override
  String get suggestionSearchMinChars => 'Digite pelo menos 2 caracteres.';

  @override
  String get suggestionSearchEmpty => 'Nenhum filme encontrado.';

  @override
  String get suggestionSearchFailed =>
      'Não é possível buscar agora. Tente de novo.';

  @override
  String get suggestionMovieSection => 'Filme';

  @override
  String get suggestionPickMovie => 'Escolha um filme para indicar.';

  @override
  String get suggestionChangeMovie => 'Mudar filme';

  @override
  String get suggestionRecipientsSection => 'Enviar para';

  @override
  String get suggestionSelectAll => 'Selecionar tudo';

  @override
  String get suggestionNoFriends =>
      'Adicione amigos antes para enviar indicações.';

  @override
  String get suggestionFriendsFailed =>
      'Não foi possível carregar seus amigos.';

  @override
  String get suggestionCommentHint => 'Adicione um comentário (opcional)';

  @override
  String get suggestionSend => 'Enviar indicação';

  @override
  String get suggestionSent => 'Indicação enviada.';

  @override
  String get suggestionFailed =>
      'Não foi possível enviar a indicação. Tente de novo.';

  @override
  String get suggestionNotFriends =>
      'Você só pode indicar filmes a amigos. Mude a seleção e tente de novo.';

  @override
  String get notificationsTitle => 'Notificações';

  @override
  String get notificationsFailed =>
      'Não foi possível carregar as notificações.';

  @override
  String notificationFriendRequest(String name) {
    return '$name seguiu você';
  }

  @override
  String notificationFriendAccepted(String name) {
    return '$name seguiu você de volta';
  }

  @override
  String get angelBirdQuestion =>
      'Que tal um debate sobre um dos seus 5 filmes favoritos? A comunidade do BFilm quer ouvir sua opinião.';

  @override
  String get angelBirdYes => 'Sim, vamos debater';

  @override
  String get angelBirdNotNow => 'Agora não';

  @override
  String get angelBirdPickFilm => 'Escolha um filme para debater';

  @override
  String get angelBirdEmptyTop5 =>
      'Seu Top 5 está vazio. Adicione cinco filmes para começar um debate.';

  @override
  String get angelBirdLoadFailed => 'Não foi possível carregar seu Top 5.';

  @override
  String get angelBirdRetry => 'Tentar de novo';

  @override
  String get angelBirdReviewQuestion =>
      'Quer abrir um debate sobre esta opinião? Escolha alguém da conversa.';

  @override
  String get angelBirdPickPerson => 'Com quem você quer debater?';

  @override
  String get angelBirdNoPeople =>
      'Ainda não há ninguém para debater. Espere um comentário nesta opinião.';

  @override
  String get angelBirdPeopleFailed =>
      'Não foi possível carregar as pessoas desta opinião.';

  @override
  String debateWaitingTitle(String name) {
    return 'Esperando $name';
  }

  @override
  String debateWaitingBody(String name) {
    return 'Seu convite foi enviado. O debate começa assim que $name aceitar.';
  }

  @override
  String debateDeclined(String name) {
    return '$name não pode debater agora. Tente outra pessoa da conversa.';
  }

  @override
  String get debateInviteFailed =>
      'Não foi possível enviar o convite. Tente de novo.';

  @override
  String get debateLoadFailed =>
      'Não foi possível carregar as perguntas. Tente de novo.';

  @override
  String get debateSubmitFailed =>
      'Não foi possível enviar suas respostas. Tente de novo.';

  @override
  String get debateRetry => 'Tentar de novo';

  @override
  String get debateCancel => 'Cancelar';

  @override
  String get debateDone => 'Pronto';

  @override
  String debateVsTitle(String name) {
    return 'Você contra $name';
  }

  @override
  String debateQuestionCounter(int current, int total) {
    return 'Pergunta $current de $total';
  }

  @override
  String get debateResultWon => 'Você venceu o debate!';

  @override
  String debateResultLost(String name) {
    return '$name venceu esta rodada.';
  }

  @override
  String get debateResultTied => 'Deu empate.';

  @override
  String debateScoreLine(int mine, String name, int theirs) {
    return 'Você $mine · $name $theirs';
  }

  @override
  String debateSagePointsWon(int points) {
    return '+$points pontos BFilm';
  }

  @override
  String debateSagePointsLost(int points, String name) {
    return '$points pontos BFilm para $name.';
  }

  @override
  String get authSignIn => 'Entrar';

  @override
  String get authEmail => 'E-mail';

  @override
  String get authPassword => 'Senha';

  @override
  String get authForgotPassword => 'Esqueceu a senha?';

  @override
  String get authNoAccountPrompt => 'Não tem uma conta?';

  @override
  String get authSignUp => 'Cadastrar-se';

  @override
  String get authCreateAccount => 'Criar conta';

  @override
  String get authUsername => 'Nome de usuário';

  @override
  String get authHaveAccountPrompt => 'Já tem uma conta?';

  @override
  String get authEmailRequired => 'Digite seu e-mail';

  @override
  String get authEmailInvalid => 'Digite um e-mail válido';

  @override
  String get authPasswordRequired => 'Digite sua senha';

  @override
  String get authPasswordTooShort =>
      'A senha precisa de pelo menos 6 caracteres';

  @override
  String get authUsernameRequired => 'Digite um nome de usuário';

  @override
  String get authUsernameTooShort =>
      'O nome de usuário precisa de pelo menos 6 caracteres';

  @override
  String get authHidePassword => 'Esconder senha';

  @override
  String get authShowPassword => 'Mostrar senha';

  @override
  String get authOr => 'ou';

  @override
  String get authContinueWithApple => 'Continuar com Apple';

  @override
  String get authContinueWithGoogle => 'Continuar com Google';

  @override
  String get authContinueWithReddit => 'Continuar com Reddit';

  @override
  String get authWelcomeBack => 'Que bom ver você de novo';

  @override
  String get authSignInSubtitle => 'Entre para continuar de onde parou.';

  @override
  String get authCreateAccountSubtitle =>
      'Entre na comunidade e compartilhe suas opiniões.';

  @override
  String get authMinLengthHint => 'Pelo menos 6 caracteres';

  @override
  String get authErrorInvalidCredentials =>
      'E-mail ou senha incorretos. Tente de novo.';

  @override
  String get authErrorRegisterFailed =>
      'Não foi possível criar sua conta. Tente de novo.';

  @override
  String get authErrorNetwork =>
      'Não foi possível acessar o servidor. Confira sua conexão e tente de novo.';

  @override
  String get authCaptchaPrompt =>
      'Confirme que você é uma pessoa para continuar.';

  @override
  String get authErrorCaptcha =>
      'A verificação de segurança não funcionou. Confira sua conexão e tente de novo.';

  @override
  String get authErrorGoogle =>
      'Não foi possível entrar com o Google. Tente de novo.';

  @override
  String get authErrorWrongPassword => 'Senha incorreta. Tente de novo.';

  @override
  String get authConnectGoogleTitle => 'Conectar o Google';

  @override
  String get authConnectGoogleBody =>
      'Você já tem uma conta no BFilm com este e-mail. Digite a senha uma vez para entrar com o Google daqui em diante.';

  @override
  String get authConnectGoogleAction => 'Conectar';

  @override
  String get appWindowTitle => 'BFilm';

  @override
  String get navHome => 'Início';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navChallenges => 'Desafios';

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
    return 'Abrir o perfil de $name';
  }

  @override
  String get authPromoLabel => 'O que você pode fazer no BFilm';

  @override
  String get authPromoPause => 'Pausar a animação';

  @override
  String get authPromoPlay => 'Reproduzir a animação';

  @override
  String get authPromoTop5 => 'Monte seu Top 5';

  @override
  String get authPromoTop5Body =>
      'Escolha seus cinco filmes favoritos. Eles vêm primeiro no seu perfil.';

  @override
  String get authPromoCollections => 'Cada filme no seu lugar';

  @override
  String get authPromoCollectionsBody =>
      'Guarde o que você quer ver. Depois de assistir, o filme vai para Vistos.';

  @override
  String get authPromoChallenge => 'Dispute um desafio com amigos';

  @override
  String get authPromoChallengeBody =>
      'Escolha alguns filmes e convide amigos, ou abra o desafio para todos.';

  @override
  String get authPromoTake => 'Acabou de ver? Publique sua opinião';

  @override
  String get authPromoTakeBody => 'Diga o que ficou com você e o que sentiu.';

  @override
  String get authPromoChat => 'Conversem sobre ele';

  @override
  String get authPromoChatBody =>
      'Escreva para amigos ou grupos e compartilhe opiniões e tópicos no chat.';

  @override
  String get authSlideshowPause => 'Pausar as fotos';

  @override
  String get authSlideshowPlay => 'Reproduzir as fotos';

  @override
  String get findActionAdd => 'Adicionar';

  @override
  String get findActionAdded => 'Adicionado';

  @override
  String get reviewTranslate => 'Traduzir';

  @override
  String get reviewShowOriginal => 'Ver original';

  @override
  String get reviewTranslateFailed => 'Não foi possível traduzir agora.';

  @override
  String reviewQuote(String body) {
    return '“$body”';
  }

  @override
  String get exploreCreateButton => 'Create';

  @override
  String get topicCreateTitle => 'Create topic';

  @override
  String get createPostTitle => 'Criar publicação';

  @override
  String get createYou => 'Você';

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
  String get topicSearchHint => 'Buscar filmes';

  @override
  String get topicNoResults => 'Nenhum filme encontrado';

  @override
  String get topicChangeMovie => 'Mudar';

  @override
  String get topicTypeLabel => 'Type';

  @override
  String get topicTagReview => 'Opinião';

  @override
  String get topicTagQuestion => 'Pergunta';

  @override
  String get topicTagDiscussion => 'Debate';

  @override
  String get topicReviewHint =>
      'Takes are about one movie and need how it made you feel.';

  @override
  String get topicBodyHint => 'Escreva sua opinião, pergunta ou debate';

  @override
  String get topicPostButton => 'Publicar';

  @override
  String get topicPostFailed => 'Não foi possível publicar. Tente de novo.';

  @override
  String get topicSearchFailed => 'A busca falhou. Tente de novo.';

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
  String get createWriteReviewTitle => 'Escreva sua opinião';

  @override
  String get createWriteQuestionTitle => 'Escreva sua pergunta';

  @override
  String get createWriteDiscussionTitle => 'Comece o debate';

  @override
  String get createReviewMovieTitle => 'Which movie is it about?';

  @override
  String get createReviewMovieHint =>
      'Your take appears on that movie\'s page.';

  @override
  String get createFeelTitle => 'O que ele fez você sentir?';

  @override
  String get createFeelHint =>
      'Escolha uma reação. Ela aparece com sua opinião.';

  @override
  String get createSubjectTitle => 'É sobre o quê?';

  @override
  String get createSubjectMovie => 'Um filme';

  @override
  String get createSubjectPhoto => 'Uma foto';

  @override
  String get createAddPhoto => 'Escolher uma foto';

  @override
  String get createChangePhoto => 'Mudar foto';

  @override
  String get createPhotoFailed =>
      'Não foi possível abrir suas fotos. Tente de novo.';

  @override
  String get createNext => 'Avançar';

  @override
  String get leaderboardTabLabel => 'Ranking';

  @override
  String get leaderboardTitle => 'Melhores críticos';

  @override
  String get leaderboardSubtitle => 'Pelas reações às opiniões';

  @override
  String get leaderboardHowItWorks => 'Como funciona';

  @override
  String get leaderboardPeriodWeek => 'Esta semana';

  @override
  String get leaderboardPeriodMonth => 'Este mês';

  @override
  String get leaderboardPeriodAll => 'Desde sempre';

  @override
  String get leaderboardReactionsLabel => 'reactions';

  @override
  String leaderboardReactionsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'reações',
      one: 'reação',
    );
    return '$_temp0';
  }

  @override
  String leaderboardReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opiniões',
      one: '1 opinião',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardYouSuffix => '(você)';

  @override
  String get leaderboardEmpty => 'Ainda não há reações neste período.';

  @override
  String get leaderboardLoadFailed => 'Não conseguimos carregar o ranking.';

  @override
  String get leaderboardRetry => 'Tentar de novo';

  @override
  String get howRankingTitle => 'Como o ranking funciona';

  @override
  String get howStep1Title => 'Escreva uma opinião';

  @override
  String get howStep1Body =>
      'Compartilhe sua opinião sobre qualquer filme. Ela aparece em Explorar e em Amigos.';

  @override
  String get howStep2Title => 'Receba reações';

  @override
  String get howStep2Body =>
      'As pessoas reagem à sua opinião. Cada reação vale um ponto.';

  @override
  String get howStep3Title => 'Suba no ranking';

  @override
  String get howStep3Body => 'Quem tiver mais reações no período vai ao pódio.';

  @override
  String get howNoteReset =>
      'A semana recomeça toda segunda às 00:00. O mês e o total continuam contando.';

  @override
  String get howNoteOncePerReview =>
      'Cada pessoa reage uma vez por opinião. Reagir à sua própria não conta.';

  @override
  String get howNoteTie =>
      'Em caso de empate, fica na frente quem chegou primeiro ao total.';

  @override
  String get badgeWellArguedTitle => 'Bem argumentado';

  @override
  String get badgeChangedMindTitle => 'Mudou minha opinião';

  @override
  String get badgeDisagreeTitle => 'Discordo, mas é justo';

  @override
  String get profileStatComments => 'Comentários';

  @override
  String get profileStatReactions => 'Reações';

  @override
  String get topicDetailTitle => 'Topic';

  @override
  String topicCommentsHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comentários',
      one: '1 comentário',
      zero: 'Ainda não há comentários',
    );
    return '$_temp0';
  }

  @override
  String get topicAboutFilm => 'Sobre este filme';

  @override
  String get topicBeFirst => 'Responda antes de todo mundo.';

  @override
  String get authClose => 'Fechar';

  @override
  String get authReasonSearch => 'Entre para buscar e adicionar filmes';

  @override
  String get authReasonProfile => 'Entre para abrir seu perfil';

  @override
  String get authReasonChallenges => 'Entre para participar de desafios';

  @override
  String get authReasonExplore => 'Entre para explorar opiniões e tópicos';

  @override
  String get authReasonNotifications => 'Entre para ver suas notificações';

  @override
  String get authReasonFilm => 'Entre para abrir os detalhes do filme';

  @override
  String get authReasonHome => 'Entre para ver seus filmes, amigos e opiniões';

  @override
  String get authGuestPromptTitle => 'Entre para ver seus filmes e amigos';

  @override
  String get authGuestPromptBody =>
      'Os próximos filmes e as notícias são abertos a todos. Entre para montar suas listas e participar da conversa.';

  @override
  String get browseSectionDiscover => 'Descobrir';

  @override
  String get browseTopTakes => 'As 100 melhores opiniões';

  @override
  String get browsePopularFilms => 'Filmes mais populares';

  @override
  String get browseByYear => 'Por ano';

  @override
  String get browseByStreaming => 'Por serviço de streaming';

  @override
  String get browseSectionTopics => 'Tópicos mais populares';

  @override
  String get browsePolls => 'Enquetes';

  @override
  String get browseConversations => 'Conversas';

  @override
  String get browseScenes => 'Cenas';

  @override
  String get browseQuestions => 'Perguntas';

  @override
  String get browseSectionFilmSage => 'BFilm';

  @override
  String get browseNewHere => 'Novo por aqui?';

  @override
  String get browseSocialMedia => 'Redes sociais';

  @override
  String get browseFollowUs => 'Siga a gente';

  @override
  String get browseGifts => 'Presentes';

  @override
  String get browseContact => 'Contato';

  @override
  String get browseTerms => 'Termos de uso / Regras da comunidade';

  @override
  String get browseYearsTitle => 'Escolha um ano';

  @override
  String browseDecade(String decade) {
    return 'Anos $decade';
  }

  @override
  String get browseServicesTitle => 'Escolha um serviço de streaming';

  @override
  String get browseServicesEmpty => 'Nenhum serviço de streaming disponível.';

  @override
  String get browseFilmsEmpty => 'Ainda não há filmes aqui.';

  @override
  String get browseTakesEmpty => 'Ainda não há publicações aqui.';

  @override
  String get browseComingSoonTitle => 'Em breve';

  @override
  String get browseComingSoonBody =>
      'Ainda estamos trabalhando nesta página. Volte em breve.';

  @override
  String get browseByGenre => 'Por gênero';

  @override
  String get browseByCountry => 'Por país';

  @override
  String get browseByLanguage => 'Por idioma';

  @override
  String get browseGenresTitle => 'Escolha um gênero';

  @override
  String get browseCountriesTitle => 'Escolha um país';

  @override
  String get browseCountriesHint =>
      'Filmes populares no streaming de cada país.';

  @override
  String browseStreamingIn(String country) {
    return 'No streaming em $country';
  }

  @override
  String get browseLanguagesTitle => 'Escolha um idioma';

  @override
  String get browsePickEmpty => 'Não há nada para escolher agora.';

  @override
  String get browseLanguageEn => 'Inglês';

  @override
  String get browseLanguageFr => 'Francês';

  @override
  String get browseLanguageEs => 'Espanhol';

  @override
  String get browseLanguageIt => 'Italiano';

  @override
  String get browseLanguageDe => 'Alemão';

  @override
  String get browseLanguagePt => 'Português';

  @override
  String get browseLanguageRu => 'Russo';

  @override
  String get browseLanguageAr => 'Árabe';

  @override
  String get browseLanguageTr => 'Turco';

  @override
  String get browseLanguageHi => 'Hindi';

  @override
  String get browseLanguageKo => 'Coreano';

  @override
  String get browseLanguageJa => 'Japonês';

  @override
  String get browseLanguageZh => 'Chinês';

  @override
  String get browseLanguageSv => 'Sueco';

  @override
  String get overviewPlayTrailer => 'Trailer';

  @override
  String get overviewTrailerUnavailable => 'Não foi possível abrir o trailer.';

  @override
  String get overviewLoading => 'Carregando…';

  @override
  String get overviewNoCastCrew =>
      'Ainda não há informações de elenco e equipe.';

  @override
  String get overviewOfferStream => 'Assinatura';

  @override
  String get overviewOfferFree => 'Grátis';

  @override
  String get overviewOfferTvProvider => 'Com operadora de TV';

  @override
  String get overviewOfferRent => 'Alugar';

  @override
  String get overviewOfferBuy => 'Comprar';

  @override
  String get overviewCloseTrailer => 'Fechar trailer';

  @override
  String get filmToWatch => 'Quero ver';

  @override
  String get filmSimilar => 'Filmes parecidos';

  @override
  String get filmRelated => 'Filmes relacionados';

  @override
  String get filmSuggest => 'Recomendar';

  @override
  String get filmListFailed =>
      'Não foi possível mudar sua lista. Tente de novo.';

  @override
  String get filmExperience => 'Sua experiência';

  @override
  String get filmFeelingsHint => 'Escolha até 3';

  @override
  String filmFeelingsCount(String count) {
    return '$count de 3 escolhidos';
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
      other: 'mais $count pessoas também',
      one: 'mais 1 pessoa também',
      zero: 'ninguém mais por enquanto',
    );
    return '$feeling: $_temp0';
  }

  @override
  String get feelingNoRoom =>
      'No máximo três. Toque em um dos seus para tirar.';

  @override
  String get feelingSayWhy => 'Diga por quê';

  @override
  String get filmAudiencePositive => 'enjoyed it';

  @override
  String get filmYourTakeTitle => 'Sua opinião';

  @override
  String filmTakeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opiniões',
      one: '1 opinião',
    );
    return '$_temp0';
  }

  @override
  String get filmTopTake => 'Opinião quente';

  @override
  String filmShowMoreTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar mais $count opiniões',
      one: 'Mostrar mais 1 opinião',
    );
    return '$_temp0';
  }

  @override
  String get filmShowLessTakes => 'Mostrar menos';

  @override
  String get filmShareYourTake => 'Compartilhe sua opinião';

  @override
  String get filmAddTake => 'Add take';

  @override
  String overviewFriendStoryNew(String name, String feeling) {
    return '$name, novidade: $feeling';
  }

  @override
  String overviewFriendStorySeen(String name, String feeling) {
    return '$name: $feeling';
  }

  @override
  String filmPersonFeelings(String feelings) {
    return 'Sentiu: $feelings';
  }

  @override
  String filmTakeComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comentários',
      one: '1 comentário',
      zero: 'Sem comentários',
    );
    return '$_temp0';
  }

  @override
  String get personBiography => 'Biografia';

  @override
  String get personFilmography => 'Filmes';

  @override
  String get personHeight => 'Altura';

  @override
  String get personBorn => 'Nascimento';

  @override
  String get personDied => 'Falecimento';

  @override
  String get personNoFilms => 'Ainda não há filmes desta pessoa.';

  @override
  String get personLoadFailed =>
      'Não foi possível carregar a página desta pessoa.';

  @override
  String personAsCharacter(String character) {
    return 'como $character';
  }

  @override
  String get createScrollDown => 'Rolar para baixo';

  @override
  String get reviewAlreadyShared => 'Você já compartilhou esta opinião.';

  @override
  String get reviewNeedsFeeling =>
      'Escolha antes o que o filme fez você sentir e depois compartilhe sua opinião.';

  @override
  String get reviewYourTake => 'Sua opinião, os outros reagem a ela';

  @override
  String get reviewBeFirstComment =>
      'Comente esta opinião antes de todo mundo.';

  @override
  String get takeMenuTooltip => 'Mais opções';

  @override
  String get takeActionShare => 'Enviar a amigos';

  @override
  String get takeActionEdit => 'Editar';

  @override
  String get takeActionDelete => 'Excluir';

  @override
  String get takeActionReport => 'Denunciar';

  @override
  String get takeEdited => 'editado';

  @override
  String get takeCancel => 'Cancelar';

  @override
  String get takeEditTitle => 'Editar sua opinião';

  @override
  String get takeEditSave => 'Salvar';

  @override
  String get takeEditSaved => 'Sua opinião foi atualizada.';

  @override
  String get takeEditFailed =>
      'Não foi possível salvar as alterações. Tente de novo.';

  @override
  String get takeDeleteTitle => 'Excluir esta opinião?';

  @override
  String get takeDeleteBody =>
      'Ela será removida para todos, junto com os comentários.';

  @override
  String get takeDeleted => 'Opinião excluída.';

  @override
  String get takeDeleteFailed => 'Não foi possível excluir. Tente de novo.';

  @override
  String get takeReportTitle => 'Denunciar esta opinião';

  @override
  String get takeReportHint =>
      'Por que você está denunciando? Só os moderadores veem as denúncias.';

  @override
  String get takeReportSpam => 'Spam';

  @override
  String get takeReportHarassment => 'Assédio ou bullying';

  @override
  String get takeReportHate => 'Discurso de ódio';

  @override
  String get takeReportSpoiler => 'Spoiler sem aviso';

  @override
  String get takeReportOther => 'Outro motivo';

  @override
  String get takeReportDetailsHint => 'Adicione detalhes (opcional)';

  @override
  String get takeReportSend => 'Enviar denúncia';

  @override
  String get takeReportThanks => 'Obrigado. Nossa equipe vai analisar.';

  @override
  String get takeReportFailed =>
      'Não foi possível enviar a denúncia. Tente de novo.';

  @override
  String get takeShareTitle => 'Enviar a amigos';

  @override
  String get takeShareMessageHint => 'Adicione uma mensagem (opcional)';

  @override
  String get takeShareNoFriends => 'Adicione amigos para enviar opiniões.';

  @override
  String get takeShareFriendsFailed => 'Não foi possível carregar seus amigos.';

  @override
  String get takeShareFailed => 'Não foi possível enviar. Tente de novo.';

  @override
  String get notificationTakeGone => 'Esta opinião não está mais disponível.';

  @override
  String get mentionSuggestionsLabel => 'Mencionar um amigo';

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
    return '$name enviou uma opinião para você';
  }

  @override
  String get reviewVoteUp => 'A favor';

  @override
  String get reviewVoteDraw => 'Empate';

  @override
  String get reviewVoteDown => 'Contra';

  @override
  String storyTake(String film) {
    return 'Compartilhou uma opinião sobre $film';
  }

  @override
  String storyQuestion(String film) {
    return 'Perguntou sobre $film';
  }

  @override
  String storyDiscussion(String film) {
    return 'Abriu um debate sobre $film';
  }

  @override
  String storyPoll(String film) {
    return 'Fez uma enquete sobre $film';
  }

  @override
  String storyScene(String film) {
    return 'Compartilhou uma cena de $film';
  }

  @override
  String storyComment(String film) {
    return 'Comentou uma publicação sobre $film';
  }

  @override
  String get storyUnknownFilm => 'um filme';

  @override
  String get storyOpen => 'Abrir';

  @override
  String get storyClose => 'Fechar';

  @override
  String storyRingLabel(String name) {
    return 'Story de $name';
  }

  @override
  String get storiesTitle => 'Stories dos amigos';

  @override
  String get inboxUnreadFilter => 'Não lidas';

  @override
  String get chatDraft => 'Rascunho';

  @override
  String get chatNewMessages => 'Novas mensagens';

  @override
  String get chatSearchHere => 'Buscar nesta conversa';

  @override
  String get chatSearchPrevious => 'Resultado anterior';

  @override
  String get chatSearchNext => 'Próximo resultado';

  @override
  String get chatToNewest => 'Ir para a última mensagem';

  @override
  String get inboxSearch => 'Buscar';

  @override
  String get inboxSearchHint => 'Buscar conversas';

  @override
  String get inboxCloseSearch => 'Fechar busca';

  @override
  String get inboxUnreadOnly => 'Mostrar só não lidas';

  @override
  String get inboxAddFriend => 'Adicionar amigo';

  @override
  String get inboxCreate => 'Novo chat';

  @override
  String get inboxNewMessage => 'Nova mensagem';

  @override
  String get inboxCreateGroup => 'Criar um grupo';

  @override
  String get inboxAllChats => 'Todos os chats';

  @override
  String get inboxAllFilter => 'Tudo';

  @override
  String get inboxGroupsFilter => 'Grupos';

  @override
  String get inboxEmptyTitle => 'Ainda não há conversas';

  @override
  String get inboxEmptyBody => 'Escreva para um amigo para começar.';

  @override
  String get inboxNoResults => 'Nenhuma conversa encontrada';

  @override
  String get inboxLoadFailed => 'Não foi possível carregar suas mensagens.';

  @override
  String inboxYouSaid(String text) {
    return 'Você: $text';
  }

  @override
  String get inboxNoMessagesYet => 'Ainda não há mensagens';

  @override
  String get inboxGroupName => 'Nome do grupo';

  @override
  String get inboxPickFriends => 'Escolher amigos';

  @override
  String get inboxPickFriend => 'Escrever para um amigo';

  @override
  String get inboxNoFriends => 'Adicione amigos antes para conversar com eles.';

  @override
  String get inboxCreateAction => 'Criar';

  @override
  String get inboxCancel => 'Cancelar';

  @override
  String get inboxCreateFailed => 'Não foi possível criar. Tente de novo.';

  @override
  String inboxMembers(int count) {
    return '$count membros';
  }

  @override
  String get inboxGroupPhoto => 'Adicionar foto do grupo';

  @override
  String get inboxGroupDescription => 'Descrição (opcional)';

  @override
  String get inboxPhotoFailed => 'Criado, mas a foto não foi enviada.';

  @override
  String get chatOpenInfo => 'Dados do grupo';

  @override
  String get groupInfoTitle => 'Dados do grupo';

  @override
  String get groupInfoDescription => 'Descrição';

  @override
  String get groupInfoNoDescription => 'Ainda não há descrição.';

  @override
  String groupInfoMembers(int count) {
    return 'Membros · $count';
  }

  @override
  String get groupInfoYou => 'Você';

  @override
  String get groupInfoCreator => 'Criador';

  @override
  String inboxUnreadLabel(int count) {
    return '$count não lidas';
  }

  @override
  String get chatHint => 'Envie uma mensagem';

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatStart => 'Comece a conversa';

  @override
  String get chatSendFailed => 'Mensagem não enviada. Tente de novo.';

  @override
  String get inboxSelectChat => 'Escolha uma conversa para começar';

  @override
  String get chatMenu => 'Menu do grupo';

  @override
  String get chatReport => 'Denunciar';

  @override
  String get chatLeaveGroup => 'Sair do grupo';

  @override
  String get chatShareBody => 'Envie o grupo para uma conversa.';

  @override
  String get chatReportTitle => 'Denunciar este grupo';

  @override
  String get chatReportBody =>
      'Conte o que há de errado. Os membros não são avisados.';

  @override
  String get chatReportSpam => 'Spam ou golpe';

  @override
  String get chatReportHarassment => 'Assédio';

  @override
  String get chatReportOther => 'Outro motivo';

  @override
  String get chatReportSent => 'Denúncia enviada';

  @override
  String get chatCancel => 'Cancelar';

  @override
  String get chatClose => 'Fechar';

  @override
  String get chatBack => 'Voltar';

  @override
  String get chatActionFailed => 'Não funcionou. Tente de novo.';

  @override
  String get chatPinned => 'Fixada';

  @override
  String chatPinnedCount(int count) {
    return 'Fixadas ($count)';
  }

  @override
  String get chatReply => 'Responder';

  @override
  String chatReplyingTo(String name) {
    return 'Respondendo a $name';
  }

  @override
  String get chatCancelReply => 'Cancelar resposta';

  @override
  String get chatPin => 'Fixar mensagem';

  @override
  String get chatUnpin => 'Desafixar mensagem';

  @override
  String get chatMessagePinned => 'Mensagem fixada';

  @override
  String get chatMessageUnpinned => 'Mensagem desafixada';

  @override
  String chatMention(String name) {
    return 'Mencionar $name';
  }

  @override
  String get chatViewProfile => 'Ver perfil';

  @override
  String get chatMoreReactions => 'Mais reações';

  @override
  String chatNotified(String names) {
    return '$names recebeu um aviso';
  }

  @override
  String get chatNoMatch => 'Ninguém encontrado';

  @override
  String get chatAdd => 'Adicionar foto, vídeo, filme ou enquete';

  @override
  String get chatEmojiButton => 'Emojis, GIFs e figurinhas';

  @override
  String get chatAddTitle => 'Adicionar ao chat';

  @override
  String get chatPhoto => 'Foto';

  @override
  String get chatPhotoBody => 'Escolha uma foto do seu aparelho.';

  @override
  String get chatVideo => 'Vídeo';

  @override
  String get chatVideoBody => 'Escolha um vídeo do seu aparelho.';

  @override
  String get chatMovie => 'Filme';

  @override
  String get chatMovieBody => 'Busque um filme e compartilhe como cartão.';

  @override
  String get chatPoll => 'Enquete';

  @override
  String get chatPollBody => 'Faça uma pergunta ao grupo.';

  @override
  String get chatSendPhoto => 'Enviar foto';

  @override
  String get chatSendVideo => 'Enviar vídeo';

  @override
  String get chatShareMovie => 'Compartilhar filme';

  @override
  String get chatNewPoll => 'Nova enquete';

  @override
  String get chatCaption => 'Adicione uma legenda';

  @override
  String get chatPollQuestion => 'Faça uma pergunta';

  @override
  String chatPollOption(int number) {
    return 'Resposta $number';
  }

  @override
  String get chatAddOption => 'Adicionar resposta';

  @override
  String get chatAllowedReactions => 'Reações permitidas nesta publicação';

  @override
  String get chatAllowedReactionsBody =>
      'Os membros podem reagir com os emojis que você escolher. Eles aparecem ao segurar uma mensagem.';

  @override
  String get chatPollInvalid =>
      'Adicione uma pergunta e pelo menos duas respostas';

  @override
  String get chatFileTooBig => 'Esse arquivo é grande demais (máx. 12 MB)';

  @override
  String get chatSearchMovie => 'Buscar um filme';

  @override
  String get chatSearchMovieHint => 'Título do filme';

  @override
  String get chatNoMovie => 'Nenhum filme encontrado.';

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
  String get chatPlayVideo => 'Reproduzir vídeo';

  @override
  String get chatGif => 'GIF';

  @override
  String get chatSticker => 'Figurinha';

  @override
  String get chatTabEmoji => 'Emojis';

  @override
  String get chatTabGif => 'GIF';

  @override
  String get chatTabStickers => 'Figurinhas';

  @override
  String get chatSearchEmoji => 'Encontre o emoji perfeito';

  @override
  String get chatSearchGif => 'Buscar GIFs';

  @override
  String get chatSearchStickers => 'Buscar figurinhas';

  @override
  String chatNothingFound(String query) {
    return 'Nada encontrado para “$query”.';
  }

  @override
  String get chatCatFrequent => 'Mais usados';

  @override
  String get chatCatFaces => 'Rostos';

  @override
  String get chatCatHands => 'Mãos';

  @override
  String get chatCatObjects => 'Objetos';

  @override
  String get chatCatSymbols => 'Símbolos';

  @override
  String get chatClosePicker => 'Fechar seletor';

  @override
  String sysPinned(String name) {
    return '$name fixou uma mensagem';
  }

  @override
  String sysRemoved(String name, String target) {
    return '$name removeu $target do grupo';
  }

  @override
  String sysLeft(String name) {
    return '$name saiu do grupo';
  }

  @override
  String sysHeritage(String name, String target) {
    return '$name deixou $target à frente do grupo';
  }

  @override
  String sysPassed(String name, String target) {
    return '$name passou o grupo para $target e saiu';
  }

  @override
  String sysVoteStarted(String name) {
    return '$name abriu uma votação para manter o grupo';
  }

  @override
  String sysVoteCancelled(String name) {
    return '$name cancelou a votação';
  }

  @override
  String get sysVoteKeep =>
      'A maioria votou por manter o grupo. Agora escolham quem fica à frente.';

  @override
  String sysVoteOwnerWon(String target) {
    return '$target venceu a votação e agora está à frente do grupo';
  }

  @override
  String get voteKeepTitle => 'Manter este grupo?';

  @override
  String voteKeepBody(String name, String time) {
    return '$name quer sair. Os membros têm $time para votar. A maioria decide; no empate, o grupo continua.';
  }

  @override
  String get voteStay => 'Manter';

  @override
  String get voteDelete => 'Excluir';

  @override
  String voteKeepTally(int stay, int delete) {
    return 'Manter $stay · Excluir $delete';
  }

  @override
  String get voteOwnPoll => 'Você não pode votar na sua própria votação.';

  @override
  String get voteCancel => 'Cancelar a votação e continuar como criador';

  @override
  String get voteOwnerTitle => 'Quem deve ficar à frente deste grupo?';

  @override
  String voteOwnerBody(String time) {
    return 'O grupo continua. Escolha outro membro. Faltam $time.';
  }

  @override
  String get voteOwnerHint => 'Toque em um membro para votar.';

  @override
  String get voteOwnerChange => 'Você pode mudar o voto até o fim da votação.';

  @override
  String voteTimeLeft(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String get voteRunning => 'Já há uma votação em andamento';

  @override
  String get leaveCreatorTitle => 'Você criou este grupo';

  @override
  String get leaveCreatorBody =>
      'Antes de sair, escolha o que acontece com o grupo.';

  @override
  String get leavePass => 'Passar o grupo';

  @override
  String get leavePassBody => 'Escolha um membro. Ele assume na hora.';

  @override
  String get leaveVote => 'Deixar o grupo decidir';

  @override
  String get leaveVoteBody =>
      'Os membros votam se o grupo continua e depois quem fica à frente. Cada votação dura 24 horas.';

  @override
  String get leavePickTitle => 'Quem assume?';

  @override
  String get leavePickBody =>
      'A pessoa fica à frente do grupo e pode denunciar, compartilhar e impulsionar.';

  @override
  String get leaveContinue => 'Continuar';

  @override
  String leavePassConfirmTitle(String name) {
    return 'Passar o grupo para $name e sair?';
  }

  @override
  String leavePassConfirmBody(String name) {
    return '$name fica à frente do grupo na hora. Você sai dele.';
  }

  @override
  String get leavePassConfirm => 'Passar e sair';

  @override
  String get leaveVoteConfirmTitle => 'Começar a votação?';

  @override
  String get leaveVoteConfirmBody =>
      'Etapa 1: os membros votam por 24 horas se o grupo continua. Se a maioria quiser manter, na etapa 2 escolhem quem fica à frente por mais 24 horas. Você continua como criador até o fim.';

  @override
  String get leaveVoteConfirm => 'Começar votação';

  @override
  String leaveSimpleTitle(String group) {
    return 'Sair de $group?';
  }

  @override
  String get leaveSimpleBody =>
      'Você não vai mais ver as mensagens deste grupo.';

  @override
  String confirmType(String name) {
    return 'Para confirmar, digite $name';
  }

  @override
  String get groupInfoSearch => 'Buscar membros';

  @override
  String groupInfoNoMatch(String query) {
    return 'Nenhum membro corresponde a “$query”.';
  }

  @override
  String get groupInfoHeritage => 'À frente do grupo';

  @override
  String memberViewProfileBody(String name) {
    return 'Veja os filmes e as coleções de $name.';
  }

  @override
  String get memberMakeHeritage => 'Deixar à frente do grupo';

  @override
  String memberMakeHeritageBody(String name) {
    return '$name assume o grupo. Você vira um membro comum.';
  }

  @override
  String get memberRemove => 'Remover do grupo';

  @override
  String memberRemoveBody(String name) {
    return '$name perde o acesso ao grupo e às mensagens.';
  }

  @override
  String memberMakeHeritageTitle(String name) {
    return 'Deixar $name à frente do grupo?';
  }

  @override
  String memberMakeHeritageConfirmBody(String name) {
    return '$name fica à frente do grupo e pode denunciar, compartilhar e impulsionar. Você continua como membro comum.';
  }

  @override
  String memberRemoveTitle(String name) {
    return 'Remover $name?';
  }

  @override
  String memberRemoveConfirmBody(String name, String group) {
    return '$name vai perder o acesso a $group e não verá novas mensagens.';
  }

  @override
  String memberRemoveConfirm(String name) {
    return 'Remover $name';
  }

  @override
  String get chatVideoFailed => 'Não foi possível reproduzir este vídeo.';

  @override
  String get chatPauseVideo => 'Pausar vídeo';

  @override
  String get chatFullScreen => 'Tela cheia';

  @override
  String get chatMute => 'Silenciar';

  @override
  String get chatUnmute => 'Ativar som';

  @override
  String get chatMutedToast => 'Chat silenciado';

  @override
  String get chatUnmutedToast => 'Chat com som';

  @override
  String get chatPinChat => 'Fixar no topo';

  @override
  String get chatUnpinChat => 'Desafixar do topo';

  @override
  String get chatMarkUnread => 'Marcar como não lida';

  @override
  String get chatMarkRead => 'Marcar como lida';

  @override
  String get chatClearHistory => 'Limpar histórico';

  @override
  String get chatClearTitle => 'Limpar o histórico?';

  @override
  String get chatClearBody =>
      'Todas as mensagens até agora somem para você. Os outros continuam vendo.';

  @override
  String get chatCleared => 'Histórico limpo';

  @override
  String get chatDeleteChat => 'Excluir chat';

  @override
  String get chatDeleteChatTitle => 'Excluir este chat?';

  @override
  String chatDeleteChatBody(String name) {
    return 'Ele sai das suas mensagens e o histórico é apagado para você. Volta se $name escrever de novo.';
  }

  @override
  String get chatChatDeleted => 'Chat excluído';

  @override
  String chatBlock(String name) {
    return 'Bloquear $name';
  }

  @override
  String chatUnblock(String name) {
    return 'Desbloquear $name';
  }

  @override
  String chatBlockTitle(String name) {
    return 'Bloquear $name?';
  }

  @override
  String get chatBlockBody =>
      'Vocês não poderão trocar mensagens até você desbloquear. A pessoa não será avisada.';

  @override
  String chatBlockedToast(String name) {
    return '$name foi bloqueado';
  }

  @override
  String chatUnblockedToast(String name) {
    return '$name foi desbloqueado';
  }

  @override
  String chatYouBlocked(String name) {
    return 'Você bloqueou $name.';
  }

  @override
  String get chatBlockedYou => 'Você não pode responder nesta conversa.';

  @override
  String get chatBlockedPeople => 'Pessoas bloqueadas';

  @override
  String get chatNoBlocked => 'Você não bloqueou ninguém.';

  @override
  String get chatUnblockShort => 'Desbloquear';

  @override
  String get chatCopy => 'Copiar texto';

  @override
  String get chatCopied => 'Copiado';

  @override
  String get chatEdit => 'Editar';

  @override
  String get chatEditing => 'Editando mensagem';

  @override
  String get chatCancelEdit => 'Cancelar edição';

  @override
  String get chatDeleteMessage => 'Excluir';

  @override
  String get chatDeleteMessageTitle => 'Excluir esta mensagem?';

  @override
  String get chatDeleteMessageBody => 'Ela é excluída para todos no chat.';

  @override
  String get chatMessageDeleted => 'Esta mensagem foi excluída';

  @override
  String get chatEdited => 'editado';

  @override
  String get chatReportMessage => 'Denunciar mensagem';

  @override
  String get chatReportHate => 'Discurso de ódio';

  @override
  String get chatReportNsfw => 'Conteúdo sexual';

  @override
  String get chatSeen => 'Visto';

  @override
  String get chatAddMembers => 'Adicionar membros';

  @override
  String chatAddMembersTitle(String name) {
    return 'Adicionar a $name';
  }

  @override
  String get chatAddMembersNone => 'Todos os seus amigos já estão aqui.';

  @override
  String get chatAddSelected => 'Adicionar';

  @override
  String get chatMembersAdded => 'Membros adicionados';

  @override
  String get chatConfirm => 'Confirm';

  @override
  String get chatViewProfileMenu => 'Ver perfil';

  @override
  String inboxChatOptions(String name) {
    return 'Options for $name';
  }

  @override
  String get inboxPinnedLabel => 'Fixado';

  @override
  String get inboxMutedLabel => 'Silenciado';

  @override
  String sysAdded(String name, String target) {
    return '$name adicionou $target';
  }

  @override
  String get homeTopicFirstReply => 'Responda antes de todo mundo';

  @override
  String get homeFriendsActivityTitle => 'Atividade dos amigos';

  @override
  String get homeFriendsActivityResize =>
      'Mudar o tamanho da atividade dos amigos';

  @override
  String get topicTitleHint => 'Título (opcional)';

  @override
  String get topicSeeMore => 'Ver mais';

  @override
  String get topicCommentsExpand => 'Expand comments';

  @override
  String get topicCommentsShrink => 'Shrink comments';

  @override
  String get chatTakeShared => 'Compartilhou uma opinião';

  @override
  String get chatTopicShared => 'Compartilhou um tópico';

  @override
  String get chatTaggedYou => 'Marcou você em um comentário';

  @override
  String get chatYouTagged => 'Você marcou a pessoa em um comentário';

  @override
  String get chatTaggedThem => 'Marcou a pessoa em um comentário';

  @override
  String get chatYouSharedTopic => 'Você compartilhou um tópico';

  @override
  String get chatYouSharedTake => 'Você compartilhou uma opinião';

  @override
  String get commentAddPhoto => 'Adicionar uma foto';

  @override
  String get commentRemovePhoto => 'Remover foto';

  @override
  String get takeFeltLabel => 'Felt';

  @override
  String homeEditList(String list) {
    return 'Editar $list';
  }

  @override
  String get homeEditListAdd => 'Adicionar um filme';

  @override
  String homeEditListRemove(String title) {
    return 'Remover $title';
  }

  @override
  String get homeEditListEmpty => 'Ainda não há filmes aqui.';

  @override
  String get homeEditListFull =>
      'Seu Top 5 está cheio. Remova um filme para adicionar outro.';

  @override
  String get homeLensHint => 'Passe o dedo pelas capas';

  @override
  String homeLensOpen(String title) {
    return 'Abrir $title';
  }

  @override
  String get homeListMore => 'Mais opções';

  @override
  String get homeListShare => 'Compartilhe sua lista';

  @override
  String get homeListRandom => 'Escolher ao acaso';

  @override
  String get homeListShuffle => 'Escolher outro';

  @override
  String homeListShareText(String list) {
    return 'Minha lista $list no BFilm:';
  }

  @override
  String get takeHeartLike => 'Curtir';

  @override
  String takeHeartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count curtidas',
      one: '1 curtida',
      zero: 'Nenhuma curtida',
    );
    return '$_temp0';
  }

  @override
  String get myListsTitle => 'Minhas listas';

  @override
  String get myListsHint => 'Listas que você criou e publicou';

  @override
  String get friendsListsTitle => 'Listas dos amigos';

  @override
  String get friendsListsHint => 'O que seus amigos reuniram';

  @override
  String get listNew => 'Criar lista';

  @override
  String get listsEmptyMine =>
      'Seu gosto, sua lista. Dê um nome e adicione filmes.';

  @override
  String get listCreateTitle => 'Criar lista';

  @override
  String get listNameLabel => 'List name';

  @override
  String get listNameHint => 'Melhores filmes de assalto';

  @override
  String get listSearchHint => 'Busque filmes para adicionar';

  @override
  String listAddFilm(String title) {
    return 'Adicionar $title';
  }

  @override
  String listRemoveFilm(String title) {
    return 'Remover $title';
  }

  @override
  String get listPost => 'Publicar lista';

  @override
  String listFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filmes',
      one: '1 filme',
    );
    return '$_temp0';
  }

  @override
  String listBy(String name) {
    return 'Por $name';
  }

  @override
  String get exploreCollectionTag => 'Lista';

  @override
  String get exploreCollectionOpen => 'Abrir lista';

  @override
  String get listCommentsTitle => 'Comentários';

  @override
  String get listCommentHint => 'Add a comment';

  @override
  String get listCommentsEmpty =>
      'Ainda não há comentários. Diga o que achou desta lista.';

  @override
  String listCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comentários',
      one: '1 comentário',
      zero: 'Sem comentários',
    );
    return '$_temp0';
  }

  @override
  String get listFollowAction => 'Seguir';

  @override
  String get listFollowStatusFailed =>
      'Não foi possível ver se você segue esta pessoa.';

  @override
  String get listDelete => 'Excluir lista';

  @override
  String get listDeleteConfirm => 'Excluir esta lista? Não dá para desfazer.';

  @override
  String get listCancel => 'Cancelar';

  @override
  String get listPostFailed =>
      'Não foi possível publicar a lista. Tente de novo.';

  @override
  String get listLoadFailed => 'Não foi possível carregar as listas.';

  @override
  String listPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filmes escolhidos',
      one: '1 filme escolhido',
      zero: 'Ainda sem filmes',
    );
    return '$_temp0';
  }

  @override
  String get listSearchEmpty => 'Nenhum filme encontrado.';

  @override
  String get listSendFailed => 'Não foi possível enviar. Tente de novo.';

  @override
  String get takeActionSave => 'Salvar';

  @override
  String get takeActionUnsave => 'Remover dos salvos';

  @override
  String get takeSavedToast => 'Salvo no seu perfil';

  @override
  String get takeUnsavedToast => 'Removido dos seus tópicos salvos';

  @override
  String get takeSaveFailed => 'Não foi possível salvar. Tente de novo.';

  @override
  String get profileSavedTitle => 'Salvos';

  @override
  String get profileSavedEmpty => 'Os tópicos que você salvar aparecem aqui.';

  @override
  String get listShare => 'Compartilhar';

  @override
  String listFilmSeeAllTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver as $count opiniões',
      one: 'Ver a opinião',
    );
    return '$_temp0';
  }

  @override
  String get listFilmFirstTake => 'Ainda não há opiniões. Escreva a primeira.';

  @override
  String get listFilmWriteTake => 'Escrever uma opinião';

  @override
  String listShareText(String name, String owner) {
    return '$name: uma lista de $owner no BFilm';
  }

  @override
  String get listSave => 'Salvar';

  @override
  String get listSavedNow => 'Salva';

  @override
  String get listUnsave => 'Remover dos salvos';

  @override
  String listSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salva por $count pessoas',
      one: 'Salva por 1 pessoa',
      zero: 'Ninguém salvou ainda',
    );
    return '$_temp0';
  }

  @override
  String get listSavedToast => 'Lista salva no seu perfil';

  @override
  String get listUnsavedToast => 'Lista removida das suas listas salvas';

  @override
  String get listSaveFailed =>
      'Não foi possível salvar a lista. Tente de novo.';

  @override
  String get listEdit => 'Editar lista';

  @override
  String get listEditTitle => 'Editar lista';

  @override
  String get listSaveChanges => 'Salvar alterações';

  @override
  String get savedListsTitle => 'Listas salvas';

  @override
  String get savedListsHint => 'Listas de outras pessoas que você guardou';

  @override
  String get listMenuTooltip => 'Mais';

  @override
  String get listShareNoFriends => 'Adicione amigos para enviar listas.';

  @override
  String get chatListShared => 'Compartilhou uma lista';

  @override
  String get chatYouSharedList => 'Você compartilhou uma lista';

  @override
  String get notificationsMarkAllRead => 'Marcar tudo como lido';

  @override
  String get notificationsTabAll => 'Tudo';

  @override
  String get notificationsTabTakes => 'Opiniões';

  @override
  String get notificationsGroupNew => 'Novas';

  @override
  String get notificationsGroupEarlier => 'Anteriores';

  @override
  String get notificationsNowFriends => 'Agora vocês são amigos';

  @override
  String notificationsRequestDeclined(String name) {
    return 'Pedido de $name recusado';
  }

  @override
  String get notificationsUndo => 'Desfazer';

  @override
  String get notificationsTimeNow => 'agora';

  @override
  String notificationsTimeMinutes(int count) {
    return '$count min';
  }

  @override
  String notificationsTimeHours(int count) {
    return '$count h';
  }

  @override
  String get notificationsTimeYesterday => 'Ontem';

  @override
  String notificationsTimeDays(int count) {
    return '$count d';
  }

  @override
  String notificationsUnreadCount(int count) {
    return '$count não lidas';
  }

  @override
  String get profileFilterAll => 'All';

  @override
  String get profileFilterTakes => 'Opiniões';

  @override
  String get profileFilterLists => 'Listas';

  @override
  String get profileAddBio => 'Adicione uma bio';

  @override
  String get profileSettingsTooltip => 'Configurações';

  @override
  String get profileFollowersLower => 'seguidores';

  @override
  String get profileFollowingLower => 'seguindo';

  @override
  String get challengesTitle => 'Desafios de filmes';

  @override
  String get challengesSearchHint => 'Search challenges or films';

  @override
  String get challengesClearSearch => 'Limpar busca';

  @override
  String get challengesLoadFailed => 'Não foi possível carregar os desafios.';

  @override
  String get challengesEmpty => 'No challenges match.';

  @override
  String get challengesFilterAll => 'Todos';

  @override
  String get challengesFilterInProgress => 'In progress';

  @override
  String get challengesFilterCompleted => 'Concluídos';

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
      other: '$count entraram esta semana',
      one: '1 entrou esta semana',
    );
    return '$_temp0';
  }

  @override
  String get challengeBatmanTitle => 'A saga Batman';

  @override
  String get challengeBatmanBlurb => 'Veja todos os filmes do Batman.';

  @override
  String challengeProgress(int watched, int total) {
    return '$watched de $total vistos';
  }

  @override
  String get challengeStart => 'Começar desafio';

  @override
  String challengeJoined(int count) {
    return '$count filmes adicionados a Quero ver';
  }

  @override
  String get challengeKeepGoing => 'Continuar vendo';

  @override
  String get challengeCompleted => 'Desafio concluído!';

  @override
  String get challengeWatched => 'Visto';

  @override
  String get challengeQueued => 'Em “Quero ver”';

  @override
  String get challengeTodo => 'Ainda não visto';

  @override
  String get challengeLoadFailed => 'Não foi possível carregar o desafio.';

  @override
  String get challengeJoinFailed =>
      'Não foi possível começar o desafio. Tente de novo.';

  @override
  String get challengeWizardingTitle => 'Mundo Bruxo';

  @override
  String get challengeWizardingBlurb => 'Veja os 8 filmes do Harry Potter.';

  @override
  String get challengeHungerGamesTitle => 'Jogos Vorazes';

  @override
  String get challengeHungerGamesBlurb =>
      'Sobreviva aos 5 filmes de Jogos Vorazes.';

  @override
  String get profileConnectionsSearch => 'Buscar por nome de usuário';

  @override
  String get profileConnectionsNoMatch => 'Ninguém com esse nome.';

  @override
  String get takeActionCopyLink => 'Copiar link';

  @override
  String get takeLinkCopied => 'Link copiado';

  @override
  String get profileEditAction => 'Editar perfil';

  @override
  String get profileJoined => 'Entrou em';

  @override
  String get profileTopThree => 'Top 3';

  @override
  String get profileNothingSaved => 'Nothing saved yet';

  @override
  String get profileSavedHint =>
      'As opiniões, tópicos e listas que você salvar aparecem aqui.';

  @override
  String get profileTopFive => 'Filmes favoritos';

  @override
  String get challengesGroupContinue => 'Continuar';

  @override
  String get challengesGroupNew => 'Start something new';

  @override
  String challengesContinueWith(String title) {
    return 'Continue com $title';
  }

  @override
  String challengesToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'faltam $count',
      one: 'falta 1',
    );
    return '$_temp0';
  }

  @override
  String challengesMarkedWatched(String title) {
    return '$title marcado como visto';
  }

  @override
  String challengesUnmarkedWatched(String title) {
    return '$title removido de Vistos';
  }

  @override
  String get challengesMarkFailed =>
      'Não foi possível mudar seus filmes vistos. Tente de novo.';

  @override
  String get challengesUndo => 'Desfazer';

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
  String get proTitle => 'Assine o BFilm Pro.';

  @override
  String get proBody => 'BFilm sem anúncios.';

  @override
  String get proPerkNoAds => 'Sem anúncios, nunca';

  @override
  String get proUpgrade => 'Mudar para o Pro';

  @override
  String get proComingSoon => 'O BFilm Pro chega em breve.';

  @override
  String get pricingTagPro => 'Para assistir sem anúncios';

  @override
  String get pricingLeadPro => 'Tudo do plano grátis, sem anúncios.';

  @override
  String get proOwned => 'Você tem o BFilm Pro';

  @override
  String get proSignInReason => 'Entre para assinar o BFilm Pro';

  @override
  String get proPaymentPending => 'Pagamento recebido. Ativando o Pro…';

  @override
  String get proWelcome => 'Boas-vindas ao BFilm Pro.';

  @override
  String get proCheckoutFailed =>
      'Não foi possível abrir o pagamento. Tente de novo.';

  @override
  String get pricingTitleLead => 'Pare de dar nota.';

  @override
  String get pricingTitleAccent => 'Comece a falar.';

  @override
  String get pricingSubtitle =>
      'Sem estrelas nem notas de zero a dez, no grátis ou no Pro.';

  @override
  String get pricingYearlySaves => 'Anual: economize 30%';

  @override
  String get pricingBillingLabel => 'Período de cobrança';

  @override
  String get pricingMonthly => 'Mensal';

  @override
  String get pricingYearly => 'Anual';

  @override
  String get pricingPlanLabel => 'Plano';

  @override
  String get pricingPlanFree => 'Grátis';

  @override
  String get pricingTagFree => 'Para encontrar sua voz';

  @override
  String get pricingLeadFree =>
      'Tudo de que você precisa para começar a falar de cinema.';

  @override
  String get pricingPerMonth => '/mês';

  @override
  String get pricingPerYear => '/ano';

  @override
  String get pricingBilledMonthly => 'cobrado todo mês';

  @override
  String get pricingBilledYearly => 'cobrado todo ano';

  @override
  String get pricingNoPayment => 'sem pagar nada';

  @override
  String get pricingPanelFreeTitle => 'BFilm Free';

  @override
  String get pricingFeatNoStars => 'Sem estrelas. Quem fala é você.';

  @override
  String get pricingFeatTaggedAds => 'Anúncios, sempre marcados como “Anúncio”';

  @override
  String get pricingFeatJoinChallenges => 'Participe de todos os desafios';

  @override
  String get pricingCtaFree => 'Continuar no Free';

  @override
  String get pricingFinePrint =>
      'Preços em dólares, sem impostos. Os planos são renovados pelo preço mostrado. Cancele quando quiser antes da próxima cobrança.';

  @override
  String get profileTabStats => 'Números';

  @override
  String profileStatsWeekTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você publicou $count opiniões esta semana.',
      one: 'Você publicou 1 opinião esta semana.',
      zero: 'Nenhuma opinião esta semana.',
    );
    return '$_temp0';
  }

  @override
  String profileStatsWeekReactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reações até agora.',
      one: '1 reação até agora.',
      zero: 'Ainda sem reações.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsWeekEmpty =>
      'Publique uma opinião e veja como as pessoas reagem.';

  @override
  String profileStatsLastWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count na semana anterior.',
      one: '1 na semana anterior.',
      zero: 'Nenhuma na semana anterior.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsTakesTitle => 'Suas opiniões';

  @override
  String get profileStatsReactions => 'Reações';

  @override
  String get profileStatsComments => 'Comentários';

  @override
  String get profileStatsMostReacted => 'Sua opinião com mais reações';

  @override
  String profileStatsReactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reações',
      one: '1 reação',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsNoTakes =>
      'Suas opiniões e as reações a elas vão aparecer aqui.';

  @override
  String get profileStatsCollectionsTitle => 'Suas coleções';

  @override
  String get profileStatsCollections => 'Coleções';

  @override
  String get profileStatsFilms => 'Filmes';

  @override
  String get profileStatsLikesAndSaves => 'Curtidas e salvos';

  @override
  String get profileStatsTrendingTop =>
      'Mais populares agora nas suas coleções';

  @override
  String profileStatsAddsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionado $count vezes esta semana',
      one: 'Adicionado 1 vez esta semana',
    );
    return '$_temp0';
  }

  @override
  String profileStatsInCollection(String name) {
    return 'Em $name';
  }

  @override
  String get profileStatsTrendingMore => 'Também em alta nas suas coleções';

  @override
  String get profileStatsTrendingNone =>
      'Nenhum filme das suas coleções está em alta esta semana.';

  @override
  String get profileStatsMostCollected => 'Na maioria das suas coleções';

  @override
  String profileStatsInCollections(int count) {
    return 'Em $count das suas coleções';
  }

  @override
  String get profileStatsTopCollection => 'Sua coleção mais curtida';

  @override
  String profileStatsLikesSaves(int likes, int saves) {
    return '$likes curtidas, $saves salvos';
  }

  @override
  String get profileStatsNoCollections =>
      'Crie uma coleção para ver quais filmes dela estão em alta.';

  @override
  String get profileStatsInboxTitle => 'Mensagens';

  @override
  String get profileStatsInboxBody =>
      'Com quem você mais conversa, a rapidez das respostas e quais indicações agradaram.';

  @override
  String get profileStatsInboxSoon => 'Ainda não disponível.';

  @override
  String get profileStatsInboxRequest => 'Pedir acesso antecipado';

  @override
  String get profileStatsInboxRequested =>
      'Você está na lista. Avisaremos quando abrir.';

  @override
  String get profileStatsLoadFailed =>
      'Não foi possível carregar seus números.';

  @override
  String get profileStatsWatchingTitle => 'O que você vê';

  @override
  String get profileStatsWatched => 'Vistos';

  @override
  String get profileStatsThisWeek => 'Esta semana';

  @override
  String get profileStatsLast30Days => 'Últimos 30 dias';

  @override
  String profileStatsWatchlistBalance(int watched, int waiting) {
    return '$watched vistos, $waiting esperando em Quero ver';
  }

  @override
  String profileStatsWatchlistAddedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filmes adicionados a Quero ver esta semana.',
      one: '1 filme adicionado a Quero ver esta semana.',
      zero: 'Nada adicionado a Quero ver esta semana.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsLastWatched => 'Último visto';

  @override
  String profileStatsWatchedOn(String date) {
    return 'Visto em $date';
  }

  @override
  String get profileStatsWaitingLongest => 'Há mais tempo em Quero ver';

  @override
  String profileStatsAddedOn(String date) {
    return 'Adicionado em $date';
  }

  @override
  String get profileStatsNoWatching =>
      'Marque filmes como vistos ou adicione a Quero ver para isto aparecer.';

  @override
  String get profileStatsBiggestCollection => 'Sua maior coleção';

  @override
  String profileStatsFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filmes',
      one: '1 filme',
    );
    return '$_temp0';
  }

  @override
  String get homeWhatsNew => 'Que filme está na sua cabeça?';

  @override
  String get challengeFriend => 'Desafie seu amigo';

  @override
  String get challengeRemindNote =>
      'Seu amigo recebe um lembrete a cada poucos dias até terminar ou recusar.';

  @override
  String challengeFrom(String name) {
    return '$name desafiou você a ver isto.';
  }

  @override
  String get challengeNoReminders => 'Não, obrigado';

  @override
  String get viewAsList => 'Ver como lista';

  @override
  String get viewAsCalendar => 'Ver como calendário';

  @override
  String get calendarNothing => 'Nada neste dia.';

  @override
  String ageRatingNote(String code) {
    return 'Classificado como $code nos Estados Unidos';
  }

  @override
  String get composerHelp => 'O que é isto?';

  @override
  String get composerHelpDiscussion =>
      'Comece uma conversa sobre um filme ou uma pessoa.';

  @override
  String get composerHelpQuestion => 'Pergunte algo que você quer saber.';

  @override
  String get composerHelpPoll => 'Dê de 2 a 4 opções e deixe votarem.';

  @override
  String get composerHelpScene =>
      'Fale de uma cena específica, com o nome dela.';

  @override
  String get sagaGroupHeroes => 'Super-heróis';

  @override
  String get sagaGroupScifi => 'Ficção científica e fantasia';

  @override
  String get sagaGroupAction => 'Ação e aventura';

  @override
  String get sagaGroupDrama => 'Crime e drama';

  @override
  String get challengeNoFriends => 'Nenhum dos seus amigos entrou ainda.';

  @override
  String get challengeFriends => 'Amigos';

  @override
  String get composerThink => 'O que você achou?';

  @override
  String get composerSpoilers => 'Spoilers';

  @override
  String get listNewTitle => 'Nova lista';

  @override
  String listStepOf(int step, int count) {
    return '$step de $count';
  }

  @override
  String get listAdd => 'Adicionar';

  @override
  String get listAdded => 'Adicionado';

  @override
  String get listStart => 'Adicione pelo menos um filme. Tente “Batman”.';

  @override
  String get listYourName => 'Dê um nome à sua lista';

  @override
  String get listDescription => 'Descrição (opcional)';

  @override
  String get listCreateNow => 'Criar';

  @override
  String unfollowConfirm(String name) {
    return 'Deixar de seguir $name? Vocês não serão mais amigos.';
  }

  @override
  String get settingsAccount => 'Conta';

  @override
  String get settingsPhoto => 'Foto';

  @override
  String get settingsName => 'Nome';

  @override
  String get settingsCurrentPassword => 'Senha atual';

  @override
  String get settingsNewPassword => 'Nova senha';

  @override
  String get settingsSetPassword => 'Não definida';

  @override
  String get settingsWrongPassword => 'Essa não é sua senha atual.';

  @override
  String get settingsNameTaken => 'Este nome já está em uso.';

  @override
  String get settingsNameRules => 'Use letras, números e . _ - sem espaços.';

  @override
  String get settingsEmailTaken => 'Outra conta usa este e-mail.';

  @override
  String get settingsPasswordFirst =>
      'Defina uma senha primeiro. Depois você pode mudar o e-mail.';

  @override
  String get settingsPasswordNote =>
      'Seus outros aparelhos serão desconectados.';

  @override
  String get settingsTooMany => 'Muitas tentativas. Espere uma hora.';

  @override
  String get settingsSaved => 'Salvo';

  @override
  String get randomOpen => 'Ver o filme';

  @override
  String statsSeen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você assistiu a $count filmes.',
      one: 'Você assistiu a 1 filme.',
    );
    return '$_temp0';
  }

  @override
  String statsHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'São $count horas de cinema.',
      one: 'É 1 hora de cinema.',
    );
    return '$_temp0';
  }

  @override
  String statsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mais $count esperam em Quero ver.',
      one: 'Mais 1 espera em Quero ver.',
    );
    return '$_temp0';
  }

  @override
  String statsKnown(int known, int total) {
    return 'Calculado com $known dos seus $total filmes. Os outros contam quando você abre a página deles.';
  }

  @override
  String get statsGenres => 'Gêneros';

  @override
  String get statsDirectors => 'Diretores';

  @override
  String get statsDecades => 'Décadas';

  @override
  String statsDecade(int decade) {
    return '$decade';
  }

  @override
  String get statsRecords => 'Recordes';

  @override
  String get statsLongest => 'Mais longo';

  @override
  String get statsShortest => 'Mais curto';

  @override
  String get statsOldest => 'Mais antigo';

  @override
  String get statsNewest => 'Mais recente';

  @override
  String get statsPosts => 'Opiniões e listas';

  @override
  String get listReportTitle => 'Denunciar esta lista';

  @override
  String get whoToFollow => 'Quem seguir';

  @override
  String get followOn => 'Seguindo';

  @override
  String get navLightMode => 'Modo claro';

  @override
  String get navDarkMode => 'Modo escuro';

  @override
  String get collectionsActors => 'Atores';

  @override
  String get collectionsStudios => 'Estúdios';

  @override
  String suggestionTitleFor(String title) {
    return 'Recomendar $title';
  }

  @override
  String get suggestionChange => 'Trocar';

  @override
  String get suggestionFindFriend => 'Buscar amigos';

  @override
  String get suggestionNoFriendFound => 'Nenhum amigo com esse nome.';

  @override
  String filmTakeInvite(String title) {
    return 'O que você achou de $title?';
  }

  @override
  String get filmYourTake => 'Sua opinião';

  @override
  String get takeEditedMark => 'Editado';

  @override
  String get takeHistory => 'Histórico de edições';

  @override
  String get takeHistoryNow => 'Agora';

  @override
  String get takeHistoryNone =>
      'As versões anteriores desta opinião não foram guardadas.';

  @override
  String get takeHistoryFailed =>
      'Não foi possível carregar o histórico. Tente de novo.';

  @override
  String get gamesSoon => 'Os jogos vêm aí';

  @override
  String get gamesSoonBody =>
      'Jogos de cinema para jogar com amigos. Ainda não há nada para jogar.';

  @override
  String get statsCountries => 'Países';

  @override
  String get statsMostDirectors => 'Diretores mais vistos';

  @override
  String get statsActors => 'Atores mais vistos';

  @override
  String get statsSubgenres => 'Subgêneros';

  @override
  String get statsFeelings => 'Sua experiência média';

  @override
  String get statsHabits => 'Hábitos';

  @override
  String get statsHabitsNote =>
      'Um filme conta no dia em que você o marca como visto.';

  @override
  String get statsMonths => 'Meses';

  @override
  String get statsYears => 'Anos';

  @override
  String get statsStreak => 'Maior sequência';

  @override
  String get statsRewatch => 'Filmes revistos';

  @override
  String get statsFavourite => 'O mais visto';

  @override
  String get statsReading =>
      'Ainda lendo os detalhes dos seus filmes. Volte em um minuto.';

  @override
  String statsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String statsStreakNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias agora',
      one: '1 dia agora',
    );
    return '$_temp0';
  }

  @override
  String statsFelt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De $count filmes avaliados',
      one: 'De 1 filme avaliado',
    );
    return '$_temp0';
  }

  @override
  String statsRewatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filmes revistos',
      one: '1 filme revisto',
      zero: 'Nenhum filme revisto ainda',
    );
    return '$_temp0';
  }

  @override
  String get homePost => 'Publicar';

  @override
  String get homeSearchHint => 'Search films';

  @override
  String get homeThemeSwitch => 'Alternar entre claro e escuro';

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
      other: '$count respostas',
      one: '1 resposta',
      zero: 'Responder',
    );
    return '$_temp0';
  }

  @override
  String get homeAddWatchlist => 'Adicionar a “Quero ver”';

  @override
  String get homeOnWatchlist => 'Em “Quero ver”';

  @override
  String get homePeopleTalking => 'Do que estão falando';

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
  String get homeComposerPollHint => 'Faça uma pergunta';

  @override
  String homeComposerChoice(int number) {
    return 'Resposta $number';
  }

  @override
  String get homeComposerAddChoice => 'Adicionar uma resposta';

  @override
  String get homeComposerSpoilers => 'Contém spoilers';

  @override
  String get homeComposerNewList => 'Criar uma lista';

  @override
  String get homeComposerCancel => 'Cancelar';

  @override
  String get homeComposerPosting => 'Publicando';

  @override
  String get linkGone => 'Esta página não existe mais ou o link está errado.';

  @override
  String get discussionWrite => 'Escrever resposta';

  @override
  String get discussionKeys =>
      'Teclas: J e K mudam de resposta, R responde, Esc sai da caixa de resposta.';

  @override
  String get discussionLike => 'Curtir';

  @override
  String get discussionDislike => 'Não curtir';

  @override
  String get discussionPhoto => 'Abrir foto';

  @override
  String get exploreFilterLists => 'Listas';

  @override
  String get exploreFilterEmpty => 'Ainda não há nada aqui.';

  @override
  String get exploreMoreFailed =>
      'Não foi possível carregar publicações mais antigas.';

  @override
  String get searchAllHint => 'Buscar filmes, elenco, equipe e cinéfilos';

  @override
  String get searchTabFilms => 'Filmes';

  @override
  String get searchTabPeople => 'Pessoas';

  @override
  String get searchSeeAllPeople => 'Ver todas as pessoas';

  @override
  String searchNoFilms(String query) {
    return 'Nenhum filme encontrado para “$query”';
  }

  @override
  String get authReasonReact => 'Entre para curtir e votar';

  @override
  String get authReasonReply => 'Entre para responder';

  @override
  String get authReasonSave => 'Entre para guardar isto';

  @override
  String get authReasonShare => 'Entre para enviar isto a um amigo';

  @override
  String get authReasonReport => 'Entre para denunciar isto';

  @override
  String get authReasonPost => 'Entre para compartilhar sua opinião';

  @override
  String get authReasonPeople => 'Entre para ver perfis';

  @override
  String get authProfilesTitle => 'Os perfis são para membros';

  @override
  String get authProfilesBody =>
      'Entre para ver o que as pessoas assistem, suas listas e suas opiniões.';

  @override
  String get authUsernameNotEmail =>
      'Todos veem seu nome de usuário, então não use seu e-mail';

  @override
  String get guestIntroTitle => 'Leia o que as pessoas dizem sobre filmes';

  @override
  String get guestIntroBody =>
      'Ler é grátis e aberto. Participe para responder, guardar filmes e compartilhar suas opiniões.';

  @override
  String get homeSeeDiscussions => 'Veja do que as pessoas falam';

  @override
  String get notificationsEmptyHint =>
      'Nada por enquanto. Quando alguém responder, mencionar você ou enviar um filme, aparece aqui.';

  @override
  String get profileFindFilm => 'Encontre um filme para comentar';

  @override
  String get challengesShowAll => 'Show all challenges';

  @override
  String get exploreFilterTopics => 'Tópicos';

  @override
  String get exploreFilterDiscussions => 'Debates';

  @override
  String get exploreTopicsAll => 'Todos os tópicos';

  @override
  String get postKindTopic => 'Tópico';

  @override
  String get composerTitle => 'Título';

  @override
  String get composerSubject => 'Busque um filme ou alguém da equipe';

  @override
  String get composerSubjectOptional => 'Filme ou pessoa (opcional)';

  @override
  String get composerSceneFilm => 'De qual filme é a cena?';

  @override
  String get composerSceneName => 'Nome da cena';

  @override
  String composerNothingFound(String query) {
    return 'Nada encontrado para “$query”';
  }

  @override
  String get composerMissingTitle => 'Adicione um título';

  @override
  String get composerRemoveSubject => 'Escolher outra coisa';

  @override
  String get composerRemovePhoto => 'Remover foto';

  @override
  String get createSubjectPhotoShort => 'Foto';

  @override
  String get jobDirector => 'Direção';

  @override
  String get jobActor => 'Atuação';

  @override
  String get jobWriter => 'Roteiro';

  @override
  String get jobProducer => 'Produção';

  @override
  String get jobCrew => 'Equipe técnica';

  @override
  String get topicAboutPerson => 'Sobre esta pessoa';

  @override
  String get composerDetails => 'Detalhes';

  @override
  String get composerMissingDetails => 'Adicione detalhes';

  @override
  String get composerMissingSubject =>
      'Escolha um filme ou uma pessoa, ou adicione um vídeo';

  @override
  String get composerVideoChecking => 'Verificando o vídeo';

  @override
  String get composerVideoKind => 'Use um vídeo MP4, MOV ou WebM.';

  @override
  String get composerVideoTooLarge => 'Os vídeos podem ter até 50 MB.';

  @override
  String get composerVideoOpenFailed =>
      'Não foi possível abrir seus vídeos. Tente de novo.';

  @override
  String get composerVideoUnplayable =>
      'Este vídeo não pode ser reproduzido aqui, então talvez outros não vejam. Tente um MP4.';

  @override
  String get composerRemoveVideo => 'Remover vídeo';

  @override
  String get composerVideoUploading =>
      'Enviando seu vídeo. Deixe esta página aberta.';

  @override
  String get topicVideoFailed => 'Não foi possível carregar este vídeo.';

  @override
  String get topicVideoMute => 'Silenciar';

  @override
  String get topicVideoUnmute => 'Ativar som';

  @override
  String get topicVideoExitFull => 'Sair da tela cheia';

  @override
  String get searchTabCrew => 'Elenco e equipe';

  @override
  String get searchTabMembers => 'Membros';

  @override
  String get searchRecent => 'Recentes';

  @override
  String get searchClearRecent => 'Limpar';

  @override
  String get searchBrowseFilms => 'Explorar filmes';

  @override
  String get searchPopular => 'Mais populares';

  @override
  String get searchByYear => 'Por ano';

  @override
  String get searchByGenre => 'Por gênero';

  @override
  String get searchByStreaming => 'Por serviço de streaming';

  @override
  String get searchByCountry => 'Por país';

  @override
  String get searchByLanguage => 'Por idioma';

  @override
  String searchSeeAll(String query) {
    return 'Ver todos os resultados de “$query”';
  }

  @override
  String get authYourAccount => 'Sua conta';

  @override
  String get authChooseUsername => 'Escolha seu nome de usuário';

  @override
  String get authChooseUsernameBody =>
      'As pessoas veem este nome ao lado das suas opiniões.';

  @override
  String get authEmailHint => 'Digite seu e-mail';

  @override
  String get authPasswordHint => 'Digite sua senha';

  @override
  String get authNewPasswordHint => 'Escolha uma senha';

  @override
  String get authUsernameHint => 'Por exemplo, noir_fan';

  @override
  String get authEmailTaken =>
      'Este e-mail já tem uma conta. Entre ou use outro e-mail.';

  @override
  String get authUsernameTaken => 'Alguém já usa este nome. Tente outro.';

  @override
  String get authNext => 'Avançar';

  @override
  String get onboardingFaceTitle => 'Dê um rosto ao seu perfil';

  @override
  String get onboardingFaceBody =>
      'Vista sua própria abelha ou envie uma foto.';

  @override
  String get onboardingUploadPhoto => 'Enviar uma foto';

  @override
  String get onboardingUseBee => 'Criar uma abelha';

  @override
  String get onboardingBeeMood => 'Expressão';

  @override
  String get onboardingBeeSkin => 'Abelha';

  @override
  String get onboardingBeeSurprise => 'Me surpreenda';

  @override
  String beeMoodName(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'open': 'Calma',
        'happy': 'Feliz',
        'wink': 'Piscando',
        'sleepy': 'Com sono',
        'wide': 'Surpresa',
        'love': 'Apaixonada',
        'starry': 'Encantada',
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
        'ivory': 'Marfim',
        'honey': 'Mel',
        'rose': 'Rosa',
        'coral': 'Coral',
        'mint': 'Menta',
        'sky': 'Azul',
        'lilac': 'Lilás',
        'gold': 'Dourado',
        'other': '$skin',
      },
    );
    return '$_temp0';
  }

  @override
  String get onboardingBeeColor => 'Fundo';

  @override
  String get onboardingBeeProp => 'Roupa';

  @override
  String get onboardingGenresTitle => 'O que você ama assistir?';

  @override
  String get onboardingGenresBody =>
      'Escolha pelo menos um. Usamos isso para mostrar filmes para seu Top 5.';

  @override
  String get onboardingFindFilm => 'Buscar qualquer filme';

  @override
  String get onboardingNoFilms => 'Nenhum filme encontrado. Confira a escrita.';

  @override
  String get onboardingPeopleTitle => 'Encontre pessoas para seguir';

  @override
  String get onboardingPeopleBody =>
      'As opiniões delas recebem mais corações. Você vai seguir quem escolher.';

  @override
  String get onboardingRequested => 'Pedido enviado';

  @override
  String get onboardingPeopleEmpty =>
      'Você está entre os primeiros aqui. Adicione pessoas depois pelo perfil delas.';

  @override
  String get onboardingLoadFailed =>
      'Não foi possível carregar. Confira sua conexão.';

  @override
  String get onboardingDoneTitle => 'Você entrou';

  @override
  String get onboardingDoneBody => 'Aqui há duas formas de falar de filmes.';

  @override
  String get onboardingTakeName => 'Opinião';

  @override
  String get onboardingTakeBody => 'O que um filme fez você sentir.';

  @override
  String get onboardingTakeSample => 'Ainda penso naquele último plano.';

  @override
  String get onboardingTopicName => 'Tópico';

  @override
  String get onboardingTopicBody =>
      'Uma pergunta ou um debate que os outros respondem.';

  @override
  String get onboardingTopicSample =>
      'Que filme você veria de novo pela primeira vez?';

  @override
  String get onboardingStart => 'Começar a explorar';

  @override
  String onboardingTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opiniões',
      one: '1 opinião',
    );
    return '$_temp0';
  }

  @override
  String beePropName(String prop) {
    String _temp0 = intl.Intl.selectLogic(
      prop,
      {
        'none': 'Nada',
        'glasses3d': 'Óculos 3D',
        'shades': 'Óculos escuros',
        'heartGlasses': 'Óculos de coração',
        'patch': 'Tapa-olho',
        'beret': 'Boina',
        'crown': 'Coroa',
        'wizardHat': 'Chapéu de mago',
        'cowboyHat': 'Chapéu de caubói',
        'topHat': 'Cartola',
        'partyHat': 'Chapéu de festa',
        'headphones': 'Fones de ouvido',
        'bowTie': 'Gravata-borboleta',
        'scarf': 'Cachecol',
        'popcorn': 'Pipoca',
        'clapper': 'Claquete',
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
        'sunset': 'Pôr do sol',
        'aurora': 'Aurora boreal',
        'ocean': 'Oceano',
        'candy': 'Doce',
        'neon': 'Neon',
        'lagoon': 'Lagoa',
        'sage': 'Sálvia',
        'night': 'Azul noturno',
        'velvet': 'Vermelho veludo',
        'amber': 'Âmbar',
        'plum': 'Ameixa',
        'ink': 'Preto',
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
        'g1': 'Ação',
        'g2': 'Aventura',
        'g3': 'Animação',
        'g33': 'Anime',
        'g31': 'Biografia',
        'g4': 'Comédia',
        'g5': 'Crime',
        'g6': 'Documentário',
        'g7': 'Drama',
        'g8': 'Família',
        'g9': 'Fantasia',
        'g10': 'História',
        'g11': 'Terror',
        'g12': 'Música',
        'g32': 'Musical',
        'g13': 'Mistério',
        'g14': 'Romance',
        'g15': 'Ficção científica',
        'g29': 'Esportes',
        'g17': 'Suspense',
        'g18': 'Guerra',
        'g19': 'Faroeste',
        'other': '$fallback',
      },
    );
    return '$_temp0';
  }

  @override
  String get filmCast => 'Elenco';

  @override
  String get filmCrew => 'Equipe';

  @override
  String get filmWatchCountry => 'Serviços e preços dos Estados Unidos.';

  @override
  String filmShowAll(int count) {
    return 'Mostrar todos os $count';
  }

  @override
  String filmFeltBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas',
      one: '1 pessoa',
    );
    return '$_temp0';
  }

  @override
  String get collectionsEdit => 'Editar';

  @override
  String collectionsFind(int count) {
    return 'Buscar em $count filmes';
  }

  @override
  String get collectionsWatchedEmpty => 'Os filmes que você viu ficam aqui.';

  @override
  String get collectionsWatchlistEmpty =>
      'Guarde filmes aqui para as noites em que não sabe o que ver.';

  @override
  String get challengesLead =>
      'Sagas, atores, diretores e estúdios para ver com amigos.';

  @override
  String get challengeNew => 'Novo desafio';

  @override
  String get challengesFind => 'Buscar por filme, ator, diretor, estúdio';

  @override
  String get challengesFilterJoined => 'Participo';

  @override
  String get challengesFilterMine => 'Criados por você';

  @override
  String get challengesGroupInvites => 'Você recebeu um convite';

  @override
  String get challengesGroupPeople => 'Das pessoas';

  @override
  String get challengesPeopleEmpty =>
      'Ainda não há desafios públicos. Crie o primeiro.';

  @override
  String get challengesNothingJoined =>
      'As coleções em que você entrar vão ficar aqui.';

  @override
  String get challengesNothingMine =>
      'Escolha alguns filmes, dê um nome e convide seus amigos.';

  @override
  String get challengesNothingDone =>
      'As coleções que você terminar vão ficar aqui.';

  @override
  String challengesNothingFound(String query) {
    return 'Nada encontrado para “$query”.';
  }

  @override
  String challengeNext(String title) {
    return 'A seguir: $title';
  }

  @override
  String challengeIncludes(String title) {
    return 'Inclui $title';
  }

  @override
  String get challengeJoin => 'Participar';

  @override
  String get challengeDecline => 'Não, obrigado';

  @override
  String get challengeLeave => 'Sair do desafio';

  @override
  String get challengeLeaveConfirm =>
      'Sair deste desafio? Os filmes continuam nas suas listas.';

  @override
  String get challengeInvite => 'Convidar amigos';

  @override
  String get challengeShare => 'Compartilhar';

  @override
  String get challengeMenu => 'Mais';

  @override
  String get challengeEdit => 'Editar desafio';

  @override
  String get challengeDelete => 'Excluir desafio';

  @override
  String get challengeDeleteConfirm =>
      'Excluir este desafio para todos os participantes?';

  @override
  String get challengePrivate => 'Privado';

  @override
  String get challengePublic => 'Público';

  @override
  String get challengeJoinNote =>
      'Os participantes verão quais dos filmes você assistiu.';

  @override
  String get challengeFilms => 'Filmes';

  @override
  String get challengePeople => 'Pessoas';

  @override
  String get challengeActivity => 'Atividade';

  @override
  String get challengesActivityTitle => 'Nas suas coleções';

  @override
  String get challengeActivityEmpty =>
      'Quando alguém entrar ou assistir a um filme, você verá aqui.';

  @override
  String get challengeYou => 'Você';

  @override
  String challengeEventJoined(String name) {
    return '$name entrou';
  }

  @override
  String challengeEventWatched(String name, String film) {
    return '$name viu $film';
  }

  @override
  String challengeEventFinished(String name) {
    return '$name viu todos os filmes';
  }

  @override
  String get challengeYouJoined => 'Você entrou';

  @override
  String challengeYouWatched(String film) {
    return 'Você viu $film';
  }

  @override
  String get challengeYouFinished => 'Você viu todos os filmes';

  @override
  String challengeMark(String title) {
    return 'Marcar $title como visto';
  }

  @override
  String challengeUnmark(String title) {
    return 'Marcar $title como não visto';
  }

  @override
  String get challengeFailed => 'Não funcionou. Tente de novo.';

  @override
  String get challengeFormName => 'Nome';

  @override
  String get challengeFormNameHint => 'Scorsese em um mês';

  @override
  String get challengeFormAbout => 'Sobre o que é (opcional)';

  @override
  String get challengeFormAboutHint =>
      'Dois filmes por semana, depois a gente discute';

  @override
  String get challengeFormWho => 'Quem pode participar';

  @override
  String get challengeFormPublic =>
      'Qualquer pessoa pode encontrar e participar.';

  @override
  String get challengeFormPrivate =>
      'Só os amigos que você convidar podem ver.';

  @override
  String get challengeFormSearch => 'Busque um filme para adicionar';

  @override
  String get challengeFormNeedsName => 'Dê um nome';

  @override
  String get challengeFormNeedsFilms => 'Adicione pelo menos 2 filmes';

  @override
  String get challengeFormFull => 'Um desafio pode ter no máximo 30 filmes';

  @override
  String challengeFormRemove(String title) {
    return 'Remover $title';
  }

  @override
  String get challengeFormCreate => 'Criar desafio';

  @override
  String get challengeFormDiscard => 'Sair sem salvar?';

  @override
  String get chatChallengeShared => 'Compartilhou um desafio';

  @override
  String get chatYouSharedChallenge => 'Você compartilhou um desafio';

  @override
  String get challengeSuggestPopular => 'Desafios populares';

  @override
  String challengeSuggestIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Em $count desafios',
      one: 'Em 1 desafio',
    );
    return '$_temp0';
  }

  @override
  String challengeSuggestMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Criou $count desafios',
      one: 'Criou 1 desafio',
    );
    return '$_temp0';
  }

  @override
  String get profileChangePhoto => 'Mudar foto';

  @override
  String get profileCoverLabel => 'Capa';

  @override
  String get profileAddCover => 'Adicionar uma capa';

  @override
  String get profileChangeCover => 'Mudar capa';

  @override
  String get profileBioLabel => 'Bio';

  @override
  String get profileBioPrompt => 'O que você ama assistir?';

  @override
  String get profileTheirNoTakes => 'Ainda não há opiniões.';

  @override
  String get profileTheirNoFilms => 'Ainda não há filmes nem listas aqui.';

  @override
  String get aboutNewHere => 'Novo por aqui?';

  @override
  String get aboutStory => 'Nossa história';

  @override
  String get aboutPrivacy => 'Privacidade';

  @override
  String get ourStoryTitle => 'Sete de dez o quê?';

  @override
  String get ourStoryTenFeelings => 'Doze sentimentos em vez de dez pontos.';

  @override
  String get ourStoryTalk =>
      'Somos dois caras que amam cinema e falam demais de filmes. Os créditos sobem, as luzes acendem e já estamos discutindo a última cena. Discutimos na saída, no caminho de casa e por mensagem no dia seguinte.';

  @override
  String get ourStoryNumber =>
      'Aí um de nós abria um app para dizer o que achou, e o app pedia um número. Sete? Oito? Um filme podia nos tirar o sono a noite toda e acabar com a mesma nota de outro que esquecemos até terça.';

  @override
  String get ourStoryScore => 'Uma nota diz quanto. Nunca diz o quê.';

  @override
  String get ourStoryQuestion =>
      'Então começamos a fazer outra pergunta. Não “é bom?”, mas “o que ele fez com você?”. Partiu meu coração. Explodiu minha cabeça. Eu ri e depois me senti mal por rir. Sobre essas respostas dava para falar por horas.';

  @override
  String get ourStoryPlace =>
      'Queríamos um lugar para essa conversa. Um lugar onde cinéfilos compartilham o que sentiram, defendem suas opiniões, descobrem filmes por meio de pessoas, se desafiam e se conectam pelo que todos amamos: o cinema.';

  @override
  String get ourStoryBuilt =>
      'Não encontramos, então construímos. Não para mudar como as pessoas veem filmes, mas como compartilhamos a experiência.';

  @override
  String get ourStoryBeeTitle => 'Por que uma abelha?';

  @override
  String get ourStoryBee =>
      'Uma abelha sai, encontra algo bom e volta para contar às outras onde está. Fazemos o mesmo com filmes.';

  @override
  String get ourStoryEnd => 'Menos nota.\nMais sentimento.\nMais cinema.';

  @override
  String get ourStorySigned => 'Nós dois, do BFilm';

  @override
  String get guideTitle => 'Você acabou de ver um filme. E agora?';

  @override
  String get guideLead =>
      'O BFilm é um lugar para falar de filmes sem dar nota. É assim que funciona, dos créditos ao chat do grupo. Os quadros funcionam, então experimente.';

  @override
  String get guideFeelTitle => 'Diga o que sentiu';

  @override
  String get guideFeel =>
      'São doze sentimentos, de “Amei” a “Chato”. Escolha até três. A página de cada filme mostra o que ele fez com os outros.';

  @override
  String get guideTakeTitle => 'Escreva uma opinião';

  @override
  String get guideTake =>
      'Sua opinião é o que você pensa de um filme, em uma linha ou em uma página inteira. Marque os spoilers e ninguém lê sem querer.';

  @override
  String get guideTakeSample =>
      'Eu sabia como terminava e mesmo assim prendi a respiração.';

  @override
  String get guideTopicTitle => 'Abra um tópico';

  @override
  String get guideTopic =>
      'Um tópico começa uma conversa: uma pergunta, um debate, uma enquete ou uma única cena. Pode ser sobre um filme ou sobre alguém que faz filmes.';

  @override
  String get guideTopicSample => 'Que filme você só entendeu na segunda vez?';

  @override
  String get guideTopTitle => 'Escolha seu Top 5';

  @override
  String get guideTop =>
      'Quem abre seu perfil vê primeiro seus cinco favoritos. Você escolhe em Coleções, onde também ficam Vistos, Quero ver e suas listas.';

  @override
  String get guideRaceTitle => 'Dispute com seus amigos';

  @override
  String get guideRace =>
      'Crie um desafio de 2 a 30 filmes e convide seus amigos. Todos avançam na fita a cada filme visto.';

  @override
  String get guideRaceNext => 'Ver mais um filme';

  @override
  String get guideRaceAgain => 'Começar de novo';

  @override
  String get guideChatTitle => 'Conversem sobre ele';

  @override
  String get guideChat =>
      'Converse com um amigo ou um grupo e envie uma opinião, uma lista ou um desafio.';

  @override
  String get guideChatOne => 'Acabei de ver. Tenho perguntas.';

  @override
  String get guideChatTwo => 'Finalmente! Comece pelo final.';

  @override
  String get guideChatThree => 'Me dá uma hora para me recuperar.';

  @override
  String get guideEndGuest =>
      'Ler é aberto a todos. Para publicar, responder e conversar, crie uma conta grátis.';

  @override
  String get guideEnd => 'É só isso. O resto são filmes.';

  @override
  String get privacyTitle => 'Sua privacidade';

  @override
  String get privacyLead =>
      'O que você publica é público. O que você conversa fica entre você e as pessoas do chat. O BFilm não tem anúncios nem análise de uso, e não vendemos seus dados.';

  @override
  String get privacyWho => 'Quem pode ver o quê';

  @override
  String get privacyEveryone => 'Todo mundo';

  @override
  String get privacyEveryoneNote => 'Mesmo sem conta';

  @override
  String get privacyEveryoneSees =>
      'Suas opiniões e tópicos\nSeus comentários\nSuas listas\nSeu nome e sua foto ao lado deles';

  @override
  String get privacyMembers => 'Membros';

  @override
  String get privacyMembersNote => 'Qualquer pessoa conectada ao BFilm';

  @override
  String get privacyMembersSee =>
      'Sua capa, sua bio e seu Top 5\nO que você viu e sua lista Quero ver\nOs desafios públicos em que você está e seu progresso\nHá quantos dias seguidos seu balde de pipoca está cheio, a menos que você oculte';

  @override
  String get privacyChosen => 'Pessoas que você escolhe';

  @override
  String get privacyChosenNote => 'Amigos e pessoas que você convida';

  @override
  String get privacyChosenSee =>
      'Seus chats e o que você envia neles\nDesafios privados, para quem participa';

  @override
  String get privacyOnlyYou => 'Só você';

  @override
  String get privacyOnlyYouNote => 'Não aparece para mais ninguém';

  @override
  String get privacyOnlyYouSees =>
      'Seu e-mail\nAs publicações e listas que você salvou';

  @override
  String get privacyKeep => 'O que guardamos';

  @override
  String get privacyKeepAccount =>
      'Sua conta: seu e-mail, seu nome de usuário e sua senha. A senha é guardada embaralhada, então não conseguimos ler. Se você entra com o Google, recebemos seu e-mail, seu primeiro nome e um código que reconhece você na próxima vez.';

  @override
  String get privacyKeepAdded =>
      'O que você adiciona: fotos e bio, filmes, sentimentos, opiniões, tópicos, comentários, listas e desafios, quem são seus amigos e o que você salva.';

  @override
  String get privacyKeepChats =>
      'Seus chats ficam no nosso servidor para você encontrá-los em todos os aparelhos. Eles não têm criptografia de ponta a ponta. Em um chat direto, a outra pessoa pode ver quando você leu pela última vez.';

  @override
  String get privacyHelpers => 'Quem nos ajuda com o BFilm';

  @override
  String get privacyHelpersLead =>
      'Cada uma destas empresas faz uma tarefa. Quando seu aparelho fala direto com uma delas, ela vê seu endereço IP, como qualquer site.';

  @override
  String get privacyRender => 'Hospeda nosso servidor e nosso banco de dados.';

  @override
  String get privacySupabase =>
      'Guarda as fotos e os vídeos que as pessoas enviam.';

  @override
  String get privacyGoogle =>
      'Mostra o botão na página de entrada e conecta você se escolher essa opção.';

  @override
  String get privacyYoutube => 'Reproduz os trailers.';

  @override
  String get privacyPosters =>
      'Enviam os cartazes e as fotos de atores e diretores.';

  @override
  String get privacyTranslate =>
      'Entrega o site ao seu navegador. Leva os pedidos do app ao nosso servidor e traduz uma publicação quando você pede. O tradutor recebe o texto, não o seu nome. Quando você cria a conta ou entra, ele verifica se você é uma pessoa, usando dados técnicos do seu navegador e o seu endereço de internet.';

  @override
  String get privacyDevice => 'O que fica no seu aparelho';

  @override
  String get privacyDeviceBody =>
      'O BFilm lembra ali que você está conectado, seu tema e idioma, se os spoilers aparecem, se você quer o lembrete da noite, suas buscas recentes e quais stories de amigos você viu. Nada disso é usado para seguir você em outros sites.';

  @override
  String get privacyDelete => 'Mudar e excluir';

  @override
  String get privacyDeleteBody =>
      'Você pode editar ou excluir suas opiniões, tópicos, comentários, listas, desafios e mensagens, e mudar seu perfil, quando quiser. Uma mensagem excluída some para todos no chat.';

  @override
  String get privacyDeleteAccount =>
      'Ainda não há um botão para excluir sua conta inteira.';

  @override
  String privacyContact(String email) {
    return 'Escreva para $email';
  }

  @override
  String get privacyChanges => 'Se isso mudar';

  @override
  String get privacyChangesBody =>
      'Quando o BFilm começar a coletar ou compartilhar algo novo, vamos dizer nesta página.';

  @override
  String privacyChanged(String date) {
    return 'Última mudança em $date';
  }

  @override
  String get coverChoose => 'Escolha uma capa';

  @override
  String get coverUpload => 'Usar sua própria foto';

  @override
  String get coverGradients => 'Degradês';

  @override
  String get coverColors => 'Cores lisas';

  @override
  String get coverRemove => 'Remover capa';

  @override
  String coverColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(
      color,
      {
        'sand': 'Areia',
        'peach': 'Pêssego',
        'honey': 'Mel',
        'sage': 'Sálvia',
        'sky': 'Azul-céu',
        'lilac': 'Lilás',
        'brick': 'Vermelho tijolo',
        'forest': 'Verde floresta',
        'navy': 'Azul-marinho',
        'graphite': 'Grafite',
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
  String get exploreFilterHint => 'Filme, ator ou equipe';

  @override
  String get exploreFilterDone => 'Concluir';

  @override
  String get jobCinematographer => 'Direção de fotografia';

  @override
  String get jobComposer => 'Música';

  @override
  String get jobEditor => 'Montagem';

  @override
  String exploreFilterClear(String name) {
    return 'Parar de filtrar por $name';
  }

  @override
  String exploreFilterNothing(String name) {
    return 'Ainda não há nada sobre $name.';
  }

  @override
  String get exploreFilterShowAll => 'Mostrar tudo';

  @override
  String get spoilersShow => 'Mostrar spoilers';

  @override
  String get spoilersShowNote => 'Publicações com spoilers abrem sem aviso.';

  @override
  String get postSheetTakeBody => 'Escolha um filme e diga o que sentiu';

  @override
  String get postSheetTopic => 'Tópico';

  @override
  String get postSheetTopicBody =>
      'Pergunte algo, abra um debate ou uma enquete';

  @override
  String get postSheetList => 'Lista';

  @override
  String get postSheetListBody => 'Filmes que combinam';

  @override
  String get postSheetChallenge => 'Desafio';

  @override
  String get postSheetChallengeBody => 'Assista a alguns filmes com amigos';

  @override
  String get composerPageTitle => 'Nova publicação';

  @override
  String get shelfPopular => 'Filmes populares';

  @override
  String get shelfFriends => 'Entre amigos';

  @override
  String get shelfSoon => 'Próximos';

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
      'Os filmes que seus amigos veem e guardam aparecem aqui.';

  @override
  String get shelfFindFriends => 'Encontrar amigos';

  @override
  String get shelfNext => 'Mais filmes';

  @override
  String get shelfBack => 'Filmes anteriores';

  @override
  String get activityTab => 'Atividade';

  @override
  String get activityToday => 'Hoje';

  @override
  String activityShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vocês dois viram $count filmes',
      one: 'Vocês dois viram 1 filme',
    );
    return '$_temp0';
  }

  @override
  String get activitySeenToo => 'Você também';

  @override
  String activityWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Viu $count filmes',
      one: 'Viu',
    );
    return '$_temp0';
  }

  @override
  String get activityWatchlist => 'Quer ver';

  @override
  String get activityTopFive => 'Adicionado aos cinco favoritos';

  @override
  String get activityPosted => 'Publicou';

  @override
  String activityReplied(String name) {
    return 'Respondeu a $name';
  }

  @override
  String get activityRepliedYours => 'Respondeu a você';

  @override
  String get activityRepliedOwn => 'Respondeu na própria publicação';

  @override
  String activityLiked(String name) {
    return 'Curtiu uma publicação de $name';
  }

  @override
  String get activityLikedYours => 'Curtiu sua publicação';

  @override
  String get activityListMade => 'Criou uma lista';

  @override
  String activityListReplied(String name) {
    return 'Comentou uma lista de $name';
  }

  @override
  String get activityListRepliedYours => 'Comentou sua lista';

  @override
  String get activityListRepliedOwn => 'Comentou a própria lista';

  @override
  String activityListLiked(String name) {
    return 'Curtiu uma lista de $name';
  }

  @override
  String get activityListLikedYours => 'Curtiu sua lista';

  @override
  String get activityOwnNote =>
      'É isto que seus amigos veem no seu perfil. Mais ninguém vê.';

  @override
  String activityEmpty(String name) {
    return 'Nada por enquanto. O que $name assistir, escrever e curtir vai aparecer aqui.';
  }

  @override
  String get activityEmptyOwn =>
      'Nada por enquanto. O que você assiste, escreve e curte aparece aqui para seus amigos.';

  @override
  String get activityOlder => 'Mostrar anteriores';

  @override
  String get translateAll => 'Traduzir tudo';

  @override
  String get translateAllHint => 'Traduzir a publicação e todas as respostas';

  @override
  String get translateAllBusy => 'Traduzindo…';

  @override
  String get translateNothing => 'Tudo aqui já está no seu idioma.';

  @override
  String get translatePartly => 'Uma parte não pôde ser traduzida.';

  @override
  String get tourPick =>
      'Bzzz! Sou a abelha do BFilm. Em que língua conversamos? Escolha, e vou fingir que nasci falando.';

  @override
  String get tourWelcome => 'Boas-vindas, honrados primeiros utilizadores!';

  @override
  String get tourAbout =>
      'O BFilm é a casa de quem ama cinema: diga o que pensa, veja o que os amigos sentiram, guarde as suas listas e encontre o filme desta noite. Estamos tão felizes por você ser dos primeiros. Até poli as antenas.';

  @override
  String get tourStart => 'Começar o passeio';

  @override
  String get tourNext => 'Seguinte';

  @override
  String get tourBack => 'Voltar';

  @override
  String get tourMore => 'Conte-me mais';

  @override
  String get tourSkip => 'Ir às perguntas';

  @override
  String get tourSkipAll => 'Fechar o passeio';

  @override
  String get tourReplay => 'Fazer o passeio';

  @override
  String get tourComposeSay =>
      'Tudo começa nesta linha. Toque e conte ao mundo o que achou de um filme.';

  @override
  String get tourComposeMore =>
      'Uma opinião, uma pergunta, uma sondagem, até um vídeo. Spoilers ficam desfocados até alguém arriscar. Já contei um final. Ainda não me falam.';

  @override
  String get tourSearchSay =>
      'Procura um filme? Aqui: filmes, equipa e membros num só lugar.';

  @override
  String get tourSearchMore =>
      'Carregue na tecla / e eu salto para lá. Mais rápida que eu atrás de um piquenique.';

  @override
  String get tourFilmsSay =>
      'Cada cartaz é uma porta. Atrás: história, elenco, onde ver e trailer.';

  @override
  String get tourFilmsMore =>
      'Na página de um filme escolha até 3 emoções. “Fome” não é uma. Perguntei.';

  @override
  String get tourInboxSay =>
      'As suas conversas moram aqui, a dois ou em grupo.';

  @override
  String get tourInboxMore =>
      'Envie um filme para a conversa. “Você TEM de ver isto” já tem botão.';

  @override
  String get tourListsSay =>
      'O seu perfil: filmes favoritos, vistos, para ver e as suas listas.';

  @override
  String get tourListsMore => 'Indeciso hoje? Sorteie da sua lista e culpe-me.';

  @override
  String get tourChallengesSay =>
      'Desafios: termine uma saga inteira, filme a filme.';

  @override
  String get tourChallengesMore =>
      'Desafie um amigo. Recebe um cartão e lembretes. Pipocas não incluídas. Comi-as.';

  @override
  String get tourBellSay =>
      'O sino diz quem respondeu, quem o mencionou e quem quer ser seu amigo.';

  @override
  String get tourBellMore =>
      'Um número vermelho: alguém tem opinião sobre a sua opinião.';

  @override
  String get tourPostSay =>
      'Com pressa? Este botão abre o editor em qualquer página.';

  @override
  String get tourPostMore =>
      'Escreva a quente. Ao contrário do mel, as opiniões estragam.';

  @override
  String get tourThemeSay =>
      'Coruja ou abelha madrugadora? Aqui muda entre claro e escuro.';

  @override
  String get tourThemeMore =>
      'Escuro para o cinema, claro para fingir que trabalha.';

  @override
  String get tourProfileSay => 'E este é você: opiniões, estatísticas e capa.';

  @override
  String get tourProfileMore =>
      'Mudou de ideia sobre um filme? Edite sua opinião. Eu nunca preciso. Tenho sempre razão.';

  @override
  String get tourAskTrip => 'Antes de zumbir embora: como foi a viagem?';

  @override
  String get tourAskBetter =>
      'O que devemos melhorar? Só sinceridade, tenho ferrão.';

  @override
  String get tourAskHint => 'Confuso, falta, feio, lindo…';

  @override
  String get tourAskFriend => 'A última: convidaria um amigo?';

  @override
  String get tourYes => 'Sim';

  @override
  String get tourMaybe => 'Talvez';

  @override
  String get tourNotYet => 'Ainda não';

  @override
  String get tourSend => 'Enviar';

  @override
  String get tourBye =>
      'Obrigada! Foi uma companhia maravilhosa. A app agora é sua. Se sentir saudades, toque na abelhinha. Bzz-tchau!';

  @override
  String get tourCopy => 'Copiar as respostas';

  @override
  String get tourCopied => 'Copiado! Cole numa mensagem a quem o convidou.';

  @override
  String get tourStay => 'Ficar na app';

  @override
  String get tourExploreSay =>
      'Este é o Explorar, a praça da aldeia. Tudo, Opiniões, Temas e Listas: escolha o sabor.';

  @override
  String get tourExploreMore =>
      'As opiniões falam de filmes, os temas são conversas, as listas são filmes empilhados com carinho. O filtro afina tudo.';

  @override
  String get tourWatchTask =>
      'Primeira missão! Procure um filme, abra-o e carregue em “Para ver”. Eu espero. Tenho petiscos.';

  @override
  String get tourWatchHint =>
      'Clique na pesquisa, escreva um título como Matrix, escolha o filme e carregue no relógio.';

  @override
  String get tourWatchDone =>
      'Muito bem! Guardado. Espera nas Coleções, em Para ver, até à noite de cinema.';

  @override
  String get tourOpenTask =>
      'Missão dois: abra as Coleções, à esquerda. Heróis por aqui.';

  @override
  String get tourOpenHint =>
      'É a pequena pilha de cartões. Não há como falhar.';

  @override
  String get tourOpenDone => 'Encontrou a arena. Sagas organizadas por tipo.';

  @override
  String get tourJoinTask =>
      'Missão três: escolha uma saga e carregue em Participar.';

  @override
  String get tourJoinHint =>
      'Abra um cartão e carregue em Participar. Os filmes vão sozinhos para a lista Para ver.';

  @override
  String get tourJoinDone =>
      'Está dentro! Todos os filmes da saga estão na lista Para ver.';

  @override
  String get tourPretendTask =>
      'Agora finjamos que viu um. Marque o circulozinho de um filme.';

  @override
  String get tourPretendHint =>
      'Fica mesmo marcado na sua conta. Marque de novo, ou Anular, para voltar atrás.';

  @override
  String get tourPretendDone =>
      'Pum! Passou para Vistos e a sua cara avançou na fita.';

  @override
  String get tourTrackSay =>
      'Esta fita é a corrida. Cada cara está no número de filmes vistos: vê-se quem vai à frente.';

  @override
  String get tourTrackMore => 'Veja todos e ganha. Senão… há sempre pipocas.';

  @override
  String tourFriendTask(String name) {
    return 'Última missão: seguir alguém. Procure $name, abra o perfil e carregue em Seguir.';
  }

  @override
  String tourFriendHint(String name) {
    return 'Escreva $name na pesquisa, escolha o membro e carregue em Seguir.';
  }

  @override
  String tourFriendDone(String name) {
    return 'Já está a seguir! $name vai adorar. Acho eu. Eu adorava.';
  }

  @override
  String get tourSkipTask => 'Saltar esta missão';

  @override
  String get tourHide => 'Esconder';

  @override
  String get tourGuest =>
      'Algumas missões precisam de conta. Crie uma e chame-me para as jogar todas.';

  @override
  String get tourSendNote =>
      'As suas respostas vão para a equipa BFilm, com o seu nome de utilizador se tiver sessão iniciada.';

  @override
  String get tourSent => 'As suas respostas chegaram à equipa. ✓';

  @override
  String get tourSendFailed =>
      'Não consegui enviar. Tente outra vez, ou copie as respostas e envie-as a quem o convidou.';

  @override
  String get tourRetry => 'Tentar de novo';

  @override
  String get privacyKeepReview =>
      'A sua opinião sobre o passeio, se a enviar: respostas e língua, com a sua conta se tiver sessão iniciada. Só a equipa BFilm a lê.';

  @override
  String get randomPick => 'Escolhe um filme por mim';

  @override
  String get randomHint => 'Carrega, move e larga para escolher';

  @override
  String get randomClose => 'Fechar';

  @override
  String get exploreFilterPopular => 'Populares';

  @override
  String get shelfThisWeek => 'Esta semana';

  @override
  String get shelfThisMonth => 'Este mês';

  @override
  String get sideHide => 'Ocultar';

  @override
  String get sideShow => 'Mostrar';

  @override
  String get favoritesFind => 'Busque um filme para adicionar';

  @override
  String get challengePickTitle => 'O que vocês vão ver juntos?';

  @override
  String challengePickNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continuar com $count coleções',
      one: 'Continuar com 1 coleção',
      zero: 'Escolha uma coleção',
    );
    return '$_temp0';
  }

  @override
  String get filmLogRewatch => 'Registrar de novo';

  @override
  String get filmWatchHistory => 'Histórico';

  @override
  String get filmRemoveWatched => 'Remover dos vistos';

  @override
  String get filmRewatchLogged => 'Registrado de novo';

  @override
  String filmLastWatched(String date) {
    return 'Visto pela última vez: $date';
  }

  @override
  String get filmFirstWatch => 'Primeira vez';

  @override
  String get filmRewatch => 'De novo';

  @override
  String get authForgotTitle => 'Esqueceu a senha?';

  @override
  String get authForgotBody =>
      'Digite seu e-mail. Vamos enviar um código para você escolher uma nova.';

  @override
  String get authForgotSend => 'Enviar código';

  @override
  String get authCodeTitle => 'Confira seu e-mail';

  @override
  String authCodeBody(String email) {
    return 'Se $email tem uma conta no BFilm, um código de 6 dígitos está a caminho. Ele vale por 15 minutos. Olhe também no spam.';
  }

  @override
  String get authCodeLabel => 'Código de 6 dígitos';

  @override
  String get authCodeWrong => 'O código está errado ou expirou.';

  @override
  String get authCodeAgain => 'Enviar outro código';

  @override
  String authCodeAgainIn(int seconds) {
    return 'Enviar outro código em $seconds s';
  }

  @override
  String get authNewPasswordTitle => 'Escolha uma nova senha';

  @override
  String get authNewPasswordBody =>
      'Você vai entrar aqui e sair dos seus outros aparelhos.';

  @override
  String get authNewPasswordSave => 'Salvar e entrar';

  @override
  String get authNewPasswordDone => 'Senha alterada';

  @override
  String get authResetUnavailable =>
      'Não dá para redefinir a senha agora. Tente mais tarde.';

  @override
  String get authResetTooMany =>
      'Muitas tentativas. Espere um pouco e tente de novo.';

  @override
  String get collectionWatchAll => 'Veja todos.';

  @override
  String filmYourTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Suas opiniões',
      one: 'Sua opinião',
    );
    return '$_temp0';
  }

  @override
  String get filmOtherTakes => 'Outras opiniões';

  @override
  String get takeWriteAgain => 'Mais alguma coisa a dizer?';

  @override
  String get takeMissingFeeling => 'Escolha primeiro um sentimento';

  @override
  String takeEditLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return 'Você pode editar por mais $_temp0';
  }

  @override
  String takeEditLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return 'Você pode editar por mais $_temp0';
  }

  @override
  String get takeEditClosed =>
      'Uma opinião pode ser editada por 24 horas. Você ainda pode arquivar ou excluir.';

  @override
  String get takeActionArchive => 'Arquivar';

  @override
  String get takeActionUnarchive => 'Trazer de volta';

  @override
  String get takeArchived => 'Arquivada. Só você a vê.';

  @override
  String get takeBroughtBack => 'Todos podem vê-la de novo.';

  @override
  String get takeArchiveFailed => 'Não deu certo. Tente de novo.';

  @override
  String takesArchived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivadas',
      one: '1 arquivada',
    );
    return '$_temp0';
  }

  @override
  String get takesArchivedNote => 'Só você vê.';

  @override
  String get filmNoStory => 'Ainda sem descrição.';

  @override
  String get streakTitle => 'Balde de pipoca';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String streakInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias seguidos',
      one: 'dia',
    );
    return '$_temp0';
  }

  @override
  String streakRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias seguidos',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String streakDayNumber(int count) {
    return 'Dia $count';
  }

  @override
  String get streakSpilled => 'Sua pipoca derramou.';

  @override
  String streakSpilledBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você manteve por $count dias.',
      one: 'Você manteve por 1 dia.',
    );
    return '$_temp0 Comece a encher de novo hoje.';
  }

  @override
  String get streakEmpty => 'Seu balde está vazio.';

  @override
  String get streakEmptyBody => 'Faça uma coisinha hoje e ele começa a encher.';

  @override
  String get streakAtRisk => 'Sua pipoca está prestes a derramar.';

  @override
  String streakAtRiskBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uma coisinha antes da meia-noite salva seus $count dias.',
      one: 'Uma coisinha antes da meia-noite salva seu primeiro dia.',
    );
    return '$_temp0';
  }

  @override
  String get streakNotYet => 'Faça uma coisinha hoje para mantê-lo.';

  @override
  String get streakFull => 'Seu balde está cheio!';

  @override
  String streakMoreShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count dias para encher',
      one: 'Falta 1 dia para encher',
    );
    return '$_temp0';
  }

  @override
  String get streakSafe => 'Cheio por hoje';

  @override
  String get streakReact => 'Reaja';

  @override
  String get streakReactBody => 'a uma opinião ou a um filme';

  @override
  String get streakComment => 'Comente';

  @override
  String get streakCommentBody => 'em um debate';

  @override
  String get streakLog => 'Registre um filme';

  @override
  String get streakLogBody => 'que você viu';

  @override
  String get streakSavePicture => 'Salvar imagem';

  @override
  String streakShareText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count dias mantenho meu balde de pipoca cheio no BFilm.',
      one: 'Há 1 dia mantenho meu balde de pipoca cheio no BFilm.',
    );
    return '$_temp0';
  }

  @override
  String get streakOnProfile => 'Mostrar ao lado do seu nome';

  @override
  String get streakRemind => 'Lembrar às 20h';

  @override
  String get streakRemindWeb =>
      'Funciona enquanto o BFilm estiver aberto no navegador';

  @override
  String get streakRemindOff =>
      'As notificações do BFilm estão desativadas. Permita-as primeiro nos ajustes.';

  @override
  String get guideStreakTitle => 'Apareça todo dia';

  @override
  String get guideStreak =>
      'Reaja, comente ou registre um filme. Uma coisinha por dia mantém seu balde de pipoca cheio.';

  @override
  String get guideStreakTry => 'Toque para somar um dia';

  @override
  String get privacyKeepStreak =>
      'Seu balde de pipoca: os dias em que você reagiu, comentou, publicou ou registrou um filme, e o fuso do seu relógio, para que o dia termine à sua meia-noite.';

  @override
  String noticeOnePerson(String name) {
    return '$name';
  }

  @override
  String noticeTwoPeople(String one, String two) {
    return '$one e $two';
  }

  @override
  String noticeManyPeople(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas',
      one: '1 pessoa',
    );
    return '$name e mais $_temp0';
  }

  @override
  String noticeBothSeen(String film) {
    return 'Vocês têm $film em comum.';
  }

  @override
  String get noticeFriendsNow =>
      'Agora vocês são amigos. Quebre o gelo com um filme.';

  @override
  String noticePicked(String name, String film) {
    return '$name escolheu $film para você';
  }

  @override
  String noticeSentTake(String name, String film) {
    return '$name enviou para você uma opinião sobre $film';
  }

  @override
  String noticeWatchedYours(String name, String film) {
    return '$name viu $film por sua causa';
  }

  @override
  String noticeTheyFelt(String feeling) {
    return 'O que sentiu: $feeling';
  }

  @override
  String noticeSaving(String name) {
    return '$name guardou sua indicação para depois';
  }

  @override
  String noticeOnTheirList(String film) {
    return '$film está na lista Quero ver.';
  }

  @override
  String noticeWroteAbout(String name, String film) {
    return '$name escreveu sobre $film';
  }

  @override
  String get noticeDoYouAgree => 'Você também viu. Concorda?';

  @override
  String noticeMadeList(String name, String list) {
    return '$name criou uma lista: $list';
  }

  @override
  String noticeListSeen(String films, int seen) {
    return '$films. Você já viu $seen.';
  }

  @override
  String noticeOpinion(String name) {
    return '$name quer sua opinião';
  }

  @override
  String noticeAnsweredTake(int count, String who, String film) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who responderam à sua opinião sobre $film',
      one: '$who respondeu à sua opinião sobre $film',
    );
    return '$_temp0';
  }

  @override
  String noticeAnsweredPost(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who responderam à sua publicação',
      one: '$who respondeu à sua publicação',
    );
    return '$_temp0';
  }

  @override
  String noticeChangedMind(String name, String film) {
    return 'Você mudou a opinião de $name sobre $film';
  }

  @override
  String noticeFairPoint(String name) {
    return '$name discorda, mas achou justo';
  }

  @override
  String noticeReplied(String name) {
    return '$name respondeu a você';
  }

  @override
  String noticeMentioned(String name) {
    return '$name mencionou você';
  }

  @override
  String noticeMentionedIn(String name, String list) {
    return '$name mencionou você em $list';
  }

  @override
  String noticeLikedTake(int count, String who, String film) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who curtiram sua opinião sobre $film',
      one: '$who curtiu sua opinião sobre $film',
    );
    return '$_temp0';
  }

  @override
  String noticeLikedPost(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who curtiram sua publicação',
      one: '$who curtiu sua publicação',
    );
    return '$_temp0';
  }

  @override
  String noticeLikedComment(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who curtiram seu comentário',
      one: '$who curtiu seu comentário',
    );
    return '$_temp0';
  }

  @override
  String noticeLikedList(int count, String who, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who curtiram $list',
      one: '$who curtiu $list',
    );
    return '$_temp0';
  }

  @override
  String noticeListComment(int count, String who, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who comentaram em $list',
      one: '$who comentou em $list',
    );
    return '$_temp0';
  }

  @override
  String get noticeFirstAnswer => 'Sua pergunta recebeu a primeira resposta';

  @override
  String get noticeTopicBusy => 'Seu tópico está dando o que falar';

  @override
  String noticeAnswersToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respostas hoje',
      one: '1 resposta hoje',
    );
    return '$_temp0';
  }

  @override
  String noticePollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas votaram na sua enquete',
      one: '1 pessoa votou na sua enquete',
    );
    return '$_temp0';
  }

  @override
  String noticeLeads(String option, int percent) {
    return '$option lidera com $percent%';
  }

  @override
  String noticeTakeSaves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas salvaram sua publicação',
      one: '1 pessoa salvou sua publicação',
    );
    return '$_temp0';
  }

  @override
  String noticeListSaves(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas salvaram $list',
      one: '1 pessoa salvou $list',
    );
    return '$_temp0';
  }

  @override
  String get noticeComeBack => 'Querem voltar a ela.';

  @override
  String get noticeNextFromYou => 'O próximo filme pode vir de você.';

  @override
  String noticeTakeTop(String film) {
    return 'Sua opinião é a número um sobre $film';
  }

  @override
  String get noticeMostLiked => 'É a mais curtida.';

  @override
  String noticeFeltSame(String name, String film) {
    return '$name sentiu o mesmo com $film';
  }

  @override
  String noticeBothSaid(String feeling) {
    return 'Vocês disseram o mesmo: $feeling.';
  }

  @override
  String noticeYouLoved(String film, String name) {
    return 'Você adorou $film. $name, não.';
  }

  @override
  String noticeTheyLoved(String name, String film) {
    return '$name adorou $film. Você, não.';
  }

  @override
  String get noticeExplain => 'Alguém precisa se explicar.';

  @override
  String noticeJustWatched(String name, String film) {
    return '$name acabou de ver $film';
  }

  @override
  String get noticeAskThem => 'Você já viu. Pergunte o que achou.';

  @override
  String noticeFriendsWatched(int count, String film) {
    return '$count amigos viram $film esta semana';
  }

  @override
  String get noticeNotYou => 'Só falta você.';

  @override
  String noticeWatchedFromList(String name, String film) {
    return '$name viu $film, da sua lista Quero ver';
  }

  @override
  String noticeFilmMatch(String who, String film) {
    return 'Você e $who querem ver $film';
  }

  @override
  String get noticeMovieNight => 'Noite de filme?';

  @override
  String noticeFilmBusy(String film) {
    return 'Estão falando de $film';
  }

  @override
  String noticeLastHour(int count) {
    return '$count respostas na última hora';
  }

  @override
  String noticeChallenge(String name, String title) {
    return '$name desafia você: $title';
  }

  @override
  String noticeWaiting(String name) {
    return '$name está esperando você';
  }

  @override
  String noticeTookChallenge(String name) {
    return '$name aceitou seu desafio';
  }

  @override
  String noticePassed(String name) {
    return '$name acabou de passar você';
  }

  @override
  String get noticeOneLeft => 'Falta só um filme';

  @override
  String noticeFinishWith(String title, String film) {
    return 'Termine $title com $film.';
  }

  @override
  String noticeFinished(String name, String title) {
    return '$name terminou $title';
  }

  @override
  String noticeToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count filmes para você.',
      one: 'Falta 1 filme para você.',
    );
    return '$_temp0';
  }

  @override
  String get noticeLastOne => 'Todo mundo terminou, menos você';

  @override
  String noticeKeepSeat(String title) {
    return '$title. Seu lugar está guardado.';
  }

  @override
  String noticeYouFinished(String title) {
    return 'Você terminou $title';
  }

  @override
  String get noticeBucketFull => 'Seu balde está cheio!';

  @override
  String noticeShowOff(int count) {
    return '$count dias seguidos. Mostre para todo mundo.';
  }

  @override
  String noticeWhy(String feeling) {
    return 'Você disse $feeling. Por quê?';
  }

  @override
  String noticeStillFresh(String film) {
    return '$film ainda está fresco na memória.';
  }

  @override
  String noticeWaits(String film) {
    return '$film ainda espera por você';
  }

  @override
  String noticeWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: 'uma semana',
    );
    return 'Em Quero ver há $_temp0.';
  }

  @override
  String noticeOnService(String film, String service) {
    return '$film chegou ao $service';
  }

  @override
  String get noticeItsOnYours => 'Está na sua lista Quero ver.';

  @override
  String noticeOut(String film) {
    return '$film estreou';
  }

  @override
  String get noticeWaitedFor => 'Você estava esperando por ele.';

  @override
  String noticeYearAgo(String film) {
    return 'Há um ano você viu $film';
  }

  @override
  String noticeStillTrue(String feeling) {
    return 'Você disse $feeling. Ainda é verdade?';
  }

  @override
  String get noticeSeeAgain => 'Que tal rever?';

  @override
  String noticeFilmCount(int count) {
    return 'Já são $count filmes';
  }

  @override
  String noticeNumberWas(int count, String film) {
    return 'O número $count foi $film.';
  }

  @override
  String noticeTopThree(int rank) {
    return 'Você foi número $rank na semana passada';
  }

  @override
  String get noticeAmongLiked =>
      'Suas opiniões estavam entre as mais curtidas.';

  @override
  String get noticeWeek => 'Sua semana em filmes';

  @override
  String noticeWeekMostly(String films, String feeling) {
    return '$films, principalmente $feeling.';
  }

  @override
  String noticeClosest(String name) {
    return 'Quem mais combina com você: $name.';
  }

  @override
  String noticeFriendsAway(int count) {
    return 'Seus amigos viram $count filmes';
  }

  @override
  String get noticeWhileAway => 'Enquanto você estava fora.';

  @override
  String noticeCameUp(String film, int count) {
    return '$film apareceu $count vezes.';
  }

  @override
  String get noticeBetterTogether => 'Filmes são melhores com amigos';

  @override
  String get noticeTrust => 'Encontre alguém em cujo gosto você confia.';

  @override
  String get noticeEditClosing => 'Última hora para editar sua opinião';

  @override
  String noticeStaysAsIs(String film) {
    return 'Sobre $film. Depois fica como está.';
  }

  @override
  String noticeMinutesLeft(int count) {
    return 'faltam $count min';
  }

  @override
  String get noticePassword => 'Sua senha foi alterada';

  @override
  String get noticeSecure => 'Não foi você? Proteja sua conta.';

  @override
  String get noticeEmail => 'Seu e-mail foi alterado';

  @override
  String noticeEmailNow(String email) {
    return 'Agora é $email. Não foi você?';
  }

  @override
  String get noticeAddToWatch => 'Pôr em Quero ver';

  @override
  String get noticeOnToWatch => 'Em Quero ver';

  @override
  String noticeKeptTold(String name) {
    return 'Em Quero ver. $name já sabe.';
  }

  @override
  String get noticeRead => 'Ler';

  @override
  String get noticeAsk => 'Perguntar';

  @override
  String get noticeTalk => 'Conversar';

  @override
  String get noticeSeeList => 'Ver a lista';

  @override
  String get noticeAnswer => 'Responder';

  @override
  String get noticeJoinIn => 'Participar';

  @override
  String get noticeSeeResult => 'Ver o resultado';

  @override
  String get noticePlan => 'Escolher uma noite';

  @override
  String get noticeWatchNext => 'Ver o próximo';

  @override
  String get noticeSeeRace => 'Ver a corrida';

  @override
  String get noticeCatchUp => 'Alcançar';

  @override
  String get noticeCongratulate => 'Parabenizar';

  @override
  String get noticeSeeIt => 'Ver';

  @override
  String get noticeStartAgain => 'Começar de novo';

  @override
  String get noticeSaveBucket => 'Salvar';

  @override
  String get noticeSeeFilm => 'Ver o filme';

  @override
  String get noticeSeeStats => 'Ver suas estatísticas';

  @override
  String get noticeSeeBoard => 'Ver o ranking';

  @override
  String get noticeNotMe => 'Não fui eu';

  @override
  String get noticeYouReplied => 'Você respondeu';

  @override
  String get noticeYouAreIn => 'Você está dentro';

  @override
  String noticeDraftAsk(String film) {
    return 'O que você achou de $film?';
  }

  @override
  String noticeDraftNight(String film) {
    return 'Noite de filme com $film? Qual dia é bom para você?';
  }

  @override
  String noticeDraftWellDone(String title) {
    return 'Parabéns por $title!';
  }

  @override
  String get noticeTabAnswers => 'Respostas';

  @override
  String get noticeTabYou => 'Você';

  @override
  String get noticeFewer => 'Menos como esta';

  @override
  String noticeQuietNow(String part) {
    return '$part: em silêncio a partir de agora';
  }

  @override
  String get noticeSettingsHint =>
      'O que estiver desligado fica na lista, sem número nem aviso.';

  @override
  String get noticeSetFriends => 'Amigos e indicações';

  @override
  String get noticeSetAnswers => 'Respostas e curtidas';

  @override
  String get noticeSetCommon => 'Filmes em comum';

  @override
  String get noticeSetChats => 'Conversas';

  @override
  String get noticeSetMe => 'Pipoca, lembretes e resumos';

  @override
  String get noticeSetMatch => 'Quando vocês querem ver o mesmo filme';

  @override
  String get noticeSetMatchBody =>
      'Avisa vocês dois quando o mesmo filme está nas duas listas Quero ver. Só com amigos que também ativarem.';

  @override
  String get noticeSafetyNote => 'A segurança da conta fica sempre ligada.';

  @override
  String noticeNewMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensagens novas',
      one: '1 mensagem nova',
    );
    return '$_temp0';
  }

  @override
  String noticeAddedYou(String name, String group) {
    return '$name adicionou você a $group';
  }

  @override
  String get noticeSayHello => 'Dizer oi';

  @override
  String noticeChoosing(String group) {
    return '$group está escolhendo';
  }

  @override
  String get noticeVote => 'Votar';

  @override
  String noticeReacted(String name) {
    return '$name reagiu à sua mensagem';
  }

  @override
  String noticeShouldStay(String group) {
    return '$group deve continuar?';
  }

  @override
  String get noticeOwnerLeaves =>
      'Quem cuida do grupo quer sair. Você tem 24 horas.';

  @override
  String noticeWhoOwns(String group) {
    return 'Quem deve cuidar de $group?';
  }

  @override
  String get noticeGroupStays => 'O grupo fica. Escolha alguém.';

  @override
  String noticeGroupYours(String group) {
    return '$group agora é com você';
  }

  @override
  String get noticeHourToVote => 'Falta 1 hora para votar';

  @override
  String get topicEditTitle => 'Editar seu tópico';

  @override
  String get commentEditTitle => 'Editar seu comentário';

  @override
  String get editSaved => 'Alterações salvas.';

  @override
  String get commentDeleteTitle => 'Excluir este comentário?';

  @override
  String get commentDeleteBody =>
      'Ele será removido para todos, junto com as respostas.';

  @override
  String get commentDeleted => 'Comentário excluído.';

  @override
  String get composerCover => 'Filme ou pessoa';

  @override
  String get composerOptional => 'Opcional';

  @override
  String get composerRemoveCover => 'Remover';

  @override
  String composerRemoveChoice(int number) {
    return 'Remover a resposta $number';
  }

  @override
  String get commentDeleteAlone => 'Ele será removido para todos.';

  @override
  String get editDiscardBody => 'Ficará como estava.';

  @override
  String get editDropped => 'Alterações descartadas.';

  @override
  String get takeDiscardTitle => 'Descartar esta opinião?';
}
