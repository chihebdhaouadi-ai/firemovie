// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get listStepFilms => '영화';

  @override
  String get listStepName => '이름';

  @override
  String get listFilmsLead => '리스트에 무엇을 담을까요?';

  @override
  String get listFilmsSub => '영화를 검색해 추가하세요. 이 순서대로 보여요.';

  @override
  String get listSearchPrompt => '영화를 검색해 추가하세요';

  @override
  String get listSearchMore => '영화를 더 찾거나 리스트 이름을 정하세요';

  @override
  String get listDragToReorder => '끌어서 순서 바꾸기';

  @override
  String get listNameLead => '리스트 이름 정하기';

  @override
  String get listNameSub => '알아보기 쉬운 짧은 이름이 좋아요.';

  @override
  String get listEditFilms => '영화 편집';

  @override
  String get listMissingFilms => '영화를 한 편 이상 추가하세요';

  @override
  String get listMissingName => '게시하려면 리스트 이름을 정하세요';

  @override
  String get listPreviewUntitled => '이름 없는 리스트';

  @override
  String get listDiscardTitle => '이 리스트를 버릴까요?';

  @override
  String get listDiscardEditTitle => '변경 내용을 버릴까요?';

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
  String get createStepFilm => '영화';

  @override
  String get createStepWrite => '쓰기';

  @override
  String get createStepStyle => '확인';

  @override
  String get createFilmLead => '어떤 영화 이야기인가요?';

  @override
  String get createFilmSub => '모든 게시물은 영화나 사진에 대한 글이에요. 투표는 따로 만들 수 있어요.';

  @override
  String get createStartPoll => '투표 만들기';

  @override
  String get createWriteSub => '형식을 고르고 써 보세요.';

  @override
  String get createWritePollSub => '질문 하나와 선택지 2~4개를 만드세요.';

  @override
  String get createStyleLead => '마무리';

  @override
  String get createStyleSub => '스포일러를 가리고 게시물을 확인하세요.';

  @override
  String get createSpoilerOnHint => '누르기 전까지 흐리게 보여요.';

  @override
  String get createSpoilerOffHint => '모두에게 바로 보여요.';

  @override
  String get createLivePreview => '미리보기';

  @override
  String get createSummaryNoFilm => '영화 없음: 투표';

  @override
  String get createSummarySpoiler => '스포일러 경고 뒤에 숨김';

  @override
  String get createSummaryVisible => '모두에게 바로 보임';

  @override
  String get createMissingFilm => '계속하려면 영화를 고르세요';

  @override
  String get createMissingPhoto => '계속하려면 사진을 고르세요';

  @override
  String get createMissingText => '계속하려면 내용을 쓰세요';

  @override
  String get createMissingScene => '계속하려면 장면 이름을 쓰세요';

  @override
  String get createMissingFeeling => '어떤 느낌이었는지 고르세요';

  @override
  String get createMissingOptions => '선택지를 두 개 이상 추가하세요';

  @override
  String get createBack => '뒤로';

  @override
  String get createDiscardTitle => '이 게시물을 버릴까요?';

  @override
  String get createDiscardBody => '작성한 내용은 저장되지 않아요.';

  @override
  String get createDiscard => '버리기';

  @override
  String get createKeepEditing => '계속 편집';

  @override
  String get createPosted => '게시했어요';

  @override
  String createStepOf(int number, int total, String name) {
    return '$number/$total단계: $name';
  }

  @override
  String homePointsLabel(int points) {
    return '$points Points';
  }

  @override
  String get homeTop5Title => '좋아하는 영화';

  @override
  String get homeTop5AddLabel => '톱 5에 영화 추가';

  @override
  String get homeCollectionsTitle => '컬렉션';

  @override
  String get homeTabYou => '나';

  @override
  String get homeTabFriends => '친구';

  @override
  String get homeTabExplore => '둘러보기';

  @override
  String get homeTabFilms => 'Films';

  @override
  String get homePopularTakesTitle => '인기 감상';

  @override
  String get homeTrendingTopicsTitle => '화제의 토픽';

  @override
  String get homeTrendingEmpty => '이번 주에는 아직 질문이나 토론이 없어요.';

  @override
  String get homeLatestArticlesTitle => '최신 기사';

  @override
  String get homeUpcomingThisMonthTitle => '개봉 예정작';

  @override
  String upcomingNotOutYet(String title, String date) {
    return '$title은(는) 아직 개봉 전이에요. 개봉일은 $date이에요.';
  }

  @override
  String get homePopularThisWeekTitle => '인기 영화';

  @override
  String get homeFriendsFilmsTitle => '친구들에게 인기';

  @override
  String get homeFriendsReviewsTitle => '친구들의 최신 감상';

  @override
  String get homeMyTakesTitle => '내 감상';

  @override
  String get homeComingSoon => '곧 공개';

  @override
  String get homeInboxTitle => '메시지';

  @override
  String get homeInboxSoonTitle => '준비 중';

  @override
  String get homeInboxSoonBody => '친구들과의 메시지가 곧 여기에 표시돼요.';

  @override
  String get homeFriendsReviewsEmpty => '친구들이 아직 감상을 올리지 않았어요.';

  @override
  String get homeMyTakesEmpty => '아직 올린 감상이 없어요.';

  @override
  String get homeUnderConstruction => 'This section is under construction.';

  @override
  String get exploreSkipStamp => 'SKIP';

  @override
  String get exploreOpenStamp => 'OPEN';

  @override
  String get exploreCaughtUp => '모두 확인했어요';

  @override
  String get exploreReviewButton => 'Take';

  @override
  String get exploreSubtitle =>
      'Discover takes, conversations and questions about films.';

  @override
  String get createSceneMovieHint =>
      'Your scene appears in that movie\'s discussion.';

  @override
  String get createPollQuestionHint => '무엇을 묻고 싶나요?';

  @override
  String get exploreFilterAll => '전체';

  @override
  String get exploreFilterConversations => 'Conversations';

  @override
  String get exploreFilterPolls => '투표';

  @override
  String get exploreFilterScenes => '장면';

  @override
  String get exploreFilterQuestions => '질문';

  @override
  String get exploreFilterReviews => '감상';

  @override
  String get exploreSpoilerReveal => '눌러서 보기';

  @override
  String get topicTagPoll => '투표';

  @override
  String get topicTagScene => '장면';

  @override
  String get topicSpoilerLabel => '스포일러 포함';

  @override
  String get pollVoteHint => '선택지를 눌러 투표하세요';

  @override
  String get pollChangeVoteHint => 'Tap another option to change your vote';

  @override
  String pollVoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count표',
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
  String get createWritePollTitle => '투표 질문 쓰기';

  @override
  String get createPollOptionsTitle => '선택지 추가';

  @override
  String get createPollOptionsHint => '선택지를 2~4개 만드세요. 한 사람이 하나만 골라요.';

  @override
  String createPollOptionLabel(int number) {
    return '선택지 $number';
  }

  @override
  String get createPollAddOption => '선택지 추가';

  @override
  String get createPollRemoveOption => '선택지 삭제';

  @override
  String get createSceneTitle => '장면 설명하기';

  @override
  String get createSceneNameLabel => '장면';

  @override
  String get createSceneNameHint => '취조실';

  @override
  String get createSceneTimecodeLabel => '시간 (선택)';

  @override
  String get createSceneTimecodeHint => '1시간 12분';

  @override
  String get createSceneExplainLabel => '왜 좋은 장면인가요';

  @override
  String get createSceneExplainHint => '이 순간이 특별한 이유를 써 보세요';

  @override
  String exploreRepliesButton(int count) {
    return 'View all $count replies';
  }

  @override
  String exploreViewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '답글 $count개 모두 보기',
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
      other: '답글 $count개',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoRepliesYet => '아직 답글이 없어요';

  @override
  String get exploreBeFirstRespond => '첫 답글을 남겨 보세요';

  @override
  String exploreReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '답글 $count개',
      zero: '답글',
    );
    return '$_temp0';
  }

  @override
  String get exploreSortTop => '인기순';

  @override
  String get exploreSortNewest => '최신순';

  @override
  String get exploreWriteReply => '답글 쓰기…';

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
  String get exploreThanksVoting => '투표해 주셔서 고마워요';

  @override
  String get exploreJoinConversation => 'Join the conversation';

  @override
  String get homeCollectionsResizeLabel => 'Resize collections';

  @override
  String get homeFeedTitle => 'Takes From Your Collections';

  @override
  String get homeFeedEmpty => '컬렉션에 있는 영화의 감상이 아직 없어요.';

  @override
  String get homeFeedShowAsRow => 'Show as row';

  @override
  String get homeFeedShowAsColumn => 'Show as column';

  @override
  String get homeQuickActionsLabel => 'Quick actions';

  @override
  String get homeQuickActionSearch => '검색';

  @override
  String get homeQuickActionAddFilm => 'Add film';

  @override
  String get homeWatchedTitle => '본 영화';

  @override
  String get homeWatchlistTitle => '볼 영화';

  @override
  String get homePopularTitle => '친구들에게 인기';

  @override
  String homeFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '영화 $count편',
    );
    return '$_temp0';
  }

  @override
  String homeAddTileLabel(String section) {
    return '$section에 추가';
  }

  @override
  String homeFilmTileSemantics(String title, String section) {
    return '$title, $section';
  }

  @override
  String homeRemoveFilm(String title) {
    return '$title 삭제';
  }

  @override
  String get homeSectionEmptyTitle => '아직 아무것도 없어요';

  @override
  String get homeSectionEmptyAction => '영화 추가';

  @override
  String get homeSectionErrorTitle => '리스트를 불러오지 못했어요';

  @override
  String get homeSectionErrorRetry => '다시 시도';

  @override
  String homeRemovedSnackbar(String title) {
    return 'Removed $title';
  }

  @override
  String get homeUndo => '실행 취소';

  @override
  String get homeTop5FullSnackbar => '톱 5가 가득 찼어요. 먼저 한 편을 빼세요.';

  @override
  String get homeGenericErrorSnackbar => '문제가 생겼어요. 다시 시도해 주세요.';

  @override
  String get findTitleTop5 => '톱 5에 추가';

  @override
  String get findTitleWatched => '본 영화에 추가';

  @override
  String get findTitleWatchlist => '볼 영화에 추가';

  @override
  String get findTitleSearch => 'Find a film';

  @override
  String get findBodySearch => 'All films';

  @override
  String get findSearchHint => '영화 제목…';

  @override
  String get findSearchClear => '검색어 지우기';

  @override
  String get findSearchSubmit => 'Search';

  @override
  String get findMinCharsTitle => '조금 더 입력하세요';

  @override
  String get findMinCharsBody => '두 글자 이상 입력하세요.';

  @override
  String get findLoadingTitle => 'Searching films…';

  @override
  String findEmptyTitle(String query) {
    return '“$query” 검색 결과가 없어요';
  }

  @override
  String get findEmptyTip1 => '맞춤법을 확인하거나 다른 제목으로 찾아보세요.';

  @override
  String get findEmptyTip2 => '더 짧은 단어나 감독 이름으로 찾아보세요.';

  @override
  String get findErrorTitle => '지금은 검색할 수 없어요';

  @override
  String get findErrorRetry => '다시 시도';

  @override
  String get findOfflineTitle => '오프라인 상태예요';

  @override
  String get findOfflineBody => '오프라인에서는 검색과 추가를 할 수 없어요.';

  @override
  String get findNoMoreResults => '검색 결과가 끝났어요';

  @override
  String get findLoadMore => '더 보기';

  @override
  String get findRecentTitle => '최근 검색';

  @override
  String get findRecentClear => '지우기';

  @override
  String get findRecentSwipeDelete => '최근 검색 삭제';

  @override
  String get findRecentEmpty => 'No recent searches yet.';

  @override
  String get findDirectedBy => '감독';

  @override
  String get findGenreChip => 'Genre';

  @override
  String get findAddToTop5 => '톱 5에 추가';

  @override
  String get findAddToWatched => '본 영화에 추가';

  @override
  String get findAddToWatchlist => '볼 영화에 추가';

  @override
  String findResultSemantics(
      String title, String year, String director, String action) {
    return '$title, $year, 감독 $director. $action';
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
    return '$target에 추가했어요';
  }

  @override
  String get findUndo => '실행 취소';

  @override
  String findRemovedSnackbar(String target) {
    return '$target에서 삭제했어요';
  }

  @override
  String get collectionToastRemovedLabel => '삭제했어요';

  @override
  String get findMovedToWatched => '본 영화로 옮겼어요';

  @override
  String findReplaceSlotTitle(String current) {
    return '$current을(를) 바꿀까요?';
  }

  @override
  String findReplaceSlotBody(String current, String replacement) {
    return '이 자리에는 $current이(가) 있어요. $replacement(으)로 바꿀까요?';
  }

  @override
  String get findReplace => '바꾸기';

  @override
  String get findCancel => '취소';

  @override
  String get findTop5FullTitle => '톱 5가 가득 찼어요';

  @override
  String get findTop5FullBody => 'Remove a film before adding to your Top 5.';

  @override
  String get findAlreadyWatchedTitle => '이미 본 영화예요';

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
  String get findGenericErrorTitle => '문제가 생겼어요';

  @override
  String get findGenericErrorBody => 'Please try again.';

  @override
  String get findDetailsErrorTitle => '영화를 불러오지 못했어요';

  @override
  String get findDetailsRetry => 'Retry';

  @override
  String get findDetailsCast => 'Cast';

  @override
  String get findDetailsOverview => '줄거리';

  @override
  String findDetailsRuntime(int minutes) {
    return '$minutes분';
  }

  @override
  String findDetailsVote(String value) {
    return '별 $value개';
  }

  @override
  String get findWatchNow => 'Watch now';

  @override
  String get findAttribution =>
      'Film data and posters via TMDB. Streaming availability via JustWatch.';

  @override
  String get overviewBack => '뒤로';

  @override
  String overviewRating(String value) {
    return '$value / 10';
  }

  @override
  String get overviewNoRating => 'No rating yet';

  @override
  String get overviewWhereToWatch => '어디서 볼 수 있나요?';

  @override
  String get overviewNoStreaming => '스트리밍 서비스를 찾지 못했어요';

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
  String get overviewActivityTitle => '친구 활동';

  @override
  String get overviewWantsToWatch => 'Wants to watch';

  @override
  String get overviewNoFriendActivity => '아직 친구 활동이 없어요.';

  @override
  String get overviewShowMore => '더 보기';

  @override
  String get overviewShowLess => '접기';

  @override
  String get overviewReviewsTitle => 'Takes';

  @override
  String get overviewAddReviewHint => 'Add a take...';

  @override
  String get overviewYourReview => 'Your Take';

  @override
  String get overviewFriendsReviews => '친구들의 감상';

  @override
  String get overviewPopularReviews => 'Popular Takes';

  @override
  String get overviewSeeAll => '모두 보기';

  @override
  String get reviewTrustedLabel => '신뢰받는 사람들의 평가';

  @override
  String reviewEveryoneTogether(String value) {
    return '모두의 평가: $value';
  }

  @override
  String get reviewMostFelt => '가장 많은 느낌:';

  @override
  String get reviewWhatIsTrusted => '“신뢰”란 무엇인가요?';

  @override
  String get reviewTrustedNote =>
      '다른 사람들이 설득력 있다고 인정하면 신뢰를 얻어요. 이런 표는 조금 더 크게 반영되어 결과가 공정해져요.';

  @override
  String get reviewReactionTitle => '어떤 느낌이었나요?';

  @override
  String get reviewReactionHint => '가장 가까운 것을 누르세요.';

  @override
  String get reviewReactionLoved => '정말 좋았어요';

  @override
  String get reviewReactionFeelGood => '기분 좋은';

  @override
  String get reviewReactionThrilling => '짜릿한';

  @override
  String get reviewReactionScary => '무서운';

  @override
  String get reviewReactionDisturbing => '불편한';

  @override
  String get reviewReactionBlewMind => '충격적인';

  @override
  String get reviewReactionMadeCry => '감동적인';

  @override
  String get reviewReactionMadeLaugh => '웃긴';

  @override
  String get reviewReactionBored => '지루한';

  @override
  String get reviewReactionDisappointed => '실망스러운';

  @override
  String get reviewReactionMadeThink => '생각하게 하는';

  @override
  String get reviewReactionMasterpiece => '걸작';

  @override
  String get reviewReactionTapToReact => '눌러서 반응하기';

  @override
  String get reviewReactionChange => '변경';

  @override
  String get reviewReactionPickOne => '하나 고르기';

  @override
  String get reviewReactionClose => '닫기';

  @override
  String get reviewWhyPrompt => '이유를 한 줄 남길까요? 선택 사항이에요.';

  @override
  String get reviewWhyHint => '무엇이 마음에 남았나요?';

  @override
  String get reviewShare => '공유';

  @override
  String get reviewNoThanks => '괜찮아요';

  @override
  String get reviewSharedThanks => '감상을 나눠 주셔서 고마워요!';

  @override
  String get reviewCountedThanks => '고마워요! 반응이 반영됐어요.';

  @override
  String get reviewReactionFailed => '반응을 저장하지 못했어요. 다시 시도하세요.';

  @override
  String get reviewSummaryFailed => '반응을 불러오지 못했어요.';

  @override
  String get reviewDetailTitle => '감상';

  @override
  String get reviewTakesTitle => '사람들의 이야기';

  @override
  String get reviewTakesHint => '다른 사람들의 짧은 감상이에요.';

  @override
  String get reviewMostHelpful => '가장 도움이 된 감상';

  @override
  String get sageNavUnread => '읽지 않은 메시지 있음';

  @override
  String get sageNavCloseMenu => 'Close menu';

  @override
  String get reviewWriterBadge => '작성자';

  @override
  String reviewCommentsButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '댓글 $count',
      zero: '댓글',
    );
    return '$_temp0';
  }

  @override
  String get reviewCommentHint => '댓글 추가';

  @override
  String get reviewSend => '보내기';

  @override
  String get reviewCommentsFailed => '댓글을 불러오지 못했어요.';

  @override
  String get reviewCommentFailed => '댓글을 올리지 못했어요. 다시 시도하세요.';

  @override
  String get reviewReply => '답글';

  @override
  String reviewReplyingTo(String name) {
    return '$name님에게 답글 쓰는 중';
  }

  @override
  String get reviewCancelReply => '답글 취소';

  @override
  String reviewShowReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '답글 $count개 보기',
    );
    return '$_temp0';
  }

  @override
  String get reviewViewAllReplies => '답글 모두 보기';

  @override
  String get reviewHideReplies => '답글 숨기기';

  @override
  String get reviewTimeJustNow => '방금';

  @override
  String reviewTimeMinutes(int count) {
    return '$count분 전';
  }

  @override
  String reviewTimeHours(int count) {
    return '$count시간 전';
  }

  @override
  String reviewTimeDays(int count) {
    return '$count일 전';
  }

  @override
  String get reviewVoteChangedMyMind => '생각이 바뀌었어요';

  @override
  String get reviewVoteWellArgued => 'Well argued';

  @override
  String get reviewVoteDisagreeFair => '동의하진 않지만 타당해요';

  @override
  String get reviewVoteFailed => '투표를 바꾸지 못했어요. 다시 시도하세요.';

  @override
  String get reviewTakeFailed => '게시하지 못했어요. 다시 시도하세요.';

  @override
  String get reviewTakesEmpty => '아직 감상이 없어요.';

  @override
  String get reviewTakesFailed => '감상을 불러오지 못했어요.';

  @override
  String get reviewRetry => '다시 시도';

  @override
  String overviewReviewBy(String name, String date) {
    return '$name님의 감상, $date';
  }

  @override
  String get homeOpenProfile => 'Open profile';

  @override
  String get profileBack => '뒤로';

  @override
  String get profileSearchTooltip => 'Search';

  @override
  String get profileMoreTooltip => '옵션 더 보기';

  @override
  String get profileLogout => '로그아웃';

  @override
  String get profileFollowers => '팔로워';

  @override
  String get profileFollowing => '팔로잉';

  @override
  String get profileBioHint => 'Edit your bio…';

  @override
  String get profileChat => '채팅';

  @override
  String get profileFollow => '팔로우';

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
  String get profileStatReviews => '감상';

  @override
  String profileTakesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '감상',
    );
    return '$_temp0';
  }

  @override
  String get profileBlockTitle => '이 사용자를 차단할까요?';

  @override
  String get profileBlockReasonHint => '이유…';

  @override
  String get profileBlockYes => '예';

  @override
  String get profileBlockNo => '아니요';

  @override
  String get profileErrorTitle => '프로필을 불러오지 못했어요.';

  @override
  String get profileRetry => '다시 시도';

  @override
  String get profileLanguageButton => 'Manage languages';

  @override
  String get profileLanguageDialogTitle => '앱 언어';

  @override
  String get profileLanguageSystem => '시스템 기본값';

  @override
  String get profileThemeButton => 'Appearance';

  @override
  String get profileThemeDialogTitle => '화면 모드';

  @override
  String get profileThemeSystem => '시스템 설정 따르기';

  @override
  String get profileThemeLight => '라이트';

  @override
  String get profileThemeDark => '다크';

  @override
  String onboardingStepCounter(int current, int total) {
    return '$current/$total단계';
  }

  @override
  String get onboardingContinue => '계속';

  @override
  String get onboardingSkip => '지금은 건너뛰기';

  @override
  String get onboardingSaveFailed => '저장하지 못했어요. 연결을 확인하고 다시 시도하세요.';

  @override
  String get onboardingTop5Title => '좋아하는 영화 5편을 고르세요';

  @override
  String get onboardingTop5Body => '좋아하는 영화가 프로필 맨 위에 보여요.';

  @override
  String onboardingTop5Progress(int count) {
    return '5편 중 $count편 선택';
  }

  @override
  String get profileNotificationsTooltip => 'Notifications';

  @override
  String get profileEditPhoto => '사진 편집';

  @override
  String get profileEditCover => '커버 편집';

  @override
  String get profileEditBio => '소개 편집';

  @override
  String get profileEditBioTitle => 'Edit your bio';

  @override
  String get profileSave => '저장';

  @override
  String get profileCancel => '취소';

  @override
  String get profileSaveFailed => '저장하지 못했어요. 다시 시도하세요.';

  @override
  String get profileNoConnections => '아직 아무도 없어요.';

  @override
  String get friendAdd => '팔로우';

  @override
  String get friendCancelRequest => '언팔로우';

  @override
  String get friendAccept => '맞팔로우';

  @override
  String get friendDecline => '삭제';

  @override
  String get friendFriends => '친구';

  @override
  String get friendRequestSent => '친구 요청을 보냈어요.';

  @override
  String get friendActionFailed => '변경하지 못했어요. 다시 시도하세요.';

  @override
  String get friendRequestGone => '더 이상 유효하지 않은 요청이에요.';

  @override
  String get friendAlreadyConnected => '이미 친구이거나 대기 중인 요청이 있어요.';

  @override
  String get searchPeopleTitle => '사람 찾기';

  @override
  String get searchPeopleResults => '결과';

  @override
  String get searchPeopleHint => '사용자 이름으로 검색';

  @override
  String get searchPeopleMinChars => '두 글자 이상 입력하세요.';

  @override
  String get searchPeopleEmpty => '사용자를 찾지 못했어요.';

  @override
  String get searchPeopleFailed => '지금은 검색할 수 없어요. 다시 시도하세요.';

  @override
  String get suggestMovieAction => '영화 추천하기';

  @override
  String get suggestionTitle => '영화 추천하기';

  @override
  String get suggestionSearchHint => '영화 제목 검색';

  @override
  String get suggestionSearchMinChars => '두 글자 이상 입력하세요.';

  @override
  String get suggestionSearchEmpty => '영화를 찾지 못했어요.';

  @override
  String get suggestionSearchFailed => '지금은 검색할 수 없어요. 다시 시도하세요.';

  @override
  String get suggestionMovieSection => '영화';

  @override
  String get suggestionPickMovie => '추천할 영화를 고르세요.';

  @override
  String get suggestionChangeMovie => '영화 변경';

  @override
  String get suggestionRecipientsSection => '받는 사람';

  @override
  String get suggestionSelectAll => '모두 선택';

  @override
  String get suggestionNoFriends => '추천을 보내려면 먼저 친구를 추가하세요.';

  @override
  String get suggestionFriendsFailed => '친구를 불러오지 못했어요.';

  @override
  String get suggestionCommentHint => '댓글 추가 (선택)';

  @override
  String get suggestionSend => '추천 보내기';

  @override
  String get suggestionSent => '추천을 보냈어요.';

  @override
  String get suggestionFailed => '추천을 보내지 못했어요. 다시 시도하세요.';

  @override
  String get suggestionNotFriends => '친구에게만 영화를 추천할 수 있어요. 선택을 바꾸고 다시 시도하세요.';

  @override
  String get notificationsTitle => '알림';

  @override
  String get notificationsFailed => '알림을 불러오지 못했어요.';

  @override
  String notificationFriendRequest(String name) {
    return '$name님이 팔로우했어요';
  }

  @override
  String notificationFriendAccepted(String name) {
    return '$name님이 맞팔로우했어요';
  }

  @override
  String get angelBirdQuestion => '톱 5 영화로 토론해 볼까요? BFilm 사람들이 의견을 듣고 싶어 해요.';

  @override
  String get angelBirdYes => '네, 토론할래요';

  @override
  String get angelBirdNotNow => '나중에';

  @override
  String get angelBirdPickFilm => '토론할 영화 고르기';

  @override
  String get angelBirdEmptyTop5 => '톱 5가 비어 있어요. 토론하려면 영화 다섯 편을 추가하세요.';

  @override
  String get angelBirdLoadFailed => '톱 5를 불러오지 못했어요.';

  @override
  String get angelBirdRetry => '다시 시도';

  @override
  String get angelBirdReviewQuestion => '이 감상으로 토론을 열까요? 대화에서 상대를 고르세요.';

  @override
  String get angelBirdPickPerson => '누구와 토론할까요?';

  @override
  String get angelBirdNoPeople => '아직 토론할 사람이 없어요. 댓글이 달리기를 기다려 보세요.';

  @override
  String get angelBirdPeopleFailed => '이 감상의 참여자를 불러오지 못했어요.';

  @override
  String debateWaitingTitle(String name) {
    return '$name님을 기다리는 중';
  }

  @override
  String debateWaitingBody(String name) {
    return '초대를 보냈어요. $name님이 수락하면 토론이 시작돼요.';
  }

  @override
  String debateDeclined(String name) {
    return '$name님은 지금 토론할 수 없어요. 다른 사람을 초대해 보세요.';
  }

  @override
  String get debateInviteFailed => '초대를 보내지 못했어요. 다시 시도하세요.';

  @override
  String get debateLoadFailed => '질문을 불러오지 못했어요. 다시 시도하세요.';

  @override
  String get debateSubmitFailed => '답변을 보내지 못했어요. 다시 시도하세요.';

  @override
  String get debateRetry => '다시 시도';

  @override
  String get debateCancel => '취소';

  @override
  String get debateDone => '완료';

  @override
  String debateVsTitle(String name) {
    return '나 대 $name님';
  }

  @override
  String debateQuestionCounter(int current, int total) {
    return '질문 $current/$total';
  }

  @override
  String get debateResultWon => '토론에서 이겼어요!';

  @override
  String debateResultLost(String name) {
    return '이번 라운드는 $name님이 이겼어요.';
  }

  @override
  String get debateResultTied => '비겼어요.';

  @override
  String debateScoreLine(int mine, String name, int theirs) {
    return '나 $mine · $name $theirs';
  }

  @override
  String debateSagePointsWon(int points) {
    return '+$points BFilm 포인트';
  }

  @override
  String debateSagePointsLost(int points, String name) {
    return '$points BFilm 포인트가 $name님에게 갔어요.';
  }

  @override
  String get authSignIn => '로그인';

  @override
  String get authEmail => '이메일';

  @override
  String get authPassword => '비밀번호';

  @override
  String get authForgotPassword => '비밀번호를 잊으셨나요?';

  @override
  String get authNoAccountPrompt => '계정이 없나요?';

  @override
  String get authSignUp => '가입하기';

  @override
  String get authCreateAccount => '계정 만들기';

  @override
  String get authUsername => '사용자 이름';

  @override
  String get authHaveAccountPrompt => '이미 계정이 있나요?';

  @override
  String get authEmailRequired => '이메일을 입력하세요';

  @override
  String get authEmailInvalid => '올바른 이메일을 입력하세요';

  @override
  String get authPasswordRequired => '비밀번호를 입력하세요';

  @override
  String get authPasswordTooShort => '비밀번호는 6자 이상이어야 해요';

  @override
  String get authUsernameRequired => '사용자 이름을 입력하세요';

  @override
  String get authUsernameTooShort => '사용자 이름은 6자 이상이어야 해요';

  @override
  String get authHidePassword => '비밀번호 숨기기';

  @override
  String get authShowPassword => '비밀번호 표시';

  @override
  String get authOr => '또는';

  @override
  String get authContinueWithApple => 'Apple로 계속하기';

  @override
  String get authContinueWithGoogle => 'Google로 계속하기';

  @override
  String get authContinueWithReddit => 'Reddit으로 계속하기';

  @override
  String get authWelcomeBack => '다시 만나 반가워요';

  @override
  String get authSignInSubtitle => '로그인하고 이어서 이용하세요.';

  @override
  String get authCreateAccountSubtitle => '커뮤니티에 참여해 감상을 나눠 보세요.';

  @override
  String get authMinLengthHint => '6자 이상';

  @override
  String get authErrorInvalidCredentials => '이메일이나 비밀번호가 맞지 않아요. 다시 시도하세요.';

  @override
  String get authErrorRegisterFailed => '계정을 만들지 못했어요. 다시 시도하세요.';

  @override
  String get authErrorNetwork => '서버에 연결할 수 없어요. 연결을 확인하고 다시 시도하세요.';

  @override
  String get authCaptchaPrompt => '계속하려면 사람인지 확인해 주세요.';

  @override
  String get authErrorCaptcha => '보안 확인을 하지 못했어요. 연결을 확인하고 다시 시도하세요.';

  @override
  String get authErrorGoogle => 'Google로 로그인하지 못했어요. 다시 시도하세요.';

  @override
  String get authErrorWrongPassword => '비밀번호가 틀렸어요. 다시 시도하세요.';

  @override
  String get authConnectGoogleTitle => 'Google 연결';

  @override
  String get authConnectGoogleBody =>
      '이 이메일로 만든 BFilm 계정이 이미 있어요. 비밀번호를 한 번 입력하면 앞으로 Google로 로그인할 수 있어요.';

  @override
  String get authConnectGoogleAction => '연결';

  @override
  String get appWindowTitle => 'BFilm';

  @override
  String get navHome => '홈';

  @override
  String get navProfile => '프로필';

  @override
  String get navChallenges => '챌린지';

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
    return '$name님의 프로필 열기';
  }

  @override
  String get authPromoLabel => 'BFilm에서 할 수 있는 일';

  @override
  String get authPromoPause => '애니메이션 일시정지';

  @override
  String get authPromoPlay => '애니메이션 재생';

  @override
  String get authPromoTop5 => '톱 5 만들기';

  @override
  String get authPromoTop5Body => '좋아하는 영화 다섯 편을 고르세요. 프로필 맨 위에 보여요.';

  @override
  String get authPromoCollections => '모든 영화를 제자리에';

  @override
  String get authPromoCollectionsBody => '보고 싶은 영화를 저장하세요. 보고 나면 본 영화로 옮겨져요.';

  @override
  String get authPromoChallenge => '친구와 챌린지 겨루기';

  @override
  String get authPromoChallengeBody => '영화를 골라 친구를 초대하거나 모두에게 공개하세요.';

  @override
  String get authPromoTake => '방금 봤나요? 감상을 남기세요';

  @override
  String get authPromoTakeBody => '마음에 남은 것과 느낀 점을 말해 보세요.';

  @override
  String get authPromoChat => '함께 이야기하세요';

  @override
  String get authPromoChatBody => '친구나 그룹에 메시지를 보내고 감상과 토픽을 공유하세요.';

  @override
  String get authSlideshowPause => '사진 일시정지';

  @override
  String get authSlideshowPlay => '사진 재생';

  @override
  String get findActionAdd => '추가';

  @override
  String get findActionAdded => '추가됨';

  @override
  String get reviewTranslate => '번역';

  @override
  String get reviewShowOriginal => '원문 보기';

  @override
  String get reviewTranslateFailed => '지금은 번역할 수 없어요.';

  @override
  String reviewQuote(String body) {
    return '“$body”';
  }

  @override
  String get exploreCreateButton => 'Create';

  @override
  String get topicCreateTitle => 'Create topic';

  @override
  String get createPostTitle => '게시물 만들기';

  @override
  String get createYou => '나';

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
  String get topicSearchHint => '영화 검색';

  @override
  String get topicNoResults => '영화를 찾지 못했어요';

  @override
  String get topicChangeMovie => '변경';

  @override
  String get topicTypeLabel => 'Type';

  @override
  String get topicTagReview => '감상';

  @override
  String get topicTagQuestion => '질문';

  @override
  String get topicTagDiscussion => '토론';

  @override
  String get topicReviewHint =>
      'Takes are about one movie and need how it made you feel.';

  @override
  String get topicBodyHint => '감상, 질문, 토론을 써 보세요';

  @override
  String get topicPostButton => '게시';

  @override
  String get topicPostFailed => '게시하지 못했어요. 다시 시도하세요.';

  @override
  String get topicSearchFailed => '검색하지 못했어요. 다시 시도하세요.';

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
  String get createWriteReviewTitle => '감상 쓰기';

  @override
  String get createWriteQuestionTitle => '질문 쓰기';

  @override
  String get createWriteDiscussionTitle => '토론 시작하기';

  @override
  String get createReviewMovieTitle => 'Which movie is it about?';

  @override
  String get createReviewMovieHint =>
      'Your take appears on that movie\'s page.';

  @override
  String get createFeelTitle => '어떤 느낌이었나요?';

  @override
  String get createFeelHint => '반응을 하나 고르세요. 감상과 함께 보여요.';

  @override
  String get createSubjectTitle => '무엇에 대한 글인가요?';

  @override
  String get createSubjectMovie => '영화';

  @override
  String get createSubjectPhoto => '사진';

  @override
  String get createAddPhoto => '사진 고르기';

  @override
  String get createChangePhoto => '사진 변경';

  @override
  String get createPhotoFailed => '사진을 열지 못했어요. 다시 시도하세요.';

  @override
  String get createNext => '다음';

  @override
  String get leaderboardTabLabel => '순위표';

  @override
  String get leaderboardTitle => '최고의 비평가';

  @override
  String get leaderboardSubtitle => '감상에 달린 반응 순';

  @override
  String get leaderboardHowItWorks => '이용 방법';

  @override
  String get leaderboardPeriodWeek => '이번 주';

  @override
  String get leaderboardPeriodMonth => '이번 달';

  @override
  String get leaderboardPeriodAll => '전체 기간';

  @override
  String get leaderboardReactionsLabel => 'reactions';

  @override
  String leaderboardReactionsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '반응',
    );
    return '$_temp0';
  }

  @override
  String leaderboardReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '감상 $count개',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardYouSuffix => '(나)';

  @override
  String get leaderboardEmpty => '이 기간에는 아직 반응이 없어요.';

  @override
  String get leaderboardLoadFailed => '순위표를 불러오지 못했어요.';

  @override
  String get leaderboardRetry => '다시 시도';

  @override
  String get howRankingTitle => '순위는 이렇게 정해져요';

  @override
  String get howStep1Title => '감상 쓰기';

  @override
  String get howStep1Body => '어떤 영화든 감상을 나눠 보세요. 둘러보기와 친구에 보여요.';

  @override
  String get howStep2Title => '반응 모으기';

  @override
  String get howStep2Body => '사람들이 감상에 반응해요. 반응 하나가 1점이에요.';

  @override
  String get howStep3Title => '순위 올리기';

  @override
  String get howStep3Body => '기간 동안 반응을 가장 많이 받은 사람이 시상대에 올라요.';

  @override
  String get howNoteReset => '이번 주 순위는 월요일 0시에 새로 시작해요. 이번 달과 전체 기간은 계속 쌓여요.';

  @override
  String get howNoteOncePerReview =>
      '감상 하나에 한 사람이 한 번 반응할 수 있어요. 내 감상에 한 반응은 세지 않아요.';

  @override
  String get howNoteTie => '동점이면 그 점수에 먼저 도달한 사람이 앞서요.';

  @override
  String get badgeWellArguedTitle => '설득력 있어요';

  @override
  String get badgeChangedMindTitle => '생각이 바뀌었어요';

  @override
  String get badgeDisagreeTitle => '동의하진 않지만 타당해요';

  @override
  String get profileStatComments => '댓글';

  @override
  String get profileStatReactions => '반응';

  @override
  String get topicDetailTitle => 'Topic';

  @override
  String topicCommentsHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '댓글 $count개',
      zero: '아직 댓글이 없어요',
    );
    return '$_temp0';
  }

  @override
  String get topicAboutFilm => '이 영화에 대해';

  @override
  String get topicBeFirst => '첫 답변을 남겨 보세요.';

  @override
  String get authClose => '닫기';

  @override
  String get authReasonSearch => '로그인하고 영화를 검색하고 추가하세요';

  @override
  String get authReasonProfile => '로그인하고 프로필을 여세요';

  @override
  String get authReasonChallenges => '로그인하고 챌린지에 참여하세요';

  @override
  String get authReasonExplore => '로그인하고 감상과 토픽을 둘러보세요';

  @override
  String get authReasonNotifications => '로그인하고 알림을 확인하세요';

  @override
  String get authReasonFilm => '로그인하고 영화 정보를 여세요';

  @override
  String get authReasonHome => '로그인하고 내 영화, 친구, 감상을 보세요';

  @override
  String get authGuestPromptTitle => '로그인하고 내 영화와 친구를 보세요';

  @override
  String get authGuestPromptBody =>
      '개봉 예정작과 소식은 누구나 볼 수 있어요. 로그인하고 리스트를 만들어 대화에 참여하세요.';

  @override
  String get browseSectionDiscover => '발견';

  @override
  String get browseTopTakes => '감상 톱 100';

  @override
  String get browsePopularFilms => '가장 인기 있는 영화';

  @override
  String get browseByYear => '연도별로 찾기';

  @override
  String get browseByStreaming => '스트리밍 서비스별로 찾기';

  @override
  String get browseSectionTopics => '가장 인기 있는 토픽';

  @override
  String get browsePolls => '투표';

  @override
  String get browseConversations => '대화';

  @override
  String get browseScenes => '장면';

  @override
  String get browseQuestions => '질문';

  @override
  String get browseSectionFilmSage => 'BFilm';

  @override
  String get browseNewHere => '처음이신가요?';

  @override
  String get browseSocialMedia => '소셜 미디어';

  @override
  String get browseFollowUs => '팔로우하기';

  @override
  String get browseGifts => '선물';

  @override
  String get browseContact => '문의';

  @override
  String get browseTerms => '이용약관 / 커뮤니티 정책';

  @override
  String get browseYearsTitle => '연도 고르기';

  @override
  String browseDecade(String decade) {
    return '$decade년대';
  }

  @override
  String get browseServicesTitle => '스트리밍 서비스 고르기';

  @override
  String get browseServicesEmpty => '이용할 수 있는 스트리밍 서비스가 없어요.';

  @override
  String get browseFilmsEmpty => '아직 영화가 없어요.';

  @override
  String get browseTakesEmpty => '아직 게시물이 없어요.';

  @override
  String get browseComingSoonTitle => '곧 공개';

  @override
  String get browseComingSoonBody => '아직 준비 중인 페이지예요. 곧 다시 찾아 주세요.';

  @override
  String get browseByGenre => '장르별로 찾기';

  @override
  String get browseByCountry => '국가별로 찾기';

  @override
  String get browseByLanguage => '언어별로 찾기';

  @override
  String get browseGenresTitle => '장르 고르기';

  @override
  String get browseCountriesTitle => '국가 고르기';

  @override
  String get browseCountriesHint => '나라별 스트리밍 인기 영화예요.';

  @override
  String browseStreamingIn(String country) {
    return '$country에서 스트리밍 중';
  }

  @override
  String get browseLanguagesTitle => '언어 고르기';

  @override
  String get browsePickEmpty => '지금은 고를 것이 없어요.';

  @override
  String get browseLanguageEn => '영어';

  @override
  String get browseLanguageFr => '프랑스어';

  @override
  String get browseLanguageEs => '스페인어';

  @override
  String get browseLanguageIt => '이탈리아어';

  @override
  String get browseLanguageDe => '독일어';

  @override
  String get browseLanguagePt => '포르투갈어';

  @override
  String get browseLanguageRu => '러시아어';

  @override
  String get browseLanguageAr => '아랍어';

  @override
  String get browseLanguageTr => '튀르키예어';

  @override
  String get browseLanguageHi => '힌디어';

  @override
  String get browseLanguageKo => '한국어';

  @override
  String get browseLanguageJa => '일본어';

  @override
  String get browseLanguageZh => '중국어';

  @override
  String get browseLanguageSv => '스웨덴어';

  @override
  String get overviewPlayTrailer => '예고편';

  @override
  String get overviewTrailerUnavailable => '예고편을 열지 못했어요.';

  @override
  String get overviewLoading => '불러오는 중…';

  @override
  String get overviewNoCastCrew => '아직 출연진과 제작진 정보가 없어요.';

  @override
  String get overviewOfferStream => '구독';

  @override
  String get overviewOfferFree => '무료';

  @override
  String get overviewOfferTvProvider => 'TV 서비스 가입 시';

  @override
  String get overviewOfferRent => '대여';

  @override
  String get overviewOfferBuy => '구매';

  @override
  String get overviewCloseTrailer => '예고편 닫기';

  @override
  String get filmToWatch => '볼 영화';

  @override
  String get filmSimilar => '비슷한 영화';

  @override
  String get filmRelated => '관련 영화';

  @override
  String get filmSuggest => '추천';

  @override
  String get filmListFailed => '리스트를 변경하지 못했어요. 다시 시도하세요.';

  @override
  String get filmExperience => '나의 경험';

  @override
  String get filmFeelingsHint => '3개까지 선택';

  @override
  String filmFeelingsCount(String count) {
    return '3개 중 $count개 선택';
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
      other: '다른 $count명도 느꼈어요',
      zero: '첫 번째예요',
    );
    return '$feeling: $_temp0';
  }

  @override
  String get feelingNoRoom => '최대 3개예요. 빼려면 고른 것을 탭하세요.';

  @override
  String get feelingSayWhy => '이유 쓰기';

  @override
  String get filmAudiencePositive => 'enjoyed it';

  @override
  String get filmYourTakeTitle => '내 감상';

  @override
  String filmTakeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '감상 $count개',
    );
    return '$_temp0';
  }

  @override
  String get filmTopTake => '핫한 감상';

  @override
  String filmShowMoreTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '감상 $count개 더 보기',
    );
    return '$_temp0';
  }

  @override
  String get filmShowLessTakes => '간단히 보기';

  @override
  String get filmShareYourTake => '감상 나누기';

  @override
  String get filmAddTake => 'Add take';

  @override
  String overviewFriendStoryNew(String name, String feeling) {
    return '$name님, 새 소식: $feeling';
  }

  @override
  String overviewFriendStorySeen(String name, String feeling) {
    return '$name님: $feeling';
  }

  @override
  String filmPersonFeelings(String feelings) {
    return '느낌: $feelings';
  }

  @override
  String filmTakeComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '댓글 $count개',
      zero: '댓글 없음',
    );
    return '$_temp0';
  }

  @override
  String get personBiography => '약력';

  @override
  String get personFilmography => '영화';

  @override
  String get personHeight => '키';

  @override
  String get personBorn => '출생';

  @override
  String get personDied => '사망';

  @override
  String get personNoFilms => '아직 이 사람의 영화가 없어요.';

  @override
  String get personLoadFailed => '이 사람의 페이지를 불러오지 못했어요.';

  @override
  String personAsCharacter(String character) {
    return '$character 역';
  }

  @override
  String get createScrollDown => '아래로 스크롤';

  @override
  String get reviewAlreadyShared => '이미 올린 감상이에요.';

  @override
  String get reviewNeedsFeeling => '먼저 어떤 느낌이었는지 고른 뒤 감상을 나눠 보세요.';

  @override
  String get reviewYourTake => '내 감상, 다른 사람들이 반응해요';

  @override
  String get reviewBeFirstComment => '이 감상에 첫 댓글을 남겨 보세요.';

  @override
  String get takeMenuTooltip => '옵션 더 보기';

  @override
  String get takeActionShare => '친구에게 보내기';

  @override
  String get takeActionEdit => '편집';

  @override
  String get takeActionDelete => '삭제';

  @override
  String get takeActionReport => '신고';

  @override
  String get takeEdited => '편집됨';

  @override
  String get takeCancel => '취소';

  @override
  String get takeEditTitle => '감상 편집';

  @override
  String get takeEditSave => '저장';

  @override
  String get takeEditSaved => '감상을 수정했어요.';

  @override
  String get takeEditFailed => '변경 내용을 저장하지 못했어요. 다시 시도하세요.';

  @override
  String get takeDeleteTitle => '이 감상을 삭제할까요?';

  @override
  String get takeDeleteBody => '댓글과 함께 모두에게서 삭제돼요.';

  @override
  String get takeDeleted => '감상을 삭제했어요.';

  @override
  String get takeDeleteFailed => '삭제하지 못했어요. 다시 시도하세요.';

  @override
  String get takeReportTitle => '이 감상 신고';

  @override
  String get takeReportHint => '왜 신고하나요? 신고는 관리자만 볼 수 있어요.';

  @override
  String get takeReportSpam => '스팸';

  @override
  String get takeReportHarassment => '괴롭힘';

  @override
  String get takeReportHate => '혐오 발언';

  @override
  String get takeReportSpoiler => '표시하지 않은 스포일러';

  @override
  String get takeReportOther => '기타';

  @override
  String get takeReportDetailsHint => '자세한 내용 추가 (선택)';

  @override
  String get takeReportSend => '신고 보내기';

  @override
  String get takeReportThanks => '고마워요. 저희 팀이 확인할게요.';

  @override
  String get takeReportFailed => '신고를 보내지 못했어요. 다시 시도하세요.';

  @override
  String get takeShareTitle => '친구에게 보내기';

  @override
  String get takeShareMessageHint => '메시지 추가 (선택)';

  @override
  String get takeShareNoFriends => '감상을 보내려면 친구를 추가하세요.';

  @override
  String get takeShareFriendsFailed => '친구를 불러오지 못했어요.';

  @override
  String get takeShareFailed => '보내지 못했어요. 다시 시도하세요.';

  @override
  String get notificationTakeGone => '더 이상 볼 수 없는 감상이에요.';

  @override
  String get mentionSuggestionsLabel => '친구 멘션';

  @override
  String takeShareSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '친구 $count명에게 보내기',
      zero: '보내기',
    );
    return '$_temp0';
  }

  @override
  String takeShareSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '친구 $count명에게 보냈어요',
    );
    return '$_temp0';
  }

  @override
  String notificationTakeShared(String name) {
    return '$name님이 감상을 보냈어요';
  }

  @override
  String get reviewVoteUp => '찬성';

  @override
  String get reviewVoteDraw => '무승부';

  @override
  String get reviewVoteDown => '반대';

  @override
  String storyTake(String film) {
    return '$film 감상을 공유했어요';
  }

  @override
  String storyQuestion(String film) {
    return '$film에 대해 질문했어요';
  }

  @override
  String storyDiscussion(String film) {
    return '$film 토론을 시작했어요';
  }

  @override
  String storyPoll(String film) {
    return '$film 투표를 만들었어요';
  }

  @override
  String storyScene(String film) {
    return '$film의 장면을 공유했어요';
  }

  @override
  String storyComment(String film) {
    return '$film 게시물에 댓글을 남겼어요';
  }

  @override
  String get storyUnknownFilm => '어떤 영화';

  @override
  String get storyOpen => '열기';

  @override
  String get storyClose => '닫기';

  @override
  String storyRingLabel(String name) {
    return '$name님의 스토리';
  }

  @override
  String get storiesTitle => '친구들의 스토리';

  @override
  String get inboxUnreadFilter => '안 읽음';

  @override
  String get chatDraft => '임시 저장';

  @override
  String get chatNewMessages => '새 메시지';

  @override
  String get chatSearchHere => '이 채팅에서 검색';

  @override
  String get chatSearchPrevious => '이전 결과';

  @override
  String get chatSearchNext => '다음 결과';

  @override
  String get chatToNewest => '최신 메시지로 이동';

  @override
  String get inboxSearch => '검색';

  @override
  String get inboxSearchHint => '대화 검색';

  @override
  String get inboxCloseSearch => '검색 닫기';

  @override
  String get inboxUnreadOnly => '읽지 않은 것만 보기';

  @override
  String get inboxAddFriend => '친구 추가';

  @override
  String get inboxCreate => '새 채팅';

  @override
  String get inboxNewMessage => '새 메시지';

  @override
  String get inboxCreateGroup => '그룹 만들기';

  @override
  String get inboxAllChats => '모든 채팅';

  @override
  String get inboxAllFilter => '전체';

  @override
  String get inboxGroupsFilter => '그룹';

  @override
  String get inboxEmptyTitle => '아직 대화가 없어요';

  @override
  String get inboxEmptyBody => '친구에게 메시지를 보내 시작하세요.';

  @override
  String get inboxNoResults => '대화를 찾지 못했어요';

  @override
  String get inboxLoadFailed => '메시지를 불러오지 못했어요.';

  @override
  String inboxYouSaid(String text) {
    return '나: $text';
  }

  @override
  String get inboxNoMessagesYet => '아직 메시지가 없어요';

  @override
  String get inboxGroupName => '그룹 이름';

  @override
  String get inboxPickFriends => '친구 고르기';

  @override
  String get inboxPickFriend => '친구에게 메시지 보내기';

  @override
  String get inboxNoFriends => '채팅하려면 먼저 친구를 추가하세요.';

  @override
  String get inboxCreateAction => '만들기';

  @override
  String get inboxCancel => '취소';

  @override
  String get inboxCreateFailed => '만들지 못했어요. 다시 시도하세요.';

  @override
  String inboxMembers(int count) {
    return '멤버 $count명';
  }

  @override
  String get inboxGroupPhoto => '그룹 사진 추가';

  @override
  String get inboxGroupDescription => '설명 (선택)';

  @override
  String get inboxPhotoFailed => '만들었지만 사진은 올리지 못했어요.';

  @override
  String get chatOpenInfo => '그룹 정보';

  @override
  String get groupInfoTitle => '그룹 정보';

  @override
  String get groupInfoDescription => '설명';

  @override
  String get groupInfoNoDescription => '아직 설명이 없어요.';

  @override
  String groupInfoMembers(int count) {
    return '멤버 · $count';
  }

  @override
  String get groupInfoYou => '나';

  @override
  String get groupInfoCreator => '만든 사람';

  @override
  String inboxUnreadLabel(int count) {
    return '읽지 않음 $count개';
  }

  @override
  String get chatHint => '메시지 보내기';

  @override
  String get chatSend => '보내기';

  @override
  String get chatStart => '대화를 시작하세요';

  @override
  String get chatSendFailed => '보내지 못했어요. 다시 시도하세요.';

  @override
  String get inboxSelectChat => '대화를 골라 채팅을 시작하세요';

  @override
  String get chatMenu => '그룹 메뉴';

  @override
  String get chatReport => '신고';

  @override
  String get chatLeaveGroup => '그룹 나가기';

  @override
  String get chatShareBody => '그룹을 대화방에 보내세요.';

  @override
  String get chatReportTitle => '이 그룹 신고';

  @override
  String get chatReportBody => '무엇이 문제인지 알려 주세요. 멤버에게는 알리지 않아요.';

  @override
  String get chatReportSpam => '스팸 또는 사기';

  @override
  String get chatReportHarassment => '괴롭힘';

  @override
  String get chatReportOther => '기타';

  @override
  String get chatReportSent => '신고를 보냈어요';

  @override
  String get chatCancel => '취소';

  @override
  String get chatClose => '닫기';

  @override
  String get chatBack => '뒤로';

  @override
  String get chatActionFailed => '잘 안 됐어요. 다시 시도하세요.';

  @override
  String get chatPinned => '고정됨';

  @override
  String chatPinnedCount(int count) {
    return '고정됨 ($count)';
  }

  @override
  String get chatReply => '답글';

  @override
  String chatReplyingTo(String name) {
    return '$name님에게 답장하는 중';
  }

  @override
  String get chatCancelReply => '답글 취소';

  @override
  String get chatPin => '메시지 고정';

  @override
  String get chatUnpin => '고정 해제';

  @override
  String get chatMessagePinned => '메시지를 고정했어요';

  @override
  String get chatMessageUnpinned => '고정을 해제했어요';

  @override
  String chatMention(String name) {
    return '$name님 멘션';
  }

  @override
  String get chatViewProfile => '프로필 보기';

  @override
  String get chatMoreReactions => '반응 더 보기';

  @override
  String chatNotified(String names) {
    return '$names님에게 알렸어요';
  }

  @override
  String get chatNoMatch => '일치하는 사람이 없어요';

  @override
  String get chatAdd => '사진, 동영상, 영화, 투표 추가';

  @override
  String get chatEmojiButton => '이모지, GIF, 스티커';

  @override
  String get chatAddTitle => '채팅에 추가';

  @override
  String get chatPhoto => '사진';

  @override
  String get chatPhotoBody => '기기에서 사진을 고르세요.';

  @override
  String get chatVideo => '동영상';

  @override
  String get chatVideoBody => '기기에서 동영상을 고르세요.';

  @override
  String get chatMovie => '영화';

  @override
  String get chatMovieBody => '영화를 검색해 카드로 공유하세요.';

  @override
  String get chatPoll => '투표';

  @override
  String get chatPollBody => '그룹에 질문하세요.';

  @override
  String get chatSendPhoto => '사진 보내기';

  @override
  String get chatSendVideo => '동영상 보내기';

  @override
  String get chatShareMovie => '영화 공유';

  @override
  String get chatNewPoll => '새 투표';

  @override
  String get chatCaption => '설명 추가';

  @override
  String get chatPollQuestion => '질문하기';

  @override
  String chatPollOption(int number) {
    return '선택지 $number';
  }

  @override
  String get chatAddOption => '선택지 추가';

  @override
  String get chatAllowedReactions => '이 게시물에 허용할 반응';

  @override
  String get chatAllowedReactionsBody =>
      '멤버는 고른 이모지로 반응할 수 있어요. 메시지를 길게 누르면 보여요.';

  @override
  String get chatPollInvalid => '질문과 선택지를 두 개 이상 추가하세요';

  @override
  String get chatFileTooBig => '파일이 너무 커요 (최대 12MB)';

  @override
  String get chatSearchMovie => '영화 검색';

  @override
  String get chatSearchMovieHint => '영화 제목';

  @override
  String get chatNoMovie => '영화를 찾지 못했어요.';

  @override
  String chatVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count표',
    );
    return '$_temp0';
  }

  @override
  String get chatPlayVideo => '동영상 재생';

  @override
  String get chatGif => 'GIF';

  @override
  String get chatSticker => '스티커';

  @override
  String get chatTabEmoji => '이모지';

  @override
  String get chatTabGif => 'GIF';

  @override
  String get chatTabStickers => '스티커';

  @override
  String get chatSearchEmoji => '딱 맞는 이모지 찾기';

  @override
  String get chatSearchGif => 'GIF 검색';

  @override
  String get chatSearchStickers => '스티커 검색';

  @override
  String chatNothingFound(String query) {
    return '“$query”을(를) 찾지 못했어요.';
  }

  @override
  String get chatCatFrequent => '자주 쓰는 항목';

  @override
  String get chatCatFaces => '얼굴';

  @override
  String get chatCatHands => '손';

  @override
  String get chatCatObjects => '사물';

  @override
  String get chatCatSymbols => '기호';

  @override
  String get chatClosePicker => '선택 창 닫기';

  @override
  String sysPinned(String name) {
    return '$name님이 메시지를 고정했어요';
  }

  @override
  String sysRemoved(String name, String target) {
    return '$name님이 $target님을 그룹에서 내보냈어요';
  }

  @override
  String sysLeft(String name) {
    return '$name님이 그룹을 나갔어요';
  }

  @override
  String sysHeritage(String name, String target) {
    return '$name님이 $target님에게 그룹을 맡겼어요';
  }

  @override
  String sysPassed(String name, String target) {
    return '$name님이 $target님에게 그룹을 넘기고 나갔어요';
  }

  @override
  String sysVoteStarted(String name) {
    return '$name님이 그룹을 유지할지 투표를 시작했어요';
  }

  @override
  String sysVoteCancelled(String name) {
    return '$name님이 투표를 취소했어요';
  }

  @override
  String get sysVoteKeep => '그룹을 유지하기로 했어요. 이제 새 관리자를 고르세요.';

  @override
  String sysVoteOwnerWon(String target) {
    return '$target님이 투표로 뽑혀 새 관리자가 됐어요';
  }

  @override
  String get voteKeepTitle => '이 그룹을 유지할까요?';

  @override
  String voteKeepBody(String name, String time) {
    return '$name님이 나가고 싶어 해요. 투표는 $time 남았어요. 다수결로 정하고, 동점이면 유지해요.';
  }

  @override
  String get voteStay => '유지';

  @override
  String get voteDelete => '삭제';

  @override
  String voteKeepTally(int stay, int delete) {
    return '유지 $stay · 삭제 $delete';
  }

  @override
  String get voteOwnPoll => '내가 시작한 투표에는 참여할 수 없어요.';

  @override
  String get voteCancel => '투표를 취소하고 계속 관리하기';

  @override
  String get voteOwnerTitle => '누가 이 그룹을 맡을까요?';

  @override
  String voteOwnerBody(String time) {
    return '그룹은 유지돼요. 나를 뺀 멤버 한 명을 고르세요. $time 남았어요.';
  }

  @override
  String get voteOwnerHint => '멤버를 눌러 투표하세요.';

  @override
  String get voteOwnerChange => '투표가 끝날 때까지 바꿀 수 있어요.';

  @override
  String voteTimeLeft(int hours, int minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String get voteRunning => '이미 투표가 진행 중이에요';

  @override
  String get leaveCreatorTitle => '내가 만든 그룹이에요';

  @override
  String get leaveCreatorBody => '나가기 전에 그룹을 어떻게 할지 고르세요.';

  @override
  String get leavePass => '그룹 넘기기';

  @override
  String get leavePassBody => '멤버를 고르세요. 바로 넘어가요.';

  @override
  String get leaveVote => '그룹이 정하게 하기';

  @override
  String get leaveVoteBody => '멤버들이 그룹을 유지할지, 그다음 누가 맡을지 투표해요. 각각 24시간이에요.';

  @override
  String get leavePickTitle => '누구에게 맡길까요?';

  @override
  String get leavePickBody => '그룹 관리자가 되어 신고, 공유, 부스트를 할 수 있어요.';

  @override
  String get leaveContinue => '계속';

  @override
  String leavePassConfirmTitle(String name) {
    return '$name님에게 넘기고 나갈까요?';
  }

  @override
  String leavePassConfirmBody(String name) {
    return '$name님이 바로 관리자가 돼요. 나는 그룹을 나가요.';
  }

  @override
  String get leavePassConfirm => '넘기고 나가기';

  @override
  String get leaveVoteConfirmTitle => '투표를 시작할까요?';

  @override
  String get leaveVoteConfirmBody =>
      '1단계: 그룹을 유지할지 24시간 동안 투표해요. 유지하기로 하면 2단계에서 24시간 동안 새 관리자를 뽑아요. 끝날 때까지는 내가 관리자예요.';

  @override
  String get leaveVoteConfirm => '투표 시작';

  @override
  String leaveSimpleTitle(String group) {
    return '$group에서 나갈까요?';
  }

  @override
  String get leaveSimpleBody => '이 그룹의 메시지를 더 이상 볼 수 없어요.';

  @override
  String confirmType(String name) {
    return '확인하려면 $name을(를) 입력하세요';
  }

  @override
  String get groupInfoSearch => '멤버 검색';

  @override
  String groupInfoNoMatch(String query) {
    return '“$query”와 일치하는 멤버가 없어요.';
  }

  @override
  String get groupInfoHeritage => '그룹 관리자';

  @override
  String memberViewProfileBody(String name) {
    return '$name님의 영화와 컬렉션을 보세요.';
  }

  @override
  String get memberMakeHeritage => '그룹 관리자로 지정';

  @override
  String memberMakeHeritageBody(String name) {
    return '$name님이 그룹을 맡아요. 나는 일반 멤버가 돼요.';
  }

  @override
  String get memberRemove => '그룹에서 내보내기';

  @override
  String memberRemoveBody(String name) {
    return '$name님은 그룹과 메시지를 볼 수 없게 돼요.';
  }

  @override
  String memberMakeHeritageTitle(String name) {
    return '$name님을 관리자로 지정할까요?';
  }

  @override
  String memberMakeHeritageConfirmBody(String name) {
    return '$name님이 관리자가 되어 신고, 공유, 부스트를 할 수 있어요. 나는 일반 멤버로 남아요.';
  }

  @override
  String memberRemoveTitle(String name) {
    return '$name님을 내보낼까요?';
  }

  @override
  String memberRemoveConfirmBody(String name, String group) {
    return '$name님은 $group에 들어올 수 없고 새 메시지도 볼 수 없어요.';
  }

  @override
  String memberRemoveConfirm(String name) {
    return '$name님 내보내기';
  }

  @override
  String get chatVideoFailed => '이 동영상을 재생하지 못했어요.';

  @override
  String get chatPauseVideo => '동영상 일시정지';

  @override
  String get chatFullScreen => '전체 화면';

  @override
  String get chatMute => '음소거';

  @override
  String get chatUnmute => '음소거 해제';

  @override
  String get chatMutedToast => '채팅을 음소거했어요';

  @override
  String get chatUnmutedToast => '채팅 음소거를 해제했어요';

  @override
  String get chatPinChat => '맨 위에 고정';

  @override
  String get chatUnpinChat => '고정 해제';

  @override
  String get chatMarkUnread => '읽지 않음으로 표시';

  @override
  String get chatMarkRead => '읽음으로 표시';

  @override
  String get chatClearHistory => '기록 지우기';

  @override
  String get chatClearTitle => '기록을 지울까요?';

  @override
  String get chatClearBody => '지금까지의 메시지가 내 화면에서 사라져요. 다른 사람에게는 그대로 보여요.';

  @override
  String get chatCleared => '기록을 지웠어요';

  @override
  String get chatDeleteChat => '채팅 삭제';

  @override
  String get chatDeleteChatTitle => '이 채팅을 삭제할까요?';

  @override
  String chatDeleteChatBody(String name) {
    return '메시지 목록에서 사라지고 내 기록도 지워져요. $name님이 다시 쓰면 돌아와요.';
  }

  @override
  String get chatChatDeleted => '채팅을 삭제했어요';

  @override
  String chatBlock(String name) {
    return '$name님 차단';
  }

  @override
  String chatUnblock(String name) {
    return '$name님 차단 해제';
  }

  @override
  String chatBlockTitle(String name) {
    return '$name님을 차단할까요?';
  }

  @override
  String get chatBlockBody => '차단을 풀 때까지 서로 메시지를 보낼 수 없어요. 상대에게는 알리지 않아요.';

  @override
  String chatBlockedToast(String name) {
    return '$name님을 차단했어요';
  }

  @override
  String chatUnblockedToast(String name) {
    return '$name님의 차단을 풀었어요';
  }

  @override
  String chatYouBlocked(String name) {
    return '$name님을 차단한 상태예요.';
  }

  @override
  String get chatBlockedYou => '이 대화에는 답장할 수 없어요.';

  @override
  String get chatBlockedPeople => '차단한 사람';

  @override
  String get chatNoBlocked => '차단한 사람이 없어요.';

  @override
  String get chatUnblockShort => '차단 해제';

  @override
  String get chatCopy => '텍스트 복사';

  @override
  String get chatCopied => '복사했어요';

  @override
  String get chatEdit => '편집';

  @override
  String get chatEditing => '메시지 편집 중';

  @override
  String get chatCancelEdit => '편집 취소';

  @override
  String get chatDeleteMessage => '삭제';

  @override
  String get chatDeleteMessageTitle => '이 메시지를 삭제할까요?';

  @override
  String get chatDeleteMessageBody => '채팅의 모든 사람에게서 삭제돼요.';

  @override
  String get chatMessageDeleted => '삭제된 메시지예요';

  @override
  String get chatEdited => '편집됨';

  @override
  String get chatReportMessage => '메시지 신고';

  @override
  String get chatReportHate => '혐오 발언';

  @override
  String get chatReportNsfw => '성적인 내용';

  @override
  String get chatSeen => '읽음';

  @override
  String get chatAddMembers => '멤버 추가';

  @override
  String chatAddMembersTitle(String name) {
    return '$name에 추가';
  }

  @override
  String get chatAddMembersNone => '친구가 모두 여기에 있어요.';

  @override
  String get chatAddSelected => '추가';

  @override
  String get chatMembersAdded => '멤버를 추가했어요';

  @override
  String get chatConfirm => 'Confirm';

  @override
  String get chatViewProfileMenu => '프로필 보기';

  @override
  String inboxChatOptions(String name) {
    return 'Options for $name';
  }

  @override
  String get inboxPinnedLabel => '고정됨';

  @override
  String get inboxMutedLabel => '음소거됨';

  @override
  String sysAdded(String name, String target) {
    return '$name님이 $target님을 추가했어요';
  }

  @override
  String get homeTopicFirstReply => '첫 답글을 남겨 보세요';

  @override
  String get homeFriendsActivityTitle => '친구 활동';

  @override
  String get homeFriendsActivityResize => '친구 활동 크기 조절';

  @override
  String get topicTitleHint => '제목 (선택)';

  @override
  String get topicSeeMore => '더 보기';

  @override
  String get topicCommentsExpand => 'Expand comments';

  @override
  String get topicCommentsShrink => 'Shrink comments';

  @override
  String get chatTakeShared => '감상을 공유했어요';

  @override
  String get chatTopicShared => '토픽을 공유했어요';

  @override
  String get chatTaggedYou => '댓글에서 회원님을 태그했어요';

  @override
  String get chatYouTagged => '댓글에서 상대를 태그했어요';

  @override
  String get chatTaggedThem => '댓글에서 태그했어요';

  @override
  String get chatYouSharedTopic => '토픽을 공유했어요';

  @override
  String get chatYouSharedTake => '감상을 공유했어요';

  @override
  String get commentAddPhoto => '사진 추가';

  @override
  String get commentRemovePhoto => '사진 삭제';

  @override
  String get takeFeltLabel => 'Felt';

  @override
  String homeEditList(String list) {
    return '$list 편집';
  }

  @override
  String get homeEditListAdd => '영화 추가';

  @override
  String homeEditListRemove(String title) {
    return '$title 삭제';
  }

  @override
  String get homeEditListEmpty => '아직 영화가 없어요.';

  @override
  String get homeEditListFull => '톱 5가 가득 찼어요. 추가하려면 한 편을 빼세요.';

  @override
  String get homeLensHint => '포스터 위로 손가락을 움직여 보세요';

  @override
  String homeLensOpen(String title) {
    return '$title 열기';
  }

  @override
  String get homeListMore => '옵션 더 보기';

  @override
  String get homeListShare => '리스트 공유하기';

  @override
  String get homeListRandom => '무작위로 고르기';

  @override
  String get homeListShuffle => '다른 영화 고르기';

  @override
  String homeListShareText(String list) {
    return 'BFilm의 내 리스트 $list:';
  }

  @override
  String get takeHeartLike => '좋아요';

  @override
  String takeHeartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '좋아요 $count개',
      zero: '좋아요 없음',
    );
    return '$_temp0';
  }

  @override
  String get myListsTitle => '내 리스트';

  @override
  String get myListsHint => '내가 만들어 올린 리스트';

  @override
  String get friendsListsTitle => '친구들의 리스트';

  @override
  String get friendsListsHint => '친구들이 모은 영화';

  @override
  String get listNew => '목록 만들기';

  @override
  String get listsEmptyMine => '내 취향, 내 목록. 이름을 짓고 영화를 추가해 보세요.';

  @override
  String get listCreateTitle => '목록 만들기';

  @override
  String get listNameLabel => 'List name';

  @override
  String get listNameHint => '최고의 하이스트 영화';

  @override
  String get listSearchHint => '추가할 영화 검색';

  @override
  String listAddFilm(String title) {
    return '$title 추가';
  }

  @override
  String listRemoveFilm(String title) {
    return '$title 삭제';
  }

  @override
  String get listPost => '리스트 게시';

  @override
  String listFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '영화 $count편',
    );
    return '$_temp0';
  }

  @override
  String listBy(String name) {
    return '$name 작성';
  }

  @override
  String get exploreCollectionTag => '리스트';

  @override
  String get exploreCollectionOpen => '리스트 열기';

  @override
  String get listCommentsTitle => '댓글';

  @override
  String get listCommentHint => 'Add a comment';

  @override
  String get listCommentsEmpty => '아직 댓글이 없어요. 이 리스트에 대한 생각을 남겨 보세요.';

  @override
  String listCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '댓글 $count개',
      zero: '댓글 없음',
    );
    return '$_temp0';
  }

  @override
  String get listFollowAction => '팔로우';

  @override
  String get listFollowStatusFailed => '팔로우 상태를 불러오지 못했어요.';

  @override
  String get listDelete => '리스트 삭제';

  @override
  String get listDeleteConfirm => '이 리스트를 삭제할까요? 되돌릴 수 없어요.';

  @override
  String get listCancel => '취소';

  @override
  String get listPostFailed => '리스트를 게시하지 못했어요. 다시 시도하세요.';

  @override
  String get listLoadFailed => '리스트를 불러오지 못했어요.';

  @override
  String listPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '영화 $count편 선택',
      zero: '아직 영화가 없어요',
    );
    return '$_temp0';
  }

  @override
  String get listSearchEmpty => '영화를 찾지 못했어요.';

  @override
  String get listSendFailed => '보내지 못했어요. 다시 시도하세요.';

  @override
  String get takeActionSave => '저장';

  @override
  String get takeActionUnsave => '저장 취소';

  @override
  String get takeSavedToast => '프로필에 저장했어요';

  @override
  String get takeUnsavedToast => '저장한 토픽에서 뺐어요';

  @override
  String get takeSaveFailed => '저장하지 못했어요. 다시 시도하세요.';

  @override
  String get profileSavedTitle => '저장됨';

  @override
  String get profileSavedEmpty => '저장한 토픽이 여기에 보여요.';

  @override
  String get listShare => '공유';

  @override
  String listFilmSeeAllTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '감상 $count개 모두 보기',
      one: '감상 보기',
    );
    return '$_temp0';
  }

  @override
  String get listFilmFirstTake => '아직 감상이 없어요. 첫 감상을 남겨 보세요.';

  @override
  String get listFilmWriteTake => '감상 쓰기';

  @override
  String listShareText(String name, String owner) {
    return '$name: BFilm에서 $owner님이 만든 리스트';
  }

  @override
  String get listSave => '저장';

  @override
  String get listSavedNow => '저장됨';

  @override
  String get listUnsave => '저장 취소';

  @override
  String listSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count명이 저장',
      zero: '아직 저장한 사람이 없어요',
    );
    return '$_temp0';
  }

  @override
  String get listSavedToast => '리스트를 프로필에 저장했어요';

  @override
  String get listUnsavedToast => '저장한 리스트에서 뺐어요';

  @override
  String get listSaveFailed => '리스트를 저장하지 못했어요. 다시 시도하세요.';

  @override
  String get listEdit => '리스트 편집';

  @override
  String get listEditTitle => '리스트 편집';

  @override
  String get listSaveChanges => '변경 내용 저장';

  @override
  String get savedListsTitle => '저장한 리스트';

  @override
  String get savedListsHint => '저장해 둔 다른 사람의 리스트';

  @override
  String get listMenuTooltip => '더 보기';

  @override
  String get listShareNoFriends => '리스트를 보내려면 친구를 추가하세요.';

  @override
  String get chatListShared => '리스트를 공유했어요';

  @override
  String get chatYouSharedList => '리스트를 공유했어요';

  @override
  String get notificationsMarkAllRead => '모두 읽음으로 표시';

  @override
  String get notificationsTabAll => '전체';

  @override
  String get notificationsTabTakes => '감상';

  @override
  String get notificationsGroupNew => '새 알림';

  @override
  String get notificationsGroupEarlier => '이전 알림';

  @override
  String get notificationsNowFriends => '이제 친구예요';

  @override
  String notificationsRequestDeclined(String name) {
    return '$name님의 요청을 거절했어요';
  }

  @override
  String get notificationsUndo => '실행 취소';

  @override
  String get notificationsTimeNow => '지금';

  @override
  String notificationsTimeMinutes(int count) {
    return '$count분';
  }

  @override
  String notificationsTimeHours(int count) {
    return '$count시간';
  }

  @override
  String get notificationsTimeYesterday => '어제';

  @override
  String notificationsTimeDays(int count) {
    return '$count일';
  }

  @override
  String notificationsUnreadCount(int count) {
    return '읽지 않음 $count개';
  }

  @override
  String get profileFilterAll => 'All';

  @override
  String get profileFilterTakes => '감상';

  @override
  String get profileFilterLists => '리스트';

  @override
  String get profileAddBio => '소개 추가';

  @override
  String get profileSettingsTooltip => '설정';

  @override
  String get profileFollowersLower => '팔로워';

  @override
  String get profileFollowingLower => '팔로잉';

  @override
  String get challengesTitle => '영화 챌린지';

  @override
  String get challengesSearchHint => 'Search challenges or films';

  @override
  String get challengesClearSearch => '검색어 지우기';

  @override
  String get challengesLoadFailed => '챌린지를 불러오지 못했어요.';

  @override
  String get challengesEmpty => 'No challenges match.';

  @override
  String get challengesFilterAll => '전체';

  @override
  String get challengesFilterInProgress => 'In progress';

  @override
  String get challengesFilterCompleted => '완료';

  @override
  String get challengesFilterNotStarted => 'Not started';

  @override
  String get challengesFilterTrending => 'Trending';

  @override
  String challengesJoinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count명 참여',
    );
    return '$_temp0';
  }

  @override
  String challengesJoinedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이번 주 $count명 참여',
    );
    return '$_temp0';
  }

  @override
  String get challengeBatmanTitle => '배트맨 시리즈';

  @override
  String get challengeBatmanBlurb => '배트맨 영화를 모두 보세요.';

  @override
  String challengeProgress(int watched, int total) {
    return '$total편 중 $watched편 감상';
  }

  @override
  String get challengeStart => '챌린지 시작';

  @override
  String challengeJoined(int count) {
    return '볼 영화에 $count편을 추가했어요';
  }

  @override
  String get challengeKeepGoing => '계속 보기';

  @override
  String get challengeCompleted => '챌린지 완료!';

  @override
  String get challengeWatched => '봤어요';

  @override
  String get challengeQueued => '볼 영화에 있음';

  @override
  String get challengeTodo => '아직 안 봤어요';

  @override
  String get challengeLoadFailed => '챌린지를 불러오지 못했어요.';

  @override
  String get challengeJoinFailed => '챌린지를 시작하지 못했어요. 다시 시도하세요.';

  @override
  String get challengeWizardingTitle => '마법 세계';

  @override
  String get challengeWizardingBlurb => '해리 포터 영화 8편을 모두 보세요.';

  @override
  String get challengeHungerGamesTitle => '헝거 게임';

  @override
  String get challengeHungerGamesBlurb => '헝거 게임 영화 5편에서 살아남으세요.';

  @override
  String get profileConnectionsSearch => '사용자 이름으로 검색';

  @override
  String get profileConnectionsNoMatch => '그 이름과 일치하는 사람이 없어요.';

  @override
  String get takeActionCopyLink => '링크 복사';

  @override
  String get takeLinkCopied => '링크를 복사했어요';

  @override
  String get profileEditAction => '프로필 편집';

  @override
  String get profileJoined => '가입';

  @override
  String get profileTopThree => 'Top 3';

  @override
  String get profileNothingSaved => 'Nothing saved yet';

  @override
  String get profileSavedHint => '저장한 감상, 토픽, 리스트가 여기에 보여요.';

  @override
  String get profileTopFive => '좋아하는 영화';

  @override
  String get challengesGroupContinue => '계속';

  @override
  String get challengesGroupNew => 'Start something new';

  @override
  String challengesContinueWith(String title) {
    return '$title 이어서 보기';
  }

  @override
  String challengesToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count편 남음',
    );
    return '$_temp0';
  }

  @override
  String challengesMarkedWatched(String title) {
    return '$title을(를) 본 영화로 표시했어요';
  }

  @override
  String challengesUnmarkedWatched(String title) {
    return '$title을(를) 본 영화에서 뺐어요';
  }

  @override
  String get challengesMarkFailed => '본 영화를 변경하지 못했어요. 다시 시도하세요.';

  @override
  String get challengesUndo => '실행 취소';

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
  String get proTitle => 'BFilm Pro를 만나 보세요.';

  @override
  String get proBody => '광고 없는 BFilm.';

  @override
  String get proPerkNoAds => '광고 없음';

  @override
  String get proUpgrade => 'Pro로 업그레이드';

  @override
  String get proComingSoon => 'BFilm Pro가 곧 나와요.';

  @override
  String get pricingTagPro => '광고 없이 보고 싶다면';

  @override
  String get pricingLeadPro => '무료의 모든 것을 광고 없이.';

  @override
  String get proOwned => 'BFilm Pro를 이용 중이에요';

  @override
  String get proSignInReason => 'BFilm Pro를 이용하려면 로그인하세요';

  @override
  String get proPaymentPending => '결제가 확인됐어요. Pro를 켜는 중…';

  @override
  String get proWelcome => 'BFilm Pro에 오신 것을 환영해요.';

  @override
  String get proCheckoutFailed => '결제 창을 열지 못했어요. 다시 시도해 주세요.';

  @override
  String get pricingTitleLead => '점수는 그만.';

  @override
  String get pricingTitleAccent => '이제 말해 보세요.';

  @override
  String get pricingSubtitle => '무료든 Pro든 별점도, 10점 만점 점수도 없어요.';

  @override
  String get pricingYearlySaves => '연간 결제: 30% 절약';

  @override
  String get pricingBillingLabel => '결제 주기';

  @override
  String get pricingMonthly => '월간';

  @override
  String get pricingYearly => '연간';

  @override
  String get pricingPlanLabel => '요금제';

  @override
  String get pricingPlanFree => '무료';

  @override
  String get pricingTagFree => '나만의 목소리를 찾는 분께';

  @override
  String get pricingLeadFree => '영화 이야기를 시작하는 데 필요한 모든 것.';

  @override
  String get pricingPerMonth => '/월';

  @override
  String get pricingPerYear => '/년';

  @override
  String get pricingBilledMonthly => '매월 결제';

  @override
  String get pricingBilledYearly => '매년 결제';

  @override
  String get pricingNoPayment => '결제 필요 없음';

  @override
  String get pricingPanelFreeTitle => 'BFilm Free';

  @override
  String get pricingFeatNoStars => '별점은 없어요. 직접 말하세요.';

  @override
  String get pricingFeatTaggedAds => '광고 있음, 모두 “광고”로 표시';

  @override
  String get pricingFeatJoinChallenges => '모든 챌린지 참여';

  @override
  String get pricingCtaFree => 'Free 계속 쓰기';

  @override
  String get pricingFinePrint =>
      '가격은 미국 달러이며 세금은 별도예요. 표시된 가격으로 갱신돼요. 다음 결제일 전에 언제든 해지할 수 있어요.';

  @override
  String get profileTabStats => '통계';

  @override
  String profileStatsWeekTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이번 주에 감상 $count개를 올렸어요.',
      zero: '이번 주에는 감상이 없어요.',
    );
    return '$_temp0';
  }

  @override
  String profileStatsWeekReactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '지금까지 반응 $count개를 받았어요.',
      zero: '아직 반응이 없어요.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsWeekEmpty => '감상을 올리고 사람들의 반응을 보세요.';

  @override
  String profileStatsLastWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '그 전주에는 $count개였어요.',
      zero: '그 전주에는 없었어요.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsTakesTitle => '내 감상';

  @override
  String get profileStatsReactions => '반응';

  @override
  String get profileStatsComments => '댓글';

  @override
  String get profileStatsMostReacted => '반응이 가장 많은 감상';

  @override
  String profileStatsReactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '반응 $count개',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsNoTakes => '내 감상과 사람들의 반응이 여기에 보여요.';

  @override
  String get profileStatsCollectionsTitle => '내 컬렉션';

  @override
  String get profileStatsCollections => '컬렉션';

  @override
  String get profileStatsFilms => '영화';

  @override
  String get profileStatsLikesAndSaves => '좋아요와 저장';

  @override
  String get profileStatsTrendingTop => '지금 내 컬렉션에서 가장 인기';

  @override
  String profileStatsAddsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이번 주 $count번 추가됨',
    );
    return '$_temp0';
  }

  @override
  String profileStatsInCollection(String name) {
    return '$name에 있음';
  }

  @override
  String get profileStatsTrendingMore => '내 컬렉션의 다른 인기 영화';

  @override
  String get profileStatsTrendingNone => '이번 주에는 컬렉션에 인기 영화가 없어요.';

  @override
  String get profileStatsMostCollected => '가장 많은 컬렉션에 담긴 영화';

  @override
  String profileStatsInCollections(int count) {
    return '내 컬렉션 $count개에 있음';
  }

  @override
  String get profileStatsTopCollection => '좋아요를 가장 많이 받은 컬렉션';

  @override
  String profileStatsLikesSaves(int likes, int saves) {
    return '좋아요 $likes개, 저장 $saves개';
  }

  @override
  String get profileStatsNoCollections => '컬렉션을 만들면 어떤 영화가 인기인지 볼 수 있어요.';

  @override
  String get profileStatsInboxTitle => '메시지';

  @override
  String get profileStatsInboxBody =>
      '누구와 가장 많이 이야기하는지, 얼마나 빨리 답하는지, 어떤 추천이 통했는지.';

  @override
  String get profileStatsInboxSoon => '아직 이용할 수 없어요.';

  @override
  String get profileStatsInboxRequest => '미리 써 보기 신청';

  @override
  String get profileStatsInboxRequested => '신청이 접수됐어요. 열리면 알려 드릴게요.';

  @override
  String get profileStatsLoadFailed => '통계를 불러오지 못했어요.';

  @override
  String get profileStatsWatchingTitle => '영화 감상';

  @override
  String get profileStatsWatched => '본 영화';

  @override
  String get profileStatsThisWeek => '이번 주';

  @override
  String get profileStatsLast30Days => '최근 30일';

  @override
  String profileStatsWatchlistBalance(int watched, int waiting) {
    return '본 영화 $watched편, 볼 영화 $waiting편';
  }

  @override
  String profileStatsWatchlistAddedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이번 주에 볼 영화에 $count편을 추가했어요.',
      zero: '이번 주에 볼 영화에 추가한 것이 없어요.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsLastWatched => '마지막으로 본 영화';

  @override
  String profileStatsWatchedOn(String date) {
    return '$date에 봄';
  }

  @override
  String get profileStatsWaitingLongest => '볼 영화에서 가장 오래 기다린 영화';

  @override
  String profileStatsAddedOn(String date) {
    return '$date에 추가';
  }

  @override
  String get profileStatsNoWatching => '영화를 본 영화로 표시하거나 볼 영화에 추가하면 여기에 보여요.';

  @override
  String get profileStatsBiggestCollection => '가장 큰 컬렉션';

  @override
  String profileStatsFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '영화 $count편',
    );
    return '$_temp0';
  }

  @override
  String get homeWhatsNew => '지금 떠오르는 영화는?';

  @override
  String get challengeFriend => '친구에게 도전장 보내기';

  @override
  String get challengeRemindNote => '끝내거나 거절할 때까지 며칠마다 친구에게 알림이 가요.';

  @override
  String challengeFrom(String name) {
    return '$name님이 도전장을 보냈어요.';
  }

  @override
  String get challengeNoReminders => '괜찮아요';

  @override
  String get viewAsList => '목록으로 보기';

  @override
  String get viewAsCalendar => '달력으로 보기';

  @override
  String get calendarNothing => '이날은 아무것도 없어요.';

  @override
  String ageRatingNote(String code) {
    return '미국 등급 $code';
  }

  @override
  String get composerHelp => '이건 뭔가요?';

  @override
  String get composerHelpDiscussion => '영화나 인물에 대해 이야기를 시작해요.';

  @override
  String get composerHelpQuestion => '답을 듣고 싶은 걸 물어보세요.';

  @override
  String get composerHelpPoll => '선택지 2~4개로 투표를 받아요.';

  @override
  String get composerHelpScene => '한 장면을 이름과 함께 이야기해요.';

  @override
  String get sagaGroupHeroes => '슈퍼히어로';

  @override
  String get sagaGroupScifi => 'SF와 판타지';

  @override
  String get sagaGroupAction => '액션과 모험';

  @override
  String get sagaGroupDrama => '범죄와 드라마';

  @override
  String get challengeNoFriends => '아직 참여한 친구가 없어요.';

  @override
  String get challengeFriends => '친구';

  @override
  String get composerThink => '어떻게 봤어요?';

  @override
  String get composerSpoilers => '스포일러';

  @override
  String get listNewTitle => '새 목록';

  @override
  String listStepOf(int step, int count) {
    return '$step/$count';
  }

  @override
  String get listAdd => '추가';

  @override
  String get listAdded => '추가됨';

  @override
  String get listStart => '영화를 한 편 이상 추가하세요. “Batman”을 검색해 보세요.';

  @override
  String get listYourName => '목록 이름을 지어 주세요';

  @override
  String get listDescription => '설명 (선택)';

  @override
  String get listCreateNow => '만들기';

  @override
  String unfollowConfirm(String name) {
    return '$name님을 언팔로우할까요? 더 이상 친구가 아니게 돼요.';
  }

  @override
  String get settingsAccount => '계정';

  @override
  String get settingsPhoto => '사진';

  @override
  String get settingsName => '이름';

  @override
  String get settingsCurrentPassword => '현재 비밀번호';

  @override
  String get settingsNewPassword => '새 비밀번호';

  @override
  String get settingsSetPassword => '설정 안 됨';

  @override
  String get settingsWrongPassword => '현재 비밀번호가 아니에요.';

  @override
  String get settingsNameTaken => '이미 사용 중인 이름이에요.';

  @override
  String get settingsNameRules => '글자, 숫자, . _ - 만 쓰고 띄어쓰기는 안 돼요.';

  @override
  String get settingsEmailTaken => '다른 계정이 쓰는 이메일이에요.';

  @override
  String get settingsPasswordFirst => '먼저 비밀번호를 설정하세요. 그다음 이메일을 바꿀 수 있어요.';

  @override
  String get settingsPasswordNote => '다른 기기에서는 로그아웃돼요.';

  @override
  String get settingsTooMany => '시도가 너무 많아요. 한 시간 뒤에 다시 하세요.';

  @override
  String get settingsSaved => '저장했어요';

  @override
  String get randomOpen => '영화 보기';

  @override
  String statsSeen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '영화 $count편을 봤어요.',
    );
    return '$_temp0';
  }

  @override
  String statsHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '모두 $count시간이에요.',
    );
    return '$_temp0';
  }

  @override
  String statsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '볼 영화에 $count편이 더 기다려요.',
    );
    return '$_temp0';
  }

  @override
  String statsKnown(int known, int total) {
    return '$total편 중 $known편으로 계산했어요. 나머지는 영화 페이지를 열면 더해져요.';
  }

  @override
  String get statsGenres => '장르';

  @override
  String get statsDirectors => '감독';

  @override
  String get statsDecades => '연대';

  @override
  String statsDecade(int decade) {
    return '$decade년대';
  }

  @override
  String get statsRecords => '기록';

  @override
  String get statsLongest => '가장 긴';

  @override
  String get statsShortest => '가장 짧은';

  @override
  String get statsOldest => '가장 오래된';

  @override
  String get statsNewest => '가장 최근';

  @override
  String get statsPosts => '감상과 리스트';

  @override
  String get listReportTitle => '이 리스트 신고';

  @override
  String get whoToFollow => '팔로우 추천';

  @override
  String get followOn => '팔로잉';

  @override
  String get navLightMode => '라이트 모드';

  @override
  String get navDarkMode => '다크 모드';

  @override
  String get collectionsActors => '배우';

  @override
  String get collectionsStudios => '스튜디오';

  @override
  String suggestionTitleFor(String title) {
    return '$title 추천하기';
  }

  @override
  String get suggestionChange => '변경';

  @override
  String get suggestionFindFriend => '친구 검색';

  @override
  String get suggestionNoFriendFound => '그 이름의 친구가 없어요.';

  @override
  String filmTakeInvite(String title) {
    return '$title, 어땠나요?';
  }

  @override
  String get filmYourTake => '내 감상';

  @override
  String get takeEditedMark => '수정됨';

  @override
  String get takeHistory => '수정 기록';

  @override
  String get takeHistoryNow => '현재';

  @override
  String get takeHistoryNone => '이전 버전은 저장되지 않았어요.';

  @override
  String get takeHistoryFailed => '기록을 불러오지 못했어요. 다시 시도하세요.';

  @override
  String get gamesSoon => '게임이 여기로 와요';

  @override
  String get gamesSoonBody => '친구와 함께하는 영화 게임. 아직 할 수 있는 게임은 없어요.';

  @override
  String get statsCountries => '국가';

  @override
  String get statsMostDirectors => '가장 많이 본 감독';

  @override
  String get statsActors => '가장 많이 본 배우';

  @override
  String get statsSubgenres => '하위 장르';

  @override
  String get statsFeelings => '나의 평균 감상';

  @override
  String get statsHabits => '관람 습관';

  @override
  String get statsHabitsNote => '본 영화로 표시한 날을 기준으로 세요.';

  @override
  String get statsMonths => '월별';

  @override
  String get statsYears => '연도별';

  @override
  String get statsStreak => '최장 연속';

  @override
  String get statsRewatch => '재관람 비율';

  @override
  String get statsFavourite => '가장 많이 본 영화';

  @override
  String get statsReading => '영화 정보를 아직 읽는 중이에요. 잠시 후 다시 보세요.';

  @override
  String statsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String statsStreakNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '지금 $count일',
    );
    return '$_temp0';
  }

  @override
  String statsFelt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '평가한 $count편 기준',
    );
    return '$_temp0';
  }

  @override
  String statsRewatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count편을 다시 봤어요',
      zero: '아직 다시 본 영화가 없어요',
    );
    return '$_temp0';
  }

  @override
  String get homePost => '게시';

  @override
  String get homeSearchHint => 'Search films';

  @override
  String get homeThemeSwitch => '라이트와 다크 전환';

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
      other: '답글 $count개',
      zero: '답글',
    );
    return '$_temp0';
  }

  @override
  String get homeAddWatchlist => '볼 영화에 추가';

  @override
  String get homeOnWatchlist => '볼 영화에 있음';

  @override
  String get homePeopleTalking => '지금 이야기 중';

  @override
  String get homeSpoilerShow => '보기';

  @override
  String homeKindOnFilm(String kind, String film) {
    return '$film $kind';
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
  String get homeComposerPollHint => '질문하기';

  @override
  String homeComposerChoice(int number) {
    return '선택지 $number';
  }

  @override
  String get homeComposerAddChoice => '선택지 추가';

  @override
  String get homeComposerSpoilers => '스포일러 포함';

  @override
  String get homeComposerNewList => '목록 만들기';

  @override
  String get homeComposerCancel => '취소';

  @override
  String get homeComposerPosting => '게시하는 중';

  @override
  String get linkGone => '페이지가 없어졌거나 링크가 잘못됐어요.';

  @override
  String get discussionWrite => '답글 쓰기';

  @override
  String get discussionKeys => '단축키: J와 K로 답글 이동, R로 답글, Esc로 입력창 나가기.';

  @override
  String get discussionLike => '좋아요';

  @override
  String get discussionDislike => '싫어요';

  @override
  String get discussionPhoto => '사진 열기';

  @override
  String get exploreFilterLists => '리스트';

  @override
  String get exploreFilterEmpty => '아직 아무것도 없어요.';

  @override
  String get exploreMoreFailed => '이전 게시물을 불러오지 못했어요.';

  @override
  String get searchAllHint => '영화, 출연진, 제작진, 영화 팬 검색';

  @override
  String get searchTabFilms => '영화';

  @override
  String get searchTabPeople => '사람';

  @override
  String get searchSeeAllPeople => '모든 사람 보기';

  @override
  String searchNoFilms(String query) {
    return '“$query” 영화를 찾지 못했어요';
  }

  @override
  String get authReasonReact => '로그인하고 좋아요와 투표를 하세요';

  @override
  String get authReasonReply => '로그인하고 답글을 남기세요';

  @override
  String get authReasonSave => '로그인하고 저장하세요';

  @override
  String get authReasonShare => '로그인하고 친구에게 보내세요';

  @override
  String get authReasonReport => '로그인하고 신고하세요';

  @override
  String get authReasonPost => '로그인하고 감상을 나누세요';

  @override
  String get authReasonPeople => '로그인하고 프로필을 보세요';

  @override
  String get authProfilesTitle => '프로필은 회원만 볼 수 있어요';

  @override
  String get authProfilesBody => '로그인하고 사람들이 본 영화, 리스트, 감상을 보세요.';

  @override
  String get authUsernameNotEmail => '사용자 이름은 모두에게 보이니 이메일 주소는 쓰지 마세요';

  @override
  String get guestIntroTitle => '사람들이 영화에 대해 하는 말을 읽어 보세요';

  @override
  String get guestIntroBody =>
      '읽는 건 무료이고 누구나 할 수 있어요. 가입하면 답글을 쓰고, 볼 영화를 저장하고, 감상을 나눌 수 있어요.';

  @override
  String get homeSeeDiscussions => '사람들의 이야기 보기';

  @override
  String get notificationsEmptyHint =>
      '아직 아무것도 없어요. 누군가 답하거나 멘션하거나 영화를 보내면 여기에 보여요.';

  @override
  String get profileFindFilm => '이야기할 영화 찾기';

  @override
  String get challengesShowAll => 'Show all challenges';

  @override
  String get exploreFilterTopics => '토픽';

  @override
  String get exploreFilterDiscussions => '토론';

  @override
  String get exploreTopicsAll => '모든 토픽';

  @override
  String get postKindTopic => '토픽';

  @override
  String get composerTitle => '제목';

  @override
  String get composerSubject => '영화나 제작진 검색';

  @override
  String get composerSubjectOptional => '영화 또는 인물 (선택)';

  @override
  String get composerSceneFilm => '어떤 영화의 장면인가요?';

  @override
  String get composerSceneName => '장면 이름';

  @override
  String composerNothingFound(String query) {
    return '“$query”을(를) 찾지 못했어요';
  }

  @override
  String get composerMissingTitle => '제목을 추가하세요';

  @override
  String get composerRemoveSubject => '다른 것 고르기';

  @override
  String get composerRemovePhoto => '사진 삭제';

  @override
  String get createSubjectPhotoShort => '사진';

  @override
  String get jobDirector => '감독';

  @override
  String get jobActor => '배우';

  @override
  String get jobWriter => '각본';

  @override
  String get jobProducer => '제작';

  @override
  String get jobCrew => '제작진';

  @override
  String get topicAboutPerson => '이 인물에 대해';

  @override
  String get composerDetails => '자세한 내용';

  @override
  String get composerMissingDetails => '자세한 내용을 추가하세요';

  @override
  String get composerMissingSubject => '영화나 인물을 고르거나 동영상을 추가하세요';

  @override
  String get composerVideoChecking => '동영상 확인 중';

  @override
  String get composerVideoKind => 'MP4, MOV, WebM 동영상을 사용하세요.';

  @override
  String get composerVideoTooLarge => '동영상은 최대 50MB까지예요.';

  @override
  String get composerVideoOpenFailed => '동영상을 열지 못했어요. 다시 시도하세요.';

  @override
  String get composerVideoUnplayable =>
      '여기서 재생할 수 없는 동영상이라 다른 사람도 못 볼 수 있어요. MP4로 시도해 보세요.';

  @override
  String get composerRemoveVideo => '동영상 삭제';

  @override
  String get composerVideoUploading => '동영상을 올리는 중이에요. 이 페이지를 닫지 마세요.';

  @override
  String get topicVideoFailed => '이 동영상을 불러오지 못했어요.';

  @override
  String get topicVideoMute => '음소거';

  @override
  String get topicVideoUnmute => '음소거 해제';

  @override
  String get topicVideoExitFull => '전체 화면 나가기';

  @override
  String get searchTabCrew => '출연진과 제작진';

  @override
  String get searchTabMembers => '회원';

  @override
  String get searchRecent => '최근';

  @override
  String get searchClearRecent => '지우기';

  @override
  String get searchBrowseFilms => '영화 찾아보기';

  @override
  String get searchPopular => '가장 인기';

  @override
  String get searchByYear => '연도별';

  @override
  String get searchByGenre => '장르별';

  @override
  String get searchByStreaming => '스트리밍 서비스별';

  @override
  String get searchByCountry => '국가별';

  @override
  String get searchByLanguage => '언어별';

  @override
  String searchSeeAll(String query) {
    return '“$query” 결과 모두 보기';
  }

  @override
  String get authYourAccount => '내 계정';

  @override
  String get authChooseUsername => '사용자 이름 정하기';

  @override
  String get authChooseUsernameBody => '이 이름이 감상 옆에 보여요.';

  @override
  String get authEmailHint => '이메일 주소 입력';

  @override
  String get authPasswordHint => '비밀번호 입력';

  @override
  String get authNewPasswordHint => '비밀번호 정하기';

  @override
  String get authUsernameHint => '예: noir_fan';

  @override
  String get authEmailTaken => '이미 계정이 있는 이메일이에요. 로그인하거나 다른 이메일을 쓰세요.';

  @override
  String get authUsernameTaken => '이미 쓰고 있는 이름이에요. 다른 이름을 써 보세요.';

  @override
  String get authNext => '다음';

  @override
  String get onboardingFaceTitle => '프로필에 얼굴을 만들어 주세요';

  @override
  String get onboardingFaceBody => '나만의 꿀벌을 꾸미거나 사진을 올리세요.';

  @override
  String get onboardingUploadPhoto => '사진 올리기';

  @override
  String get onboardingUseBee => '꿀벌 만들기';

  @override
  String get onboardingBeeMood => '표정';

  @override
  String get onboardingBeeSkin => '꿀벌';

  @override
  String get onboardingBeeSurprise => '무작위로 꾸미기';

  @override
  String beeMoodName(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'open': '차분함',
        'happy': '행복',
        'wink': '윙크',
        'sleepy': '졸림',
        'wide': '놀람',
        'love': '사랑',
        'starry': '반짝반짝',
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
        'ivory': '아이보리',
        'honey': '허니',
        'rose': '핑크',
        'coral': '코랄',
        'mint': '민트',
        'sky': '블루',
        'lilac': '라일락',
        'gold': '골드',
        'other': '$skin',
      },
    );
    return '$_temp0';
  }

  @override
  String get onboardingBeeColor => '배경';

  @override
  String get onboardingBeeProp => '의상';

  @override
  String get onboardingGenresTitle => '어떤 영화를 좋아하나요?';

  @override
  String get onboardingGenresBody => '하나 이상 고르세요. 톱 5에 넣을 영화를 보여 드려요.';

  @override
  String get onboardingFindFilm => '모든 영화 검색';

  @override
  String get onboardingNoFilms => '영화를 찾지 못했어요. 맞춤법을 확인하세요.';

  @override
  String get onboardingPeopleTitle => '팔로우할 사람 찾기';

  @override
  String get onboardingPeopleBody => '하트를 가장 많이 받는 사람들이에요. 고른 사람을 팔로우해요.';

  @override
  String get onboardingRequested => '요청함';

  @override
  String get onboardingPeopleEmpty => '첫 회원 중 한 명이에요. 나중에 프로필에서 사람들을 추가하세요.';

  @override
  String get onboardingLoadFailed => '불러오지 못했어요. 연결을 확인하세요.';

  @override
  String get onboardingDoneTitle => '준비됐어요';

  @override
  String get onboardingDoneBody => '여기서 영화를 이야기하는 방법은 두 가지예요.';

  @override
  String get onboardingTakeName => '감상';

  @override
  String get onboardingTakeBody => '영화 한 편이 준 느낌.';

  @override
  String get onboardingTakeSample => '그 마지막 장면이 아직도 생각나요.';

  @override
  String get onboardingTopicName => '토픽';

  @override
  String get onboardingTopicBody => '다른 사람들이 답하는 질문이나 토론.';

  @override
  String get onboardingTopicSample => '기억을 지우고 다시 보고 싶은 영화는?';

  @override
  String get onboardingStart => '둘러보기 시작';

  @override
  String onboardingTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '감상 $count개',
    );
    return '$_temp0';
  }

  @override
  String beePropName(String prop) {
    String _temp0 = intl.Intl.selectLogic(
      prop,
      {
        'none': '없음',
        'glasses3d': '3D 안경',
        'shades': '선글라스',
        'heartGlasses': '하트 안경',
        'patch': '안대',
        'beret': '베레모',
        'crown': '왕관',
        'wizardHat': '마법사 모자',
        'cowboyHat': '카우보이 모자',
        'topHat': '실크해트',
        'partyHat': '파티 모자',
        'headphones': '헤드폰',
        'bowTie': '나비넥타이',
        'scarf': '목도리',
        'popcorn': '팝콘',
        'clapper': '슬레이트',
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
        'sunset': '노을',
        'aurora': '오로라',
        'ocean': '바다',
        'candy': '캔디',
        'neon': '네온',
        'lagoon': '라군',
        'sage': '세이지',
        'night': '나이트 블루',
        'velvet': '벨벳 레드',
        'amber': '앰버',
        'plum': '플럼',
        'ink': '블랙',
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
        'g1': '액션',
        'g2': '모험',
        'g3': '애니메이션',
        'g33': '일본 애니메이션',
        'g31': '전기',
        'g4': '코미디',
        'g5': '범죄',
        'g6': '다큐멘터리',
        'g7': '드라마',
        'g8': '가족',
        'g9': '판타지',
        'g10': '역사',
        'g11': '공포',
        'g12': '음악',
        'g32': '뮤지컬',
        'g13': '미스터리',
        'g14': '로맨스',
        'g15': 'SF',
        'g29': '스포츠',
        'g17': '스릴러',
        'g18': '전쟁',
        'g19': '서부극',
        'other': '$fallback',
      },
    );
    return '$_temp0';
  }

  @override
  String get filmCast => '출연진';

  @override
  String get filmCrew => '제작진';

  @override
  String get filmWatchCountry => '미국 기준 서비스와 가격이에요.';

  @override
  String filmShowAll(int count) {
    return '$count개 모두 보기';
  }

  @override
  String filmFeltBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count명',
    );
    return '$_temp0';
  }

  @override
  String get collectionsEdit => '편집';

  @override
  String collectionsFind(int count) {
    return '영화 $count편에서 찾기';
  }

  @override
  String get collectionsWatchedEmpty => '본 영화가 여기에 모여요.';

  @override
  String get collectionsWatchlistEmpty => '뭘 볼지 모르는 저녁을 위해 영화를 저장해 두세요.';

  @override
  String get challengesLead => '시리즈, 배우, 감독, 스튜디오를 친구와 함께 보세요.';

  @override
  String get challengeNew => '새 챌린지';

  @override
  String get challengesFind => '영화, 배우, 감독, 스튜디오로 검색';

  @override
  String get challengesFilterJoined => '참여 중';

  @override
  String get challengesFilterMine => '내가 만든 것';

  @override
  String get challengesGroupInvites => '초대받았어요';

  @override
  String get challengesGroupPeople => '사람들이 만든 챌린지';

  @override
  String get challengesPeopleEmpty => '아직 참여할 공개 챌린지가 없어요. 첫 챌린지를 만들어 보세요.';

  @override
  String get challengesNothingJoined => '참여한 컬렉션이 여기에 보여요.';

  @override
  String get challengesNothingMine => '영화를 몇 편 고르고 이름을 정해 친구를 초대하세요.';

  @override
  String get challengesNothingDone => '완료한 컬렉션이 여기에 보여요.';

  @override
  String challengesNothingFound(String query) {
    return '“$query”을(를) 찾지 못했어요.';
  }

  @override
  String challengeNext(String title) {
    return '다음: $title';
  }

  @override
  String challengeIncludes(String title) {
    return '$title 포함';
  }

  @override
  String get challengeJoin => '참여하기';

  @override
  String get challengeDecline => '괜찮아요';

  @override
  String get challengeLeave => '챌린지 나가기';

  @override
  String get challengeLeaveConfirm => '이 챌린지에서 나갈까요? 영화는 내 리스트에 남아요.';

  @override
  String get challengeInvite => '친구 초대';

  @override
  String get challengeShare => '공유';

  @override
  String get challengeMenu => '더 보기';

  @override
  String get challengeEdit => '챌린지 편집';

  @override
  String get challengeDelete => '챌린지 삭제';

  @override
  String get challengeDeleteConfirm => '모든 참여자에게서 이 챌린지를 삭제할까요?';

  @override
  String get challengePrivate => '비공개';

  @override
  String get challengePublic => '공개';

  @override
  String get challengeJoinNote => '참여자는 내가 어떤 영화를 봤는지 볼 수 있어요.';

  @override
  String get challengeFilms => '영화';

  @override
  String get challengePeople => '참여자';

  @override
  String get challengeActivity => '활동';

  @override
  String get challengesActivityTitle => '내 컬렉션에서';

  @override
  String get challengeActivityEmpty => '누군가 참여하거나 영화를 보면 여기에 보여요.';

  @override
  String get challengeYou => '나';

  @override
  String challengeEventJoined(String name) {
    return '$name님이 참여했어요';
  }

  @override
  String challengeEventWatched(String name, String film) {
    return '$name님이 $film을(를) 봤어요';
  }

  @override
  String challengeEventFinished(String name) {
    return '$name님이 모든 영화를 봤어요';
  }

  @override
  String get challengeYouJoined => '참여했어요';

  @override
  String challengeYouWatched(String film) {
    return '$film을(를) 봤어요';
  }

  @override
  String get challengeYouFinished => '모든 영화를 봤어요';

  @override
  String challengeMark(String title) {
    return '$title을(를) 본 영화로 표시';
  }

  @override
  String challengeUnmark(String title) {
    return '$title을(를) 안 본 영화로 표시';
  }

  @override
  String get challengeFailed => '잘 안 됐어요. 다시 시도하세요.';

  @override
  String get challengeFormName => '이름';

  @override
  String get challengeFormNameHint => '한 달 동안 스코세이지';

  @override
  String get challengeFormAbout => '어떤 챌린지인가요 (선택)';

  @override
  String get challengeFormAboutHint => '일주일에 두 편 보고 열띠게 이야기하기';

  @override
  String get challengeFormWho => '누가 참여할 수 있나요';

  @override
  String get challengeFormPublic => '누구나 찾아서 참여할 수 있어요.';

  @override
  String get challengeFormPrivate => '초대한 친구만 볼 수 있어요.';

  @override
  String get challengeFormSearch => '추가할 영화 검색';

  @override
  String get challengeFormNeedsName => '이름을 정하세요';

  @override
  String get challengeFormNeedsFilms => '영화를 2편 이상 추가하세요';

  @override
  String get challengeFormFull => '챌린지에는 영화를 30편까지 담을 수 있어요';

  @override
  String challengeFormRemove(String title) {
    return '$title 삭제';
  }

  @override
  String get challengeFormCreate => '챌린지 만들기';

  @override
  String get challengeFormDiscard => '저장하지 않고 나갈까요?';

  @override
  String get chatChallengeShared => '챌린지를 공유했어요';

  @override
  String get chatYouSharedChallenge => '챌린지를 공유했어요';

  @override
  String get challengeSuggestPopular => '인기 챌린지';

  @override
  String challengeSuggestIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '챌린지 $count개 참여 중',
    );
    return '$_temp0';
  }

  @override
  String challengeSuggestMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '챌린지 $count개 만듦',
    );
    return '$_temp0';
  }

  @override
  String get profileChangePhoto => '사진 변경';

  @override
  String get profileCoverLabel => '커버';

  @override
  String get profileAddCover => '커버 추가';

  @override
  String get profileChangeCover => '커버 변경';

  @override
  String get profileBioLabel => '소개';

  @override
  String get profileBioPrompt => '어떤 영화를 좋아하나요?';

  @override
  String get profileTheirNoTakes => '아직 감상이 없어요.';

  @override
  String get profileTheirNoFilms => '아직 영화나 리스트가 없어요.';

  @override
  String get aboutNewHere => '처음이신가요?';

  @override
  String get aboutStory => '우리 이야기';

  @override
  String get aboutPrivacy => '개인정보 보호';

  @override
  String get ourStoryTitle => '10점 만점에 7점, 뭐가요?';

  @override
  String get ourStoryTenFeelings => '10점 만점 대신 열두 가지 느낌.';

  @override
  String get ourStoryTalk =>
      '저희는 영화를 사랑하고 영화 이야기를 너무 많이 하는 두 사람이에요. 엔딩 크레딧이 오르고 불이 켜지면 벌써 마지막 장면으로 다투고 있어요. 나가는 길에도, 집에 가는 길에도, 다음 날 메시지로도요.';

  @override
  String get ourStoryNumber =>
      '그러다 한 사람이 생각을 남기려고 앱을 열면, 앱은 숫자를 물었어요. 7점? 8점? 밤새 잠 못 들게 한 영화도 화요일이면 잊은 영화와 같은 점수를 받곤 했죠.';

  @override
  String get ourStoryScore => '점수는 얼마나 좋았는지만 말해요. 무엇이 좋았는지는 말해 주지 않아요.';

  @override
  String get ourStoryQuestion =>
      '그래서 서로 다른 질문을 하기 시작했어요. “얼마나 좋았어?”가 아니라 “어떤 느낌이었어?”라고요. 가슴이 아팠다. 머리를 한 대 맞은 듯했다. 웃다가 웃은 게 미안해졌다. 그런 대답이라면 몇 시간이고 이야기할 수 있었어요.';

  @override
  String get ourStoryPlace =>
      '그런 대화를 위한 곳이 필요했어요. 영화 팬들이 느낀 것을 나누고, 자기 생각을 지키고, 사람을 통해 영화를 만나고, 서로 도전하며, 우리 모두가 사랑하는 영화로 이어지는 곳이요.';

  @override
  String get ourStoryBuilt =>
      '찾을 수 없어서 직접 만들었어요. 영화를 보는 방식이 아니라 그 경험을 나누는 방식을 바꾸려고요.';

  @override
  String get ourStoryBeeTitle => '왜 꿀벌인가요?';

  @override
  String get ourStoryBee =>
      '꿀벌은 밖으로 나가 좋은 것을 찾고, 돌아와 친구들에게 어디 있는지 알려 줘요. 저희는 영화로 똑같이 해요.';

  @override
  String get ourStoryEnd => '점수는 덜.\n느낌은 더.\n영화는 더 많이.';

  @override
  String get ourStorySigned => 'BFilm의 두 사람';

  @override
  String get guideTitle => '방금 영화를 봤어요. 이제 뭘 할까요?';

  @override
  String get guideLead =>
      'BFilm은 점수 없이 영화를 이야기하는 곳이에요. 엔딩 크레딧부터 그룹 채팅까지 이렇게 흘러가요. 아래 화면은 실제로 움직이니 눌러 보세요.';

  @override
  String get guideFeelTitle => '어떤 느낌이었는지 말하기';

  @override
  String get guideFeel =>
      '“정말 좋았어요”부터 “지루한”까지 열두 가지 느낌 중 세 개까지 고르세요. 영화마다 다른 사람들이 무엇을 느꼈는지도 볼 수 있어요.';

  @override
  String get guideTakeTitle => '감상 쓰기';

  @override
  String get guideTake =>
      '감상은 영화 한 편에 대한 내 생각이에요. 한 줄이어도, 한 페이지여도 좋아요. 스포일러를 표시하면 아무도 실수로 읽지 않아요.';

  @override
  String get guideTakeSample => '결말을 알고 있었는데도 숨을 죽였어요.';

  @override
  String get guideTopicTitle => '토픽 열기';

  @override
  String get guideTopic =>
      '토픽은 대화의 시작이에요. 질문, 토론, 투표, 한 장면 모두 좋아요. 영화나 영화를 만드는 사람에 대한 것이면 돼요.';

  @override
  String get guideTopicSample => '두 번째 볼 때에야 이해한 영화는?';

  @override
  String get guideTopTitle => '톱 5 고르기';

  @override
  String get guideTop =>
      '내 프로필을 열면 좋아하는 다섯 편이 가장 먼저 보여요. 컬렉션에서 고를 수 있고, 본 영화와 볼 영화, 리스트도 거기에 있어요.';

  @override
  String get guideRaceTitle => '친구들과 겨루기';

  @override
  String get guideRace =>
      '영화 2~30편으로 챌린지를 만들고 친구를 초대하세요. 영화를 볼 때마다 모두 필름 위를 한 칸씩 나아가요.';

  @override
  String get guideRaceNext => '한 편 더 보기';

  @override
  String get guideRaceAgain => '처음부터 다시';

  @override
  String get guideChatTitle => '함께 이야기하기';

  @override
  String get guideChat => '친구나 그룹과 채팅하며 감상, 리스트, 챌린지를 보내세요.';

  @override
  String get guideChatOne => '방금 다 봤어. 물어볼 게 많아.';

  @override
  String get guideChatTwo => '드디어! 결말부터 얘기하자.';

  @override
  String get guideChatThree => '마음을 추스를 시간 한 시간만 줘.';

  @override
  String get guideEndGuest => '읽기는 누구나 할 수 있어요. 글을 쓰고 답하고 채팅하려면 무료 계정을 만드세요.';

  @override
  String get guideEnd => '이게 전부예요. 나머지는 영화예요.';

  @override
  String get privacyTitle => '내 개인정보';

  @override
  String get privacyLead =>
      '게시물은 공개돼요. 채팅은 나와 채팅 상대만 볼 수 있어요. BFilm에는 광고도 분석 도구도 없고, 데이터를 팔지 않아요.';

  @override
  String get privacyWho => '누가 무엇을 볼 수 있나요';

  @override
  String get privacyEveryone => '모든 사람';

  @override
  String get privacyEveryoneNote => '계정이 없어도 볼 수 있어요';

  @override
  String get privacyEveryoneSees => '감상과 토픽\n댓글\n리스트\n함께 보이는 이름과 사진';

  @override
  String get privacyMembers => '회원';

  @override
  String get privacyMembersNote => 'BFilm에 로그인한 모든 사람';

  @override
  String get privacyMembersSee =>
      '커버, 소개, 톱 5\n본 영화와 볼 영화\n참여 중인 공개 챌린지와 진행 상황\n팝콘 통을 연속으로 채운 날수(숨길 수 있어요)';

  @override
  String get privacyChosen => '내가 고른 사람';

  @override
  String get privacyChosenNote => '친구와 내가 초대한 사람';

  @override
  String get privacyChosenSee => '채팅과 그 안에서 보낸 것\n비공개 챌린지 (참여자만)';

  @override
  String get privacyOnlyYou => '나만';

  @override
  String get privacyOnlyYouNote => '다른 사람에게는 보이지 않아요';

  @override
  String get privacyOnlyYouSees => '이메일 주소\n저장한 게시물과 리스트';

  @override
  String get privacyKeep => '저희가 보관하는 것';

  @override
  String get privacyKeepAccount =>
      '계정: 이메일, 사용자 이름, 비밀번호예요. 비밀번호는 알아볼 수 없게 저장되어 저희도 읽을 수 없어요. Google로 로그인하면 이메일, 이름, 다음에 알아볼 수 있는 ID를 받아요.';

  @override
  String get privacyKeepAdded =>
      '내가 추가한 것: 사진과 소개, 영화, 느낌, 감상, 토픽, 댓글, 리스트, 챌린지, 친구, 저장한 것.';

  @override
  String get privacyKeepChats =>
      '채팅은 어느 기기에서나 볼 수 있도록 저희 서버에 저장돼요. 종단간 암호화는 되어 있지 않아요. 일대일 채팅에서는 마지막으로 읽은 시간을 상대가 볼 수 있어요.';

  @override
  String get privacyHelpers => 'BFilm 운영을 돕는 회사';

  @override
  String get privacyHelpersLead =>
      '각 회사가 한 가지 일을 맡아요. 기기가 이 회사들과 직접 연결되면 다른 웹사이트처럼 IP 주소가 전달돼요.';

  @override
  String get privacyRender => '서버와 데이터베이스를 운영해요.';

  @override
  String get privacySupabase => '사람들이 올린 사진과 동영상을 보관해요.';

  @override
  String get privacyGoogle => '로그인 페이지에 버튼을 보여 주고, 선택하면 로그인해 줘요.';

  @override
  String get privacyYoutube => '예고편을 재생해요.';

  @override
  String get privacyPosters => '영화 포스터와 배우, 감독의 사진을 보내 줘요.';

  @override
  String get privacyTranslate =>
      '웹사이트를 브라우저에 전달해요. 앱의 요청을 저희 서버에 전달하고, 요청하면 게시물을 번역해요. 번역기는 게시물 내용만 받고 이름은 받지 않아요. 가입하거나 로그인할 때 브라우저의 기술 정보와 인터넷 주소로 사람인지 확인해요.';

  @override
  String get privacyDevice => '기기에 남는 것';

  @override
  String get privacyDeviceBody =>
      '로그인 상태, 테마와 언어, 스포일러 표시 여부, 저녁 알림, 최근 검색, 본 친구 스토리를 기기에 기억해요. 다른 웹사이트에서 추적하는 데 쓰지 않아요.';

  @override
  String get privacyDelete => '변경과 삭제';

  @override
  String get privacyDeleteBody =>
      '감상, 토픽, 댓글, 리스트, 챌린지, 메시지를 언제든 편집하거나 삭제하고 프로필도 바꿀 수 있어요. 삭제한 메시지는 채팅의 모든 사람에게서 사라져요.';

  @override
  String get privacyDeleteAccount => '계정 전체를 삭제하는 버튼은 아직 없어요.';

  @override
  String privacyContact(String email) {
    return '$email(으)로 문의하세요';
  }

  @override
  String get privacyChanges => '내용이 바뀌면';

  @override
  String get privacyChangesBody =>
      'BFilm이 새로운 것을 수집하거나 공유하기 시작하면 이 페이지에서 알려 드릴게요.';

  @override
  String privacyChanged(String date) {
    return '마지막 변경: $date';
  }

  @override
  String get coverChoose => '커버 고르기';

  @override
  String get coverUpload => '내 사진 쓰기';

  @override
  String get coverGradients => '그라데이션';

  @override
  String get coverColors => '단색';

  @override
  String get coverRemove => '커버 삭제';

  @override
  String coverColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(
      color,
      {
        'sand': '샌드',
        'peach': '피치',
        'honey': '허니',
        'sage': '세이지',
        'sky': '스카이 블루',
        'lilac': '라일락',
        'brick': '벽돌색',
        'forest': '포레스트 그린',
        'navy': '네이비',
        'graphite': '그래파이트',
        'other': '$color',
      },
    );
    return '$_temp0';
  }

  @override
  String get spoilerAlert => '스포일러 주의';

  @override
  String get exploreFilter => '필터';

  @override
  String get exploreFilterHint => '영화, 배우, 제작진';

  @override
  String get exploreFilterDone => '완료';

  @override
  String get jobCinematographer => '촬영 감독';

  @override
  String get jobComposer => '음악';

  @override
  String get jobEditor => '편집';

  @override
  String exploreFilterClear(String name) {
    return '$name 필터 해제';
  }

  @override
  String exploreFilterNothing(String name) {
    return '아직 $name에 대한 글이 없어요.';
  }

  @override
  String get exploreFilterShowAll => '모두 보기';

  @override
  String get spoilersShow => '스포일러 보기';

  @override
  String get spoilersShowNote => '스포일러가 있는 게시물이 경고 없이 열려요.';

  @override
  String get postSheetTakeBody => '영화를 고르고 느낌을 말하기';

  @override
  String get postSheetTopic => '토픽';

  @override
  String get postSheetTopicBody => '질문하거나 토론, 투표 시작하기';

  @override
  String get postSheetList => '리스트';

  @override
  String get postSheetListBody => '함께 묶고 싶은 영화들';

  @override
  String get postSheetChallenge => '챌린지';

  @override
  String get postSheetChallengeBody => '친구들과 여러 영화 보기';

  @override
  String get composerPageTitle => '새 글';

  @override
  String get shelfPopular => '인기 영화';

  @override
  String get shelfFriends => '친구들에게 인기';

  @override
  String get shelfSoon => '개봉 예정';

  @override
  String shelfFriendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '친구 $count명',
    );
    return '$_temp0';
  }

  @override
  String get shelfFriendsEmpty => '친구들이 보고 저장한 영화가 여기에 보여요.';

  @override
  String get shelfFindFriends => '친구 찾기';

  @override
  String get shelfNext => '다음 영화';

  @override
  String get shelfBack => '이전 영화';

  @override
  String get activityTab => '활동';

  @override
  String get activityToday => '오늘';

  @override
  String activityShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '둘 다 본 영화 $count편',
    );
    return '$_temp0';
  }

  @override
  String get activitySeenToo => '나도 봤어요';

  @override
  String activityWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '영화 $count편을 봤어요',
      one: '봤어요',
    );
    return '$_temp0';
  }

  @override
  String get activityWatchlist => '보고 싶어 해요';

  @override
  String get activityTopFive => '최애 다섯 편에 추가';

  @override
  String get activityPosted => '게시했어요';

  @override
  String activityReplied(String name) {
    return '$name님에게 답글을 남겼어요';
  }

  @override
  String get activityRepliedYours => '내게 답글을 남겼어요';

  @override
  String get activityRepliedOwn => '자기 게시물에 답글을 남겼어요';

  @override
  String activityLiked(String name) {
    return '$name님의 게시물을 좋아해요';
  }

  @override
  String get activityLikedYours => '내 게시물을 좋아해요';

  @override
  String get activityListMade => '리스트를 만들었어요';

  @override
  String activityListReplied(String name) {
    return '$name님의 리스트에 댓글을 남겼어요';
  }

  @override
  String get activityListRepliedYours => '내 리스트에 댓글을 남겼어요';

  @override
  String get activityListRepliedOwn => '자기 리스트에 댓글을 남겼어요';

  @override
  String activityListLiked(String name) {
    return '$name님의 리스트를 좋아해요';
  }

  @override
  String get activityListLikedYours => '내 리스트를 좋아해요';

  @override
  String get activityOwnNote => '친구들이 내 프로필에서 보는 내용이에요. 다른 사람은 볼 수 없어요.';

  @override
  String activityEmpty(String name) {
    return '아직 아무것도 없어요. $name님이 보고, 쓰고, 좋아한 것이 여기에 보여요.';
  }

  @override
  String get activityEmptyOwn => '아직 아무것도 없어요. 내가 보고, 쓰고, 좋아한 것이 친구들에게 보여요.';

  @override
  String get activityOlder => '이전 활동 보기';

  @override
  String get translateAll => '모두 번역';

  @override
  String get translateAllHint => '게시물과 모든 답글 번역';

  @override
  String get translateAllBusy => '번역 중…';

  @override
  String get translateNothing => '이미 모두 내 언어로 되어 있어요.';

  @override
  String get translatePartly => '일부는 번역하지 못했어요.';

  @override
  String get tourPick =>
      '붕붕! 저는 BFilm 꿀벌이에요. 어떤 언어로 수다 떨까요? 고르시면 태어날 때부터 한 척할게요.';

  @override
  String get tourWelcome => '어서 오세요, 소중한 첫 사용자님!';

  @override
  String get tourAbout =>
      'BFilm은 영화를 사랑하는 사람들의 집이에요. 생각을 말하고, 친구들의 느낌을 보고, 목록을 만들고, 오늘 밤 볼 영화를 찾아요. 첫 번째로 와 주셔서 정말 기뻐요. 더듬이까지 닦았답니다.';

  @override
  String get tourStart => '투어 시작';

  @override
  String get tourNext => '다음';

  @override
  String get tourBack => '이전';

  @override
  String get tourMore => '더 알려줘';

  @override
  String get tourSkip => '질문으로 가기';

  @override
  String get tourSkipAll => '투어 닫기';

  @override
  String get tourReplay => '투어 보기';

  @override
  String get tourComposeSay => '모든 건 이 한 줄에서 시작해요. 눌러서 영화에 대한 생각을 들려주세요.';

  @override
  String get tourComposeMore =>
      '감상, 질문, 투표, 영상까지. 스포일러는 누가 용기 낼 때까지 흐려요. 결말을 말했다가 아직도 따돌림 중이에요.';

  @override
  String get tourSearchSay => '영화를 찾으세요? 영화, 제작진, 회원을 여기서 한 번에.';

  @override
  String get tourSearchMore => '/ 키를 누르면 바로 뛰어갈게요. 소풍 가는 저보다 빨라요.';

  @override
  String get tourFilmsSay => '포스터 하나하나가 문이에요. 줄거리, 출연진, 볼 수 있는 곳, 예고편이 있어요.';

  @override
  String get tourFilmsMore => '영화 페이지에서 감정을 3개까지 골라요. ‘배고픔’은 없어요. 물어봤어요.';

  @override
  String get tourInboxSay => '대화는 여기에 있어요. 1:1도, 그룹도.';

  @override
  String get tourInboxMore => '영화를 대화로 바로 보내요. ‘이건 꼭 봐!’ 버튼이 드디어 생겼어요.';

  @override
  String get tourListsSay => '프로필: 좋아하는 영화, 본 영화, 볼 영화, 내 목록.';

  @override
  String get tourListsMore => '오늘 못 고르겠으면 목록에서 랜덤으로 뽑고 제 탓을 하세요.';

  @override
  String get tourChallengesSay => '챌린지: 시리즈 전체를 한 편씩 완주해요.';

  @override
  String get tourChallengesMore => '친구에게 도전하세요. 카드와 알림이 가요. 팝콘은 없어요. 제가 먹었어요.';

  @override
  String get tourBellSay => '종 모양은 답글, 멘션, 친구 요청을 알려줘요.';

  @override
  String get tourBellMore => '빨간 숫자는 내 의견에 의견이 있는 사람이 있다는 뜻.';

  @override
  String get tourPostSay => '급하세요? 이 버튼은 어느 페이지에서든 글쓰기를 열어요.';

  @override
  String get tourPostMore => '뜨거울 때 쓰세요. 꿀과 달리 의견은 식어요.';

  @override
  String get tourThemeSay => '올빼미형? 아침 꿀벌형? 여기서 밝기를 바꿔요.';

  @override
  String get tourThemeMore => '영화관 느낌은 어둡게, 일하는 척은 밝게.';

  @override
  String get tourProfileSay => '그리고 이게 나예요. 감상, 통계, 커버.';

  @override
  String get tourProfileMore =>
      '영화에 대한 생각이 바뀌었나요? 감상을 수정하세요. 전 그럴 일이 없어요. 늘 옳거든요.';

  @override
  String get tourAskTrip => '날아가기 전에, 여행은 어땠나요?';

  @override
  String get tourAskBetter => '무엇을 고쳐야 할까요? 솔직하게요, 저는 침이 있어요.';

  @override
  String get tourAskHint => '헷갈림, 부족함, 별로, 좋음…';

  @override
  String get tourAskFriend => '마지막: 친구를 초대하시겠어요?';

  @override
  String get tourYes => '네';

  @override
  String get tourMaybe => '아마도';

  @override
  String get tourNotYet => '아직은';

  @override
  String get tourSend => '보내기';

  @override
  String get tourBye =>
      '고마워요! 정말 즐거웠어요. 이제 앱은 당신 거예요. 보고 싶으면 작은 꿀벌을 누르세요. 붕바이!';

  @override
  String get tourCopy => '내 답변 복사';

  @override
  String get tourCopied => '복사했어요! 초대해 준 분에게 보내는 메시지에 붙여 넣으세요.';

  @override
  String get tourStay => '앱에 남기';

  @override
  String get tourExploreSay =>
      '여기는 ‘둘러보기’, 마을 광장이에요. 전체, 감상, 토픽, 리스트 중 골라 보세요.';

  @override
  String get tourExploreMore =>
      '감상은 영화에 대한 의견, 토픽은 대화, 리스트는 애정으로 쌓은 영화예요. 필터로 좁힐 수 있어요.';

  @override
  String get tourWatchTask =>
      '첫 번째 퀘스트! 검색에서 영화를 찾아 열고 ‘볼 영화’를 눌러요. 기다릴게요. 간식 있어요.';

  @override
  String get tourWatchHint =>
      '검색창을 누르고 Matrix 같은 제목을 입력한 뒤 영화를 고르고 시계 버튼을 눌러요.';

  @override
  String get tourWatchDone => '대단해요! 저장됐어요. 영화의 밤까지 컬렉션의 ‘볼 영화’에서 기다려요.';

  @override
  String get tourOpenTask => '퀘스트 2: 왼쪽의 ‘컬렉션’을 열어요. 영웅은 이쪽.';

  @override
  String get tourOpenHint => '작은 카드 더미 버튼이에요. 못 지나쳐요.';

  @override
  String get tourOpenDone => '경기장을 찾았네요. 시리즈가 종류별로 정리돼 있어요.';

  @override
  String get tourJoinTask => '퀘스트 3: 마음에 드는 시리즈를 골라 ‘참여’를 눌러요.';

  @override
  String get tourJoinHint => '카드를 열고 ‘참여’를 눌러요. 작품들이 ‘볼 영화’에 자동으로 들어가요.';

  @override
  String get tourJoinDone => '참여 완료! 시리즈 전체가 ‘볼 영화’에 담겼어요.';

  @override
  String get tourPretendTask => '이제 하나 봤다고 해 봐요. 영화의 작은 동그라미를 체크하세요.';

  @override
  String get tourPretendHint => '내 계정에 실제로 표시돼요. 다시 누르거나 ‘실행 취소’로 되돌려요.';

  @override
  String get tourPretendDone => '짠! ‘본 영화’로 옮겨졌고, 내 얼굴이 필름 위에서 앞으로 갔어요.';

  @override
  String get tourTrackSay => '이 필름이 경주예요. 얼굴은 본 편수 위치에 서서 누가 앞서는지 보여요.';

  @override
  String get tourTrackMore => '전부 보면 승리. 지면… 팝콘이 있어요.';

  @override
  String tourFriendTask(String name) {
    return '마지막 퀘스트: 팔로우. $name 님을 검색해 프로필에서 ‘팔로우’를 눌러요.';
  }

  @override
  String tourFriendHint(String name) {
    return '검색창에 $name 입력, 회원을 고른 뒤 ‘팔로우’를 눌러요.';
  }

  @override
  String tourFriendDone(String name) {
    return '팔로우 완료! $name 님이 좋아할 거예요. 저라면 그래요.';
  }

  @override
  String get tourSkipTask => '이 퀘스트 건너뛰기';

  @override
  String get tourHide => '숨기기';

  @override
  String get tourGuest => '일부 퀘스트는 계정이 필요해요. 만든 뒤 저를 다시 불러 주세요.';

  @override
  String get tourSendNote => '답변은 BFilm 팀에게 전달돼요. 로그인 상태면 사용자 이름도 함께요.';

  @override
  String get tourSent => '답변이 팀에 도착했어요. ✓';

  @override
  String get tourSendFailed => '보내지 못했어요. 다시 시도하거나, 복사해서 초대해 준 분께 보내 주세요.';

  @override
  String get tourRetry => '다시 시도';

  @override
  String get privacyKeepReview =>
      '투어 후기(보낸 경우): 답변과 언어, 로그인 상태면 계정도 저장해요. BFilm 팀만 읽어요.';

  @override
  String get randomPick => '영화 골라 주기';

  @override
  String get randomHint => '길게 누른 채 움직이다가 놓으면 선택돼요';

  @override
  String get randomClose => '닫기';

  @override
  String get exploreFilterPopular => '인기';

  @override
  String get shelfThisWeek => '이번 주';

  @override
  String get shelfThisMonth => '이번 달';

  @override
  String get sideHide => '숨기기';

  @override
  String get sideShow => '보기';

  @override
  String get favoritesFind => '추가할 영화 검색';

  @override
  String get challengePickTitle => '함께 뭘 볼까요?';

  @override
  String challengePickNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '컬렉션 $count개로 계속',
      zero: '컬렉션을 고르세요',
    );
    return '$_temp0';
  }

  @override
  String get filmLogRewatch => '재관람 기록';

  @override
  String get filmWatchHistory => '시청 기록';

  @override
  String get filmRemoveWatched => '본 영화에서 제거';

  @override
  String get filmRewatchLogged => '재관람을 기록했어요';

  @override
  String filmLastWatched(String date) {
    return '마지막 시청: $date';
  }

  @override
  String get filmFirstWatch => '첫 관람';

  @override
  String get filmRewatch => '재관람';

  @override
  String get authForgotTitle => '비밀번호를 잊으셨나요?';

  @override
  String get authForgotBody => '이메일을 입력하세요. 새 비밀번호를 정할 수 있는 코드를 보내 드려요.';

  @override
  String get authForgotSend => '코드 보내기';

  @override
  String get authCodeTitle => '이메일을 확인하세요';

  @override
  String authCodeBody(String email) {
    return '$email 계정이 BFilm에 있으면 6자리 코드가 곧 도착해요. 15분 동안 쓸 수 있어요. 스팸함도 확인하세요.';
  }

  @override
  String get authCodeLabel => '6자리 코드';

  @override
  String get authCodeWrong => '코드가 틀렸거나 만료됐어요.';

  @override
  String get authCodeAgain => '새 코드 보내기';

  @override
  String authCodeAgainIn(int seconds) {
    return '$seconds초 뒤에 새 코드를 보낼 수 있어요';
  }

  @override
  String get authNewPasswordTitle => '새 비밀번호 정하기';

  @override
  String get authNewPasswordBody => '여기서는 로그인되고 다른 기기에서는 로그아웃돼요.';

  @override
  String get authNewPasswordSave => '저장하고 로그인';

  @override
  String get authNewPasswordDone => '비밀번호를 바꿨어요';

  @override
  String get authResetUnavailable => '지금은 비밀번호를 재설정할 수 없어요. 나중에 다시 시도하세요.';

  @override
  String get authResetTooMany => '너무 여러 번 시도했어요. 잠시 뒤에 다시 시도하세요.';

  @override
  String get collectionWatchAll => '모두 감상해 보세요.';

  @override
  String filmYourTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '내 감상',
    );
    return '$_temp0';
  }

  @override
  String get filmOtherTakes => '다른 사람들의 감상';

  @override
  String get takeWriteAgain => '더 하고 싶은 말이 있나요?';

  @override
  String get takeMissingFeeling => '먼저 느낌을 골라 주세요';

  @override
  String takeEditLeftHours(int count) {
    return '$count시간 동안 더 수정할 수 있어요';
  }

  @override
  String takeEditLeftMinutes(int count) {
    return '$count분 동안 더 수정할 수 있어요';
  }

  @override
  String get takeEditClosed => '감상은 24시간 동안만 수정할 수 있어요. 보관하거나 삭제할 수는 있어요.';

  @override
  String get takeActionArchive => '보관';

  @override
  String get takeActionUnarchive => '되돌리기';

  @override
  String get takeArchived => '보관했어요. 이제 나만 볼 수 있어요.';

  @override
  String get takeBroughtBack => '다시 모두에게 보여요.';

  @override
  String get takeArchiveFailed => '처리하지 못했어요. 다시 시도해 주세요.';

  @override
  String takesArchived(int count) {
    return '보관됨 $count개';
  }

  @override
  String get takesArchivedNote => '나만 볼 수 있어요.';

  @override
  String get filmNoStory => '아직 줄거리가 없어요.';

  @override
  String get streakTitle => '팝콘 통';

  @override
  String streakDays(int count) {
    return '$count일';
  }

  @override
  String streakInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '일 연속',
      one: '일',
    );
    return '$_temp0';
  }

  @override
  String streakRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 연속',
      one: '1일',
    );
    return '$_temp0';
  }

  @override
  String streakDayNumber(int count) {
    return '$count일째';
  }

  @override
  String get streakSpilled => '팝콘이 쏟아졌어요.';

  @override
  String streakSpilledBody(int count) {
    return '$count일 동안 지켰어요. 오늘부터 다시 채워 보세요.';
  }

  @override
  String get streakEmpty => '통이 비어 있어요.';

  @override
  String get streakEmptyBody => '오늘 작은 일 하나만 하면 차기 시작해요.';

  @override
  String get streakAtRisk => '팝콘이 곧 쏟아져요.';

  @override
  String streakAtRiskBody(int count) {
    return '자정 전에 작은 일 하나만 하면 $count일을 지킬 수 있어요.';
  }

  @override
  String get streakNotYet => '오늘 작은 일 하나로 이어 가세요.';

  @override
  String get streakFull => '통이 가득 찼어요!';

  @override
  String streakMoreShort(int count) {
    return '$count일만 더 하면 가득 차요';
  }

  @override
  String get streakSafe => '오늘은 채웠어요';

  @override
  String get streakReact => '반응하기';

  @override
  String get streakReactBody => '감상이나 영화에';

  @override
  String get streakComment => '댓글 달기';

  @override
  String get streakCommentBody => '토론에';

  @override
  String get streakLog => '영화 기록';

  @override
  String get streakLogBody => '(본 영화)';

  @override
  String get streakSavePicture => '이미지 저장';

  @override
  String streakShareText(int count) {
    return 'BFilm에서 $count일째 팝콘 통을 채우고 있어요.';
  }

  @override
  String get streakOnProfile => '이름 옆에 표시';

  @override
  String get streakRemind => '오후 8시에 알림';

  @override
  String get streakRemindWeb => '브라우저에서 BFilm이 열려 있는 동안 작동해요';

  @override
  String get streakRemindOff => 'BFilm 알림이 꺼져 있어요. 먼저 설정에서 허용해 주세요.';

  @override
  String get guideStreakTitle => '매일 들러 보세요';

  @override
  String get guideStreak => '반응, 댓글, 영화 기록. 하루에 하나면 팝콘 통이 채워져요.';

  @override
  String get guideStreakTry => '눌러서 하루 더하기';

  @override
  String get privacyKeepStreak =>
      '팝콘 통: 반응, 댓글, 게시, 영화 기록을 한 날과 기기의 시차. 하루가 현지 자정에 끝나도록 하기 위해서예요.';

  @override
  String noticeOnePerson(String name) {
    return '$name님';
  }

  @override
  String noticeTwoPeople(String one, String two) {
    return '$one님과 $two님';
  }

  @override
  String noticeManyPeople(String name, int count) {
    return '$name님 외 $count명';
  }

  @override
  String noticeBothSeen(String film) {
    return '둘 다 $film을(를) 봤어요.';
  }

  @override
  String get noticeFriendsNow => '이제 친구예요. 영화로 말을 걸어 보세요.';

  @override
  String noticePicked(String name, String film) {
    return '$name님이 $film을(를) 골라 줬어요';
  }

  @override
  String noticeSentTake(String name, String film) {
    return '$name님이 $film 감상을 보냈어요';
  }

  @override
  String noticeWatchedYours(String name, String film) {
    return '$name님이 회원님 덕분에 $film을(를) 봤어요';
  }

  @override
  String noticeTheyFelt(String feeling) {
    return '느낌: $feeling';
  }

  @override
  String noticeSaving(String name) {
    return '$name님이 회원님의 추천을 담아 뒀어요';
  }

  @override
  String noticeOnTheirList(String film) {
    return '$film이(가) 볼 영화에 들어갔어요.';
  }

  @override
  String noticeWroteAbout(String name, String film) {
    return '$name님이 $film에 대해 썼어요';
  }

  @override
  String get noticeDoYouAgree => '회원님도 본 영화예요. 같은 생각인가요?';

  @override
  String noticeMadeList(String name, String list) {
    return '$name님이 리스트를 만들었어요: $list';
  }

  @override
  String noticeListSeen(String films, int seen) {
    return '$films. $seen편은 이미 봤어요.';
  }

  @override
  String noticeOpinion(String name) {
    return '$name님이 회원님 생각을 궁금해해요';
  }

  @override
  String noticeAnsweredTake(int count, String who, String film) {
    return '$who이 $film 감상에 답했어요';
  }

  @override
  String noticeAnsweredPost(int count, String who) {
    return '$who이 회원님 글에 답했어요';
  }

  @override
  String noticeChangedMind(String name, String film) {
    return '$film에 대한 $name님의 생각을 바꿨어요';
  }

  @override
  String noticeFairPoint(String name) {
    return '$name님은 생각이 다르지만 일리 있다고 해요';
  }

  @override
  String noticeReplied(String name) {
    return '$name님이 답글을 남겼어요';
  }

  @override
  String noticeMentioned(String name) {
    return '$name님이 회원님을 멘션했어요';
  }

  @override
  String noticeMentionedIn(String name, String list) {
    return '$name님이 $list에서 회원님을 멘션했어요';
  }

  @override
  String noticeLikedTake(int count, String who, String film) {
    return '$who이 $film 감상을 좋아해요';
  }

  @override
  String noticeLikedPost(int count, String who) {
    return '$who이 회원님 글을 좋아해요';
  }

  @override
  String noticeLikedComment(int count, String who) {
    return '$who이 회원님 댓글을 좋아해요';
  }

  @override
  String noticeLikedList(int count, String who, String list) {
    return '$who이 $list 리스트를 좋아해요';
  }

  @override
  String noticeListComment(int count, String who, String list) {
    return '$who이 $list에 댓글을 남겼어요';
  }

  @override
  String get noticeFirstAnswer => '질문에 첫 답변이 달렸어요';

  @override
  String get noticeTopicBusy => '회원님의 토픽이 뜨거워요';

  @override
  String noticeAnswersToday(int count) {
    return '오늘 답변 $count개';
  }

  @override
  String noticePollVotes(int count) {
    return '$count명이 회원님 투표에 참여했어요';
  }

  @override
  String noticeLeads(String option, int percent) {
    return '$option이(가) $percent%로 앞서요';
  }

  @override
  String noticeTakeSaves(int count) {
    return '$count명이 회원님 글을 저장했어요';
  }

  @override
  String noticeListSaves(int count, String list) {
    return '$count명이 $list을(를) 저장했어요';
  }

  @override
  String get noticeComeBack => '다시 보고 싶어 해요.';

  @override
  String get noticeNextFromYou => '다음 영화는 회원님 리스트에서 고를지도 몰라요.';

  @override
  String noticeTakeTop(String film) {
    return '$film에서 회원님 감상이 1위예요';
  }

  @override
  String get noticeMostLiked => '가장 많은 좋아요를 받았어요.';

  @override
  String noticeFeltSame(String name, String film) {
    return '$name님도 $film에서 같은 걸 느꼈어요';
  }

  @override
  String noticeBothSaid(String feeling) {
    return '둘 다 같은 느낌: $feeling.';
  }

  @override
  String noticeYouLoved(String film, String name) {
    return '회원님은 $film을(를) 사랑했지만 $name님은 아니었어요';
  }

  @override
  String noticeTheyLoved(String name, String film) {
    return '$name님은 $film을(를) 사랑했지만 회원님은 아니었어요';
  }

  @override
  String get noticeExplain => '누군가는 설명해야겠네요.';

  @override
  String noticeJustWatched(String name, String film) {
    return '$name님이 방금 $film을(를) 봤어요';
  }

  @override
  String get noticeAskThem => '회원님도 본 영화예요. 어땠는지 물어보세요.';

  @override
  String noticeFriendsWatched(int count, String film) {
    return '이번 주에 친구 $count명이 $film을(를) 봤어요';
  }

  @override
  String get noticeNotYou => '이제 회원님만 남았어요.';

  @override
  String noticeWatchedFromList(String name, String film) {
    return '$name님이 회원님의 볼 영화 $film을(를) 봤어요';
  }

  @override
  String noticeFilmMatch(String who, String film) {
    return '회원님과 $who이 $film을(를) 보고 싶어 해요';
  }

  @override
  String get noticeMovieNight => '영화의 밤 어때요?';

  @override
  String noticeFilmBusy(String film) {
    return '지금 $film 이야기가 한창이에요';
  }

  @override
  String noticeLastHour(int count) {
    return '지난 한 시간 동안 답변 $count개';
  }

  @override
  String noticeChallenge(String name, String title) {
    return '$name님의 도전장: $title';
  }

  @override
  String noticeWaiting(String name) {
    return '$name님이 기다리고 있어요';
  }

  @override
  String noticeTookChallenge(String name) {
    return '$name님이 도전을 받아들였어요';
  }

  @override
  String noticePassed(String name) {
    return '$name님이 회원님을 앞질렀어요';
  }

  @override
  String get noticeOneLeft => '한 편 남았어요';

  @override
  String noticeFinishWith(String title, String film) {
    return '$film만 보면 $title 완주예요.';
  }

  @override
  String noticeFinished(String name, String title) {
    return '$name님이 $title을(를) 완주했어요';
  }

  @override
  String noticeToGo(int count) {
    return '회원님은 $count편 남았어요.';
  }

  @override
  String get noticeLastOne => '회원님만 빼고 모두 끝냈어요';

  @override
  String noticeKeepSeat(String title) {
    return '$title. 자리를 맡아 뒀어요.';
  }

  @override
  String noticeYouFinished(String title) {
    return '$title을(를) 완주했어요';
  }

  @override
  String get noticeBucketFull => '팝콘 통이 가득 찼어요!';

  @override
  String noticeShowOff(int count) {
    return '$count일 연속이에요. 자랑해 보세요.';
  }

  @override
  String noticeWhy(String feeling) {
    return '$feeling. 왜 그랬나요?';
  }

  @override
  String noticeStillFresh(String film) {
    return '$film의 여운이 남아 있을 때예요.';
  }

  @override
  String noticeWaits(String film) {
    return '$film이(가) 아직 기다리고 있어요';
  }

  @override
  String noticeWeeks(int count) {
    return '볼 영화에 담은 지 $count주 됐어요.';
  }

  @override
  String noticeOnService(String film, String service) {
    return '이제 $service에서 $film을(를) 볼 수 있어요';
  }

  @override
  String get noticeItsOnYours => '볼 영화에 담아 둔 영화예요.';

  @override
  String noticeOut(String film) {
    return '$film이(가) 개봉했어요';
  }

  @override
  String get noticeWaitedFor => '기다리던 영화예요.';

  @override
  String noticeYearAgo(String film) {
    return '1년 전 오늘 $film을(를) 봤어요';
  }

  @override
  String noticeStillTrue(String feeling) {
    return '그때는 $feeling. 지금도 그런가요?';
  }

  @override
  String get noticeSeeAgain => '다시 볼까요?';

  @override
  String noticeFilmCount(int count) {
    return '벌써 $count편이에요';
  }

  @override
  String noticeNumberWas(int count, String film) {
    return '$count번째는 $film이었어요.';
  }

  @override
  String noticeTopThree(int rank) {
    return '지난주 $rank위였어요';
  }

  @override
  String get noticeAmongLiked => '회원님 감상이 큰 사랑을 받았어요.';

  @override
  String get noticeWeek => '나의 한 주 영화';

  @override
  String noticeWeekMostly(String films, String feeling) {
    return '$films, 대부분 $feeling.';
  }

  @override
  String noticeClosest(String name) {
    return '취향이 가장 비슷한 사람: $name님.';
  }

  @override
  String noticeFriendsAway(int count) {
    return '친구들이 영화 $count편을 봤어요';
  }

  @override
  String get noticeWhileAway => '자리를 비운 사이에요.';

  @override
  String noticeCameUp(String film, int count) {
    return '$film이(가) $count번 나왔어요.';
  }

  @override
  String get noticeBetterTogether => '영화는 친구와 함께할 때 더 좋아요';

  @override
  String get noticeTrust => '취향을 믿을 수 있는 사람을 찾아보세요.';

  @override
  String get noticeEditClosing => '감상을 수정할 수 있는 마지막 한 시간이에요';

  @override
  String noticeStaysAsIs(String film) {
    return '$film 감상이에요. 이후에는 그대로 남아요.';
  }

  @override
  String noticeMinutesLeft(int count) {
    return '$count분 남음';
  }

  @override
  String get noticePassword => '비밀번호가 변경됐어요';

  @override
  String get noticeSecure => '본인이 아닌가요? 계정을 보호하세요.';

  @override
  String get noticeEmail => '이메일이 변경됐어요';

  @override
  String noticeEmailNow(String email) {
    return '지금은 $email예요. 본인이 아닌가요?';
  }

  @override
  String get noticeAddToWatch => '볼 영화에 담기';

  @override
  String get noticeOnToWatch => '볼 영화에 담았어요';

  @override
  String noticeKeptTold(String name) {
    return '볼 영화에 담았어요. $name님도 알아요.';
  }

  @override
  String get noticeRead => '읽기';

  @override
  String get noticeAsk => '물어보기';

  @override
  String get noticeTalk => '이야기하기';

  @override
  String get noticeSeeList => '리스트 보기';

  @override
  String get noticeAnswer => '답하기';

  @override
  String get noticeJoinIn => '참여하기';

  @override
  String get noticeSeeResult => '결과 보기';

  @override
  String get noticePlan => '날짜 정하기';

  @override
  String get noticeWatchNext => '다음 영화 보기';

  @override
  String get noticeSeeRace => '경주 보기';

  @override
  String get noticeCatchUp => '따라잡기';

  @override
  String get noticeCongratulate => '축하하기';

  @override
  String get noticeSeeIt => '보기';

  @override
  String get noticeStartAgain => '다시 시작하기';

  @override
  String get noticeSaveBucket => '지키기';

  @override
  String get noticeSeeFilm => '영화 보기';

  @override
  String get noticeSeeStats => '통계 보기';

  @override
  String get noticeSeeBoard => '순위표 보기';

  @override
  String get noticeNotMe => '제가 아니에요';

  @override
  String get noticeYouReplied => '답했어요';

  @override
  String get noticeYouAreIn => '참여 중';

  @override
  String noticeDraftAsk(String film) {
    return '$film 어땠어?';
  }

  @override
  String noticeDraftNight(String film) {
    return '$film 같이 볼래? 언제가 좋아?';
  }

  @override
  String noticeDraftWellDone(String title) {
    return '$title 완주 축하해!';
  }

  @override
  String get noticeTabAnswers => '답변';

  @override
  String get noticeTabYou => '나';

  @override
  String get noticeFewer => '이런 알림 줄이기';

  @override
  String noticeQuietNow(String part) {
    return '$part: 이제 조용히 받아요';
  }

  @override
  String get noticeSettingsHint => '꺼도 목록에는 남아요. 숫자와 배너만 나오지 않아요.';

  @override
  String get noticeSetFriends => '친구와 추천';

  @override
  String get noticeSetAnswers => '답변과 좋아요';

  @override
  String get noticeSetCommon => '함께 아는 영화';

  @override
  String get noticeSetChats => '채팅';

  @override
  String get noticeSetMe => '팝콘, 알림, 요약';

  @override
  String get noticeSetMatch => '같은 영화를 보고 싶을 때';

  @override
  String get noticeSetMatchBody => '두 사람의 볼 영화에 같은 영화가 있으면 알려 줘요. 친구도 켠 경우에만요.';

  @override
  String get noticeSafetyNote => '계정 보안 알림은 항상 켜져 있어요.';

  @override
  String noticeNewMessages(int count) {
    return '새 메시지 $count개';
  }

  @override
  String noticeAddedYou(String name, String group) {
    return '$name님이 회원님을 $group에 초대했어요';
  }

  @override
  String get noticeSayHello => '인사하기';

  @override
  String noticeChoosing(String group) {
    return '$group에서 고르는 중';
  }

  @override
  String get noticeVote => '투표하기';

  @override
  String noticeReacted(String name) {
    return '$name님이 회원님 메시지에 반응했어요';
  }

  @override
  String noticeShouldStay(String group) {
    return '$group, 계속할까요?';
  }

  @override
  String get noticeOwnerLeaves => '방장이 나가려고 해요. 24시간 남았어요.';

  @override
  String noticeWhoOwns(String group) {
    return '$group을(를) 누가 맡을까요?';
  }

  @override
  String get noticeGroupStays => '그룹은 계속돼요. 한 명을 골라 주세요.';

  @override
  String noticeGroupYours(String group) {
    return '이제 $group을(를) 회원님이 맡아요';
  }

  @override
  String get noticeHourToVote => '투표 마감 1시간 전이에요';

  @override
  String get topicEditTitle => '주제 편집';

  @override
  String get commentEditTitle => '댓글 편집';

  @override
  String get editSaved => '변경 내용을 저장했어요.';

  @override
  String get commentDeleteTitle => '이 댓글을 삭제할까요?';

  @override
  String get commentDeleteBody => '답글과 함께 모두에게서 삭제돼요.';

  @override
  String get commentDeleted => '댓글을 삭제했어요.';

  @override
  String get composerCover => '영화 또는 인물';

  @override
  String get composerOptional => '선택';

  @override
  String get composerRemoveCover => '빼기';

  @override
  String composerRemoveChoice(int number) {
    return '선택지 $number 삭제';
  }

  @override
  String get commentDeleteAlone => '모두에게서 삭제돼요.';

  @override
  String get editDiscardBody => '원래대로 남아요.';

  @override
  String get editDropped => '변경 내용을 버렸어요.';

  @override
  String get takeDiscardTitle => '이 감상을 버릴까요?';
}
