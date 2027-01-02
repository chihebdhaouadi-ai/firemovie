// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get listStepFilms => 'Фильмы';

  @override
  String get listStepName => 'Название';

  @override
  String get listFilmsLead => 'Что войдёт в ваш список?';

  @override
  String get listFilmsSub =>
      'Найдите фильмы и добавьте их. Порядок здесь — порядок в списке.';

  @override
  String get listSearchPrompt => 'Найдите фильм, чтобы добавить его';

  @override
  String get listSearchMore => 'Найдите ещё фильмы или переходите к названию';

  @override
  String get listDragToReorder => 'Перетащите, чтобы изменить порядок';

  @override
  String get listNameLead => 'Назовите список';

  @override
  String get listNameSub => 'Короткое понятное название.';

  @override
  String get listEditFilms => 'Изменить фильмы';

  @override
  String get listMissingFilms => 'Добавьте хотя бы один фильм';

  @override
  String get listMissingName => 'Назовите список, чтобы опубликовать';

  @override
  String get listPreviewUntitled => 'Список без названия';

  @override
  String get listDiscardTitle => 'Удалить этот список?';

  @override
  String get listDiscardEditTitle => 'Отменить изменения?';

  @override
  String get navCreate => 'Создать';

  @override
  String get navCreateTake => 'Мнение';

  @override
  String get navCreateTakeHint => 'Мнение, вопрос, опрос или сцена';

  @override
  String get navCreateList => 'Список';

  @override
  String get navCreateListHint => 'Фильмы на ваш выбор в одной подборке';

  @override
  String get createStepFilm => 'Фильм';

  @override
  String get createStepWrite => 'Текст';

  @override
  String get createStepStyle => 'Проверка';

  @override
  String get createFilmLead => 'О каком фильме речь?';

  @override
  String get createFilmSub =>
      'Каждый пост посвящён фильму или фото. Опросы публикуются отдельно.';

  @override
  String get createStartPoll => 'Создать опрос';

  @override
  String get createWriteSub => 'Выберите формат и напишите.';

  @override
  String get createWritePollSub =>
      'Задайте один вопрос и дайте от 2 до 4 вариантов.';

  @override
  String get createStyleLead => 'Последние штрихи';

  @override
  String get createStyleSub => 'Скройте спойлеры и проверьте пост.';

  @override
  String get createSpoilerOnHint =>
      'Читатели увидят размытый текст, пока не нажмут, чтобы открыть.';

  @override
  String get createSpoilerOffHint => 'Все увидят его сразу.';

  @override
  String get createLivePreview => 'Предпросмотр';

  @override
  String get createSummaryNoFilm => 'Без фильма: опрос';

  @override
  String get createSummarySpoiler => 'Скрыт за предупреждением о спойлере';

  @override
  String get createSummaryVisible => 'Сразу виден всем';

  @override
  String get createMissingFilm => 'Выберите фильм, чтобы продолжить';

  @override
  String get createMissingPhoto => 'Выберите фото, чтобы продолжить';

  @override
  String get createMissingText => 'Напишите что-нибудь, чтобы продолжить';

  @override
  String get createMissingScene => 'Назовите сцену, чтобы продолжить';

  @override
  String get createMissingFeeling => 'Выберите, что вы почувствовали';

  @override
  String get createMissingOptions => 'Добавьте хотя бы два варианта';

  @override
  String get createBack => 'Назад';

  @override
  String get createDiscardTitle => 'Удалить черновик?';

  @override
  String get createDiscardBody => 'Написанное не сохранится.';

  @override
  String get createDiscard => 'Удалить';

  @override
  String get createKeepEditing => 'Продолжить';

  @override
  String get createPosted => 'Опубликовано';

  @override
  String createStepOf(int number, int total, String name) {
    return 'Шаг $number из $total: $name';
  }

  @override
  String homePointsLabel(int points) {
    return 'Баллы: $points';
  }

  @override
  String get homeTop5Title => 'Любимые фильмы';

  @override
  String get homeTop5AddLabel => 'Добавить фильм в твой топ-5';

  @override
  String get homeCollectionsTitle => 'Коллекции';

  @override
  String get homeTabYou => 'Вы';

  @override
  String get homeTabFriends => 'Друзья';

  @override
  String get homeTabExplore => 'Обзор';

  @override
  String get homeTabFilms => 'Фильмы';

  @override
  String get homePopularTakesTitle => 'Популярные отзывы';

  @override
  String get homeTrendingTopicsTitle => 'Популярные темы';

  @override
  String get homeTrendingEmpty => 'No questions or discussions this week yet.';

  @override
  String get homeLatestArticlesTitle => 'Последние статьи';

  @override
  String get homeUpcomingThisMonthTitle => 'Фильмы, которые скоро выйдут';

  @override
  String upcomingNotOutYet(String title, String date) {
    return '$title ещё не вышел. Премьера: $date.';
  }

  @override
  String get homePopularThisWeekTitle => 'Популярные фильмы';

  @override
  String get homeFriendsFilmsTitle => 'Популярно у друзей';

  @override
  String get homeFriendsReviewsTitle => 'Последние мнения друзей';

  @override
  String get homeMyTakesTitle => 'Мои мнения';

  @override
  String get homeComingSoon => 'Скоро';

  @override
  String get homeInboxTitle => 'Входящие';

  @override
  String get homeInboxSoonTitle => 'В разработке';

  @override
  String get homeInboxSoonBody => 'Скоро здесь появятся сообщения от друзей.';

  @override
  String get homeFriendsReviewsEmpty => 'Друзья ещё не поделились мнениями.';

  @override
  String get homeMyTakesEmpty => 'Ты ещё не делился мнениями.';

  @override
  String get homeUnderConstruction => 'Этот раздел в разработке.';

  @override
  String get exploreSkipStamp => 'ПРОПУСТИТЬ';

  @override
  String get exploreOpenStamp => 'ОТКРЫТЬ';

  @override
  String get exploreCaughtUp => 'Вы всё просмотрели';

  @override
  String get exploreReviewButton => 'Мнение';

  @override
  String get exploreSubtitle =>
      'Открывай мнения, обсуждения и вопросы о фильмах.';

  @override
  String get createSceneMovieHint =>
      'Ваша сцена появится в обсуждении этого фильма.';

  @override
  String get createPollQuestionHint => 'Что вы хотите спросить?';

  @override
  String get exploreFilterAll => 'Все';

  @override
  String get exploreFilterConversations => 'Обсуждения';

  @override
  String get exploreFilterPolls => 'Опросы';

  @override
  String get exploreFilterScenes => 'Сцены';

  @override
  String get exploreFilterQuestions => 'Вопросы';

  @override
  String get exploreFilterReviews => 'Мнения';

  @override
  String get exploreSpoilerReveal => 'Нажмите, чтобы открыть';

  @override
  String get topicTagPoll => 'Опрос';

  @override
  String get topicTagScene => 'Сцена';

  @override
  String get topicSpoilerLabel => 'Есть спойлеры';

  @override
  String get pollVoteHint => 'Нажмите вариант, чтобы проголосовать';

  @override
  String get pollChangeVoteHint =>
      'Нажмите другой вариант, чтобы изменить голос';

  @override
  String pollVoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count голоса',
      many: '$count голосов',
      few: '$count голоса',
      one: '$count голос',
    );
    return '$_temp0';
  }

  @override
  String get createTypePollSubtitle =>
      'Пусть люди голосуют между 2 и 4 вариантами.';

  @override
  String get createTypeSceneSubtitle =>
      'Выбери один момент из фильма и объясни, почему он работает.';

  @override
  String get createWritePollTitle => 'Напишите вопрос опроса';

  @override
  String get createPollOptionsTitle => 'Добавьте варианты';

  @override
  String get createPollOptionsHint =>
      'Добавьте от 2 до 4 вариантов. Каждый выберет один.';

  @override
  String createPollOptionLabel(int number) {
    return 'Вариант $number';
  }

  @override
  String get createPollAddOption => 'Добавить вариант';

  @override
  String get createPollRemoveOption => 'Удалить вариант';

  @override
  String get createSceneTitle => 'Опишите сцену';

  @override
  String get createSceneNameLabel => 'Сцена';

  @override
  String get createSceneNameHint => 'Комната для допросов';

  @override
  String get createSceneTimecodeLabel => 'Таймкод (необязательно)';

  @override
  String get createSceneTimecodeHint => '1 ч 12 мин';

  @override
  String get createSceneExplainLabel => 'Почему это работает';

  @override
  String get createSceneExplainHint =>
      'Расскажите, что делает этот момент особенным';

  @override
  String exploreRepliesButton(int count) {
    return 'Все ответы: $count';
  }

  @override
  String exploreViewReplies(int count) {
    return 'Все ответы: $count';
  }

  @override
  String get exploreStripConversation => 'Беседа';

  @override
  String exploreRepliesShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ответа',
      many: '$count ответов',
      few: '$count ответа',
      one: '$count ответ',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoRepliesYet => 'Ответов пока нет';

  @override
  String get exploreBeFirstRespond => 'Будь первым, кто ответит';

  @override
  String exploreReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ответа',
      many: '$count ответов',
      few: '$count ответа',
      one: '$count ответ',
      zero: 'Ответы',
    );
    return '$_temp0';
  }

  @override
  String get exploreSortTop => 'Популярные';

  @override
  String get exploreSortNewest => 'Новые';

  @override
  String get exploreWriteReply => 'Написать ответ…';

  @override
  String explorePeopleTalking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человека обсуждают',
      many: '$count человек обсуждают',
      few: '$count человека обсуждают',
      one: '$count человек обсуждает',
    );
    return '$_temp0';
  }

  @override
  String exploreLastReply(String time) {
    return 'последний ответ $time';
  }

  @override
  String explorePickedBy(String name) {
    return 'выбрал $name';
  }

  @override
  String get exploreThanksVoting => 'Спасибо за голос';

  @override
  String get exploreJoinConversation => 'Присоединиться к беседе';

  @override
  String get homeCollectionsResizeLabel => 'Изменить размер коллекций';

  @override
  String get homeFeedTitle => 'Мнения из твоих коллекций';

  @override
  String get homeFeedEmpty => 'Пока нет мнений о фильмах из твоих коллекций.';

  @override
  String get homeFeedShowAsRow => 'Показать в ряд';

  @override
  String get homeFeedShowAsColumn => 'Показать в столбец';

  @override
  String get homeQuickActionsLabel => 'Быстрые действия';

  @override
  String get homeQuickActionSearch => 'Поиск';

  @override
  String get homeQuickActionAddFilm => 'Добавить фильм';

  @override
  String get homeWatchedTitle => 'Просмотрено';

  @override
  String get homeWatchlistTitle => 'Буду смотреть';

  @override
  String get homePopularTitle => 'Популярное у друзей';

  @override
  String homeFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фильма',
      many: '$count фильмов',
      few: '$count фильма',
      one: '$count фильм',
    );
    return '$_temp0';
  }

  @override
  String homeAddTileLabel(String section) {
    return 'Добавить в «$section»';
  }

  @override
  String homeFilmTileSemantics(String title, String section) {
    return '$title, $section';
  }

  @override
  String homeRemoveFilm(String title) {
    return 'Удалить $title';
  }

  @override
  String get homeSectionEmptyTitle => 'Здесь пока пусто';

  @override
  String get homeSectionEmptyAction => 'Добавить фильм';

  @override
  String get homeSectionErrorTitle => 'Не удалось загрузить список';

  @override
  String get homeSectionErrorRetry => 'Повторить';

  @override
  String homeRemovedSnackbar(String title) {
    return '$title удалён';
  }

  @override
  String get homeUndo => 'Отменить';

  @override
  String get homeTop5FullSnackbar =>
      'Твой топ-5 заполнен. Сначала удали фильм.';

  @override
  String get homeGenericErrorSnackbar =>
      'Что-то пошло не так. Попробуй ещё раз.';

  @override
  String get findTitleTop5 => 'Добавить в топ-5';

  @override
  String get findTitleWatched => 'Добавить в просмотренные';

  @override
  String get findTitleWatchlist => 'Добавить в «Хочу посмотреть»';

  @override
  String get findTitleSearch => 'Найти фильм';

  @override
  String get findBodySearch => 'Все фильмы';

  @override
  String get findSearchHint => 'Название фильма…';

  @override
  String get findSearchClear => 'Очистить поиск';

  @override
  String get findSearchSubmit => 'Искать';

  @override
  String get findMinCharsTitle => 'Продолжай вводить';

  @override
  String get findMinCharsBody => 'Введи минимум 2 символа для поиска.';

  @override
  String get findLoadingTitle => 'Ищем фильмы…';

  @override
  String findEmptyTitle(String query) {
    return 'Нет результатов по запросу «$query»';
  }

  @override
  String get findEmptyTip1 => 'Проверь написание или попробуй другое название.';

  @override
  String get findEmptyTip2 =>
      'Попробуй более короткое слово или имя режиссёра.';

  @override
  String get findErrorTitle => 'Не удалось выполнить поиск';

  @override
  String get findErrorRetry => 'Повторить';

  @override
  String get findOfflineTitle => 'Нет подключения';

  @override
  String get findOfflineBody => 'Поиск и добавление недоступны без сети.';

  @override
  String get findNoMoreResults => 'Это все результаты';

  @override
  String get findLoadMore => 'Загрузить ещё';

  @override
  String get findRecentTitle => 'Недавние запросы';

  @override
  String get findRecentClear => 'Очистить';

  @override
  String get findRecentSwipeDelete => 'Удалить запрос из истории';

  @override
  String get findRecentEmpty => 'Недавних запросов пока нет.';

  @override
  String get findDirectedBy => 'Режиссёр:';

  @override
  String get findGenreChip => 'Жанр';

  @override
  String get findAddToTop5 => 'Добавить в топ-5';

  @override
  String get findAddToWatched => 'Добавить в просмотренные';

  @override
  String get findAddToWatchlist => 'Добавить в «Хочу посмотреть»';

  @override
  String findResultSemantics(
      String title, String year, String director, String action) {
    return '$title, $year, режиссёр $director. $action';
  }

  @override
  String findAddedSemantics(String title, String target) {
    return '$title уже в списке «$target»';
  }

  @override
  String findResultDetailsAction(String title) {
    return 'Открыть подробности о $title';
  }

  @override
  String get findViewDetails => 'Подробнее';

  @override
  String get findSendToFriend => 'Отправить другу';

  @override
  String findAddedSnackbar(String target) {
    return 'Добавлено в «$target»';
  }

  @override
  String get findUndo => 'Отменить';

  @override
  String findRemovedSnackbar(String target) {
    return 'Удалено из «$target»';
  }

  @override
  String get collectionToastRemovedLabel => 'Удалено';

  @override
  String get findMovedToWatched => 'Перенесено в просмотренные';

  @override
  String findReplaceSlotTitle(String current) {
    return 'Заменить $current?';
  }

  @override
  String findReplaceSlotBody(String current, String replacement) {
    return 'Это место уже занято фильмом $current. Заменить его на $replacement?';
  }

  @override
  String get findReplace => 'Заменить';

  @override
  String get findCancel => 'Отмена';

  @override
  String get findTop5FullTitle => 'Топ-5 заполнен';

  @override
  String get findTop5FullBody =>
      'Удали фильм, прежде чем добавлять новый в топ-5.';

  @override
  String get findAlreadyWatchedTitle => 'Уже просмотрено';

  @override
  String get findAlreadyWatchedBody =>
      'Фильм, который ты уже посмотрел, нельзя добавить в «Хочу посмотреть».';

  @override
  String get findAlreadyInListTitle => 'Уже добавлено';

  @override
  String findAlreadyInListBody(String title, String target) {
    return '$title уже в списке «$target».';
  }

  @override
  String get findGenericErrorTitle => 'Что-то пошло не так';

  @override
  String get findGenericErrorBody => 'Попробуй ещё раз.';

  @override
  String get findDetailsErrorTitle => 'Не удалось загрузить фильм';

  @override
  String get findDetailsRetry => 'Повторить';

  @override
  String get findDetailsCast => 'Актёры';

  @override
  String get findDetailsOverview => 'Описание';

  @override
  String findDetailsRuntime(int minutes) {
    return '$minutes мин';
  }

  @override
  String findDetailsVote(String value) {
    return '$value звёзд';
  }

  @override
  String get findWatchNow => 'Смотреть';

  @override
  String get findAttribution =>
      'Данные о фильмах и постеры предоставлены TMDB. Доступность для просмотра — JustWatch.';

  @override
  String get overviewBack => 'Назад';

  @override
  String overviewRating(String value) {
    return '$value / 10';
  }

  @override
  String get overviewNoRating => 'Оценок пока нет';

  @override
  String get overviewWhereToWatch => 'Где посмотреть?';

  @override
  String get overviewNoStreaming => 'Платформы для просмотра не найдены';

  @override
  String overviewRatingsCount(int count) {
    return 'Оценки BFilm: $count';
  }

  @override
  String overviewStarsValue(String value) {
    return '$value из 5 звёзд';
  }

  @override
  String get overviewTrailer => 'Трейлер';

  @override
  String get overviewNoGenres => 'Жанры не указаны';

  @override
  String get overviewTabGenres => 'ЖАНРЫ';

  @override
  String get overviewTabProd => 'ПРОИЗВОДСТВО';

  @override
  String get overviewActivityTitle => 'Активность друзей';

  @override
  String get overviewWantsToWatch => 'Хочет посмотреть';

  @override
  String get overviewNoFriendActivity => 'Пока нет активности друзей.';

  @override
  String get overviewShowMore => 'ещё';

  @override
  String get overviewShowLess => 'свернуть';

  @override
  String get overviewReviewsTitle => 'Мнения';

  @override
  String get overviewAddReviewHint => 'Поделиться мнением...';

  @override
  String get overviewYourReview => 'Твоё мнение';

  @override
  String get overviewFriendsReviews => 'Мнения друзей';

  @override
  String get overviewPopularReviews => 'Популярные мнения';

  @override
  String get overviewSeeAll => 'Смотреть все';

  @override
  String get reviewTrustedLabel => 'от доверенных зрителей';

  @override
  String reviewEveryoneTogether(String value) {
    return 'Все вместе: $value';
  }

  @override
  String get reviewMostFelt => 'Сильнее всего:';

  @override
  String get reviewWhatIsTrusted => 'Что значит «доверенный»?';

  @override
  String get reviewTrustedNote =>
      'Зрители получают доверие, когда их мнения признают обоснованными. Их голоса весят немного больше, поэтому оценка выглядит справедливой и взвешенной.';

  @override
  String get reviewReactionTitle => 'Какие эмоции вызвал фильм?';

  @override
  String get reviewReactionHint => 'Выбери подходящий вариант.';

  @override
  String get reviewReactionLoved => 'Понравился';

  @override
  String get reviewReactionFeelGood => 'Душевно';

  @override
  String get reviewReactionThrilling => 'Захватывает';

  @override
  String get reviewReactionScary => 'Страшно';

  @override
  String get reviewReactionDisturbing => 'Тревожно';

  @override
  String get reviewReactionBlewMind => 'Взрыв мозга';

  @override
  String get reviewReactionMadeCry => 'Трогательно';

  @override
  String get reviewReactionMadeLaugh => 'Смешно';

  @override
  String get reviewReactionBored => 'Скучно';

  @override
  String get reviewReactionDisappointed => 'Разочарование';

  @override
  String get reviewReactionMadeThink => 'Есть над чем подумать';

  @override
  String get reviewReactionMasterpiece => 'Шедевр';

  @override
  String get reviewReactionTapToReact => 'Нажми, чтобы отреагировать';

  @override
  String get reviewReactionChange => 'Изменить';

  @override
  String get reviewReactionPickOne => 'Выбери вариант';

  @override
  String get reviewReactionClose => 'Закрыть';

  @override
  String get reviewWhyPrompt =>
      'Хочешь добавить пару слов, почему? Это необязательно.';

  @override
  String get reviewWhyHint => 'Что тебя задело?';

  @override
  String get reviewShare => 'Поделиться';

  @override
  String get reviewNoThanks => 'Нет, спасибо';

  @override
  String get reviewSharedThanks => 'Спасибо за мнение!';

  @override
  String get reviewCountedThanks => 'Спасибо! Твоя реакция учтена.';

  @override
  String get reviewReactionFailed =>
      'Не удалось сохранить реакцию. Попробуй ещё раз.';

  @override
  String get reviewSummaryFailed => 'Не удалось загрузить реакции.';

  @override
  String get reviewDetailTitle => 'Мнение';

  @override
  String get reviewTakesTitle => 'Что говорят люди';

  @override
  String get reviewTakesHint => 'Короткие мнения других зрителей.';

  @override
  String get reviewMostHelpful => 'Самое полезное мнение';

  @override
  String get sageNavUnread => 'Есть непрочитанные';

  @override
  String get sageNavCloseMenu => 'Закрыть меню';

  @override
  String get reviewWriterBadge => 'Автор';

  @override
  String reviewCommentsButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count комментария',
      many: '$count комментариев',
      few: '$count комментария',
      one: '$count комментарий',
      zero: 'Комментарий',
    );
    return '$_temp0';
  }

  @override
  String get reviewCommentHint => 'Напиши комментарий';

  @override
  String get reviewSend => 'Отправить';

  @override
  String get reviewCommentsFailed => 'Не удалось загрузить комментарии.';

  @override
  String get reviewCommentFailed =>
      'Не удалось отправить комментарий. Попробуй ещё раз.';

  @override
  String get reviewReply => 'Ответить';

  @override
  String reviewReplyingTo(String name) {
    return 'Ответ для $name';
  }

  @override
  String get reviewCancelReply => 'Отменить ответ';

  @override
  String reviewShowReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать $count ответа',
      many: 'Показать $count ответов',
      few: 'Показать $count ответа',
      one: 'Показать $count ответ',
    );
    return '$_temp0';
  }

  @override
  String get reviewViewAllReplies => 'Посмотреть все ответы';

  @override
  String get reviewHideReplies => 'Скрыть ответы';

  @override
  String get reviewTimeJustNow => 'Только что';

  @override
  String reviewTimeMinutes(int count) {
    return '$count мин назад';
  }

  @override
  String reviewTimeHours(int count) {
    return '$count ч назад';
  }

  @override
  String reviewTimeDays(int count) {
    return '$count д назад';
  }

  @override
  String get reviewVoteChangedMyMind => 'Мнение изменилось';

  @override
  String get reviewVoteWellArgued => 'Хорошо аргументировано';

  @override
  String get reviewVoteDisagreeFair => 'Не согласен, но справедливо';

  @override
  String get reviewVoteFailed =>
      'Не удалось засчитать голос. Попробуй ещё раз.';

  @override
  String get reviewTakeFailed => 'Не удалось опубликовать. Попробуй ещё раз.';

  @override
  String get reviewTakesEmpty => 'Мнений пока нет.';

  @override
  String get reviewTakesFailed => 'Не удалось загрузить мнения.';

  @override
  String get reviewRetry => 'Попробовать снова';

  @override
  String overviewReviewBy(String name, String date) {
    return 'Мнение от $name, $date';
  }

  @override
  String get homeOpenProfile => 'Открыть профиль';

  @override
  String get profileBack => 'Назад';

  @override
  String get profileSearchTooltip => 'Поиск';

  @override
  String get profileMoreTooltip => 'Ещё';

  @override
  String get profileLogout => 'Выйти';

  @override
  String get profileFollowers => 'Подписчики';

  @override
  String get profileFollowing => 'Подписки';

  @override
  String get profileBioHint => 'Измени описание…';

  @override
  String get profileChat => 'Чат';

  @override
  String get profileFollow => 'Подписаться';

  @override
  String get profileSend => 'Отправить';

  @override
  String get profileClaim => 'Получить';

  @override
  String get profileStatisticsTitle => 'Статистика';

  @override
  String get profileStatWatched => 'Просмотрено';

  @override
  String get profileStatWatchlist => 'Буду смотреть';

  @override
  String get profileStatReviews => 'Мнения';

  @override
  String profileTakesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'мнения',
      many: 'мнений',
      few: 'мнения',
      one: 'мнение',
    );
    return '$_temp0';
  }

  @override
  String get profileBlockTitle => 'Заблокировать этого пользователя?';

  @override
  String get profileBlockReasonHint => 'Почему?…';

  @override
  String get profileBlockYes => 'Да';

  @override
  String get profileBlockNo => 'Нет';

  @override
  String get profileErrorTitle => 'Не удалось загрузить профиль.';

  @override
  String get profileRetry => 'Попробовать снова';

  @override
  String get profileLanguageButton => 'Управление языками';

  @override
  String get profileLanguageDialogTitle => 'Язык приложения';

  @override
  String get profileLanguageSystem => 'Как в системе';

  @override
  String get profileThemeButton => 'Оформление';

  @override
  String get profileThemeDialogTitle => 'Оформление';

  @override
  String get profileThemeSystem => 'Как в системе';

  @override
  String get profileThemeLight => 'Светлое';

  @override
  String get profileThemeDark => 'Тёмное';

  @override
  String onboardingStepCounter(int current, int total) {
    return 'Шаг $current из $total';
  }

  @override
  String get onboardingContinue => 'Продолжить';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get onboardingSaveFailed =>
      'Не удалось сохранить. Проверь подключение и попробуй ещё раз.';

  @override
  String get onboardingTop5Title => 'Выбери свой топ-5 фильмов';

  @override
  String get onboardingTop5Body =>
      'Твои любимые фильмы будут показаны первыми в профиле.';

  @override
  String onboardingTop5Progress(int count) {
    return 'Выбрано $count из 5';
  }

  @override
  String get profileNotificationsTooltip => 'Уведомления';

  @override
  String get profileEditPhoto => 'Изменить фото';

  @override
  String get profileEditCover => 'Изменить обложку';

  @override
  String get profileEditBio => 'Изменить описание';

  @override
  String get profileEditBioTitle => 'Изменить описание';

  @override
  String get profileSave => 'Сохранить';

  @override
  String get profileCancel => 'Отмена';

  @override
  String get profileSaveFailed => 'Не удалось сохранить. Попробуй ещё раз.';

  @override
  String get profileNoConnections => 'Пока никого нет.';

  @override
  String get friendAdd => 'Подписаться';

  @override
  String get friendCancelRequest => 'Отписаться';

  @override
  String get friendAccept => 'Подписаться в ответ';

  @override
  String get friendDecline => 'Убрать';

  @override
  String get friendFriends => 'Друзья';

  @override
  String get friendRequestSent => 'Запрос в друзья отправлен.';

  @override
  String get friendActionFailed => 'Не получилось. Попробуй ещё раз.';

  @override
  String get friendRequestGone => 'Этот запрос больше недоступен.';

  @override
  String get friendAlreadyConnected =>
      'Уже в друзьях или запрос ожидает ответа.';

  @override
  String get searchPeopleTitle => 'Найти людей';

  @override
  String get searchPeopleResults => 'Результаты';

  @override
  String get searchPeopleHint => 'Поиск по имени пользователя';

  @override
  String get searchPeopleMinChars => 'Введи минимум 2 символа.';

  @override
  String get searchPeopleEmpty => 'Пользователи не найдены.';

  @override
  String get searchPeopleFailed =>
      'Не удалось выполнить поиск. Попробуй ещё раз.';

  @override
  String get suggestMovieAction => 'Предложить фильм';

  @override
  String get suggestionTitle => 'Предложить фильм';

  @override
  String get suggestionSearchHint => 'Поиск названия фильма';

  @override
  String get suggestionSearchMinChars => 'Введи минимум 2 символа.';

  @override
  String get suggestionSearchEmpty => 'Фильмы не найдены.';

  @override
  String get suggestionSearchFailed =>
      'Не удалось выполнить поиск. Попробуй ещё раз.';

  @override
  String get suggestionMovieSection => 'Фильм';

  @override
  String get suggestionPickMovie => 'Выбери фильм для предложения.';

  @override
  String get suggestionChangeMovie => 'Изменить фильм';

  @override
  String get suggestionRecipientsSection => 'Кому отправить';

  @override
  String get suggestionSelectAll => 'Выбрать всех';

  @override
  String get suggestionNoFriends =>
      'Сначала добавь друзей, чтобы отправлять им предложения.';

  @override
  String get suggestionFriendsFailed => 'Не удалось загрузить друзей.';

  @override
  String get suggestionCommentHint => 'Комментарий (необязательно)';

  @override
  String get suggestionSend => 'Отправить предложение';

  @override
  String get suggestionSent => 'Предложение отправлено.';

  @override
  String get suggestionFailed =>
      'Не удалось отправить предложение. Попробуй ещё раз.';

  @override
  String get suggestionNotFriends =>
      'Фильмы можно предлагать только друзьям. Измени выбор и попробуй снова.';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notificationsFailed => 'Не удалось загрузить уведомления.';

  @override
  String notificationFriendRequest(String name) {
    return 'Новый подписчик: $name';
  }

  @override
  String notificationFriendAccepted(String name) {
    return 'Взаимная подписка: $name';
  }

  @override
  String get angelBirdQuestion =>
      'Хочешь участвовать в дебатах о одном из твоих топ-5 фильмов? Сообщество BFilm хотело бы услышать твоё мнение.';

  @override
  String get angelBirdYes => 'Да, давай поспорим';

  @override
  String get angelBirdNotNow => 'Не сейчас';

  @override
  String get angelBirdPickFilm => 'Выбери фильм для дебатов';

  @override
  String get angelBirdEmptyTop5 =>
      'Твой топ-5 пуст. Добавь пять фильмов, чтобы начать дебаты.';

  @override
  String get angelBirdLoadFailed => 'Не удалось загрузить твой топ-5.';

  @override
  String get angelBirdRetry => 'Попробовать снова';

  @override
  String get angelBirdReviewQuestion =>
      'Хочешь начать дебаты об этом мнении? Выбери собеседника из этой переписки.';

  @override
  String get angelBirdPickPerson => 'С кем ты хочешь поспорить?';

  @override
  String get angelBirdNoPeople =>
      'Пока не с кем спорить. Дождись комментария к этому мнению.';

  @override
  String get angelBirdPeopleFailed =>
      'Не удалось загрузить участников этого мнения.';

  @override
  String debateWaitingTitle(String name) {
    return 'Ждём $name';
  }

  @override
  String debateWaitingBody(String name) {
    return 'Приглашение отправлено. Дебаты начнутся, как только $name его примет.';
  }

  @override
  String debateDeclined(String name) {
    return '$name сейчас не может участвовать. Попробуй кого-то другого из переписки.';
  }

  @override
  String get debateInviteFailed =>
      'Не удалось отправить приглашение. Попробуй ещё раз.';

  @override
  String get debateLoadFailed =>
      'Не удалось загрузить вопросы. Попробуй ещё раз.';

  @override
  String get debateSubmitFailed =>
      'Не удалось отправить ответы. Попробуй ещё раз.';

  @override
  String get debateRetry => 'Попробовать снова';

  @override
  String get debateCancel => 'Отмена';

  @override
  String get debateDone => 'Готово';

  @override
  String debateVsTitle(String name) {
    return 'Ты против $name';
  }

  @override
  String debateQuestionCounter(int current, int total) {
    return 'Вопрос $current из $total';
  }

  @override
  String get debateResultWon => 'Победа в дебатах!';

  @override
  String debateResultLost(String name) {
    return 'В этом раунде победа у $name.';
  }

  @override
  String get debateResultTied => 'Ничья.';

  @override
  String debateScoreLine(int mine, String name, int theirs) {
    return 'Ты $mine · $name $theirs';
  }

  @override
  String debateSagePointsWon(int points) {
    return '+$points очков BFilm';
  }

  @override
  String debateSagePointsLost(int points, String name) {
    return '$points очков BFilm достаются $name.';
  }

  @override
  String get authSignIn => 'Войти';

  @override
  String get authEmail => 'Эл. почта';

  @override
  String get authPassword => 'Пароль';

  @override
  String get authForgotPassword => 'Забыли пароль?';

  @override
  String get authNoAccountPrompt => 'Нет аккаунта?';

  @override
  String get authSignUp => 'Зарегистрироваться';

  @override
  String get authCreateAccount => 'Создать аккаунт';

  @override
  String get authUsername => 'Имя пользователя';

  @override
  String get authHaveAccountPrompt => 'Уже есть аккаунт?';

  @override
  String get authEmailRequired => 'Введи адрес эл. почты';

  @override
  String get authEmailInvalid => 'Введи корректный адрес эл. почты';

  @override
  String get authPasswordRequired => 'Введи пароль';

  @override
  String get authPasswordTooShort => 'Пароль должен быть не короче 6 символов';

  @override
  String get authUsernameRequired => 'Введи имя пользователя';

  @override
  String get authUsernameTooShort =>
      'Имя пользователя должно быть не короче 6 символов';

  @override
  String get authHidePassword => 'Скрыть пароль';

  @override
  String get authShowPassword => 'Показать пароль';

  @override
  String get authOr => 'или';

  @override
  String get authContinueWithApple => 'Продолжить с Apple';

  @override
  String get authContinueWithGoogle => 'Продолжить с Google';

  @override
  String get authContinueWithReddit => 'Продолжить с Reddit';

  @override
  String get authWelcomeBack => 'С возвращением';

  @override
  String get authSignInSubtitle =>
      'Войдите, чтобы продолжить с того места, где остановились.';

  @override
  String get authCreateAccountSubtitle =>
      'Присоединяйтесь к сообществу и делитесь своими мнениями о фильмах.';

  @override
  String get authMinLengthHint => 'Не менее 6 символов';

  @override
  String get authErrorInvalidCredentials =>
      'Неверная почта или пароль. Попробуй ещё раз.';

  @override
  String get authErrorRegisterFailed =>
      'Не удалось создать аккаунт. Попробуй ещё раз.';

  @override
  String get authErrorNetwork =>
      'Не удалось связаться с сервером. Проверь подключение и попробуй ещё раз.';

  @override
  String get authCaptchaPrompt =>
      'Подтверди, что ты человек, чтобы продолжить.';

  @override
  String get authErrorCaptcha =>
      'Проверка безопасности не сработала. Проверь подключение и попробуй ещё раз.';

  @override
  String get authErrorGoogle =>
      'Не удалось войти через Google. Попробуй ещё раз.';

  @override
  String get authErrorWrongPassword => 'Неверный пароль. Попробуй ещё раз.';

  @override
  String get authConnectGoogleTitle => 'Подключить Google';

  @override
  String get authConnectGoogleBody =>
      'У тебя уже есть аккаунт BFilm с этой почтой. Введи его пароль один раз, чтобы дальше входить через Google.';

  @override
  String get authConnectGoogleAction => 'Подключить';

  @override
  String get appWindowTitle => 'BFilm';

  @override
  String get navHome => 'Главная';

  @override
  String get navProfile => 'Профиль';

  @override
  String get navChallenges => 'Челленджи';

  @override
  String youHeroFriendsWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Смотрели $count друга',
      many: 'Смотрели $count друзей',
      few: 'Смотрели $count друга',
      one: 'Смотрел 1 друг',
    );
    return '$_temp0';
  }

  @override
  String get youHeroSeeTakes => 'Их мнения';

  @override
  String get youTabForYou => 'Для вас';

  @override
  String get youTabTrending => 'В тренде';

  @override
  String exploreOpenProfile(String name) {
    return 'Открыть профиль $name';
  }

  @override
  String get authPromoLabel => 'Что можно делать в BFilm';

  @override
  String get authPromoPause => 'Остановить анимацию';

  @override
  String get authPromoPlay => 'Запустить анимацию';

  @override
  String get authPromoTop5 => 'Соберите свой топ-5';

  @override
  String get authPromoTop5Body =>
      'Выберите пять любимых фильмов. В профиле они идут первыми.';

  @override
  String get authPromoCollections => 'Каждый фильм на своём месте';

  @override
  String get authPromoCollectionsBody =>
      'Сохраняйте то, что хотите посмотреть. После просмотра фильм перейдёт в просмотренные.';

  @override
  String get authPromoChallenge => 'Соревнуйтесь с друзьями';

  @override
  String get authPromoChallengeBody =>
      'Выберите фильмы и позовите друзей или откройте челлендж для всех.';

  @override
  String get authPromoTake => 'Посмотрели? Поделитесь мнением';

  @override
  String get authPromoTakeBody =>
      'Расскажите, что запомнилось и что вы почувствовали.';

  @override
  String get authPromoChat => 'Обсудите вместе';

  @override
  String get authPromoChatBody =>
      'Пишите друзьям и группам, делитесь мнениями и темами в чате.';

  @override
  String get authSlideshowPause => 'Остановить фото';

  @override
  String get authSlideshowPlay => 'Запустить фото';

  @override
  String get findActionAdd => 'Добавить';

  @override
  String get findActionAdded => 'Добавлено';

  @override
  String get reviewTranslate => 'Перевести';

  @override
  String get reviewShowOriginal => 'Показать оригинал';

  @override
  String get reviewTranslateFailed => 'Не удалось перевести. Попробуй ещё раз.';

  @override
  String reviewQuote(String body) {
    return '«$body»';
  }

  @override
  String get exploreCreateButton => 'Создать';

  @override
  String get topicCreateTitle => 'Создать тему';

  @override
  String get createPostTitle => 'Создать публикацию';

  @override
  String get createYou => 'Вы';

  @override
  String get createAudience => 'Публично · Обзор';

  @override
  String get createPreviewTitle => 'Предпросмотр';

  @override
  String exploreComposerHint(String name) {
    return 'Что думаете о фильме, $name?';
  }

  @override
  String get exploreComposerHintGuest => 'Что думаете о фильме?';

  @override
  String get topicFindMovie => 'Найти фильм';

  @override
  String get topicSearchHint => 'Поиск фильмов';

  @override
  String get topicNoResults => 'Фильмы не найдены';

  @override
  String get topicChangeMovie => 'Изменить';

  @override
  String get topicTypeLabel => 'Тип';

  @override
  String get topicTagReview => 'Мнение';

  @override
  String get topicTagQuestion => 'Вопрос';

  @override
  String get topicTagDiscussion => 'Обсуждение';

  @override
  String get topicReviewHint => 'Для мнения нужна твоя реакция на фильм.';

  @override
  String get topicBodyHint => 'Напиши мнение, вопрос или тему для обсуждения';

  @override
  String get topicPostButton => 'Опубликовать';

  @override
  String get topicPostFailed => 'Не удалось опубликовать. Попробуй ещё раз.';

  @override
  String get topicSearchFailed => 'Поиск не удался. Попробуй ещё раз.';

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
  String get leaderboardTabLabel => 'Рейтинг';

  @override
  String get leaderboardTitle => 'Лучшие критики';

  @override
  String get leaderboardSubtitle => 'Рейтинг по реакциям на их мнения';

  @override
  String get leaderboardHowItWorks => 'Как это работает';

  @override
  String get leaderboardPeriodWeek => 'Эта неделя';

  @override
  String get leaderboardPeriodMonth => 'Этот месяц';

  @override
  String get leaderboardPeriodAll => 'За всё время';

  @override
  String get leaderboardReactionsLabel => 'реакций';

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
      other: '$count мнения',
      many: '$count мнений',
      few: '$count мнения',
      one: '$count мнение',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardYouSuffix => '(вы)';

  @override
  String get leaderboardEmpty => 'Пока нет реакций за этот период.';

  @override
  String get leaderboardLoadFailed => 'Не удалось загрузить рейтинг.';

  @override
  String get leaderboardRetry => 'Повторить';

  @override
  String get howRankingTitle => 'Как работает рейтинг';

  @override
  String get howStep1Title => 'Поделитесь мнением';

  @override
  String get howStep1Body =>
      'Поделитесь мнением о любом фильме. Оно появится в разделах «Обзор» и «Друзья».';

  @override
  String get howStep2Title => 'Соберите реакции';

  @override
  String get howStep2Body =>
      'Читатели реагируют на вашу рецензию. Каждая реакция стоит одно очко.';

  @override
  String get howStep3Title => 'Поднимайтесь в рейтинге';

  @override
  String get howStep3Body =>
      'Критики с наибольшим числом реакций за период займут пьедестал.';

  @override
  String get howNoteReset =>
      'Эта неделя сбрасывается каждый понедельник в 00:00. «Этот месяц» и «За всё время» продолжают считаться.';

  @override
  String get howNoteOncePerReview =>
      'Каждый может отреагировать один раз на мнение. Реакция на собственное мнение не засчитывается.';

  @override
  String get howNoteTie =>
      'Если у двух критиков равный счёт, выше тот, кто первым набрал это число.';

  @override
  String get badgeWellArguedTitle => 'Убедительно';

  @override
  String get badgeChangedMindTitle => 'Я передумал';

  @override
  String get badgeDisagreeTitle => 'Не согласен, но справедливо';

  @override
  String get profileStatComments => 'Комментарии';

  @override
  String get profileStatReactions => 'Реакции';

  @override
  String get topicDetailTitle => 'Тема';

  @override
  String topicCommentsHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count комментария',
      many: '$count комментариев',
      few: '$count комментария',
      one: '$count комментарий',
      zero: 'Комментариев пока нет',
    );
    return '$_temp0';
  }

  @override
  String get topicAboutFilm => 'О фильме';

  @override
  String get topicBeFirst => 'Будь первым, кто ответит.';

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
  String get browseSectionDiscover => 'Обзор';

  @override
  String get browseTopTakes => 'Топ-100 отзывов';

  @override
  String get browsePopularFilms => 'Самые популярные фильмы';

  @override
  String get browseByYear => 'По году выхода';

  @override
  String get browseByStreaming => 'По стриминговому сервису';

  @override
  String get browseSectionTopics => 'Популярные темы';

  @override
  String get browsePolls => 'Опросы';

  @override
  String get browseConversations => 'Обсуждения';

  @override
  String get browseScenes => 'Сцены';

  @override
  String get browseQuestions => 'Вопросы';

  @override
  String get browseSectionFilmSage => 'BFilm';

  @override
  String get browseNewHere => 'Впервые здесь?';

  @override
  String get browseSocialMedia => 'Соцсети';

  @override
  String get browseFollowUs => 'Подписывайтесь на нас';

  @override
  String get browseGifts => 'Подарки';

  @override
  String get browseContact => 'Контакты';

  @override
  String get browseTerms => 'Условия использования / Правила сообщества';

  @override
  String get browseYearsTitle => 'Выберите год';

  @override
  String browseDecade(String decade) {
    return '$decade-е';
  }

  @override
  String get browseServicesTitle => 'Выберите сервис';

  @override
  String get browseServicesEmpty => 'Нет доступных сервисов.';

  @override
  String get browseFilmsEmpty => 'Здесь пока нет фильмов.';

  @override
  String get browseTakesEmpty => 'Здесь пока ничего нет.';

  @override
  String get browseComingSoonTitle => 'Скоро';

  @override
  String get browseComingSoonBody =>
      'Мы ещё работаем над этой страницей. Загляните позже.';

  @override
  String get browseByGenre => 'По жанру';

  @override
  String get browseByCountry => 'По стране';

  @override
  String get browseByLanguage => 'По языку';

  @override
  String get browseGenresTitle => 'Выберите жанр';

  @override
  String get browseCountriesTitle => 'Выберите страну';

  @override
  String get browseCountriesHint =>
      'Популярные фильмы, доступные для просмотра в каждой стране.';

  @override
  String browseStreamingIn(String country) {
    return 'Смотреть в стране: $country';
  }

  @override
  String get browseLanguagesTitle => 'Выберите язык';

  @override
  String get browsePickEmpty => 'Пока выбрать не из чего.';

  @override
  String get browseLanguageEn => 'Английский';

  @override
  String get browseLanguageFr => 'Французский';

  @override
  String get browseLanguageEs => 'Испанский';

  @override
  String get browseLanguageIt => 'Итальянский';

  @override
  String get browseLanguageDe => 'Немецкий';

  @override
  String get browseLanguagePt => 'Португальский';

  @override
  String get browseLanguageRu => 'Русский';

  @override
  String get browseLanguageAr => 'Арабский';

  @override
  String get browseLanguageTr => 'Турецкий';

  @override
  String get browseLanguageHi => 'Хинди';

  @override
  String get browseLanguageKo => 'Корейский';

  @override
  String get browseLanguageJa => 'Японский';

  @override
  String get browseLanguageZh => 'Китайский';

  @override
  String get browseLanguageSv => 'Шведский';

  @override
  String get overviewPlayTrailer => 'Трейлер';

  @override
  String get overviewTrailerUnavailable => 'Не удалось открыть трейлер.';

  @override
  String get overviewLoading => 'Загрузка…';

  @override
  String get overviewNoCastCrew =>
      'Пока нет данных об актёрах и съёмочной группе.';

  @override
  String get overviewOfferStream => 'Подписка';

  @override
  String get overviewOfferFree => 'Бесплатно';

  @override
  String get overviewOfferTvProvider => 'С ТВ-провайдером';

  @override
  String get overviewOfferRent => 'Аренда';

  @override
  String get overviewOfferBuy => 'Покупка';

  @override
  String get overviewCloseTrailer => 'Закрыть трейлер';

  @override
  String get filmToWatch => 'Буду смотреть';

  @override
  String get filmSimilar => 'Похожие фильмы';

  @override
  String get filmRelated => 'Связанные фильмы';

  @override
  String get filmSuggest => 'Посоветовать';

  @override
  String get filmListFailed =>
      'Не удалось обновить список. Попробуйте ещё раз.';

  @override
  String get filmExperience => 'Ваши впечатления';

  @override
  String get filmFeelingsHint => 'Выберите до 3';

  @override
  String filmFeelingsCount(String count) {
    return 'Выбрано $count из 3';
  }

  @override
  String get filmFeelingsSave => 'Сохранить';

  @override
  String get filmFeelingsClear => 'Очистить';

  @override
  String feelingOthers(String feeling, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ещё $count человека тоже',
      many: 'ещё $count человек тоже',
      few: 'ещё $count человека тоже',
      one: 'ещё $count человек тоже',
      zero: 'вы первые',
    );
    return '$feeling: $_temp0';
  }

  @override
  String get feelingNoRoom =>
      'Не больше трёх. Нажмите на одну из своих, чтобы убрать.';

  @override
  String get feelingSayWhy => 'Сказать почему';

  @override
  String get filmAudiencePositive => 'понравилось';

  @override
  String get filmYourTakeTitle => 'Ваше мнение';

  @override
  String filmTakeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count мнения',
      many: '$count мнений',
      few: '$count мнения',
      one: '1 мнение',
    );
    return '$_temp0';
  }

  @override
  String get filmTopTake => 'Горячее мнение';

  @override
  String filmShowMoreTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count мнения',
      many: 'Ещё $count мнений',
      few: 'Ещё $count мнения',
      one: 'Ещё 1 мнение',
    );
    return '$_temp0';
  }

  @override
  String get filmShowLessTakes => 'Свернуть';

  @override
  String get filmShareYourTake => 'Поделиться мнением';

  @override
  String get filmAddTake => 'Добавить мнение';

  @override
  String overviewFriendStoryNew(String name, String feeling) {
    return '$name, новое: $feeling';
  }

  @override
  String overviewFriendStorySeen(String name, String feeling) {
    return '$name: $feeling';
  }

  @override
  String filmPersonFeelings(String feelings) {
    return 'Чувства: $feelings';
  }

  @override
  String filmTakeComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count комментария',
      many: '$count комментариев',
      few: '$count комментария',
      one: '1 комментарий',
      zero: 'Нет комментариев',
    );
    return '$_temp0';
  }

  @override
  String get personBiography => 'Биография';

  @override
  String get personFilmography => 'Фильмы';

  @override
  String get personHeight => 'Рост';

  @override
  String get personBorn => 'Дата рождения';

  @override
  String get personDied => 'Дата смерти';

  @override
  String get personNoFilms => 'Фильмы этого человека пока не найдены.';

  @override
  String get personLoadFailed =>
      'Не удалось загрузить страницу этого человека.';

  @override
  String personAsCharacter(String character) {
    return 'в роли $character';
  }

  @override
  String get createScrollDown => 'Прокрутить вниз';

  @override
  String get reviewAlreadyShared => 'Это мнение уже опубликовано.';

  @override
  String get reviewNeedsFeeling =>
      'Сначала выберите, что вы почувствовали, затем поделитесь мнением.';

  @override
  String get reviewYourTake => 'Ваше мнение — другие на него реагируют';

  @override
  String get reviewBeFirstComment => 'Прокомментируйте это мнение первым.';

  @override
  String get takeMenuTooltip => 'Ещё';

  @override
  String get takeActionShare => 'Отправить друзьям';

  @override
  String get takeActionEdit => 'Изменить';

  @override
  String get takeActionDelete => 'Удалить';

  @override
  String get takeActionReport => 'Пожаловаться';

  @override
  String get takeEdited => 'изменено';

  @override
  String get takeCancel => 'Отмена';

  @override
  String get takeEditTitle => 'Изменить мнение';

  @override
  String get takeEditSave => 'Сохранить';

  @override
  String get takeEditSaved => 'Мнение обновлено.';

  @override
  String get takeEditFailed => 'Не удалось сохранить. Попробуйте ещё раз.';

  @override
  String get takeDeleteTitle => 'Удалить это мнение?';

  @override
  String get takeDeleteBody => 'Оно исчезнет для всех вместе с комментариями.';

  @override
  String get takeDeleted => 'Мнение удалено.';

  @override
  String get takeDeleteFailed => 'Не удалось удалить. Попробуйте ещё раз.';

  @override
  String get takeReportTitle => 'Пожаловаться на мнение';

  @override
  String get takeReportHint =>
      'Почему вы жалуетесь? Жалобы видят только модераторы.';

  @override
  String get takeReportSpam => 'Спам';

  @override
  String get takeReportHarassment => 'Травля или оскорбления';

  @override
  String get takeReportHate => 'Язык вражды';

  @override
  String get takeReportSpoiler => 'Спойлер без пометки';

  @override
  String get takeReportOther => 'Другое';

  @override
  String get takeReportDetailsHint => 'Подробности (необязательно)';

  @override
  String get takeReportSend => 'Отправить жалобу';

  @override
  String get takeReportThanks => 'Спасибо. Мы всё проверим.';

  @override
  String get takeReportFailed =>
      'Не удалось отправить жалобу. Попробуйте ещё раз.';

  @override
  String get takeShareTitle => 'Отправить друзьям';

  @override
  String get takeShareMessageHint => 'Сообщение (необязательно)';

  @override
  String get takeShareNoFriends =>
      'Добавьте друзей, чтобы отправлять им мнения.';

  @override
  String get takeShareFriendsFailed => 'Не удалось загрузить друзей.';

  @override
  String get takeShareFailed => 'Не удалось отправить. Попробуйте ещё раз.';

  @override
  String get notificationTakeGone => 'Это мнение больше недоступно.';

  @override
  String get mentionSuggestionsLabel => 'Упомянуть друга';

  @override
  String takeShareSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отправить друзьям: $count',
      one: 'Отправить 1 другу',
      zero: 'Отправить',
    );
    return '$_temp0';
  }

  @override
  String takeShareSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отправлено друзьям: $count',
      one: 'Отправлено 1 другу',
    );
    return '$_temp0';
  }

  @override
  String notificationTakeShared(String name) {
    return '$name отправил(а) вам мнение';
  }

  @override
  String get reviewVoteUp => 'За';

  @override
  String get reviewVoteDraw => 'Ничья';

  @override
  String get reviewVoteDown => 'Против';

  @override
  String storyTake(String film) {
    return 'Поделился мнением о $film';
  }

  @override
  String storyQuestion(String film) {
    return 'Спросил о $film';
  }

  @override
  String storyDiscussion(String film) {
    return 'Начал обсуждение $film';
  }

  @override
  String storyPoll(String film) {
    return 'Создал опрос о $film';
  }

  @override
  String storyScene(String film) {
    return 'Поделился сценой из $film';
  }

  @override
  String storyComment(String film) {
    return 'Прокомментировал пост о $film';
  }

  @override
  String get storyUnknownFilm => 'фильм';

  @override
  String get storyOpen => 'Открыть';

  @override
  String get storyClose => 'Закрыть';

  @override
  String storyRingLabel(String name) {
    return 'История $name';
  }

  @override
  String get storiesTitle => 'Истории друзей';

  @override
  String get inboxUnreadFilter => 'Новые';

  @override
  String get chatDraft => 'Черновик';

  @override
  String get chatNewMessages => 'Новые сообщения';

  @override
  String get chatSearchHere => 'Поиск в этом чате';

  @override
  String get chatSearchPrevious => 'Предыдущий результат';

  @override
  String get chatSearchNext => 'Следующий результат';

  @override
  String get chatToNewest => 'К последнему сообщению';

  @override
  String get inboxSearch => 'Поиск';

  @override
  String get inboxSearchHint => 'Поиск по чатам';

  @override
  String get inboxCloseSearch => 'Закрыть поиск';

  @override
  String get inboxUnreadOnly => 'Только непрочитанные';

  @override
  String get inboxAddFriend => 'Добавить друга';

  @override
  String get inboxCreate => 'Новый чат';

  @override
  String get inboxNewMessage => 'Новое сообщение';

  @override
  String get inboxCreateGroup => 'Создать группу';

  @override
  String get inboxAllChats => 'Все чаты';

  @override
  String get inboxAllFilter => 'Все';

  @override
  String get inboxGroupsFilter => 'Группы';

  @override
  String get inboxEmptyTitle => 'Пока нет чатов';

  @override
  String get inboxEmptyBody => 'Напишите другу, чтобы начать.';

  @override
  String get inboxNoResults => 'Чаты не найдены';

  @override
  String get inboxLoadFailed => 'Не удалось загрузить сообщения.';

  @override
  String inboxYouSaid(String text) {
    return 'Вы: $text';
  }

  @override
  String get inboxNoMessagesYet => 'Сообщений пока нет';

  @override
  String get inboxGroupName => 'Название группы';

  @override
  String get inboxPickFriends => 'Выберите друзей';

  @override
  String get inboxPickFriend => 'Написать другу';

  @override
  String get inboxNoFriends => 'Сначала добавьте друзей.';

  @override
  String get inboxCreateAction => 'Создать';

  @override
  String get inboxCancel => 'Отмена';

  @override
  String get inboxCreateFailed => 'Не удалось создать. Попробуйте снова.';

  @override
  String inboxMembers(int count) {
    return 'Участников: $count';
  }

  @override
  String get inboxGroupPhoto => 'Добавить фото группы';

  @override
  String get inboxGroupDescription => 'Описание (необязательно)';

  @override
  String get inboxPhotoFailed => 'Создано, но фото не загрузилось.';

  @override
  String get chatOpenInfo => 'О группе';

  @override
  String get groupInfoTitle => 'О группе';

  @override
  String get groupInfoDescription => 'Описание';

  @override
  String get groupInfoNoDescription => 'Описания пока нет.';

  @override
  String groupInfoMembers(int count) {
    return 'Участники · $count';
  }

  @override
  String get groupInfoYou => 'Вы';

  @override
  String get groupInfoCreator => 'Создатель';

  @override
  String inboxUnreadLabel(int count) {
    return 'Непрочитанных: $count';
  }

  @override
  String get chatHint => 'Сообщение';

  @override
  String get chatSend => 'Отправить';

  @override
  String get chatStart => 'Начните разговор';

  @override
  String get chatSendFailed => 'Сообщение не отправлено. Попробуйте снова.';

  @override
  String get inboxSelectChat => 'Выберите чат, чтобы начать переписку';

  @override
  String get chatMenu => 'Меню группы';

  @override
  String get chatReport => 'Пожаловаться';

  @override
  String get chatLeaveGroup => 'Покинуть группу';

  @override
  String get chatShareBody => 'Отправьте группу в чат.';

  @override
  String get chatReportTitle => 'Пожаловаться на группу';

  @override
  String get chatReportBody => 'Расскажите, что не так. Участники не узнают.';

  @override
  String get chatReportSpam => 'Спам или мошенничество';

  @override
  String get chatReportHarassment => 'Травля';

  @override
  String get chatReportOther => 'Другое';

  @override
  String get chatReportSent => 'Жалоба отправлена';

  @override
  String get chatCancel => 'Отмена';

  @override
  String get chatClose => 'Закрыть';

  @override
  String get chatBack => 'Назад';

  @override
  String get chatActionFailed => 'Не получилось. Попробуйте ещё раз.';

  @override
  String get chatPinned => 'Закреплено';

  @override
  String chatPinnedCount(int count) {
    return 'Закреплено ($count)';
  }

  @override
  String get chatReply => 'Ответить';

  @override
  String chatReplyingTo(String name) {
    return 'Ответ $name';
  }

  @override
  String get chatCancelReply => 'Отменить ответ';

  @override
  String get chatPin => 'Закрепить сообщение';

  @override
  String get chatUnpin => 'Открепить сообщение';

  @override
  String get chatMessagePinned => 'Сообщение закреплено';

  @override
  String get chatMessageUnpinned => 'Сообщение откреплено';

  @override
  String chatMention(String name) {
    return 'Упомянуть $name';
  }

  @override
  String get chatViewProfile => 'Открыть профиль';

  @override
  String get chatMoreReactions => 'Другие реакции';

  @override
  String chatNotified(String names) {
    return 'Уведомлены: $names';
  }

  @override
  String get chatNoMatch => 'Никого не найдено';

  @override
  String get chatAdd => 'Добавить фото, видео, фильм или опрос';

  @override
  String get chatEmojiButton => 'Эмодзи, GIF и стикеры';

  @override
  String get chatAddTitle => 'Добавить в чат';

  @override
  String get chatPhoto => 'Фото';

  @override
  String get chatPhotoBody => 'Выберите фото на устройстве.';

  @override
  String get chatVideo => 'Видео';

  @override
  String get chatVideoBody => 'Выберите видео на устройстве.';

  @override
  String get chatMovie => 'Фильм';

  @override
  String get chatMovieBody => 'Найдите фильм и отправьте его карточкой.';

  @override
  String get chatPoll => 'Опрос';

  @override
  String get chatPollBody => 'Задайте группе вопрос.';

  @override
  String get chatSendPhoto => 'Отправить фото';

  @override
  String get chatSendVideo => 'Отправить видео';

  @override
  String get chatShareMovie => 'Поделиться фильмом';

  @override
  String get chatNewPoll => 'Новый опрос';

  @override
  String get chatCaption => 'Добавьте подпись';

  @override
  String get chatPollQuestion => 'Задайте вопрос';

  @override
  String chatPollOption(int number) {
    return 'Вариант $number';
  }

  @override
  String get chatAddOption => 'Добавить вариант';

  @override
  String get chatAllowedReactions => 'Разрешённые реакции';

  @override
  String get chatAllowedReactionsBody =>
      'Участники могут реагировать выбранными эмодзи. Они видят их, удерживая сообщение.';

  @override
  String get chatPollInvalid => 'Добавьте вопрос и хотя бы два варианта';

  @override
  String get chatFileTooBig => 'Файл слишком большой (максимум 12 МБ)';

  @override
  String get chatSearchMovie => 'Найти фильм';

  @override
  String get chatSearchMovieHint => 'Название фильма';

  @override
  String get chatNoMovie => 'Фильм не найден.';

  @override
  String chatVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count голоса',
      many: '$count голосов',
      few: '$count голоса',
      one: '1 голос',
    );
    return '$_temp0';
  }

  @override
  String get chatPlayVideo => 'Смотреть видео';

  @override
  String get chatGif => 'GIF';

  @override
  String get chatSticker => 'Стикер';

  @override
  String get chatTabEmoji => 'Эмодзи';

  @override
  String get chatTabGif => 'GIF';

  @override
  String get chatTabStickers => 'Стикеры';

  @override
  String get chatSearchEmoji => 'Найдите нужный эмодзи';

  @override
  String get chatSearchGif => 'Поиск GIF';

  @override
  String get chatSearchStickers => 'Поиск стикеров';

  @override
  String chatNothingFound(String query) {
    return 'По запросу «$query» ничего нет.';
  }

  @override
  String get chatCatFrequent => 'Часто используемые';

  @override
  String get chatCatFaces => 'Лица';

  @override
  String get chatCatHands => 'Руки';

  @override
  String get chatCatObjects => 'Предметы';

  @override
  String get chatCatSymbols => 'Символы';

  @override
  String get chatClosePicker => 'Закрыть панель';

  @override
  String sysPinned(String name) {
    return '$name закрепил(а) сообщение';
  }

  @override
  String sysRemoved(String name, String target) {
    return '$name удалил(а) $target из группы';
  }

  @override
  String sysLeft(String name) {
    return '$name покинул(а) группу';
  }

  @override
  String sysHeritage(String name, String target) {
    return '$name сделал(а) $target наследным создателем';
  }

  @override
  String sysPassed(String name, String target) {
    return '$name передал(а) роль создателя $target и вышел(а)';
  }

  @override
  String sysVoteStarted(String name) {
    return '$name начал(а) голосование о судьбе группы';
  }

  @override
  String sysVoteCancelled(String name) {
    return '$name отменил(а) голосование';
  }

  @override
  String get sysVoteKeep =>
      'Большинство решило оставить группу. Теперь выберите нового владельца.';

  @override
  String sysVoteOwnerWon(String target) {
    return '$target победил(а) в голосовании и стал(а) наследным создателем';
  }

  @override
  String get voteKeepTitle => 'Оставить группу?';

  @override
  String voteKeepBody(String name, String time) {
    return '$name хочет уйти. На голосование осталось $time. Решает большинство; при ничьей группа остаётся.';
  }

  @override
  String get voteStay => 'Оставить';

  @override
  String get voteDelete => 'Удалить';

  @override
  String voteKeepTally(int stay, int delete) {
    return 'Оставить $stay · Удалить $delete';
  }

  @override
  String get voteOwnPoll => 'Нельзя голосовать в своём опросе.';

  @override
  String get voteCancel => 'Отменить опрос и остаться создателем';

  @override
  String get voteOwnerTitle => 'Кто будет владельцем группы?';

  @override
  String voteOwnerBody(String time) {
    return 'Группа остаётся. Выберите участника, кроме себя. Осталось $time.';
  }

  @override
  String get voteOwnerHint => 'Нажмите на участника, чтобы проголосовать.';

  @override
  String get voteOwnerChange => 'Голос можно изменить до конца опроса.';

  @override
  String voteTimeLeft(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String get voteRunning => 'Голосование уже идёт';

  @override
  String get leaveCreatorTitle => 'Вы создали эту группу';

  @override
  String get leaveCreatorBody =>
      'Прежде чем уйти, решите, что будет с группой.';

  @override
  String get leavePass => 'Передать роль создателя';

  @override
  String get leavePassBody => 'Выберите участника. Он сразу станет главным.';

  @override
  String get leaveVote => 'Пусть решит группа';

  @override
  String get leaveVoteBody =>
      'Участники голосуют, оставить ли группу, а затем выбирают владельца. Каждое голосование длится 24 часа.';

  @override
  String get leavePickTitle => 'Кто станет главным?';

  @override
  String get leavePickBody =>
      'Он получит роль наследного создателя и сохранит жалобы, отправку и продвижение.';

  @override
  String get leaveContinue => 'Продолжить';

  @override
  String leavePassConfirmTitle(String name) {
    return 'Передать роль $name и уйти?';
  }

  @override
  String leavePassConfirmBody(String name) {
    return '$name сразу станет наследным создателем. Вы покинете группу.';
  }

  @override
  String get leavePassConfirm => 'Передать роль и уйти';

  @override
  String get leaveVoteConfirmTitle => 'Начать голосование?';

  @override
  String get leaveVoteConfirmBody =>
      'Шаг 1: 24 часа участники голосуют, оставить или удалить группу. Если большинство за, на шаге 2 они ещё 24 часа выбирают нового владельца. До конца вы остаётесь создателем.';

  @override
  String get leaveVoteConfirm => 'Начать голосование';

  @override
  String leaveSimpleTitle(String group) {
    return 'Покинуть $group?';
  }

  @override
  String get leaveSimpleBody =>
      'Вы больше не будете видеть сообщения этой группы.';

  @override
  String confirmType(String name) {
    return 'Для подтверждения введите $name';
  }

  @override
  String get groupInfoSearch => 'Поиск участников';

  @override
  String groupInfoNoMatch(String query) {
    return 'Нет участников по запросу «$query».';
  }

  @override
  String get groupInfoHeritage => 'Наследный создатель';

  @override
  String memberViewProfileBody(String name) {
    return 'Фильмы и коллекции $name.';
  }

  @override
  String get memberMakeHeritage => 'Сделать наследным создателем';

  @override
  String memberMakeHeritageBody(String name) {
    return '$name станет главным в группе. Вы станете обычным участником.';
  }

  @override
  String get memberRemove => 'Удалить из группы';

  @override
  String memberRemoveBody(String name) {
    return '$name потеряет доступ к группе и её сообщениям.';
  }

  @override
  String memberMakeHeritageTitle(String name) {
    return 'Сделать $name наследным создателем?';
  }

  @override
  String memberMakeHeritageConfirmBody(String name) {
    return '$name получит роль наследного создателя и сможет жаловаться, делиться и продвигать группу. Вы останетесь обычным участником.';
  }

  @override
  String memberRemoveTitle(String name) {
    return 'Удалить $name?';
  }

  @override
  String memberRemoveConfirmBody(String name, String group) {
    return '$name потеряет доступ к $group и не увидит новых сообщений.';
  }

  @override
  String memberRemoveConfirm(String name) {
    return 'Удалить $name';
  }

  @override
  String get chatVideoFailed => 'Не удалось воспроизвести видео.';

  @override
  String get chatPauseVideo => 'Пауза';

  @override
  String get chatFullScreen => 'Во весь экран';

  @override
  String get chatMute => 'Без звука';

  @override
  String get chatUnmute => 'Включить звук';

  @override
  String get chatMutedToast => 'Чат без звука';

  @override
  String get chatUnmutedToast => 'Звук включён';

  @override
  String get chatPinChat => 'Закрепить вверху';

  @override
  String get chatUnpinChat => 'Открепить';

  @override
  String get chatMarkUnread => 'Отметить непрочитанным';

  @override
  String get chatMarkRead => 'Отметить прочитанным';

  @override
  String get chatClearHistory => 'Очистить историю';

  @override
  String get chatClearTitle => 'Очистить историю?';

  @override
  String get chatClearBody =>
      'Все сообщения до этого момента исчезнут у вас. Остальные их по-прежнему видят.';

  @override
  String get chatCleared => 'История очищена';

  @override
  String get chatDeleteChat => 'Удалить чат';

  @override
  String get chatDeleteChatTitle => 'Удалить этот чат?';

  @override
  String chatDeleteChatBody(String name) {
    return 'Чат исчезнет из входящих, а история очистится у вас. Он вернётся, если $name напишет снова.';
  }

  @override
  String get chatChatDeleted => 'Чат удалён';

  @override
  String chatBlock(String name) {
    return 'Заблокировать $name';
  }

  @override
  String chatUnblock(String name) {
    return 'Разблокировать $name';
  }

  @override
  String chatBlockTitle(String name) {
    return 'Заблокировать $name?';
  }

  @override
  String get chatBlockBody =>
      'Вы не сможете писать друг другу, пока вы не разблокируете его. Он не узнает об этом.';

  @override
  String chatBlockedToast(String name) {
    return '$name заблокирован';
  }

  @override
  String chatUnblockedToast(String name) {
    return '$name разблокирован';
  }

  @override
  String chatYouBlocked(String name) {
    return 'Вы заблокировали $name.';
  }

  @override
  String get chatBlockedYou => 'Вы не можете ответить в этом чате.';

  @override
  String get chatBlockedPeople => 'Заблокированные';

  @override
  String get chatNoBlocked => 'Вы никого не заблокировали.';

  @override
  String get chatUnblockShort => 'Разблокировать';

  @override
  String get chatCopy => 'Копировать текст';

  @override
  String get chatCopied => 'Скопировано';

  @override
  String get chatEdit => 'Изменить';

  @override
  String get chatEditing => 'Редактирование';

  @override
  String get chatCancelEdit => 'Отменить редактирование';

  @override
  String get chatDeleteMessage => 'Удалить';

  @override
  String get chatDeleteMessageTitle => 'Удалить это сообщение?';

  @override
  String get chatDeleteMessageBody => 'Оно удалится у всех в чате.';

  @override
  String get chatMessageDeleted => 'Сообщение удалено';

  @override
  String get chatEdited => 'изменено';

  @override
  String get chatReportMessage => 'Пожаловаться';

  @override
  String get chatReportHate => 'Язык вражды';

  @override
  String get chatReportNsfw => 'Сексуальный контент';

  @override
  String get chatSeen => 'Просмотрено';

  @override
  String get chatAddMembers => 'Добавить участников';

  @override
  String chatAddMembersTitle(String name) {
    return 'Добавить в $name';
  }

  @override
  String get chatAddMembersNone => 'Все ваши друзья уже здесь.';

  @override
  String get chatAddSelected => 'Добавить';

  @override
  String get chatMembersAdded => 'Участники добавлены';

  @override
  String get chatConfirm => 'Подтвердить';

  @override
  String get chatViewProfileMenu => 'Открыть профиль';

  @override
  String inboxChatOptions(String name) {
    return 'Действия для $name';
  }

  @override
  String get inboxPinnedLabel => 'Закреплён';

  @override
  String get inboxMutedLabel => 'Без звука';

  @override
  String sysAdded(String name, String target) {
    return '$name добавил(а) $target';
  }

  @override
  String get homeTopicFirstReply => 'Ответьте первым';

  @override
  String get homeFriendsActivityTitle => 'Активность друзей';

  @override
  String get homeFriendsActivityResize => 'Изменить размер блока друзей';

  @override
  String get topicTitleHint => 'Заголовок (необязательно)';

  @override
  String get topicSeeMore => 'Ещё';

  @override
  String get topicCommentsExpand => 'Развернуть комментарии';

  @override
  String get topicCommentsShrink => 'Свернуть комментарии';

  @override
  String get chatTakeShared => 'Поделился мнением';

  @override
  String get chatTopicShared => 'Поделился темой';

  @override
  String get chatTaggedYou => 'Отметил вас в комментарии';

  @override
  String get chatYouTagged => 'Вы отметили его в комментарии';

  @override
  String get chatTaggedThem => 'Отметили в комментарии';

  @override
  String get chatYouSharedTopic => 'Вы поделились темой';

  @override
  String get chatYouSharedTake => 'Вы поделились мнением';

  @override
  String get commentAddPhoto => 'Добавить фото';

  @override
  String get commentRemovePhoto => 'Убрать фото';

  @override
  String get takeFeltLabel => 'Чувства';

  @override
  String homeEditList(String list) {
    return 'Изменить: $list';
  }

  @override
  String get homeEditListAdd => 'Добавить фильм';

  @override
  String homeEditListRemove(String title) {
    return 'Убрать «$title»';
  }

  @override
  String get homeEditListEmpty => 'Здесь пока нет фильмов.';

  @override
  String get homeEditListFull =>
      'Ваш топ-5 заполнен. Уберите фильм, чтобы добавить другой.';

  @override
  String get homeLensHint => 'Проведи пальцем по обложкам';

  @override
  String homeLensOpen(String title) {
    return 'Открыть «$title»';
  }

  @override
  String get homeListMore => 'Ещё';

  @override
  String get homeListShare => 'Поделиться списком';

  @override
  String get homeListRandom => 'Случайный выбор';

  @override
  String get homeListShuffle => 'Выбрать другой';

  @override
  String homeListShareText(String list) {
    return 'Мой список «$list» в BFilm:';
  }

  @override
  String get takeHeartLike => 'Нравится';

  @override
  String takeHeartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отметки',
      many: '$count отметок',
      few: '$count отметки',
      one: '$count отметка',
      zero: 'Нет отметок',
    );
    return '$_temp0';
  }

  @override
  String get myListsTitle => 'Мои списки';

  @override
  String get myListsHint => 'Списки, которые ты создал и опубликовал';

  @override
  String get friendsListsTitle => 'Списки друзей';

  @override
  String get friendsListsHint => 'Что собрали твои друзья';

  @override
  String get listNew => 'Создать список';

  @override
  String get listsEmptyMine =>
      'Твой вкус, твой список. Назови его и добавь фильмы.';

  @override
  String get listCreateTitle => 'Создать список';

  @override
  String get listNameLabel => 'Название списка';

  @override
  String get listNameHint => 'Лучшие фильмы об ограблениях';

  @override
  String get listSearchHint => 'Найди фильмы, чтобы добавить';

  @override
  String listAddFilm(String title) {
    return 'Добавить «$title»';
  }

  @override
  String listRemoveFilm(String title) {
    return 'Убрать «$title»';
  }

  @override
  String get listPost => 'Опубликовать';

  @override
  String listFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фильма',
      many: '$count фильмов',
      few: '$count фильма',
      one: '$count фильм',
    );
    return '$_temp0';
  }

  @override
  String listBy(String name) {
    return 'Автор: $name';
  }

  @override
  String get exploreCollectionTag => 'Список';

  @override
  String get exploreCollectionOpen => 'Открыть список';

  @override
  String get listCommentsTitle => 'Комментарии';

  @override
  String get listCommentHint => 'Написать комментарий';

  @override
  String get listCommentsEmpty =>
      'Комментариев пока нет. Скажи, что думаешь об этом списке.';

  @override
  String listCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count комментария',
      many: '$count комментариев',
      few: '$count комментария',
      one: '$count комментарий',
      zero: 'Нет комментариев',
    );
    return '$_temp0';
  }

  @override
  String get listFollowAction => 'Подписаться';

  @override
  String get listFollowStatusFailed => 'Не удалось загрузить статус подписки.';

  @override
  String get listDelete => 'Удалить список';

  @override
  String get listDeleteConfirm => 'Удалить этот список? Это нельзя отменить.';

  @override
  String get listCancel => 'Отмена';

  @override
  String get listPostFailed =>
      'Не удалось опубликовать список. Попробуй ещё раз.';

  @override
  String get listLoadFailed => 'Не удалось загрузить списки.';

  @override
  String listPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count фильма',
      many: 'Выбрано $count фильмов',
      few: 'Выбрано $count фильма',
      one: 'Выбран $count фильм',
      zero: 'Пока нет фильмов',
    );
    return '$_temp0';
  }

  @override
  String get listSearchEmpty => 'Фильмы не найдены.';

  @override
  String get listSendFailed => 'Не удалось отправить. Попробуй ещё раз.';

  @override
  String get takeActionSave => 'Сохранить';

  @override
  String get takeActionUnsave => 'Убрать из сохранённого';

  @override
  String get takeSavedToast => 'Сохранено в профиле';

  @override
  String get takeUnsavedToast => 'Убрано из сохранённых тем';

  @override
  String get takeSaveFailed => 'Не удалось сохранить. Попробуй ещё раз.';

  @override
  String get profileSavedTitle => 'Сохранённое';

  @override
  String get profileSavedEmpty =>
      'Темы, которые ты сохраняешь, появятся здесь.';

  @override
  String get listShare => 'Поделиться';

  @override
  String listFilmSeeAllTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Смотреть все $count мнения',
      many: 'Смотреть все $count мнений',
      few: 'Смотреть все $count мнения',
      one: 'Смотреть $count мнение',
    );
    return '$_temp0';
  }

  @override
  String get listFilmFirstTake => 'Мнений пока нет. Будьте первым.';

  @override
  String get listFilmWriteTake => 'Написать мнение';

  @override
  String listShareText(String name, String owner) {
    return '$name — список от $owner в Film Wise';
  }

  @override
  String get listSave => 'Сохранить';

  @override
  String get listSavedNow => 'Сохранено';

  @override
  String get listUnsave => 'Убрать из сохранённого';

  @override
  String listSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохранили $count человека',
      many: 'Сохранили $count человек',
      few: 'Сохранили $count человека',
      one: 'Сохранил $count человек',
      zero: 'Ещё никто не сохранил',
    );
    return '$_temp0';
  }

  @override
  String get listSavedToast => 'Список сохранён в профиле';

  @override
  String get listUnsavedToast => 'Список убран из сохранённых';

  @override
  String get listSaveFailed => 'Не удалось сохранить список. Попробуй ещё раз.';

  @override
  String get listEdit => 'Изменить список';

  @override
  String get listEditTitle => 'Изменить список';

  @override
  String get listSaveChanges => 'Сохранить изменения';

  @override
  String get savedListsTitle => 'Сохранённые списки';

  @override
  String get savedListsHint => 'Чужие списки, которые ты сохранил';

  @override
  String get listMenuTooltip => 'Ещё';

  @override
  String get listShareNoFriends => 'Добавь друзей, чтобы отправлять им списки.';

  @override
  String get chatListShared => 'Поделился списком';

  @override
  String get chatYouSharedList => 'Ты поделился списком';

  @override
  String get notificationsMarkAllRead => 'Прочитать все';

  @override
  String get notificationsTabAll => 'Все';

  @override
  String get notificationsTabTakes => 'Мнения';

  @override
  String get notificationsGroupNew => 'Новые';

  @override
  String get notificationsGroupEarlier => 'Ранее';

  @override
  String get notificationsNowFriends => 'Теперь вы друзья';

  @override
  String notificationsRequestDeclined(String name) {
    return 'Заявка от $name отклонена';
  }

  @override
  String get notificationsUndo => 'Отменить';

  @override
  String get notificationsTimeNow => 'сейчас';

  @override
  String notificationsTimeMinutes(int count) {
    return '$count мин';
  }

  @override
  String notificationsTimeHours(int count) {
    return '$count ч';
  }

  @override
  String get notificationsTimeYesterday => 'Вчера';

  @override
  String notificationsTimeDays(int count) {
    return '$count д';
  }

  @override
  String notificationsUnreadCount(int count) {
    return 'Непрочитанных: $count';
  }

  @override
  String get profileFilterAll => 'Все';

  @override
  String get profileFilterTakes => 'Мнения';

  @override
  String get profileFilterLists => 'Списки';

  @override
  String get profileAddBio => 'Добавить био';

  @override
  String get profileSettingsTooltip => 'Настройки';

  @override
  String get profileFollowersLower => 'подписчиков';

  @override
  String get profileFollowingLower => 'подписок';

  @override
  String get challengesTitle => 'Киночелленджи';

  @override
  String get challengesSearchHint => 'Искать челленджи или фильмы';

  @override
  String get challengesClearSearch => 'Очистить поиск';

  @override
  String get challengesLoadFailed => 'Не удалось загрузить челленджи.';

  @override
  String get challengesEmpty => 'Ничего не найдено.';

  @override
  String get challengesFilterAll => 'Все';

  @override
  String get challengesFilterInProgress => 'В процессе';

  @override
  String get challengesFilterCompleted => 'Завершённые';

  @override
  String get challengesFilterNotStarted => 'Не начатые';

  @override
  String get challengesFilterTrending => 'Популярные';

  @override
  String challengesJoinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count участника',
      many: '$count участников',
      few: '$count участника',
      one: '$count участник',
    );
    return '$_temp0';
  }

  @override
  String challengesJoinedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count присоединились за неделю',
      many: '$count присоединились за неделю',
      few: '$count присоединились за неделю',
      one: '$count присоединился за неделю',
    );
    return '$_temp0';
  }

  @override
  String get challengeBatmanTitle => 'Сага о Бэтмене';

  @override
  String get challengeBatmanBlurb => 'Посмотрите все фильмы о Бэтмене.';

  @override
  String challengeProgress(int watched, int total) {
    return 'Просмотрено $watched из $total';
  }

  @override
  String get challengeStart => 'Начать челлендж';

  @override
  String challengeJoined(int count) {
    return 'Добавлено фильмов в список: $count';
  }

  @override
  String get challengeKeepGoing => 'Смотреть дальше';

  @override
  String get challengeCompleted => 'Челлендж пройден!';

  @override
  String get challengeWatched => 'Просмотрено';

  @override
  String get challengeQueued => 'В «Буду смотреть»';

  @override
  String get challengeTodo => 'Ещё не смотрели';

  @override
  String get challengeLoadFailed => 'Не удалось загрузить челлендж.';

  @override
  String get challengeJoinFailed =>
      'Не удалось начать челлендж. Попробуйте ещё раз.';

  @override
  String get challengeWizardingTitle => 'Волшебный мир';

  @override
  String get challengeWizardingBlurb =>
      'Посмотрите все 8 фильмов о Гарри Поттере.';

  @override
  String get challengeHungerGamesTitle => 'Голодные игры';

  @override
  String get challengeHungerGamesBlurb =>
      'Переживите все 5 фильмов «Голодных игр».';

  @override
  String get profileConnectionsSearch => 'Поиск по имени пользователя';

  @override
  String get profileConnectionsNoMatch => 'Никто не найден.';

  @override
  String get takeActionCopyLink => 'Копировать ссылку';

  @override
  String get takeLinkCopied => 'Ссылка скопирована';

  @override
  String get profileEditAction => 'Редактировать профиль';

  @override
  String get profileJoined => 'Дата регистрации';

  @override
  String get profileTopThree => 'Топ 3';

  @override
  String get profileNothingSaved => 'Пока ничего не сохранено';

  @override
  String get profileSavedHint =>
      'Здесь появятся сохранённые мнения, темы и списки.';

  @override
  String get profileTopFive => 'Любимые фильмы';

  @override
  String get challengesGroupContinue => 'Продолжить';

  @override
  String get challengesGroupNew => 'Начать что-то новое';

  @override
  String challengesContinueWith(String title) {
    return 'Дальше: $title';
  }

  @override
  String challengesToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'осталось $count',
      many: 'осталось $count',
      few: 'осталось $count',
      one: 'осталось $count',
    );
    return '$_temp0';
  }

  @override
  String challengesMarkedWatched(String title) {
    return '«$title» отмечен просмотренным';
  }

  @override
  String challengesUnmarkedWatched(String title) {
    return '«$title» убран из просмотренных';
  }

  @override
  String get challengesMarkFailed =>
      'Не удалось обновить просмотренные фильмы. Попробуйте ещё раз.';

  @override
  String get challengesUndo => 'Отменить';

  @override
  String challengesPosterLabel(String title, String status) {
    return '$title, $status';
  }

  @override
  String get challengesNoMatchHint =>
      'Ничего не найдено. Очистите поиск или выберите другой фильтр.';

  @override
  String get proLabel => 'BFilm Pro';

  @override
  String get proBadge => 'PRO';

  @override
  String get proTitle => 'Оформите BFilm Pro.';

  @override
  String get proBody => 'BFilm без рекламы.';

  @override
  String get proPerkNoAds => 'Никакой рекламы';

  @override
  String get proUpgrade => 'Перейти на Pro';

  @override
  String get proComingSoon => 'BFilm Pro скоро появится.';

  @override
  String get pricingTagPro => 'Чтобы смотреть без рекламы';

  @override
  String get pricingLeadPro => 'Всё из бесплатного тарифа, но без рекламы.';

  @override
  String get proOwned => 'У вас есть BFilm Pro';

  @override
  String get proSignInReason => 'Войдите, чтобы оформить BFilm Pro';

  @override
  String get proPaymentPending => 'Оплата получена. Включаем Pro…';

  @override
  String get proWelcome => 'Добро пожаловать в BFilm Pro.';

  @override
  String get proCheckoutFailed =>
      'Не удалось открыть оплату. Попробуйте ещё раз.';

  @override
  String get pricingTitleLead => 'Хватит ставить оценки.';

  @override
  String get pricingTitleAccent => 'Начните говорить.';

  @override
  String get pricingSubtitle =>
      'Никаких звёзд и оценок по десятибалльной шкале — ни бесплатно, ни в Pro.';

  @override
  String get pricingYearlySaves => 'За год: экономия 30 %';

  @override
  String get pricingBillingLabel => 'Период оплаты';

  @override
  String get pricingMonthly => 'Помесячно';

  @override
  String get pricingYearly => 'На год';

  @override
  String get pricingPlanLabel => 'Тариф';

  @override
  String get pricingPlanFree => 'Бесплатный';

  @override
  String get pricingTagFree => 'Чтобы найти свой голос';

  @override
  String get pricingLeadFree => 'Всё, чтобы начать говорить о кино.';

  @override
  String get pricingPerMonth => '/мес';

  @override
  String get pricingPerYear => '/год';

  @override
  String get pricingBilledMonthly => 'оплата каждый месяц';

  @override
  String get pricingBilledYearly => 'оплата раз в год';

  @override
  String get pricingNoPayment => 'без оплаты';

  @override
  String get pricingPanelFreeTitle => 'BFilm бесплатно';

  @override
  String get pricingFeatNoStars => 'Никаких звёзд. Говорите вы.';

  @override
  String get pricingFeatTaggedAds => 'Реклама, каждая с меткой «Реклама»';

  @override
  String get pricingFeatJoinChallenges => 'Участие во всех челленджах';

  @override
  String get pricingCtaFree => 'Остаться на бесплатном';

  @override
  String get pricingFinePrint =>
      'Цены в долларах США без учёта налогов. Тариф продлевается по указанной цене. Отменить можно в любой момент до следующей оплаты.';

  @override
  String get profileTabStats => 'Статистика';

  @override
  String profileStatsWeekTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'На этой неделе вы опубликовали $count отзыва.',
      many: 'На этой неделе вы опубликовали $count отзывов.',
      few: 'На этой неделе вы опубликовали $count отзыва.',
      one: 'На этой неделе вы опубликовали 1 отзыв.',
      zero: 'На этой неделе отзывов нет.',
    );
    return '$_temp0';
  }

  @override
  String profileStatsWeekReactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пока $count реакции.',
      many: 'Пока $count реакций.',
      few: 'Пока $count реакции.',
      one: 'Пока 1 реакция.',
      zero: 'Реакций пока нет.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsWeekEmpty =>
      'Опубликуйте отзыв и посмотрите, как на него отреагируют.';

  @override
  String profileStatsLastWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Неделей раньше: $count.',
      zero: 'Неделей раньше — ни одного.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsTakesTitle => 'Ваши отзывы';

  @override
  String get profileStatsReactions => 'Реакции';

  @override
  String get profileStatsComments => 'Комментарии';

  @override
  String get profileStatsMostReacted => 'Ваш самый обсуждаемый отзыв';

  @override
  String profileStatsReactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count реакции',
      many: '$count реакций',
      few: '$count реакции',
      one: '1 реакция',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsNoTakes =>
      'Здесь появятся ваши отзывы и реакции на них.';

  @override
  String get profileStatsCollectionsTitle => 'Ваши подборки';

  @override
  String get profileStatsCollections => 'Подборки';

  @override
  String get profileStatsFilms => 'Фильмы';

  @override
  String get profileStatsLikesAndSaves => 'Лайки и сохранения';

  @override
  String get profileStatsTrendingTop =>
      'Самый популярный сейчас в ваших подборках';

  @override
  String profileStatsAddsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлен $count раза на этой неделе',
      many: 'Добавлен $count раз на этой неделе',
      few: 'Добавлен $count раза на этой неделе',
      one: 'Добавлен 1 раз на этой неделе',
    );
    return '$_temp0';
  }

  @override
  String profileStatsInCollection(String name) {
    return 'В подборке $name';
  }

  @override
  String get profileStatsTrendingMore => 'Ещё в тренде в ваших подборках';

  @override
  String get profileStatsTrendingNone =>
      'Ни один фильм из ваших подборок не популярен на этой неделе.';

  @override
  String get profileStatsMostCollected => 'Чаще всего в ваших подборках';

  @override
  String profileStatsInCollections(int count) {
    return 'В $count ваших подборках';
  }

  @override
  String get profileStatsTopCollection => 'Ваша самая любимая подборка';

  @override
  String profileStatsLikesSaves(int likes, int saves) {
    return 'Лайков: $likes, сохранений: $saves';
  }

  @override
  String get profileStatsNoCollections =>
      'Создайте подборку, чтобы увидеть, какие её фильмы в тренде.';

  @override
  String get profileStatsInboxTitle => 'Сообщения';

  @override
  String get profileStatsInboxBody =>
      'С кем вы общаетесь чаще всего, как быстро отвечаете и какие советы понравились.';

  @override
  String get profileStatsInboxSoon => 'Пока недоступно.';

  @override
  String get profileStatsInboxRequest => 'Запросить ранний доступ';

  @override
  String get profileStatsInboxRequested =>
      'Вы в списке. Мы сообщим, когда откроем доступ.';

  @override
  String get profileStatsLoadFailed => 'Не удалось загрузить статистику.';

  @override
  String get profileStatsWatchingTitle => 'Просмотры';

  @override
  String get profileStatsWatched => 'Просмотрено';

  @override
  String get profileStatsThisWeek => 'На этой неделе';

  @override
  String get profileStatsLast30Days => 'За 30 дней';

  @override
  String profileStatsWatchlistBalance(int watched, int waiting) {
    return 'Просмотрено: $watched, ждут в списке: $waiting';
  }

  @override
  String profileStatsWatchlistAddedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'На этой неделе в список добавлено $count фильма.',
      many: 'На этой неделе в список добавлено $count фильмов.',
      few: 'На этой неделе в список добавлено $count фильма.',
      one: 'На этой неделе в список добавлен 1 фильм.',
      zero: 'На этой неделе в список ничего не добавлено.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsLastWatched => 'Последний просмотренный';

  @override
  String profileStatsWatchedOn(String date) {
    return 'Просмотрен $date';
  }

  @override
  String get profileStatsWaitingLongest => 'Дольше всех ждёт в списке';

  @override
  String profileStatsAddedOn(String date) {
    return 'Добавлен $date';
  }

  @override
  String get profileStatsNoWatching =>
      'Отмечайте фильмы как просмотренные или добавляйте в список, чтобы увидеть это.';

  @override
  String get profileStatsBiggestCollection => 'Ваша самая большая подборка';

  @override
  String profileStatsFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фильма',
      many: '$count фильмов',
      few: '$count фильма',
      one: '1 фильм',
    );
    return '$_temp0';
  }

  @override
  String get homeWhatsNew => 'О каком фильме ты думаешь?';

  @override
  String get challengeFriend => 'Брось вызов другу';

  @override
  String get challengeRemindNote =>
      'Друг будет получать напоминание раз в несколько дней, пока не закончит или не откажется.';

  @override
  String challengeFrom(String name) {
    return '$name бросает тебе вызов посмотреть это.';
  }

  @override
  String get challengeNoReminders => 'Нет, спасибо';

  @override
  String get viewAsList => 'Показать списком';

  @override
  String get viewAsCalendar => 'Показать календарём';

  @override
  String get calendarNothing => 'В этот день ничего нет.';

  @override
  String ageRatingNote(String code) {
    return 'Рейтинг $code в США';
  }

  @override
  String get composerHelp => 'Что это такое?';

  @override
  String get composerHelpDiscussion => 'Начни разговор о фильме или человеке.';

  @override
  String get composerHelpQuestion => 'Задай вопрос, на который хочешь ответ.';

  @override
  String get composerHelpPoll => 'Дай 2–4 варианта, и пусть люди голосуют.';

  @override
  String get composerHelpScene => 'Обсуди одну сцену и назови её.';

  @override
  String get sagaGroupHeroes => 'Супергерои';

  @override
  String get sagaGroupScifi => 'Фантастика и фэнтези';

  @override
  String get sagaGroupAction => 'Боевики и приключения';

  @override
  String get sagaGroupDrama => 'Криминал и драма';

  @override
  String get challengeNoFriends => 'Никто из твоих друзей пока не участвует.';

  @override
  String get challengeFriends => 'Друзья';

  @override
  String get composerThink => 'Что думаешь?';

  @override
  String get composerSpoilers => 'Спойлеры';

  @override
  String get listNewTitle => 'Новый список';

  @override
  String listStepOf(int step, int count) {
    return '$step из $count';
  }

  @override
  String get listAdd => 'Добавить';

  @override
  String get listAdded => 'Добавлен';

  @override
  String get listStart => 'Добавь хотя бы один фильм. Попробуй «Batman».';

  @override
  String get listYourName => 'Назови свой список';

  @override
  String get listDescription => 'Описание (необязательно)';

  @override
  String get listCreateNow => 'Создать';

  @override
  String unfollowConfirm(String name) {
    return 'Отписаться от $name? Вы больше не будете друзьями.';
  }

  @override
  String get settingsAccount => 'Аккаунт';

  @override
  String get settingsPhoto => 'Фото';

  @override
  String get settingsName => 'Имя';

  @override
  String get settingsCurrentPassword => 'Текущий пароль';

  @override
  String get settingsNewPassword => 'Новый пароль';

  @override
  String get settingsSetPassword => 'Не задан';

  @override
  String get settingsWrongPassword => 'Это не твой текущий пароль.';

  @override
  String get settingsNameTaken => 'Это имя занято.';

  @override
  String get settingsNameRules => 'Буквы, цифры и . _ - без пробелов.';

  @override
  String get settingsEmailTaken => 'Эта почта у другого аккаунта.';

  @override
  String get settingsPasswordFirst =>
      'Сначала задай пароль. Потом можно сменить почту.';

  @override
  String get settingsPasswordNote =>
      'На других устройствах нужно будет войти снова.';

  @override
  String get settingsTooMany => 'Слишком много попыток. Подожди час.';

  @override
  String get settingsSaved => 'Сохранено';

  @override
  String get randomOpen => 'Открыть фильм';

  @override
  String statsSeen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вы посмотрели $count фильма.',
      many: 'Вы посмотрели $count фильмов.',
      few: 'Вы посмотрели $count фильма.',
      one: 'Вы посмотрели $count фильм.',
    );
    return '$_temp0';
  }

  @override
  String statsHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Это $count часа кино.',
      many: 'Это $count часов кино.',
      few: 'Это $count часа кино.',
      one: 'Это $count час кино.',
    );
    return '$_temp0';
  }

  @override
  String statsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count ждут в «Буду смотреть».',
      many: 'Ещё $count ждут в «Буду смотреть».',
      few: 'Ещё $count ждут в «Буду смотреть».',
      one: 'Ещё $count ждёт в «Буду смотреть».',
    );
    return '$_temp0';
  }

  @override
  String statsKnown(int known, int total) {
    return 'Посчитано по $known из $total фильмов. Остальные добавятся, когда вы откроете их страницы.';
  }

  @override
  String get statsGenres => 'Жанры';

  @override
  String get statsDirectors => 'Режиссёры';

  @override
  String get statsDecades => 'Десятилетия';

  @override
  String statsDecade(int decade) {
    return '$decade-е';
  }

  @override
  String get statsRecords => 'Рекорды';

  @override
  String get statsLongest => 'Самый длинный';

  @override
  String get statsShortest => 'Самый короткий';

  @override
  String get statsOldest => 'Самый старый';

  @override
  String get statsNewest => 'Самый новый';

  @override
  String get statsPosts => 'Отзывы и списки';

  @override
  String get listReportTitle => 'Пожаловаться на список';

  @override
  String get whoToFollow => 'На кого подписаться';

  @override
  String get followOn => 'Вы подписаны';

  @override
  String get navLightMode => 'Светлая тема';

  @override
  String get navDarkMode => 'Тёмная тема';

  @override
  String get collectionsActors => 'Актёры';

  @override
  String get collectionsStudios => 'Студии';

  @override
  String suggestionTitleFor(String title) {
    return 'Посоветовать «$title»';
  }

  @override
  String get suggestionChange => 'Изменить';

  @override
  String get suggestionFindFriend => 'Найти друга';

  @override
  String get suggestionNoFriendFound => 'Нет друга с таким именем.';

  @override
  String filmTakeInvite(String title) {
    return 'Что скажешь о «$title»?';
  }

  @override
  String get filmYourTake => 'Твоё мнение';

  @override
  String get takeEditedMark => 'Изменено';

  @override
  String get takeHistory => 'История изменений';

  @override
  String get takeHistoryNow => 'Сейчас';

  @override
  String get takeHistoryNone => 'Прежние версии этого мнения не сохранились.';

  @override
  String get takeHistoryFailed =>
      'Не удалось загрузить историю. Попробуй ещё раз.';

  @override
  String get gamesSoon => 'Здесь скоро будут игры';

  @override
  String get gamesSoonBody =>
      'Киноигры, чтобы играть с друзьями. Пока играть не во что.';

  @override
  String get statsCountries => 'Страны';

  @override
  String get statsMostDirectors => 'Самые частые режиссёры';

  @override
  String get statsActors => 'Самые частые актёры';

  @override
  String get statsSubgenres => 'Поджанры';

  @override
  String get statsFeelings => 'Твои обычные впечатления';

  @override
  String get statsHabits => 'Привычки';

  @override
  String get statsHabitsNote => 'Фильм считается в день, когда ты его отметил.';

  @override
  String get statsMonths => 'Месяцы';

  @override
  String get statsYears => 'Годы';

  @override
  String get statsStreak => 'Лучшая серия';

  @override
  String get statsRewatch => 'Доля пересмотров';

  @override
  String get statsFavourite => 'Чаще всего';

  @override
  String get statsReading =>
      'Сведения о твоих фильмах ещё загружаются. Загляни через минуту.';

  @override
  String statsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String statsStreakNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сейчас $count дня',
      many: 'Сейчас $count дней',
      few: 'Сейчас $count дня',
      one: 'Сейчас $count день',
    );
    return '$_temp0';
  }

  @override
  String statsFelt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'По $count оценённым фильмам',
      one: 'По $count оценённому фильму',
    );
    return '$_temp0';
  }

  @override
  String statsRewatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фильма пересмотрено',
      many: '$count фильмов пересмотрено',
      few: '$count фильма пересмотрено',
      one: '$count фильм пересмотрен',
      zero: 'Пока ничего не пересмотрено',
    );
    return '$_temp0';
  }

  @override
  String get homePost => 'Опубликовать';

  @override
  String get homeSearchHint => 'Поиск фильмов';

  @override
  String get homeThemeSwitch => 'Переключить светлую и тёмную тему';

  @override
  String homeReadReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Читать все $count ответов',
      few: 'Читать все $count ответа',
      one: 'Читать ответ',
    );
    return '$_temp0';
  }

  @override
  String homeReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ответов',
      few: '$count ответа',
      one: '$count ответ',
      zero: 'Ответить',
    );
    return '$_temp0';
  }

  @override
  String get homeAddWatchlist => 'Добавить в «Буду смотреть»';

  @override
  String get homeOnWatchlist => 'В «Буду смотреть»';

  @override
  String get homePeopleTalking => 'Сейчас обсуждают';

  @override
  String get homeSpoilerShow => 'Показать';

  @override
  String homeKindOnFilm(String kind, String film) {
    return '$kind о «$film»';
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
      other: 'Список из $count фильмов',
      one: 'Список из $count фильма',
    );
    return '$_temp0';
  }

  @override
  String get homeEmptySeePopular => 'Посмотреть, что обсуждают';

  @override
  String get homeFeedQuiet => 'Публикаций пока нет. Напишите первую.';

  @override
  String get homeComposerPollHint => 'Задайте вопрос';

  @override
  String homeComposerChoice(int number) {
    return 'Вариант $number';
  }

  @override
  String get homeComposerAddChoice => 'Добавить вариант';

  @override
  String get homeComposerSpoilers => 'Содержит спойлеры';

  @override
  String get homeComposerNewList => 'Создать список';

  @override
  String get homeComposerCancel => 'Отмена';

  @override
  String get homeComposerPosting => 'Публикация';

  @override
  String get linkGone => 'Этой страницы больше нет, или ссылка неверна.';

  @override
  String get discussionWrite => 'Ответить';

  @override
  String get discussionKeys =>
      'Клавиши: J и K — переход между ответами, R — ответить, Esc — выйти из поля ответа.';

  @override
  String get discussionLike => 'Нравится';

  @override
  String get discussionDislike => 'Не нравится';

  @override
  String get discussionPhoto => 'Открыть фото';

  @override
  String get exploreFilterLists => 'Списки';

  @override
  String get exploreFilterEmpty => 'Здесь пока ничего нет.';

  @override
  String get exploreMoreFailed =>
      'Не удалось загрузить более старые публикации.';

  @override
  String get searchAllHint => 'Поиск фильмов, актёров, авторов и киноманов';

  @override
  String get searchTabFilms => 'Фильмы';

  @override
  String get searchTabPeople => 'Люди';

  @override
  String get searchSeeAllPeople => 'Показать всех людей';

  @override
  String searchNoFilms(String query) {
    return 'Фильмы по запросу «$query» не найдены';
  }

  @override
  String get authReasonReact => 'Войдите, чтобы ставить лайки и голосовать';

  @override
  String get authReasonReply => 'Войдите, чтобы ответить';

  @override
  String get authReasonSave => 'Войдите, чтобы сохранить это';

  @override
  String get authReasonShare => 'Войдите, чтобы отправить это другу';

  @override
  String get authReasonReport => 'Войдите, чтобы пожаловаться';

  @override
  String get authReasonPost => 'Войдите, чтобы поделиться мнением';

  @override
  String get authReasonPeople => 'Войдите, чтобы смотреть профили';

  @override
  String get authProfilesTitle => 'Профили доступны участникам';

  @override
  String get authProfilesBody =>
      'Войдите, чтобы увидеть, что смотрят люди, их списки и мнения.';

  @override
  String get authUsernameNotEmail =>
      'Имя пользователя видят все, поэтому не указывайте адрес почты';

  @override
  String get guestIntroTitle => 'Читайте, что люди говорят о фильмах';

  @override
  String get guestIntroBody =>
      'Читать можно свободно. Присоединяйтесь, чтобы отвечать, вести список фильмов и делиться мнением.';

  @override
  String get homeSeeDiscussions => 'Посмотреть обсуждения';

  @override
  String get notificationsEmptyHint =>
      'Пока ничего нет. Здесь появятся ответы, упоминания и присланные вам фильмы.';

  @override
  String get profileFindFilm => 'Найти фильм для разговора';

  @override
  String get challengesShowAll => 'Показать все испытания';

  @override
  String get exploreFilterTopics => 'Темы';

  @override
  String get exploreFilterDiscussions => 'Обсуждения';

  @override
  String get exploreTopicsAll => 'Все темы';

  @override
  String get postKindTopic => 'Тема';

  @override
  String get composerTitle => 'Заголовок';

  @override
  String get composerSubject => 'Найди фильм или человека';

  @override
  String get composerSubjectOptional => 'Фильм или человек (необязательно)';

  @override
  String get composerSceneFilm => 'Из какого фильма сцена?';

  @override
  String get composerSceneName => 'Название сцены';

  @override
  String composerNothingFound(String query) {
    return 'По запросу «$query» ничего не найдено';
  }

  @override
  String get composerMissingTitle => 'Добавьте заголовок';

  @override
  String get composerRemoveSubject => 'Выбрать другое';

  @override
  String get composerRemovePhoto => 'Убрать фото';

  @override
  String get createSubjectPhotoShort => 'Фото';

  @override
  String get jobDirector => 'Режиссура';

  @override
  String get jobActor => 'Актёрская работа';

  @override
  String get jobWriter => 'Сценарий';

  @override
  String get jobProducer => 'Продюсирование';

  @override
  String get jobCrew => 'Съёмочная группа';

  @override
  String get topicAboutPerson => 'Об этом человеке';

  @override
  String get composerDetails => 'Подробности';

  @override
  String get composerMissingDetails => 'Добавьте подробности';

  @override
  String get composerMissingSubject =>
      'Выберите фильм или человека либо добавьте видео';

  @override
  String get composerVideoChecking => 'Проверяем видео';

  @override
  String get composerVideoKind => 'Подойдёт видео MP4, MOV или WebM.';

  @override
  String get composerVideoTooLarge => 'Видео может быть до 50 МБ.';

  @override
  String get composerVideoOpenFailed =>
      'Не удалось открыть видео. Попробуйте ещё раз.';

  @override
  String get composerVideoUnplayable =>
      'Это видео здесь не воспроизводится, и другие могут его не увидеть. Попробуйте MP4.';

  @override
  String get composerRemoveVideo => 'Убрать видео';

  @override
  String get composerVideoUploading =>
      'Загружаем видео. Не закрывайте страницу.';

  @override
  String get topicVideoFailed => 'Не удалось загрузить видео.';

  @override
  String get topicVideoMute => 'Выключить звук';

  @override
  String get topicVideoUnmute => 'Включить звук';

  @override
  String get topicVideoExitFull => 'Выйти из полного экрана';

  @override
  String get searchTabCrew => 'Актёры и команда';

  @override
  String get searchTabMembers => 'Участники';

  @override
  String get searchRecent => 'Недавние';

  @override
  String get searchClearRecent => 'Очистить';

  @override
  String get searchBrowseFilms => 'Обзор фильмов';

  @override
  String get searchPopular => 'Самые популярные';

  @override
  String get searchByYear => 'По году';

  @override
  String get searchByGenre => 'По жанру';

  @override
  String get searchByStreaming => 'По сервису';

  @override
  String get searchByCountry => 'По стране';

  @override
  String get searchByLanguage => 'По языку';

  @override
  String searchSeeAll(String query) {
    return 'Все результаты по запросу «$query»';
  }

  @override
  String get authYourAccount => 'Ваш аккаунт';

  @override
  String get authChooseUsername => 'Выберите имя';

  @override
  String get authChooseUsernameBody => 'Это имя видно рядом с вашими отзывами.';

  @override
  String get authEmailHint => 'Введите адрес почты';

  @override
  String get authPasswordHint => 'Введите пароль';

  @override
  String get authNewPasswordHint => 'Придумайте пароль';

  @override
  String get authUsernameHint => 'Например, noir_fan';

  @override
  String get authEmailTaken =>
      'У этой почты уже есть аккаунт. Войдите или укажите другую почту.';

  @override
  String get authUsernameTaken => 'Это имя уже занято. Попробуйте другое.';

  @override
  String get authNext => 'Далее';

  @override
  String get onboardingFaceTitle => 'Добавьте лицо профилю';

  @override
  String get onboardingFaceBody => 'Нарядите свою пчелу или загрузите фото.';

  @override
  String get onboardingUploadPhoto => 'Загрузить фото';

  @override
  String get onboardingUseBee => 'Лучше сделать пчелу';

  @override
  String get onboardingBeeMood => 'Эмоция';

  @override
  String get onboardingBeeSkin => 'Пчела';

  @override
  String get onboardingBeeSurprise => 'Случайно';

  @override
  String beeMoodName(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'open': 'Спокойная',
        'happy': 'Весёлая',
        'wink': 'Подмигивает',
        'sleepy': 'Сонная',
        'wide': 'Удивлённая',
        'love': 'Влюблённая',
        'starry': 'В восторге',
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
        'ivory': 'Слоновая кость',
        'honey': 'Медовая',
        'rose': 'Розовая',
        'coral': 'Коралловая',
        'mint': 'Мятная',
        'sky': 'Голубая',
        'lilac': 'Сиреневая',
        'gold': 'Золотая',
        'other': '$skin',
      },
    );
    return '$_temp0';
  }

  @override
  String get onboardingBeeColor => 'Фон';

  @override
  String get onboardingBeeProp => 'Образ';

  @override
  String get onboardingGenresTitle => 'Что вы любите смотреть?';

  @override
  String get onboardingGenresBody =>
      'Выберите хотя бы один. По ним мы покажем фильмы для вашего топ-5.';

  @override
  String get onboardingFindFilm => 'Найти любой фильм';

  @override
  String get onboardingNoFilms => 'Фильм не найден. Проверьте написание.';

  @override
  String get onboardingPeopleTitle => 'Найдите, на кого подписаться';

  @override
  String get onboardingPeopleBody =>
      'Их отзывы собирают больше всего сердец. Ты подпишешься на тех, кого выберешь.';

  @override
  String get onboardingRequested => 'Запрос отправлен';

  @override
  String get onboardingPeopleEmpty =>
      'Вы здесь одни из первых. Добавляйте людей позже из их профилей.';

  @override
  String get onboardingLoadFailed =>
      'Не удалось загрузить. Проверьте соединение.';

  @override
  String get onboardingDoneTitle => 'Вы с нами';

  @override
  String get onboardingDoneBody => 'Здесь о фильмах говорят двумя способами.';

  @override
  String get onboardingTakeName => 'Отзыв';

  @override
  String get onboardingTakeBody => 'Что вы почувствовали после фильма.';

  @override
  String get onboardingTakeSample => 'До сих пор думаю о последнем кадре.';

  @override
  String get onboardingTopicName => 'Тема';

  @override
  String get onboardingTopicBody =>
      'Вопрос или спор, на который отвечают другие.';

  @override
  String get onboardingTopicSample =>
      'Какой фильм вы бы посмотрели снова как в первый раз?';

  @override
  String get onboardingStart => 'Начать';

  @override
  String onboardingTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отзыва',
      many: '$count отзывов',
      few: '$count отзыва',
      one: '$count отзыв',
    );
    return '$_temp0';
  }

  @override
  String beePropName(String prop) {
    String _temp0 = intl.Intl.selectLogic(
      prop,
      {
        'none': 'Ничего',
        'glasses3d': '3D-очки',
        'shades': 'Тёмные очки',
        'heartGlasses': 'Очки-сердца',
        'patch': 'Повязка на глаз',
        'beret': 'Берет',
        'crown': 'Корона',
        'wizardHat': 'Шляпа волшебника',
        'cowboyHat': 'Ковбойская шляпа',
        'topHat': 'Цилиндр',
        'partyHat': 'Праздничный колпак',
        'headphones': 'Наушники',
        'bowTie': 'Бабочка',
        'scarf': 'Шарф',
        'popcorn': 'Попкорн',
        'clapper': 'Хлопушка',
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
        'sunset': 'Закат',
        'aurora': 'Северное сияние',
        'ocean': 'Океан',
        'candy': 'Конфетный',
        'neon': 'Неон',
        'lagoon': 'Лагуна',
        'sage': 'Шалфей',
        'night': 'Ночной синий',
        'velvet': 'Бархатный красный',
        'amber': 'Янтарный',
        'plum': 'Сливовый',
        'ink': 'Чёрный',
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
        'g1': 'Боевик',
        'g2': 'Приключения',
        'g3': 'Мультфильм',
        'g33': 'Аниме',
        'g31': 'Биография',
        'g4': 'Комедия',
        'g5': 'Криминал',
        'g6': 'Документальный',
        'g7': 'Драма',
        'g8': 'Семейный',
        'g9': 'Фэнтези',
        'g10': 'История',
        'g11': 'Ужасы',
        'g12': 'Музыка',
        'g32': 'Мюзикл',
        'g13': 'Детектив',
        'g14': 'Мелодрама',
        'g15': 'Фантастика',
        'g29': 'Спорт',
        'g17': 'Триллер',
        'g18': 'Военный',
        'g19': 'Вестерн',
        'other': '$fallback',
      },
    );
    return '$_temp0';
  }

  @override
  String get filmCast => 'В ролях';

  @override
  String get filmCrew => 'Съёмочная группа';

  @override
  String get filmWatchCountry => 'Сервисы и цены в США.';

  @override
  String filmShowAll(int count) {
    return 'Показать все ($count)';
  }

  @override
  String filmFeltBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человека',
      many: '$count человек',
      few: '$count человека',
      one: '$count человек',
    );
    return '$_temp0';
  }

  @override
  String get collectionsEdit => 'Изменить';

  @override
  String collectionsFind(int count) {
    return 'Поиск среди $count фильмов';
  }

  @override
  String get collectionsWatchedEmpty =>
      'Здесь хранятся фильмы, которые вы посмотрели.';

  @override
  String get collectionsWatchlistEmpty =>
      'Сохраняйте сюда фильмы на вечер, когда не знаете, что посмотреть.';

  @override
  String get challengesLead =>
      'Саги, актёры, режиссёры и студии, чтобы смотреть с друзьями.';

  @override
  String get challengeNew => 'Новый челлендж';

  @override
  String get challengesFind => 'Фильм, актёр, режиссёр или студия';

  @override
  String get challengesFilterJoined => 'Участвую';

  @override
  String get challengesFilterMine => 'Созданы тобой';

  @override
  String get challengesGroupInvites => 'Тебя пригласили';

  @override
  String get challengesGroupPeople => 'От участников';

  @override
  String get challengesPeopleEmpty =>
      'Пока нет открытых челленджей. Создай первый.';

  @override
  String get challengesNothingJoined =>
      'Здесь будут коллекции, в которых ты участвуешь.';

  @override
  String get challengesNothingMine =>
      'Выбери несколько фильмов, придумай название и позови друзей.';

  @override
  String get challengesNothingDone => 'Здесь будут пройденные коллекции.';

  @override
  String challengesNothingFound(String query) {
    return 'Ничего не найдено по запросу «$query».';
  }

  @override
  String challengeNext(String title) {
    return 'Дальше: $title';
  }

  @override
  String challengeIncludes(String title) {
    return 'Есть $title';
  }

  @override
  String get challengeJoin => 'Участвовать';

  @override
  String get challengeDecline => 'Нет, спасибо';

  @override
  String get challengeLeave => 'Выйти из челленджа';

  @override
  String get challengeLeaveConfirm =>
      'Выйти из челленджа? Фильмы останутся в твоих списках.';

  @override
  String get challengeInvite => 'Пригласить друзей';

  @override
  String get challengeShare => 'Поделиться';

  @override
  String get challengeMenu => 'Ещё';

  @override
  String get challengeEdit => 'Изменить челлендж';

  @override
  String get challengeDelete => 'Удалить челлендж';

  @override
  String get challengeDeleteConfirm => 'Удалить челлендж для всех участников?';

  @override
  String get challengePrivate => 'Закрытый';

  @override
  String get challengePublic => 'Открытый';

  @override
  String get challengeJoinNote =>
      'Участники увидят, какие из этих фильмов ты смотришь.';

  @override
  String get challengeFilms => 'Фильмы';

  @override
  String get challengePeople => 'Участники';

  @override
  String get challengeActivity => 'Активность';

  @override
  String get challengesActivityTitle => 'В твоих коллекциях';

  @override
  String get challengeActivityEmpty =>
      'Когда кто-то присоединится или посмотрит фильм, это появится здесь.';

  @override
  String get challengeYou => 'Ты';

  @override
  String challengeEventJoined(String name) {
    return '$name участвует';
  }

  @override
  String challengeEventWatched(String name, String film) {
    return '$name: просмотрен фильм $film';
  }

  @override
  String challengeEventFinished(String name) {
    return '$name: просмотрены все фильмы';
  }

  @override
  String get challengeYouJoined => 'Ты участвуешь';

  @override
  String challengeYouWatched(String film) {
    return 'Просмотрен фильм $film';
  }

  @override
  String get challengeYouFinished => 'Все фильмы просмотрены';

  @override
  String challengeMark(String title) {
    return 'Отметить $title как просмотренный';
  }

  @override
  String challengeUnmark(String title) {
    return 'Отметить $title как непросмотренный';
  }

  @override
  String get challengeFailed => 'Не получилось. Попробуй ещё раз.';

  @override
  String get challengeFormName => 'Название';

  @override
  String get challengeFormNameHint => 'Скорсезе за месяц';

  @override
  String get challengeFormAbout => 'О чём он (необязательно)';

  @override
  String get challengeFormAboutHint => 'Два фильма в неделю, потом спорим';

  @override
  String get challengeFormWho => 'Кто может участвовать';

  @override
  String get challengeFormPublic => 'Любой может найти его и присоединиться.';

  @override
  String get challengeFormPrivate => 'Его видят только приглашённые друзья.';

  @override
  String get challengeFormSearch => 'Найди фильм, чтобы добавить';

  @override
  String get challengeFormNeedsName => 'Придумай название';

  @override
  String get challengeFormNeedsFilms => 'Добавь хотя бы 2 фильма';

  @override
  String get challengeFormFull => 'В челлендже может быть до 30 фильмов';

  @override
  String challengeFormRemove(String title) {
    return 'Убрать $title';
  }

  @override
  String get challengeFormCreate => 'Создать челлендж';

  @override
  String get challengeFormDiscard => 'Выйти без сохранения?';

  @override
  String get chatChallengeShared => 'Поделился челленджем';

  @override
  String get chatYouSharedChallenge => 'Ты поделился челленджем';

  @override
  String get challengeSuggestPopular => 'Популярные челленджи';

  @override
  String challengeSuggestIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В $count челленджа',
      many: 'В $count челленджах',
      few: 'В $count челленджах',
      one: 'В $count челлендже',
    );
    return '$_temp0';
  }

  @override
  String challengeSuggestMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count челленджа',
      many: '$count челленджей',
      few: '$count челленджа',
      one: '$count челлендж',
    );
    return '$_temp0';
  }

  @override
  String get profileChangePhoto => 'Изменить фото';

  @override
  String get profileCoverLabel => 'Обложка';

  @override
  String get profileAddCover => 'Добавить обложку';

  @override
  String get profileChangeCover => 'Изменить обложку';

  @override
  String get profileBioLabel => 'О себе';

  @override
  String get profileBioPrompt => 'Что вы любите смотреть?';

  @override
  String get profileTheirNoTakes => 'Отзывов пока нет.';

  @override
  String get profileTheirNoFilms => 'Здесь пока нет фильмов и списков.';

  @override
  String get aboutNewHere => 'Впервые?';

  @override
  String get aboutStory => 'Наша история';

  @override
  String get aboutPrivacy => 'Приватность';

  @override
  String get ourStoryTitle => 'Семь из десяти чего?';

  @override
  String get ourStoryTenFeelings => 'Двенадцать чувств вместо десяти баллов.';

  @override
  String get ourStoryTalk =>
      'Мы двое парней, которые любят кино и слишком много говорят о фильмах. Идут титры, включается свет, а мы уже спорим о последней сцене. Спорим на выходе, по дороге домой и на следующий день в сообщениях.';

  @override
  String get ourStoryNumber =>
      'Потом кто-то из нас открывал приложение, чтобы сказать, что он думает, а приложение просило число. Семь? Восемь? Фильм мог не давать нам спать всю ночь и получить ту же оценку, что и другой, забытый уже ко вторнику.';

  @override
  String get ourStoryScore =>
      'Оценка говорит, насколько. Но никогда не говорит, что именно.';

  @override
  String get ourStoryQuestion =>
      'И мы стали задавать друг другу другой вопрос. Не «хороший фильм?», а «что он с тобой сделал?». Разбил мне сердце. Взорвал мозг. Я смеялся, а потом мне стало стыдно. О таких ответах можно было говорить часами.';

  @override
  String get ourStoryPlace =>
      'Нам хотелось места для такого разговора. Где киноманы делятся тем, что почувствовали, отстаивают своё мнение, открывают фильмы через людей, бросают друг другу вызов и сходятся в том, что любим мы все: в кино.';

  @override
  String get ourStoryBuilt =>
      'Мы его не нашли и построили сами. Не чтобы изменить то, как люди смотрят фильмы, а чтобы изменить то, как мы делимся впечатлениями.';

  @override
  String get ourStoryBeeTitle => 'Почему пчела?';

  @override
  String get ourStoryBee =>
      'Пчела улетает, находит что-то хорошее и возвращается рассказать остальным, где это. Мы делаем то же самое с фильмами.';

  @override
  String get ourStoryEnd => 'Меньше оценок.\nБольше чувств.\nБольше кино.';

  @override
  String get ourStorySigned => 'Мы вдвоём, BFilm';

  @override
  String get guideTitle => 'Вы только что посмотрели фильм. Что дальше?';

  @override
  String get guideLead =>
      'BFilm — место, где говорят о фильмах без оценок. Вот как это происходит, от финальных титров до общего чата. Кадры работают, попробуйте.';

  @override
  String get guideFeelTitle => 'Скажите, что почувствовали';

  @override
  String get guideFeel =>
      'Есть двенадцать чувств, от любви до скуки. Выберите до трёх. На странице каждого фильма видно, что он сделал с другими.';

  @override
  String get guideTakeTitle => 'Поделитесь мнением';

  @override
  String get guideTake =>
      'Мнение — это то, что вы думаете об одном фильме, в одной строке или на целую страницу. Отметьте спойлеры, и никто не прочтёт их случайно.';

  @override
  String get guideTakeSample =>
      'Я знал, чем всё кончится, и всё равно затаил дыхание.';

  @override
  String get guideTopicTitle => 'Откройте тему';

  @override
  String get guideTopic =>
      'Тема начинает разговор: вопрос, спор, опрос или одна сцена. Она может быть о фильме или о человеке, который их создаёт.';

  @override
  String get guideTopicSample =>
      'Какой фильм вы поняли только со второго раза?';

  @override
  String get guideTopTitle => 'Выберите свой топ-5';

  @override
  String get guideTop =>
      'Каждый, кто открывает ваш профиль, сначала видит пять ваших любимых фильмов. Вы выбираете их в «Коллекциях», там же «Просмотрено», «Хочу посмотреть» и ваши списки.';

  @override
  String get guideRaceTitle => 'Соревнуйтесь с друзьями';

  @override
  String get guideRace =>
      'Составьте челлендж из 2–30 фильмов и пригласите друзей. С каждым просмотренным фильмом участник продвигается по плёнке.';

  @override
  String get guideRaceNext => 'Посмотреть ещё один фильм';

  @override
  String get guideRaceAgain => 'Начать заново';

  @override
  String get guideChatTitle => 'Обсудите';

  @override
  String get guideChat =>
      'Общайтесь с другом или в группе и отправляйте им мнение, список или челлендж.';

  @override
  String get guideChatOne => 'Только что досмотрел. У меня вопросы.';

  @override
  String get guideChatTwo => 'Наконец-то! Начни с финала.';

  @override
  String get guideChatThree => 'Дай мне час прийти в себя.';

  @override
  String get guideEndGuest =>
      'Читать может каждый. Чтобы публиковать, отвечать и общаться, создайте бесплатный аккаунт.';

  @override
  String get guideEnd => 'Вот и всё. Остальное — фильмы.';

  @override
  String get privacyTitle => 'Ваша конфиденциальность';

  @override
  String get privacyLead =>
      'То, что вы публикуете, видно всем. Переписка остаётся между вами и участниками чата. В BFilm нет рекламы и аналитики, и мы не продаём ваши данные.';

  @override
  String get privacyWho => 'Кто что видит';

  @override
  String get privacyEveryone => 'Все';

  @override
  String get privacyEveryoneNote => 'Даже без аккаунта';

  @override
  String get privacyEveryoneSees =>
      'Ваши мнения и темы\nВаши комментарии\nВаши списки\nВаше имя и фото рядом с ними';

  @override
  String get privacyMembers => 'Участники';

  @override
  String get privacyMembersNote => 'Все, кто вошёл в BFilm';

  @override
  String get privacyMembersSee =>
      'Ваша обложка, описание и топ-5\nЧто вы посмотрели и хотите посмотреть\nПубличные челленджи и ваш прогресс в них\nСколько дней подряд наполнено ваше ведро попкорна, если вы это не скрыли';

  @override
  String get privacyChosen => 'Те, кого вы выбрали';

  @override
  String get privacyChosenNote => 'Друзья и приглашённые';

  @override
  String get privacyChosenSee =>
      'Ваши чаты и всё, что вы в них отправляете\nЗакрытые челленджи — для их участников';

  @override
  String get privacyOnlyYou => 'Только вы';

  @override
  String get privacyOnlyYouNote => 'Не показывается никому';

  @override
  String get privacyOnlyYouSees =>
      'Ваш адрес эл. почты\nСохранённые публикации и списки';

  @override
  String get privacyKeep => 'Что мы храним';

  @override
  String get privacyKeepAccount =>
      'Ваш аккаунт: почта, имя пользователя и пароль. Пароль хранится в зашифрованном виде, прочитать его мы не можем. Если вы входите через Google, мы получаем вашу почту, имя и идентификатор, по которому узнаём вас в следующий раз.';

  @override
  String get privacyKeepAdded =>
      'То, что вы добавляете: фото и описание, фильмы, чувства, мнения, темы, комментарии, списки и челленджи, кто ваши друзья и что вы сохраняете.';

  @override
  String get privacyKeepChats =>
      'Ваши чаты хранятся на нашем сервере, чтобы вы находили их на любом устройстве. Сквозного шифрования в них нет. В личном чате собеседник видит, когда вы читали его в последний раз.';

  @override
  String get privacyHelpers => 'Кто помогает нам поддерживать BFilm';

  @override
  String get privacyHelpersLead =>
      'У каждой из этих компаний одна задача. Когда ваше устройство обращается к одной из них напрямую, она видит ваш IP-адрес, как любой сайт.';

  @override
  String get privacyRender => 'Обеспечивает работу сервера и базы данных.';

  @override
  String get privacySupabase => 'Хранит загруженные фото и видео.';

  @override
  String get privacyGoogle =>
      'Показывает свою кнопку на странице входа и выполняет вход, если вы её выберете.';

  @override
  String get privacyYoutube => 'Воспроизводит трейлеры.';

  @override
  String get privacyPosters =>
      'Отправляют постеры фильмов и фото актёров и режиссёров.';

  @override
  String get privacyTranslate =>
      'Доставляет сайт в ваш браузер. Передаёт запросы приложения нашему серверу и переводит публикацию, когда вы об этом просите. Переводчик получает текст, но не ваше имя. При регистрации и входе проверяет, что вы человек, по техническим данным браузера и вашему интернет-адресу.';

  @override
  String get privacyDevice => 'Что остаётся на вашем устройстве';

  @override
  String get privacyDeviceBody =>
      'BFilm запоминает там, что вы вошли, тему и язык, показ спойлеров, вечернее напоминание, недавние поиски и просмотренные истории друзей. Ничто из этого не используется, чтобы следить за вами на других сайтах.';

  @override
  String get privacyDelete => 'Изменение и удаление';

  @override
  String get privacyDeleteBody =>
      'Вы можете изменить или удалить свои мнения, темы, комментарии, списки, челленджи и сообщения, а также поменять профиль в любое время. Удалённое сообщение стирается у всех участников чата.';

  @override
  String get privacyDeleteAccount =>
      'Кнопки для удаления всего аккаунта пока нет.';

  @override
  String privacyContact(String email) {
    return 'Написать на $email';
  }

  @override
  String get privacyChanges => 'Если что-то изменится';

  @override
  String get privacyChangesBody =>
      'Когда BFilm начнёт собирать или передавать что-то новое, мы сообщим об этом на этой странице.';

  @override
  String privacyChanged(String date) {
    return 'Последнее изменение: $date';
  }

  @override
  String get coverChoose => 'Выберите обложку';

  @override
  String get coverUpload => 'Загрузить своё фото';

  @override
  String get coverGradients => 'Градиенты';

  @override
  String get coverColors => 'Однотонные';

  @override
  String get coverRemove => 'Убрать обложку';

  @override
  String coverColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(
      color,
      {
        'sand': 'Песочный',
        'peach': 'Персиковый',
        'honey': 'Медовый',
        'sage': 'Шалфей',
        'sky': 'Небесно-голубой',
        'lilac': 'Сиреневый',
        'brick': 'Кирпично-красный',
        'forest': 'Тёмно-зелёный',
        'navy': 'Тёмно-синий',
        'graphite': 'Графитовый',
        'other': '$color',
      },
    );
    return '$_temp0';
  }

  @override
  String get spoilerAlert => 'Осторожно, спойлер';

  @override
  String get exploreFilter => 'Фильтр';

  @override
  String get exploreFilterHint => 'Фильм, актёр или автор';

  @override
  String get exploreFilterDone => 'Готово';

  @override
  String get jobCinematographer => 'Оператор';

  @override
  String get jobComposer => 'Композитор';

  @override
  String get jobEditor => 'Монтаж';

  @override
  String exploreFilterClear(String name) {
    return 'Убрать фильтр: $name';
  }

  @override
  String exploreFilterNothing(String name) {
    return 'Пока ничего о $name.';
  }

  @override
  String get exploreFilterShowAll => 'Показать всё';

  @override
  String get spoilersShow => 'Показывать спойлеры';

  @override
  String get spoilersShowNote =>
      'Посты со спойлерами открываются без предупреждения.';

  @override
  String get postSheetTakeBody => 'Выбери фильм и расскажи о впечатлениях';

  @override
  String get postSheetTopic => 'Тема';

  @override
  String get postSheetTopicBody => 'Задай вопрос, начни обсуждение или опрос';

  @override
  String get postSheetList => 'Список';

  @override
  String get postSheetListBody => 'Фильмы, которые подходят друг другу';

  @override
  String get postSheetChallenge => 'Челлендж';

  @override
  String get postSheetChallengeBody => 'Смотри подборку фильмов с друзьями';

  @override
  String get composerPageTitle => 'Новый пост';

  @override
  String get shelfPopular => 'Популярные фильмы';

  @override
  String get shelfFriends => 'У друзей';

  @override
  String get shelfSoon => 'Скоро';

  @override
  String shelfFriendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count друга',
      many: '$count друзей',
      few: '$count друга',
      one: '$count друг',
    );
    return '$_temp0';
  }

  @override
  String get shelfFriendsEmpty =>
      'Здесь появятся фильмы, которые смотрят и сохраняют твои друзья.';

  @override
  String get shelfFindFriends => 'Найти друзей';

  @override
  String get shelfNext => 'Ещё фильмы';

  @override
  String get shelfBack => 'Предыдущие фильмы';

  @override
  String get activityTab => 'Активность';

  @override
  String get activityToday => 'Сегодня';

  @override
  String activityShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вы оба посмотрели $count фильма',
      many: 'Вы оба посмотрели $count фильмов',
      few: 'Вы оба посмотрели $count фильма',
      one: 'Вы оба посмотрели $count фильм',
    );
    return '$_temp0';
  }

  @override
  String get activitySeenToo => 'И ты тоже';

  @override
  String activityWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Просмотрено $count фильма',
      many: 'Просмотрено $count фильмов',
      few: 'Просмотрено $count фильма',
      one: 'Просмотрен $count фильм',
    );
    return '$_temp0';
  }

  @override
  String get activityWatchlist => 'Хочет посмотреть';

  @override
  String get activityTopFive => 'Добавлено в пять любимых';

  @override
  String get activityPosted => 'Новая публикация';

  @override
  String activityReplied(String name) {
    return 'Ответ для $name';
  }

  @override
  String get activityRepliedYours => 'Ответ тебе';

  @override
  String get activityRepliedOwn => 'Ответ под своей публикацией';

  @override
  String activityLiked(String name) {
    return 'Нравится публикация $name';
  }

  @override
  String get activityLikedYours => 'Нравится твоя публикация';

  @override
  String get activityListMade => 'Новый список';

  @override
  String activityListReplied(String name) {
    return 'Комментарий к списку $name';
  }

  @override
  String get activityListRepliedYours => 'Комментарий к твоему списку';

  @override
  String get activityListRepliedOwn => 'Комментарий к своему списку';

  @override
  String activityListLiked(String name) {
    return 'Нравится список $name';
  }

  @override
  String get activityListLikedYours => 'Нравится твой список';

  @override
  String get activityOwnNote =>
      'Это видят твои друзья в твоём профиле. Больше никто.';

  @override
  String activityEmpty(String name) {
    return 'Пока ничего. Здесь появится то, что $name смотрит, пишет и отмечает.';
  }

  @override
  String get activityEmptyOwn =>
      'Пока ничего. Здесь друзья увидят, что ты смотришь, пишешь и отмечаешь.';

  @override
  String get activityOlder => 'Показать старое';

  @override
  String get translateAll => 'Перевести всё';

  @override
  String get translateAllHint => 'Перевести публикацию и все ответы';

  @override
  String get translateAllBusy => 'Перевод…';

  @override
  String get translateNothing => 'Здесь всё уже на твоём языке.';

  @override
  String get translatePartly => 'Часть текста не удалось перевести.';

  @override
  String get tourPick =>
      'Бзз! Я пчела BFilm. На каком языке поболтаем? Выбирайте, а я сделаю вид, что знаю его с рождения.';

  @override
  String get tourWelcome => 'Добро пожаловать, почётные первые пользователи!';

  @override
  String get tourAbout =>
      'BFilm — дом для тех, кто любит кино: делитесь мнением, узнавайте, что почувствовали друзья, ведите списки и находите фильм на вечер. Мы так рады, что вы одни из самых первых. Я даже усики отполировала.';

  @override
  String get tourStart => 'Начать экскурсию';

  @override
  String get tourNext => 'Дальше';

  @override
  String get tourBack => 'Назад';

  @override
  String get tourMore => 'Расскажи ещё';

  @override
  String get tourSkip => 'К вопросам';

  @override
  String get tourSkipAll => 'Закрыть экскурсию';

  @override
  String get tourReplay => 'Пройти экскурсию';

  @override
  String get tourComposeSay =>
      'Всё начинается с этой строки. Нажмите и расскажите миру, что думаете о фильме.';

  @override
  String get tourComposeMore =>
      'Отзыв, вопрос, опрос и даже видео. Спойлеры размыты, пока кто-то не рискнёт. Однажды я раскрыла финал. Со мной до сих пор не разговаривают.';

  @override
  String get tourSearchSay =>
      'Ищете фильм? Здесь фильмы, съёмочные группы и участники в одном месте.';

  @override
  String get tourSearchMore =>
      'Нажмите клавишу /, и я прыгну туда. Быстрее, чем я на пикник.';

  @override
  String get tourFilmsSay =>
      'Каждый постер — это дверь. За ней сюжет, актёры, где смотреть и трейлер.';

  @override
  String get tourFilmsMore =>
      'На странице фильма выберите до 3 эмоций. «Голод» — не эмоция. Я уточняла.';

  @override
  String get tourInboxSay => 'Здесь ваши чаты, вдвоём и в группах.';

  @override
  String get tourInboxMore =>
      'Отправьте фильм прямо в чат. У фразы «Ты ОБЯЗАН это увидеть» наконец есть кнопка.';

  @override
  String get tourListsSay =>
      'Ваш профиль: любимые фильмы, просмотренное, «посмотреть» и свои списки.';

  @override
  String get tourListsMore =>
      'Не можете выбрать? Возьмите наугад из списка и вините меня.';

  @override
  String get tourChallengesSay =>
      'Киновызовы: досмотрите целую сагу, фильм за фильмом.';

  @override
  String get tourChallengesMore =>
      'Бросьте вызов другу. Он получит карточку и напоминания. Попкорн не входит. Я его съела.';

  @override
  String get tourBellSay =>
      'Колокольчик расскажет, кто ответил, упомянул вас или хочет дружить.';

  @override
  String get tourBellMore =>
      'Красная цифра: у кого-то есть мнение о вашем мнении.';

  @override
  String get tourPostSay =>
      'Спешите? Эта кнопка открывает редактор с любой страницы.';

  @override
  String get tourPostMore =>
      'Пишите, пока горячо. В отличие от мёда, мнения черствеют.';

  @override
  String get tourThemeSay =>
      'Сова или ранняя пчёлка? Здесь светлая и тёмная тема.';

  @override
  String get tourThemeMore =>
      'Тёмная для кино, светлая, чтобы делать вид, что работаете.';

  @override
  String get tourProfileSay => 'А это вы: тейки, статистика и обложка.';

  @override
  String get tourProfileMore =>
      'Передумали насчёт фильма? Измените свой тейк. Мне это не нужно. Я всегда права.';

  @override
  String get tourAskTrip => 'Прежде чем улететь: как вам путешествие?';

  @override
  String get tourAskBetter =>
      'Что нам улучшить? Только честно, у меня есть жало.';

  @override
  String get tourAskHint => 'Непонятно, не хватает, некрасиво, мило…';

  @override
  String get tourAskFriend => 'Последний: пригласили бы друга?';

  @override
  String get tourYes => 'Да';

  @override
  String get tourMaybe => 'Может быть';

  @override
  String get tourNotYet => 'Пока нет';

  @override
  String get tourSend => 'Отправить';

  @override
  String get tourBye =>
      'Спасибо! С вами было чудесно. Теперь приложение ваше. Соскучитесь — нажмите на маленькую пчёлку. Бзз-пока!';

  @override
  String get tourCopy => 'Скопировать ответы';

  @override
  String get tourCopied =>
      'Скопировано! Вставьте в сообщение тому, кто вас пригласил.';

  @override
  String get tourStay => 'Остаться в приложении';

  @override
  String get tourExploreSay =>
      'Это «Обзор», городская площадь. Всё, тейки, темы и списки: выбирайте на вкус.';

  @override
  String get tourExploreMore =>
      'Тейки — мнения о фильмах, темы — разговоры, списки — фильмы, сложенные с любовью. Фильтр сузит поиск.';

  @override
  String get tourWatchTask =>
      'Первое задание! Найдите любой фильм через поиск, откройте и нажмите «Посмотреть». Я подожду. У меня есть перекус.';

  @override
  String get tourWatchHint =>
      'Нажмите на поиск, введите название, например Matrix, выберите фильм и нажмите часы.';

  @override
  String get tourWatchDone =>
      'Отлично! Сохранено. Фильм ждёт в «Коллекциях», в «Посмотреть», до киновечера.';

  @override
  String get tourOpenTask =>
      'Задание второе: откройте «Коллекции» слева. Герои, сюда.';

  @override
  String get tourOpenHint => 'Это маленькая стопка карточек. Не пропустите.';

  @override
  String get tourOpenDone => 'Вы нашли арену. Саги, разложенные по жанрам.';

  @override
  String get tourJoinTask =>
      'Задание третье: выберите сагу и нажмите «Участвовать».';

  @override
  String get tourJoinHint =>
      'Откройте карточку и нажмите «Участвовать». Фильмы сами попадут в «Посмотреть».';

  @override
  String get tourJoinDone =>
      'Вы в игре! Все фильмы саги теперь в списке «Посмотреть».';

  @override
  String get tourPretendTask =>
      'А теперь представим, что вы один посмотрели. Отметьте кружок на фильме.';

  @override
  String get tourPretendHint =>
      'Фильм правда отметится в вашем аккаунте. Нажмите ещё раз или «Отменить», чтобы вернуть.';

  @override
  String get tourPretendDone =>
      'Бум! Он в просмотренных, а ваше лицо шагнуло вперёд по плёнке.';

  @override
  String get tourTrackSay =>
      'Эта плёнка — гонка. Каждое лицо стоит на числе просмотренных фильмов: видно, кто впереди.';

  @override
  String get tourTrackMore =>
      'Досмотрите все — и победа. Если нет… остаётся попкорн.';

  @override
  String tourFriendTask(String name) {
    return 'Последнее задание: подписка. Найдите $name, откройте профиль и нажмите «Подписаться».';
  }

  @override
  String tourFriendHint(String name) {
    return 'Введите $name в поиск, выберите участника и нажмите «Подписаться».';
  }

  @override
  String tourFriendDone(String name) {
    return 'Подписка есть! $name будет в восторге. Наверное. Я бы точно.';
  }

  @override
  String get tourSkipTask => 'Пропустить задание';

  @override
  String get tourHide => 'Скрыть';

  @override
  String get tourGuest =>
      'Некоторым заданиям нужен аккаунт. Создайте его и позовите меня, чтобы пройти все.';

  @override
  String get tourSendNote =>
      'Ответы получит команда BFilm, вместе с вашим именем пользователя, если вы вошли.';

  @override
  String get tourSent => 'Ваши ответы дошли до команды. ✓';

  @override
  String get tourSendFailed =>
      'Не получилось отправить. Попробуйте ещё раз или скопируйте ответы и пришлите тому, кто вас пригласил.';

  @override
  String get tourRetry => 'Повторить';

  @override
  String get privacyKeepReview =>
      'Ваш отзыв об экскурсии, если вы его отправите: ответы и язык, с вашим аккаунтом, если вы вошли. Читает только команда BFilm.';

  @override
  String get randomPick => 'Выбери фильм за меня';

  @override
  String get randomHint => 'Удерживайте, двигайте и отпустите, чтобы выбрать';

  @override
  String get randomClose => 'Закрыть';

  @override
  String get exploreFilterPopular => 'Популярное';

  @override
  String get shelfThisWeek => 'На этой неделе';

  @override
  String get shelfThisMonth => 'В этом месяце';

  @override
  String get sideHide => 'Скрыть';

  @override
  String get sideShow => 'Показать';

  @override
  String get favoritesFind => 'Найди фильм, чтобы добавить';

  @override
  String get challengePickTitle => 'Что посмотрите вместе?';

  @override
  String challengePickNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Продолжить: $count коллекции',
      many: 'Продолжить: $count коллекций',
      few: 'Продолжить: $count коллекции',
      one: 'Продолжить: $count коллекция',
      zero: 'Выбери коллекцию',
    );
    return '$_temp0';
  }

  @override
  String get filmLogRewatch => 'Отметить пересмотр';

  @override
  String get filmWatchHistory => 'История просмотров';

  @override
  String get filmRemoveWatched => 'Убрать из просмотренных';

  @override
  String get filmRewatchLogged => 'Пересмотр отмечен';

  @override
  String filmLastWatched(String date) {
    return 'Последний просмотр: $date';
  }

  @override
  String get filmFirstWatch => 'Первый просмотр';

  @override
  String get filmRewatch => 'Пересмотр';

  @override
  String get authForgotTitle => 'Забыли пароль?';

  @override
  String get authForgotBody =>
      'Введите почту. Мы пришлём код, чтобы задать новый.';

  @override
  String get authForgotSend => 'Отправить код';

  @override
  String get authCodeTitle => 'Проверьте почту';

  @override
  String authCodeBody(String email) {
    return 'Если у $email есть аккаунт BFilm, код из 6 цифр уже в пути. Он действует 15 минут. Загляните и в спам.';
  }

  @override
  String get authCodeLabel => 'Код из 6 цифр';

  @override
  String get authCodeWrong => 'Код неверный или устарел.';

  @override
  String get authCodeAgain => 'Отправить новый код';

  @override
  String authCodeAgainIn(int seconds) {
    return 'Новый код через $seconds с';
  }

  @override
  String get authNewPasswordTitle => 'Придумайте новый пароль';

  @override
  String get authNewPasswordBody =>
      'Вы войдёте здесь и выйдете на других устройствах.';

  @override
  String get authNewPasswordSave => 'Сохранить и войти';

  @override
  String get authNewPasswordDone => 'Пароль изменён';

  @override
  String get authResetUnavailable =>
      'Сейчас сбросить пароль нельзя. Попробуйте позже.';

  @override
  String get authResetTooMany =>
      'Слишком много попыток. Подождите немного и попробуйте снова.';

  @override
  String get collectionWatchAll => 'Посмотри их все.';

  @override
  String filmYourTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Твои мнения',
      one: 'Твоё мнение',
    );
    return '$_temp0';
  }

  @override
  String get filmOtherTakes => 'Другие мнения';

  @override
  String get takeWriteAgain => 'Хочешь добавить что-то ещё?';

  @override
  String get takeMissingFeeling => 'Сначала выбери чувство';

  @override
  String takeEditLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа',
      many: '$count часов',
      few: '$count часа',
      one: '$count час',
    );
    return 'Можно изменить ещё $_temp0';
  }

  @override
  String takeEditLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минуту',
    );
    return 'Можно изменить ещё $_temp0';
  }

  @override
  String get takeEditClosed =>
      'Мнение можно менять 24 часа. Его всё ещё можно убрать в архив или удалить.';

  @override
  String get takeActionArchive => 'В архив';

  @override
  String get takeActionUnarchive => 'Вернуть';

  @override
  String get takeArchived => 'В архиве. Теперь это видишь только ты.';

  @override
  String get takeBroughtBack => 'Теперь это снова видят все.';

  @override
  String get takeArchiveFailed => 'Не получилось. Попробуй ещё раз.';

  @override
  String takesArchived(int count) {
    return 'В архиве: $count';
  }

  @override
  String get takesArchivedNote => 'Это видишь только ты.';

  @override
  String get filmNoStory => 'Описания пока нет.';

  @override
  String get streakTitle => 'Ведро попкорна';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String streakInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня подряд',
      many: 'дней подряд',
      few: 'дня подряд',
      one: 'день подряд',
    );
    return '$_temp0';
  }

  @override
  String streakRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня подряд',
      many: '$count дней подряд',
      few: '$count дня подряд',
      one: '$count день подряд',
    );
    return '$_temp0';
  }

  @override
  String streakDayNumber(int count) {
    return 'День $count';
  }

  @override
  String get streakSpilled => 'Твой попкорн рассыпался.';

  @override
  String streakSpilledBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Оно продержалось $count дня.',
      many: 'Оно продержалось $count дней.',
      few: 'Оно продержалось $count дня.',
      one: 'Оно продержалось $count день.',
    );
    return '$_temp0 Начни наполнять снова сегодня.';
  }

  @override
  String get streakEmpty => 'Твоё ведро пустое.';

  @override
  String get streakEmptyBody =>
      'Сделай сегодня одну мелочь, и оно начнёт наполняться.';

  @override
  String get streakAtRisk => 'Твой попкорн вот-вот рассыплется.';

  @override
  String streakAtRiskBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сделай одну мелочь до полуночи, и $count дня не пропадут.',
      many: 'Сделай одну мелочь до полуночи, и $count дней не пропадут.',
      few: 'Сделай одну мелочь до полуночи, и $count дня не пропадут.',
      one: 'Сделай одну мелочь до полуночи, и $count день не пропадёт.',
    );
    return '$_temp0';
  }

  @override
  String get streakNotYet => 'Сделай сегодня одну мелочь, чтобы его сохранить.';

  @override
  String get streakFull => 'Твоё ведро полное!';

  @override
  String streakMoreShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'До полного ведра $count дня',
      many: 'До полного ведра $count дней',
      few: 'До полного ведра $count дня',
      one: 'До полного ведра $count день',
    );
    return '$_temp0';
  }

  @override
  String get streakSafe => 'На сегодня готово';

  @override
  String get streakReact => 'Отреагируй';

  @override
  String get streakReactBody => 'на мнение или фильм';

  @override
  String get streakComment => 'Прокомментируй';

  @override
  String get streakCommentBody => 'обсуждение';

  @override
  String get streakLog => 'Отметь фильм';

  @override
  String get streakLogBody => 'который посмотрел';

  @override
  String get streakSavePicture => 'Сохранить картинку';

  @override
  String streakShareText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Моё ведро попкорна в BFilm не пустеет уже $count дня.',
      many: 'Моё ведро попкорна в BFilm не пустеет уже $count дней.',
      few: 'Моё ведро попкорна в BFilm не пустеет уже $count дня.',
      one: 'Моё ведро попкорна в BFilm не пустеет уже $count день.',
    );
    return '$_temp0';
  }

  @override
  String get streakOnProfile => 'Показывать рядом с именем';

  @override
  String get streakRemind => 'Напоминать в 20:00';

  @override
  String get streakRemindWeb => 'Работает, пока BFilm открыт в браузере';

  @override
  String get streakRemindOff =>
      'Уведомления для BFilm выключены. Сначала разреши их в настройках.';

  @override
  String get guideStreakTitle => 'Заглядывай каждый день';

  @override
  String get guideStreak =>
      'Отреагируй, прокомментируй или отметь фильм. Одной мелочи в день хватит, чтобы ведро попкорна не пустело.';

  @override
  String get guideStreakTry => 'Нажми, чтобы добавить день';

  @override
  String get privacyKeepStreak =>
      'Ваше ведро попкорна: дни, когда вы реагировали, комментировали, публиковали или отмечали фильм, и разница ваших часов с мировым временем, чтобы день заканчивался в вашу полночь.';

  @override
  String noticeOnePerson(String name) {
    return '$name';
  }

  @override
  String noticeTwoPeople(String one, String two) {
    return '$one и $two';
  }

  @override
  String noticeManyPeople(String name, int count) {
    return '$name и ещё $count';
  }

  @override
  String noticeBothSeen(String film) {
    return 'Вас объединяет «$film».';
  }

  @override
  String get noticeFriendsNow => 'Теперь вы друзья. Начни разговор с фильма.';

  @override
  String noticePicked(String name, String film) {
    return '$name советует тебе «$film»';
  }

  @override
  String noticeSentTake(String name, String film) {
    return '$name делится с тобой мнением о фильме «$film»';
  }

  @override
  String noticeWatchedYours(String name, String film) {
    return '$name посмотрел(а) «$film» по твоему совету';
  }

  @override
  String noticeTheyFelt(String feeling) {
    return 'Впечатление: $feeling';
  }

  @override
  String noticeSaving(String name) {
    return '$name хранит твой совет на потом';
  }

  @override
  String noticeOnTheirList(String film) {
    return '«$film» теперь в списке «Буду смотреть».';
  }

  @override
  String noticeWroteAbout(String name, String film) {
    return '$name пишет о фильме «$film»';
  }

  @override
  String get noticeDoYouAgree => 'Этот фильм есть и у тебя. Что думаешь ты?';

  @override
  String noticeMadeList(String name, String list) {
    return '$name собирает список «$list»';
  }

  @override
  String noticeListSeen(String films, int seen) {
    return '$films. Из них знаешь $seen.';
  }

  @override
  String noticeOpinion(String name) {
    return '$name хочет знать твоё мнение';
  }

  @override
  String noticeAnsweredTake(int count, String who, String film) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who отвечают на твоё мнение о фильме «$film»',
      one: '$who отвечает на твоё мнение о фильме «$film»',
    );
    return '$_temp0';
  }

  @override
  String noticeAnsweredPost(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who отвечают на твой пост',
      one: '$who отвечает на твой пост',
    );
    return '$_temp0';
  }

  @override
  String noticeChangedMind(String name, String film) {
    return '$name теперь иначе смотрит на «$film»';
  }

  @override
  String noticeFairPoint(String name) {
    return '$name думает иначе, но твои доводы ценит';
  }

  @override
  String noticeReplied(String name) {
    return '$name отвечает тебе';
  }

  @override
  String noticeMentioned(String name) {
    return '$name упоминает тебя';
  }

  @override
  String noticeMentionedIn(String name, String list) {
    return '$name упоминает тебя в списке «$list»';
  }

  @override
  String noticeLikedTake(int count, String who, String film) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who ставят лайк твоему мнению о фильме «$film»',
      one: '$who ставит лайк твоему мнению о фильме «$film»',
    );
    return '$_temp0';
  }

  @override
  String noticeLikedPost(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who ставят лайк твоему посту',
      one: '$who ставит лайк твоему посту',
    );
    return '$_temp0';
  }

  @override
  String noticeLikedComment(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who ставят лайк твоему комментарию',
      one: '$who ставит лайк твоему комментарию',
    );
    return '$_temp0';
  }

  @override
  String noticeLikedList(int count, String who, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who ставят лайк списку «$list»',
      one: '$who ставит лайк списку «$list»',
    );
    return '$_temp0';
  }

  @override
  String noticeListComment(int count, String who, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who пишут о списке «$list»',
      one: '$who пишет о списке «$list»',
    );
    return '$_temp0';
  }

  @override
  String get noticeFirstAnswer => 'Первый ответ на твой вопрос';

  @override
  String get noticeTopicBusy => 'Твою тему обсуждают';

  @override
  String noticeAnswersToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ответа за день',
      many: '$count ответов за день',
      few: '$count ответа за день',
      one: '$count ответ за день',
    );
    return '$_temp0';
  }

  @override
  String noticePollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count голоса в твоём опросе',
      many: '$count голосов в твоём опросе',
      few: '$count голоса в твоём опросе',
      one: '$count голос в твоём опросе',
    );
    return '$_temp0';
  }

  @override
  String noticeLeads(String option, int percent) {
    return 'Впереди «$option»: $percent %';
  }

  @override
  String noticeTakeSaves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человека хранят твой пост',
      many: '$count человек хранят твой пост',
      few: '$count человека хранят твой пост',
      one: '$count человек хранит твой пост',
    );
    return '$_temp0';
  }

  @override
  String noticeListSaves(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человека хранят список «$list»',
      many: '$count человек хранят список «$list»',
      few: '$count человека хранят список «$list»',
      one: '$count человек хранит список «$list»',
    );
    return '$_temp0';
  }

  @override
  String get noticeComeBack => 'К нему хотят вернуться.';

  @override
  String get noticeNextFromYou => 'Следующий фильм они могут выбрать у тебя.';

  @override
  String noticeTakeTop(String film) {
    return 'Твоё мнение о фильме «$film» на первом месте';
  }

  @override
  String get noticeMostLiked => 'Его лайкают чаще всех.';

  @override
  String noticeFeltSame(String name, String film) {
    return 'У $name то же чувство: «$film»';
  }

  @override
  String noticeBothSaid(String feeling) {
    return 'Вы сказали одно и то же: $feeling.';
  }

  @override
  String noticeYouLoved(String film, String name) {
    return 'Ты в восторге от «$film». $name — нет.';
  }

  @override
  String noticeTheyLoved(String name, String film) {
    return '$name в восторге от «$film». Ты — нет.';
  }

  @override
  String get noticeExplain => 'Кому-то придётся объясниться.';

  @override
  String noticeJustWatched(String name, String film) {
    return '$name только что посмотрел(а) «$film»';
  }

  @override
  String get noticeAskThem => 'Этот фильм ты знаешь. Спроси о впечатлениях.';

  @override
  String noticeFriendsWatched(int count, String film) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count друга посмотрели «$film» на этой неделе',
      many: '$count друзей посмотрели «$film» на этой неделе',
      few: '$count друга посмотрели «$film» на этой неделе',
      one: '$count друг посмотрел «$film» на этой неделе',
    );
    return '$_temp0';
  }

  @override
  String get noticeNotYou => 'Остаёшься только ты.';

  @override
  String noticeWatchedFromList(String name, String film) {
    return '$name посмотрел(а) «$film» из твоего списка';
  }

  @override
  String noticeFilmMatch(String who, String film) {
    return 'Ты и $who хотите посмотреть «$film»';
  }

  @override
  String get noticeMovieNight => 'Устроим киновечер?';

  @override
  String noticeFilmBusy(String film) {
    return 'Сейчас обсуждают «$film»';
  }

  @override
  String noticeLastHour(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ответа за час',
      many: '$count ответов за час',
      few: '$count ответа за час',
      one: '$count ответ за час',
    );
    return '$_temp0';
  }

  @override
  String noticeChallenge(String name, String title) {
    return '$name бросает тебе вызов: «$title»';
  }

  @override
  String noticeWaiting(String name) {
    return '$name ждёт тебя';
  }

  @override
  String noticeTookChallenge(String name) {
    return '$name принимает твой вызов';
  }

  @override
  String noticePassed(String name) {
    return '$name тебя обгоняет';
  }

  @override
  String get noticeOneLeft => 'Остался один фильм';

  @override
  String noticeFinishWith(String title, String film) {
    return 'Заверши «$title»: остался «$film».';
  }

  @override
  String noticeFinished(String name, String title) {
    return '$name проходит «$title» до конца';
  }

  @override
  String noticeToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Тебе осталось $count фильма.',
      many: 'Тебе осталось $count фильмов.',
      few: 'Тебе осталось $count фильма.',
      one: 'Тебе остался $count фильм.',
    );
    return '$_temp0';
  }

  @override
  String get noticeLastOne => 'Все уже закончили, кроме тебя';

  @override
  String noticeKeepSeat(String title) {
    return '«$title». Место для тебя держат.';
  }

  @override
  String noticeYouFinished(String title) {
    return '«$title»: пройдено до конца';
  }

  @override
  String get noticeBucketFull => 'Твоё ведро полное!';

  @override
  String noticeShowOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня подряд.',
      many: '$count дней подряд.',
      few: '$count дня подряд.',
      one: '$count день подряд.',
    );
    return '$_temp0 Покажи всем.';
  }

  @override
  String noticeWhy(String feeling) {
    return 'Твоё чувство: $feeling. Почему?';
  }

  @override
  String noticeStillFresh(String film) {
    return '«$film» ещё свеж в памяти.';
  }

  @override
  String noticeWaits(String film) {
    return '«$film» всё ещё ждёт тебя';
  }

  @override
  String noticeWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count недели',
      many: '$count недель',
      few: '$count недели',
      one: '$count неделю',
    );
    return 'В списке «Буду смотреть» уже $_temp0.';
  }

  @override
  String noticeOnService(String film, String service) {
    return '«$film» теперь на $service';
  }

  @override
  String get noticeItsOnYours => 'Он в твоём списке «Буду смотреть».';

  @override
  String noticeOut(String film) {
    return '«$film» уже вышел';
  }

  @override
  String get noticeWaitedFor => 'Ты ждёшь этот фильм.';

  @override
  String noticeYearAgo(String film) {
    return 'Год назад был «$film»';
  }

  @override
  String noticeStillTrue(String feeling) {
    return 'Твоё чувство тогда: $feeling. А сейчас?';
  }

  @override
  String get noticeSeeAgain => 'Пересмотрим?';

  @override
  String noticeFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Уже $count фильма',
      many: 'Уже $count фильмов',
      few: 'Уже $count фильма',
      one: 'Уже $count фильм',
    );
    return '$_temp0';
  }

  @override
  String noticeNumberWas(int count, String film) {
    return 'Номер $count — «$film».';
  }

  @override
  String noticeTopThree(int rank) {
    return 'На прошлой неделе ты — номер $rank';
  }

  @override
  String get noticeAmongLiked => 'Твои мнения — среди самых любимых.';

  @override
  String get noticeWeek => 'Твоя неделя в кино';

  @override
  String noticeWeekMostly(String films, String feeling) {
    return '$films, чаще всего — $feeling.';
  }

  @override
  String noticeClosest(String name) {
    return 'Ближе всех к тебе: $name.';
  }

  @override
  String noticeFriendsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Друзья посмотрели $count фильма',
      many: 'Друзья посмотрели $count фильмов',
      few: 'Друзья посмотрели $count фильма',
      one: 'Друзья посмотрели $count фильм',
    );
    return '$_temp0';
  }

  @override
  String get noticeWhileAway => 'Пока тебя не было.';

  @override
  String noticeCameUp(String film, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раза',
      many: '$count раз',
      few: '$count раза',
      one: '$count раз',
    );
    return '«$film» встречается $_temp0.';
  }

  @override
  String get noticeBetterTogether => 'С друзьями кино лучше';

  @override
  String get noticeTrust => 'Найди того, чьему вкусу доверяешь.';

  @override
  String get noticeEditClosing => 'Последний час, чтобы изменить мнение';

  @override
  String noticeStaysAsIs(String film) {
    return 'О фильме «$film». Потом текст не изменить.';
  }

  @override
  String noticeMinutesLeft(int count) {
    return 'ещё $count мин';
  }

  @override
  String get noticePassword => 'Твой пароль изменён';

  @override
  String get noticeSecure => 'Это не ты? Защити аккаунт.';

  @override
  String get noticeEmail => 'Твоя почта изменена';

  @override
  String noticeEmailNow(String email) {
    return 'Теперь это $email. Это не ты?';
  }

  @override
  String get noticeAddToWatch => 'Буду смотреть';

  @override
  String get noticeOnToWatch => 'В «Буду смотреть»';

  @override
  String noticeKeptTold(String name) {
    return 'В «Буду смотреть». $name знает.';
  }

  @override
  String get noticeRead => 'Читать';

  @override
  String get noticeAsk => 'Спросить';

  @override
  String get noticeTalk => 'Обсудить';

  @override
  String get noticeSeeList => 'Открыть список';

  @override
  String get noticeAnswer => 'Ответить';

  @override
  String get noticeJoinIn => 'Присоединиться';

  @override
  String get noticeSeeResult => 'Посмотреть итог';

  @override
  String get noticePlan => 'Выбрать вечер';

  @override
  String get noticeWatchNext => 'К следующему фильму';

  @override
  String get noticeSeeRace => 'Смотреть гонку';

  @override
  String get noticeCatchUp => 'Догнать';

  @override
  String get noticeCongratulate => 'Поздравить';

  @override
  String get noticeSeeIt => 'Посмотреть';

  @override
  String get noticeStartAgain => 'Начать заново';

  @override
  String get noticeSaveBucket => 'Спасти';

  @override
  String get noticeSeeFilm => 'Открыть фильм';

  @override
  String get noticeSeeStats => 'Смотреть статистику';

  @override
  String get noticeSeeBoard => 'Открыть рейтинг';

  @override
  String get noticeNotMe => 'Это не я';

  @override
  String get noticeYouReplied => 'Ответ отправлен';

  @override
  String get noticeYouAreIn => 'Ты участвуешь';

  @override
  String noticeDraftAsk(String film) {
    return 'Как тебе «$film»?';
  }

  @override
  String noticeDraftNight(String film) {
    return 'Посмотрим «$film»? В какой вечер тебе удобно?';
  }

  @override
  String noticeDraftWellDone(String title) {
    return 'Поздравляю с «$title»!';
  }

  @override
  String get noticeTabAnswers => 'Ответы';

  @override
  String get noticeTabYou => 'Ты';

  @override
  String get noticeFewer => 'Меньше такого';

  @override
  String noticeQuietNow(String part) {
    return '$part: теперь без сигналов';
  }

  @override
  String get noticeSettingsHint =>
      'Выключенное остаётся в списке, но без цифр и баннеров.';

  @override
  String get noticeSetFriends => 'Друзья и советы';

  @override
  String get noticeSetAnswers => 'Ответы и лайки';

  @override
  String get noticeSetCommon => 'Общие фильмы';

  @override
  String get noticeSetChats => 'Чаты';

  @override
  String get noticeSetMe => 'Попкорн, напоминания и итоги';

  @override
  String get noticeSetMatch => 'Когда вы хотите посмотреть один фильм';

  @override
  String get noticeSetMatchBody =>
      'Сообщит тебе и другу, когда один фильм есть в обоих списках. Только если друг тоже это включит.';

  @override
  String get noticeSafetyNote => 'Безопасность аккаунта включена всегда.';

  @override
  String noticeNewMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count новых сообщения',
      many: '$count новых сообщений',
      few: '$count новых сообщения',
      one: '$count новое сообщение',
    );
    return '$_temp0';
  }

  @override
  String noticeAddedYou(String name, String group) {
    return '$name добавляет тебя в «$group»';
  }

  @override
  String get noticeSayHello => 'Поздороваться';

  @override
  String noticeChoosing(String group) {
    return '«$group» выбирает';
  }

  @override
  String get noticeVote => 'Голосовать';

  @override
  String noticeReacted(String name) {
    return '$name реагирует на твоё сообщение';
  }

  @override
  String noticeShouldStay(String group) {
    return 'Оставить «$group»?';
  }

  @override
  String get noticeOwnerLeaves => 'Владелец хочет уйти. У тебя 24 часа.';

  @override
  String noticeWhoOwns(String group) {
    return 'Кому передать «$group»?';
  }

  @override
  String get noticeGroupStays => 'Группа остаётся. Выбери, кто будет главным.';

  @override
  String noticeGroupYours(String group) {
    return '«$group» теперь в твоих руках';
  }

  @override
  String get noticeHourToVote => 'Остался час на голосование';

  @override
  String get topicEditTitle => 'Изменить тему';

  @override
  String get commentEditTitle => 'Изменить комментарий';

  @override
  String get editSaved => 'Изменения сохранены.';

  @override
  String get commentDeleteTitle => 'Удалить этот комментарий?';

  @override
  String get commentDeleteBody => 'Он исчезнет для всех вместе с ответами.';

  @override
  String get commentDeleted => 'Комментарий удалён.';

  @override
  String get composerCover => 'Фильм или человек';

  @override
  String get composerOptional => 'Необязательно';

  @override
  String get composerRemoveCover => 'Убрать';

  @override
  String composerRemoveChoice(int number) {
    return 'Убрать вариант $number';
  }

  @override
  String get commentDeleteAlone => 'Он исчезнет для всех.';

  @override
  String get editDiscardBody => 'Всё останется как было.';

  @override
  String get editDropped => 'Изменения отменены.';

  @override
  String get takeDiscardTitle => 'Удалить черновик?';
}
