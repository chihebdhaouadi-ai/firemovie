// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get listStepFilms => '映画';

  @override
  String get listStepName => '名前';

  @override
  String get listFilmsLead => 'どんなリストにしますか？';

  @override
  String get listFilmsSub => '映画を検索して追加しましょう。この順番でみんなに表示されます。';

  @override
  String get listSearchPrompt => '映画を検索して追加';

  @override
  String get listSearchMore => 'さらに映画を探すか、リストに名前をつけましょう';

  @override
  String get listDragToReorder => 'ドラッグして並べ替え';

  @override
  String get listNameLead => 'リストに名前をつける';

  @override
  String get listNameSub => '覚えやすい短い名前がおすすめです。';

  @override
  String get listEditFilms => '映画を編集';

  @override
  String get listMissingFilms => '映画を1本以上追加してください';

  @override
  String get listMissingName => '投稿するにはリストに名前をつけてください';

  @override
  String get listPreviewUntitled => '無題のリスト';

  @override
  String get listDiscardTitle => 'このリストを破棄しますか？';

  @override
  String get listDiscardEditTitle => '変更を破棄しますか？';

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
  String get createStepFilm => '映画';

  @override
  String get createStepWrite => '書く';

  @override
  String get createStepStyle => '確認';

  @override
  String get createFilmLead => 'どの映画についてですか？';

  @override
  String get createFilmSub => '投稿は映画か写真についてのものです。アンケートは単独で作れます。';

  @override
  String get createStartPoll => 'アンケートを作る';

  @override
  String get createWriteSub => '形式を選んで、書きましょう。';

  @override
  String get createWritePollSub => '質問をひとつ、選択肢を2〜4つ用意しましょう。';

  @override
  String get createStyleLead => '仕上げ';

  @override
  String get createStyleSub => 'ネタバレを隠して、投稿を確認しましょう。';

  @override
  String get createSpoilerOnHint => 'タップするまでぼかして表示されます。';

  @override
  String get createSpoilerOffHint => 'すぐに全員に表示されます。';

  @override
  String get createLivePreview => 'プレビュー';

  @override
  String get createSummaryNoFilm => '映画なし：アンケート';

  @override
  String get createSummarySpoiler => 'ネタバレ注意で隠されています';

  @override
  String get createSummaryVisible => 'すぐに全員に表示されます';

  @override
  String get createMissingFilm => '続けるには映画を選んでください';

  @override
  String get createMissingPhoto => '続けるには写真を選んでください';

  @override
  String get createMissingText => '続けるには何か書いてください';

  @override
  String get createMissingScene => '続けるにはシーンに名前をつけてください';

  @override
  String get createMissingFeeling => 'どう感じたか選んでください';

  @override
  String get createMissingOptions => '選択肢を2つ以上追加してください';

  @override
  String get createBack => '戻る';

  @override
  String get createDiscardTitle => 'この投稿を破棄しますか？';

  @override
  String get createDiscardBody => '書いた内容は保存されません。';

  @override
  String get createDiscard => '破棄';

  @override
  String get createKeepEditing => '編集を続ける';

  @override
  String get createPosted => '投稿しました';

  @override
  String createStepOf(int number, int total, String name) {
    return 'ステップ $number/$total：$name';
  }

  @override
  String homePointsLabel(int points) {
    return '$points Points';
  }

  @override
  String get homeTop5Title => 'お気に入りの映画';

  @override
  String get homeTop5AddLabel => 'トップ5に映画を追加';

  @override
  String get homeCollectionsTitle => 'コレクション';

  @override
  String get homeTabYou => 'あなた';

  @override
  String get homeTabFriends => '友達';

  @override
  String get homeTabExplore => '見つける';

  @override
  String get homeTabFilms => 'Films';

  @override
  String get homePopularTakesTitle => '人気の感想';

  @override
  String get homeTrendingTopicsTitle => '話題のトピック';

  @override
  String get homeTrendingEmpty => '今週はまだ質問も議論もありません。';

  @override
  String get homeLatestArticlesTitle => '最新記事';

  @override
  String get homeUpcomingThisMonthTitle => '公開予定の映画';

  @override
  String upcomingNotOutYet(String title, String date) {
    return '「$title」はまだ公開されていません。公開日は$dateです。';
  }

  @override
  String get homePopularThisWeekTitle => '人気の映画';

  @override
  String get homeFriendsFilmsTitle => '友達に人気';

  @override
  String get homeFriendsReviewsTitle => '友達の最新の感想';

  @override
  String get homeMyTakesTitle => '自分の感想';

  @override
  String get homeComingSoon => '近日公開';

  @override
  String get homeInboxTitle => 'メッセージ';

  @override
  String get homeInboxSoonTitle => '準備中';

  @override
  String get homeInboxSoonBody => '友達とのメッセージがもうすぐここに届きます。';

  @override
  String get homeFriendsReviewsEmpty => '友達はまだ感想を投稿していません。';

  @override
  String get homeMyTakesEmpty => 'まだ感想を投稿していません。';

  @override
  String get homeUnderConstruction => 'This section is under construction.';

  @override
  String get exploreSkipStamp => 'SKIP';

  @override
  String get exploreOpenStamp => 'OPEN';

  @override
  String get exploreCaughtUp => 'すべて確認しました';

  @override
  String get exploreReviewButton => 'Take';

  @override
  String get exploreSubtitle =>
      'Discover takes, conversations and questions about films.';

  @override
  String get createSceneMovieHint =>
      'Your scene appears in that movie\'s discussion.';

  @override
  String get createPollQuestionHint => '何を聞きたいですか？';

  @override
  String get exploreFilterAll => 'すべて';

  @override
  String get exploreFilterConversations => 'Conversations';

  @override
  String get exploreFilterPolls => 'アンケート';

  @override
  String get exploreFilterScenes => 'シーン';

  @override
  String get exploreFilterQuestions => '質問';

  @override
  String get exploreFilterReviews => '感想';

  @override
  String get exploreSpoilerReveal => 'タップして表示';

  @override
  String get topicTagPoll => 'アンケート';

  @override
  String get topicTagScene => 'シーン';

  @override
  String get topicSpoilerLabel => 'ネタバレあり';

  @override
  String get pollVoteHint => '選択肢をタップして投票';

  @override
  String get pollChangeVoteHint => 'Tap another option to change your vote';

  @override
  String pollVoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count票',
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
  String get createWritePollTitle => 'アンケートの質問を書く';

  @override
  String get createPollOptionsTitle => '選択肢を追加';

  @override
  String get createPollOptionsHint => '選択肢を2〜4つ用意します。選べるのは1つです。';

  @override
  String createPollOptionLabel(int number) {
    return '選択肢$number';
  }

  @override
  String get createPollAddOption => '選択肢を追加';

  @override
  String get createPollRemoveOption => '選択肢を削除';

  @override
  String get createSceneTitle => 'シーンを説明する';

  @override
  String get createSceneNameLabel => 'シーン';

  @override
  String get createSceneNameHint => '取調室';

  @override
  String get createSceneTimecodeLabel => '時間（任意）';

  @override
  String get createSceneTimecodeHint => '1時間12分';

  @override
  String get createSceneExplainLabel => 'なぜ印象に残るのか';

  @override
  String get createSceneExplainHint => 'この瞬間が特別な理由を書きましょう';

  @override
  String exploreRepliesButton(int count) {
    return 'View all $count replies';
  }

  @override
  String exploreViewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の返信をすべて見る',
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
      other: '返信$count件',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoRepliesYet => 'まだ返信はありません';

  @override
  String get exploreBeFirstRespond => '最初に返信しましょう';

  @override
  String exploreReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '返信$count件',
      zero: '返信',
    );
    return '$_temp0';
  }

  @override
  String get exploreSortTop => '人気順';

  @override
  String get exploreSortNewest => '新着順';

  @override
  String get exploreWriteReply => '返信を書く…';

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
  String get exploreThanksVoting => '投票ありがとうございます';

  @override
  String get exploreJoinConversation => 'Join the conversation';

  @override
  String get homeCollectionsResizeLabel => 'Resize collections';

  @override
  String get homeFeedTitle => 'Takes From Your Collections';

  @override
  String get homeFeedEmpty => 'コレクションの映画にはまだ感想がありません。';

  @override
  String get homeFeedShowAsRow => 'Show as row';

  @override
  String get homeFeedShowAsColumn => 'Show as column';

  @override
  String get homeQuickActionsLabel => 'Quick actions';

  @override
  String get homeQuickActionSearch => '検索';

  @override
  String get homeQuickActionAddFilm => 'Add film';

  @override
  String get homeWatchedTitle => '鑑賞済み';

  @override
  String get homeWatchlistTitle => '観たい';

  @override
  String get homePopularTitle => '友達に人気';

  @override
  String homeFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count本',
    );
    return '$_temp0';
  }

  @override
  String homeAddTileLabel(String section) {
    return '$sectionに追加';
  }

  @override
  String homeFilmTileSemantics(String title, String section) {
    return '$title、$section';
  }

  @override
  String homeRemoveFilm(String title) {
    return '「$title」を削除';
  }

  @override
  String get homeSectionEmptyTitle => 'まだ何もありません';

  @override
  String get homeSectionEmptyAction => '映画を追加';

  @override
  String get homeSectionErrorTitle => 'リストを読み込めませんでした';

  @override
  String get homeSectionErrorRetry => '再試行';

  @override
  String homeRemovedSnackbar(String title) {
    return 'Removed $title';
  }

  @override
  String get homeUndo => '元に戻す';

  @override
  String get homeTop5FullSnackbar => 'トップ5がいっぱいです。先に1本外してください。';

  @override
  String get homeGenericErrorSnackbar => '問題が発生しました。もう一度お試しください。';

  @override
  String get findTitleTop5 => 'トップ5に追加';

  @override
  String get findTitleWatched => '鑑賞済みに追加';

  @override
  String get findTitleWatchlist => '見たい映画に追加';

  @override
  String get findTitleSearch => 'Find a film';

  @override
  String get findBodySearch => 'All films';

  @override
  String get findSearchHint => '映画のタイトル…';

  @override
  String get findSearchClear => '検索を消去';

  @override
  String get findSearchSubmit => 'Search';

  @override
  String get findMinCharsTitle => 'もう少し入力してください';

  @override
  String get findMinCharsBody => '2文字以上入力してください。';

  @override
  String get findLoadingTitle => 'Searching films…';

  @override
  String findEmptyTitle(String query) {
    return '「$query」の検索結果はありません';
  }

  @override
  String get findEmptyTip1 => 'つづりを確認するか、別のタイトルをお試しください。';

  @override
  String get findEmptyTip2 => '短い言葉や監督の名前もお試しください。';

  @override
  String get findErrorTitle => 'いまは検索できません';

  @override
  String get findErrorRetry => '再試行';

  @override
  String get findOfflineTitle => 'オフラインです';

  @override
  String get findOfflineBody => 'オフラインでは検索と追加ができません。';

  @override
  String get findNoMoreResults => '結果は以上です';

  @override
  String get findLoadMore => 'もっと読み込む';

  @override
  String get findRecentTitle => '最近の検索';

  @override
  String get findRecentClear => '消去';

  @override
  String get findRecentSwipeDelete => '最近の検索を削除';

  @override
  String get findRecentEmpty => 'No recent searches yet.';

  @override
  String get findDirectedBy => '監督';

  @override
  String get findGenreChip => 'Genre';

  @override
  String get findAddToTop5 => 'トップ5に追加';

  @override
  String get findAddToWatched => '鑑賞済みに追加';

  @override
  String get findAddToWatchlist => '見たい映画に追加';

  @override
  String findResultSemantics(
      String title, String year, String director, String action) {
    return '$title、$year、監督：$director。$action';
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
    return '$targetに追加しました';
  }

  @override
  String get findUndo => '元に戻す';

  @override
  String findRemovedSnackbar(String target) {
    return '$targetから削除しました';
  }

  @override
  String get collectionToastRemovedLabel => '削除しました';

  @override
  String get findMovedToWatched => '鑑賞済みに移動しました';

  @override
  String findReplaceSlotTitle(String current) {
    return '「$current」を入れ替えますか？';
  }

  @override
  String findReplaceSlotBody(String current, String replacement) {
    return 'ここには「$current」が入っています。「$replacement」に入れ替えますか？';
  }

  @override
  String get findReplace => '入れ替える';

  @override
  String get findCancel => 'キャンセル';

  @override
  String get findTop5FullTitle => 'トップ5がいっぱいです';

  @override
  String get findTop5FullBody => 'Remove a film before adding to your Top 5.';

  @override
  String get findAlreadyWatchedTitle => '鑑賞済みです';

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
  String get findGenericErrorTitle => '問題が発生しました';

  @override
  String get findGenericErrorBody => 'Please try again.';

  @override
  String get findDetailsErrorTitle => '映画を読み込めませんでした';

  @override
  String get findDetailsRetry => 'Retry';

  @override
  String get findDetailsCast => 'Cast';

  @override
  String get findDetailsOverview => 'あらすじ';

  @override
  String findDetailsRuntime(int minutes) {
    return '$minutes分';
  }

  @override
  String findDetailsVote(String value) {
    return '星$value';
  }

  @override
  String get findWatchNow => 'Watch now';

  @override
  String get findAttribution =>
      'Film data and posters via TMDB. Streaming availability via JustWatch.';

  @override
  String get overviewBack => '戻る';

  @override
  String overviewRating(String value) {
    return '$value / 10';
  }

  @override
  String get overviewNoRating => 'No rating yet';

  @override
  String get overviewWhereToWatch => 'どこで見られる？';

  @override
  String get overviewNoStreaming => '配信サービスが見つかりません';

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
  String get overviewActivityTitle => '友達のアクティビティ';

  @override
  String get overviewWantsToWatch => 'Wants to watch';

  @override
  String get overviewNoFriendActivity => '友達のアクティビティはまだありません。';

  @override
  String get overviewShowMore => 'もっと見る';

  @override
  String get overviewShowLess => '閉じる';

  @override
  String get overviewReviewsTitle => 'Takes';

  @override
  String get overviewAddReviewHint => 'Add a take...';

  @override
  String get overviewYourReview => 'Your Take';

  @override
  String get overviewFriendsReviews => '友達の感想';

  @override
  String get overviewPopularReviews => 'Popular Takes';

  @override
  String get overviewSeeAll => 'すべて見る';

  @override
  String get reviewTrustedLabel => '信頼されている人から';

  @override
  String reviewEveryoneTogether(String value) {
    return 'みんなの結果：$value';
  }

  @override
  String get reviewMostFelt => 'いちばん多い気持ち：';

  @override
  String get reviewWhatIsTrusted => '「信頼」とは？';

  @override
  String get reviewTrustedNote =>
      '感想に説得力があると認められた人は、信頼を得ます。その票は少し重く数えられ、結果がより公平になります。';

  @override
  String get reviewReactionTitle => 'どう感じましたか？';

  @override
  String get reviewReactionHint => 'いちばん近いものをタップしてください。';

  @override
  String get reviewReactionLoved => '大好き';

  @override
  String get reviewReactionFeelGood => '心温まる';

  @override
  String get reviewReactionThrilling => 'ハラハラする';

  @override
  String get reviewReactionScary => '怖い';

  @override
  String get reviewReactionDisturbing => '不穏';

  @override
  String get reviewReactionBlewMind => '衝撃的';

  @override
  String get reviewReactionMadeCry => '感動した';

  @override
  String get reviewReactionMadeLaugh => '笑える';

  @override
  String get reviewReactionBored => '退屈';

  @override
  String get reviewReactionDisappointed => '期待外れ';

  @override
  String get reviewReactionMadeThink => '考えさせられる';

  @override
  String get reviewReactionMasterpiece => '最高傑作';

  @override
  String get reviewReactionTapToReact => 'タップしてリアクション';

  @override
  String get reviewReactionChange => '変更';

  @override
  String get reviewReactionPickOne => '1つ選ぶ';

  @override
  String get reviewReactionClose => '閉じる';

  @override
  String get reviewWhyPrompt => '理由をひとこと書きますか？任意です。';

  @override
  String get reviewWhyHint => '何が心に残りましたか？';

  @override
  String get reviewShare => 'シェア';

  @override
  String get reviewNoThanks => '今はしない';

  @override
  String get reviewSharedThanks => '感想をありがとうございます！';

  @override
  String get reviewCountedThanks => 'ありがとうございます！リアクションを記録しました。';

  @override
  String get reviewReactionFailed => 'リアクションを保存できませんでした。もう一度お試しください。';

  @override
  String get reviewSummaryFailed => 'リアクションを読み込めませんでした。';

  @override
  String get reviewDetailTitle => '感想';

  @override
  String get reviewTakesTitle => 'みんなの声';

  @override
  String get reviewTakesHint => 'ほかの人の短い感想です。';

  @override
  String get reviewMostHelpful => 'いちばん参考になった感想';

  @override
  String get sageNavUnread => '未読あり';

  @override
  String get sageNavCloseMenu => 'Close menu';

  @override
  String get reviewWriterBadge => '投稿者';

  @override
  String reviewCommentsButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'コメント $count',
      zero: 'コメント',
    );
    return '$_temp0';
  }

  @override
  String get reviewCommentHint => 'コメントを追加';

  @override
  String get reviewSend => '送信';

  @override
  String get reviewCommentsFailed => 'コメントを読み込めませんでした。';

  @override
  String get reviewCommentFailed => 'コメントを投稿できませんでした。もう一度お試しください。';

  @override
  String get reviewReply => '返信';

  @override
  String reviewReplyingTo(String name) {
    return '$nameさんに返信中';
  }

  @override
  String get reviewCancelReply => '返信をやめる';

  @override
  String reviewShowReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の返信を表示',
    );
    return '$_temp0';
  }

  @override
  String get reviewViewAllReplies => '返信をすべて見る';

  @override
  String get reviewHideReplies => '返信を隠す';

  @override
  String get reviewTimeJustNow => 'たった今';

  @override
  String reviewTimeMinutes(int count) {
    return '$count分前';
  }

  @override
  String reviewTimeHours(int count) {
    return '$count時間前';
  }

  @override
  String reviewTimeDays(int count) {
    return '$count日前';
  }

  @override
  String get reviewVoteChangedMyMind => '考えが変わった';

  @override
  String get reviewVoteWellArgued => 'Well argued';

  @override
  String get reviewVoteDisagreeFair => '反対だけど納得';

  @override
  String get reviewVoteFailed => '投票を変更できませんでした。もう一度お試しください。';

  @override
  String get reviewTakeFailed => '投稿できませんでした。もう一度お試しください。';

  @override
  String get reviewTakesEmpty => 'まだ感想はありません。';

  @override
  String get reviewTakesFailed => '感想を読み込めませんでした。';

  @override
  String get reviewRetry => 'もう一度試す';

  @override
  String overviewReviewBy(String name, String date) {
    return '$nameさんの感想（$date）';
  }

  @override
  String get homeOpenProfile => 'Open profile';

  @override
  String get profileBack => '戻る';

  @override
  String get profileSearchTooltip => 'Search';

  @override
  String get profileMoreTooltip => 'その他のオプション';

  @override
  String get profileLogout => 'ログアウト';

  @override
  String get profileFollowers => 'フォロワー';

  @override
  String get profileFollowing => 'フォロー中';

  @override
  String get profileBioHint => 'Edit your bio…';

  @override
  String get profileChat => 'チャット';

  @override
  String get profileFollow => 'フォロー';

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
  String get profileStatReviews => '感想';

  @override
  String profileTakesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '感想',
    );
    return '$_temp0';
  }

  @override
  String get profileBlockTitle => 'このユーザーをブロックしますか？';

  @override
  String get profileBlockReasonHint => '理由…';

  @override
  String get profileBlockYes => 'はい';

  @override
  String get profileBlockNo => 'いいえ';

  @override
  String get profileErrorTitle => 'プロフィールを読み込めませんでした。';

  @override
  String get profileRetry => 'もう一度試す';

  @override
  String get profileLanguageButton => 'Manage languages';

  @override
  String get profileLanguageDialogTitle => 'アプリの言語';

  @override
  String get profileLanguageSystem => 'システムの設定';

  @override
  String get profileThemeButton => 'Appearance';

  @override
  String get profileThemeDialogTitle => '外観';

  @override
  String get profileThemeSystem => 'システムに合わせる';

  @override
  String get profileThemeLight => 'ライト';

  @override
  String get profileThemeDark => 'ダーク';

  @override
  String onboardingStepCounter(int current, int total) {
    return 'ステップ $current/$total';
  }

  @override
  String get onboardingContinue => '続ける';

  @override
  String get onboardingSkip => '今はスキップ';

  @override
  String get onboardingSaveFailed => '保存できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get onboardingTop5Title => '好きな映画を5本選びましょう';

  @override
  String get onboardingTop5Body => 'お気に入りの映画がプロフィールの一番上に表示されます。';

  @override
  String onboardingTop5Progress(int count) {
    return '5本中$count本を選択';
  }

  @override
  String get profileNotificationsTooltip => 'Notifications';

  @override
  String get profileEditPhoto => '写真を編集';

  @override
  String get profileEditCover => 'カバーを編集';

  @override
  String get profileEditBio => '自己紹介を編集';

  @override
  String get profileEditBioTitle => 'Edit your bio';

  @override
  String get profileSave => '保存';

  @override
  String get profileCancel => 'キャンセル';

  @override
  String get profileSaveFailed => '保存できませんでした。もう一度お試しください。';

  @override
  String get profileNoConnections => 'まだ誰もいません。';

  @override
  String get friendAdd => 'フォロー';

  @override
  String get friendCancelRequest => 'フォロー解除';

  @override
  String get friendAccept => 'フォローバック';

  @override
  String get friendDecline => '削除';

  @override
  String get friendFriends => '友達';

  @override
  String get friendRequestSent => '友達申請を送りました。';

  @override
  String get friendActionFailed => '変更できませんでした。もう一度お試しください。';

  @override
  String get friendRequestGone => 'この申請はもう利用できません。';

  @override
  String get friendAlreadyConnected => 'すでに友達か、申請中です。';

  @override
  String get searchPeopleTitle => '人を探す';

  @override
  String get searchPeopleResults => '結果';

  @override
  String get searchPeopleHint => 'ユーザー名で検索';

  @override
  String get searchPeopleMinChars => '2文字以上入力してください。';

  @override
  String get searchPeopleEmpty => 'ユーザーが見つかりません。';

  @override
  String get searchPeopleFailed => 'いまは検索できません。もう一度お試しください。';

  @override
  String get suggestMovieAction => '映画をすすめる';

  @override
  String get suggestionTitle => '映画をすすめる';

  @override
  String get suggestionSearchHint => '映画のタイトルを検索';

  @override
  String get suggestionSearchMinChars => '2文字以上入力してください。';

  @override
  String get suggestionSearchEmpty => '映画が見つかりません。';

  @override
  String get suggestionSearchFailed => 'いまは検索できません。もう一度お試しください。';

  @override
  String get suggestionMovieSection => '映画';

  @override
  String get suggestionPickMovie => 'すすめる映画を選んでください。';

  @override
  String get suggestionChangeMovie => '映画を変更';

  @override
  String get suggestionRecipientsSection => '送信先';

  @override
  String get suggestionSelectAll => 'すべて選択';

  @override
  String get suggestionNoFriends => '映画をすすめるには、まず友達を追加してください。';

  @override
  String get suggestionFriendsFailed => '友達を読み込めませんでした。';

  @override
  String get suggestionCommentHint => 'コメントを追加（任意）';

  @override
  String get suggestionSend => 'おすすめを送る';

  @override
  String get suggestionSent => 'おすすめを送りました。';

  @override
  String get suggestionFailed => 'おすすめを送れませんでした。もう一度お試しください。';

  @override
  String get suggestionNotFriends => 'おすすめできるのは友達だけです。選び直して、もう一度お試しください。';

  @override
  String get notificationsTitle => 'お知らせ';

  @override
  String get notificationsFailed => 'お知らせを読み込めませんでした。';

  @override
  String notificationFriendRequest(String name) {
    return '$nameさんにフォローされました';
  }

  @override
  String notificationFriendAccepted(String name) {
    return '$nameさんがフォローバックしました';
  }

  @override
  String get angelBirdQuestion => 'トップ5の映画について議論しませんか？BFilmのみんながあなたの意見を待っています。';

  @override
  String get angelBirdYes => 'はい、議論する';

  @override
  String get angelBirdNotNow => '今はしない';

  @override
  String get angelBirdPickFilm => '議論する映画を選ぶ';

  @override
  String get angelBirdEmptyTop5 => 'トップ5が空です。議論を始めるには映画を5本追加してください。';

  @override
  String get angelBirdLoadFailed => 'トップ5を読み込めませんでした。';

  @override
  String get angelBirdRetry => 'もう一度試す';

  @override
  String get angelBirdReviewQuestion => 'この感想について議論しますか？会話から相手を選んでください。';

  @override
  String get angelBirdPickPerson => '誰と議論しますか？';

  @override
  String get angelBirdNoPeople => 'まだ相手がいません。コメントがつくのを待ちましょう。';

  @override
  String get angelBirdPeopleFailed => 'この感想の参加者を読み込めませんでした。';

  @override
  String debateWaitingTitle(String name) {
    return '$nameさんを待っています';
  }

  @override
  String debateWaitingBody(String name) {
    return '招待を送りました。$nameさんが承認すると議論が始まります。';
  }

  @override
  String debateDeclined(String name) {
    return '$nameさんはいま議論できません。ほかの人を誘ってみましょう。';
  }

  @override
  String get debateInviteFailed => '招待を送れませんでした。もう一度お試しください。';

  @override
  String get debateLoadFailed => '質問を読み込めませんでした。もう一度お試しください。';

  @override
  String get debateSubmitFailed => '回答を送れませんでした。もう一度お試しください。';

  @override
  String get debateRetry => 'もう一度試す';

  @override
  String get debateCancel => 'キャンセル';

  @override
  String get debateDone => '完了';

  @override
  String debateVsTitle(String name) {
    return 'あなた 対 $nameさん';
  }

  @override
  String debateQuestionCounter(int current, int total) {
    return '質問 $current/$total';
  }

  @override
  String get debateResultWon => '議論に勝ちました！';

  @override
  String debateResultLost(String name) {
    return 'このラウンドは$nameさんの勝ちです。';
  }

  @override
  String get debateResultTied => '引き分けです。';

  @override
  String debateScoreLine(int mine, String name, int theirs) {
    return 'あなた $mine · $name $theirs';
  }

  @override
  String debateSagePointsWon(int points) {
    return '+$points BFilmポイント';
  }

  @override
  String debateSagePointsLost(int points, String name) {
    return '$nameさんに$points BFilmポイント。';
  }

  @override
  String get authSignIn => 'ログイン';

  @override
  String get authEmail => 'メールアドレス';

  @override
  String get authPassword => 'パスワード';

  @override
  String get authForgotPassword => 'パスワードを忘れた場合';

  @override
  String get authNoAccountPrompt => 'アカウントをお持ちでないですか？';

  @override
  String get authSignUp => '登録';

  @override
  String get authCreateAccount => 'アカウントを作成';

  @override
  String get authUsername => 'ユーザー名';

  @override
  String get authHaveAccountPrompt => 'すでにアカウントをお持ちですか？';

  @override
  String get authEmailRequired => 'メールアドレスを入力してください';

  @override
  String get authEmailInvalid => '正しいメールアドレスを入力してください';

  @override
  String get authPasswordRequired => 'パスワードを入力してください';

  @override
  String get authPasswordTooShort => 'パスワードは6文字以上にしてください';

  @override
  String get authUsernameRequired => 'ユーザー名を入力してください';

  @override
  String get authUsernameTooShort => 'ユーザー名は6文字以上にしてください';

  @override
  String get authHidePassword => 'パスワードを隠す';

  @override
  String get authShowPassword => 'パスワードを表示';

  @override
  String get authOr => 'または';

  @override
  String get authContinueWithApple => 'Appleで続ける';

  @override
  String get authContinueWithGoogle => 'Googleで続ける';

  @override
  String get authContinueWithReddit => 'Redditで続ける';

  @override
  String get authWelcomeBack => 'おかえりなさい';

  @override
  String get authSignInSubtitle => 'ログインして続きから始めましょう。';

  @override
  String get authCreateAccountSubtitle => 'コミュニティに参加して、感想をシェアしましょう。';

  @override
  String get authMinLengthHint => '6文字以上';

  @override
  String get authErrorInvalidCredentials => 'メールアドレスかパスワードが違います。もう一度お試しください。';

  @override
  String get authErrorRegisterFailed => 'アカウントを作成できませんでした。もう一度お試しください。';

  @override
  String get authErrorNetwork => 'サーバーに接続できません。接続を確認して、もう一度お試しください。';

  @override
  String get authCaptchaPrompt => '続けるには、人間であることを確認してください。';

  @override
  String get authErrorCaptcha => 'セキュリティチェックができませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get authErrorGoogle => 'Googleでログインできませんでした。もう一度お試しください。';

  @override
  String get authErrorWrongPassword => 'パスワードが違います。もう一度お試しください。';

  @override
  String get authConnectGoogleTitle => 'Googleと連携';

  @override
  String get authConnectGoogleBody =>
      'このメールアドレスのBFilmアカウントがすでにあります。一度だけパスワードを入力すると、次回からGoogleでログインできます。';

  @override
  String get authConnectGoogleAction => '連携する';

  @override
  String get appWindowTitle => 'BFilm';

  @override
  String get navHome => 'ホーム';

  @override
  String get navProfile => 'プロフィール';

  @override
  String get navChallenges => 'チャレンジ';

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
    return '$nameさんのプロフィールを開く';
  }

  @override
  String get authPromoLabel => 'BFilmでできること';

  @override
  String get authPromoPause => 'アニメーションを一時停止';

  @override
  String get authPromoPlay => 'アニメーションを再生';

  @override
  String get authPromoTop5 => 'トップ5を作る';

  @override
  String get authPromoTop5Body => 'お気に入りの映画を5本選びましょう。プロフィールの一番上に表示されます。';

  @override
  String get authPromoCollections => '映画をきちんと整理';

  @override
  String get authPromoCollectionsBody => '見たい映画を保存しましょう。見終わったら鑑賞済みに移ります。';

  @override
  String get authPromoChallenge => '友達とチャレンジで競う';

  @override
  String get authPromoChallengeBody => '映画を選んで友達を招待。誰でも参加できるようにもできます。';

  @override
  String get authPromoTake => '見終わったら、感想を投稿';

  @override
  String get authPromoTakeBody => '心に残ったことや感じたことを書きましょう。';

  @override
  String get authPromoChat => 'みんなで話そう';

  @override
  String get authPromoChatBody => '友達やグループにメッセージを送り、感想やトピックをシェアしましょう。';

  @override
  String get authSlideshowPause => '写真を一時停止';

  @override
  String get authSlideshowPlay => '写真を再生';

  @override
  String get findActionAdd => '追加';

  @override
  String get findActionAdded => '追加済み';

  @override
  String get reviewTranslate => '翻訳';

  @override
  String get reviewShowOriginal => '原文を表示';

  @override
  String get reviewTranslateFailed => 'いまは翻訳できません。';

  @override
  String reviewQuote(String body) {
    return '「$body」';
  }

  @override
  String get exploreCreateButton => 'Create';

  @override
  String get topicCreateTitle => 'Create topic';

  @override
  String get createPostTitle => '投稿を作成';

  @override
  String get createYou => 'あなた';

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
  String get topicSearchHint => '映画を検索';

  @override
  String get topicNoResults => '映画が見つかりません';

  @override
  String get topicChangeMovie => '変更';

  @override
  String get topicTypeLabel => 'Type';

  @override
  String get topicTagReview => '感想';

  @override
  String get topicTagQuestion => '質問';

  @override
  String get topicTagDiscussion => '議論';

  @override
  String get topicReviewHint =>
      'Takes are about one movie and need how it made you feel.';

  @override
  String get topicBodyHint => '感想、質問、議論を書く';

  @override
  String get topicPostButton => '投稿';

  @override
  String get topicPostFailed => '投稿できませんでした。もう一度お試しください。';

  @override
  String get topicSearchFailed => '検索できませんでした。もう一度お試しください。';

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
  String get createWriteReviewTitle => '感想を書く';

  @override
  String get createWriteQuestionTitle => '質問を書く';

  @override
  String get createWriteDiscussionTitle => '議論を始める';

  @override
  String get createReviewMovieTitle => 'Which movie is it about?';

  @override
  String get createReviewMovieHint =>
      'Your take appears on that movie\'s page.';

  @override
  String get createFeelTitle => 'どう感じましたか？';

  @override
  String get createFeelHint => 'リアクションを1つ選んでください。感想と一緒に表示されます。';

  @override
  String get createSubjectTitle => '何についてですか？';

  @override
  String get createSubjectMovie => '映画';

  @override
  String get createSubjectPhoto => '写真';

  @override
  String get createAddPhoto => '写真を選ぶ';

  @override
  String get createChangePhoto => '写真を変更';

  @override
  String get createPhotoFailed => '写真を開けませんでした。もう一度お試しください。';

  @override
  String get createNext => '次へ';

  @override
  String get leaderboardTabLabel => 'ランキング';

  @override
  String get leaderboardTitle => 'トップ批評家';

  @override
  String get leaderboardSubtitle => '感想へのリアクション数の順位';

  @override
  String get leaderboardHowItWorks => 'しくみ';

  @override
  String get leaderboardPeriodWeek => '今週';

  @override
  String get leaderboardPeriodMonth => '今月';

  @override
  String get leaderboardPeriodAll => '全期間';

  @override
  String get leaderboardReactionsLabel => 'reactions';

  @override
  String leaderboardReactionsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'リアクション',
    );
    return '$_temp0';
  }

  @override
  String leaderboardReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '感想$count件',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardYouSuffix => '（あなた）';

  @override
  String get leaderboardEmpty => 'この期間のリアクションはまだありません。';

  @override
  String get leaderboardLoadFailed => 'ランキングを読み込めませんでした。';

  @override
  String get leaderboardRetry => 'もう一度試す';

  @override
  String get howRankingTitle => 'ランキングのしくみ';

  @override
  String get howStep1Title => '感想を書く';

  @override
  String get howStep1Body => '好きな映画の感想をシェアしましょう。「見つける」と「友達」に表示されます。';

  @override
  String get howStep2Title => 'リアクションを集める';

  @override
  String get howStep2Body => '読んだ人が感想にリアクションします。1つにつき1ポイントです。';

  @override
  String get howStep3Title => '順位を上げる';

  @override
  String get howStep3Body => '期間中に最も多くのリアクションを集めた人が表彰台に立ちます。';

  @override
  String get howNoteReset => '今週の順位は毎週月曜0:00にリセットされます。今月と全期間は続けて集計します。';

  @override
  String get howNoteOncePerReview => 'リアクションは1つの感想に1人1回です。自分の感想へのリアクションは数えません。';

  @override
  String get howNoteTie => '同点の場合は、先にその数に達した人が上位です。';

  @override
  String get badgeWellArguedTitle => '説得力がある';

  @override
  String get badgeChangedMindTitle => '考えが変わった';

  @override
  String get badgeDisagreeTitle => '反対だけど納得';

  @override
  String get profileStatComments => 'コメント';

  @override
  String get profileStatReactions => 'リアクション';

  @override
  String get topicDetailTitle => 'Topic';

  @override
  String topicCommentsHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'コメント$count件',
      zero: 'まだコメントはありません',
    );
    return '$_temp0';
  }

  @override
  String get topicAboutFilm => 'この映画について';

  @override
  String get topicBeFirst => '最初に答えましょう。';

  @override
  String get authClose => '閉じる';

  @override
  String get authReasonSearch => 'ログインして映画を検索・追加';

  @override
  String get authReasonProfile => 'ログインしてプロフィールを開く';

  @override
  String get authReasonChallenges => 'ログインしてチャレンジに参加';

  @override
  String get authReasonExplore => 'ログインして感想やトピックを見る';

  @override
  String get authReasonNotifications => 'ログインしてお知らせを見る';

  @override
  String get authReasonFilm => 'ログインして映画の詳細を見る';

  @override
  String get authReasonHome => 'ログインして映画・友達・感想を見る';

  @override
  String get authGuestPromptTitle => 'ログインして映画と友達を見る';

  @override
  String get authGuestPromptBody =>
      '公開予定の映画とニュースは誰でも見られます。ログインしてリストを作り、会話に参加しましょう。';

  @override
  String get browseSectionDiscover => '発見';

  @override
  String get browseTopTakes => '感想トップ100';

  @override
  String get browsePopularFilms => '人気の映画';

  @override
  String get browseByYear => '年で探す';

  @override
  String get browseByStreaming => '配信サービスで探す';

  @override
  String get browseSectionTopics => '人気のトピック';

  @override
  String get browsePolls => 'アンケート';

  @override
  String get browseConversations => '会話';

  @override
  String get browseScenes => 'シーン';

  @override
  String get browseQuestions => '質問';

  @override
  String get browseSectionFilmSage => 'BFilm';

  @override
  String get browseNewHere => 'はじめての方へ';

  @override
  String get browseSocialMedia => 'SNS';

  @override
  String get browseFollowUs => 'フォローする';

  @override
  String get browseGifts => 'ギフト';

  @override
  String get browseContact => 'お問い合わせ';

  @override
  String get browseTerms => '利用規約／コミュニティポリシー';

  @override
  String get browseYearsTitle => '年を選ぶ';

  @override
  String browseDecade(String decade) {
    return '$decade年代';
  }

  @override
  String get browseServicesTitle => '配信サービスを選ぶ';

  @override
  String get browseServicesEmpty => '利用できる配信サービスはありません。';

  @override
  String get browseFilmsEmpty => 'まだ映画がありません。';

  @override
  String get browseTakesEmpty => 'まだ投稿がありません。';

  @override
  String get browseComingSoonTitle => '近日公開';

  @override
  String get browseComingSoonBody => 'このページは準備中です。またお越しください。';

  @override
  String get browseByGenre => 'ジャンルで探す';

  @override
  String get browseByCountry => '国で探す';

  @override
  String get browseByLanguage => '言語で探す';

  @override
  String get browseGenresTitle => 'ジャンルを選ぶ';

  @override
  String get browseCountriesTitle => '国を選ぶ';

  @override
  String get browseCountriesHint => '各国で配信中の人気映画です。';

  @override
  String browseStreamingIn(String country) {
    return '$countryで配信中';
  }

  @override
  String get browseLanguagesTitle => '言語を選ぶ';

  @override
  String get browsePickEmpty => 'いま選べるものがありません。';

  @override
  String get browseLanguageEn => '英語';

  @override
  String get browseLanguageFr => 'フランス語';

  @override
  String get browseLanguageEs => 'スペイン語';

  @override
  String get browseLanguageIt => 'イタリア語';

  @override
  String get browseLanguageDe => 'ドイツ語';

  @override
  String get browseLanguagePt => 'ポルトガル語';

  @override
  String get browseLanguageRu => 'ロシア語';

  @override
  String get browseLanguageAr => 'アラビア語';

  @override
  String get browseLanguageTr => 'トルコ語';

  @override
  String get browseLanguageHi => 'ヒンディー語';

  @override
  String get browseLanguageKo => '韓国語';

  @override
  String get browseLanguageJa => '日本語';

  @override
  String get browseLanguageZh => '中国語';

  @override
  String get browseLanguageSv => 'スウェーデン語';

  @override
  String get overviewPlayTrailer => '予告編';

  @override
  String get overviewTrailerUnavailable => '予告編を開けませんでした。';

  @override
  String get overviewLoading => '読み込み中…';

  @override
  String get overviewNoCastCrew => 'キャストとスタッフの情報はまだありません。';

  @override
  String get overviewOfferStream => '見放題';

  @override
  String get overviewOfferFree => '無料';

  @override
  String get overviewOfferTvProvider => 'テレビ契約で視聴';

  @override
  String get overviewOfferRent => 'レンタル';

  @override
  String get overviewOfferBuy => '購入';

  @override
  String get overviewCloseTrailer => '予告編を閉じる';

  @override
  String get filmToWatch => '観たい';

  @override
  String get filmSimilar => '似ている映画';

  @override
  String get filmRelated => '関連する映画';

  @override
  String get filmSuggest => 'すすめる';

  @override
  String get filmListFailed => 'リストを変更できませんでした。もう一度お試しください。';

  @override
  String get filmExperience => 'あなたの体験';

  @override
  String get filmFeelingsHint => '3つまで選べます';

  @override
  String filmFeelingsCount(String count) {
    return '3つ中$countつを選択';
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
      other: 'ほかに$count人も同じ気持ち',
      zero: 'あなたが最初です',
    );
    return '$feeling：$_temp0';
  }

  @override
  String get feelingNoRoom => '3つまでです。外すには、選んだものをタップしてください。';

  @override
  String get feelingSayWhy => '理由を書く';

  @override
  String get filmAudiencePositive => 'enjoyed it';

  @override
  String get filmYourTakeTitle => 'あなたの感想';

  @override
  String filmTakeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '感想$count件',
    );
    return '$_temp0';
  }

  @override
  String get filmTopTake => 'ホットな感想';

  @override
  String filmShowMoreTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '感想をあと$count件表示',
    );
    return '$_temp0';
  }

  @override
  String get filmShowLessTakes => '表示を減らす';

  @override
  String get filmShareYourTake => '感想をシェア';

  @override
  String get filmAddTake => 'Add take';

  @override
  String overviewFriendStoryNew(String name, String feeling) {
    return '$nameさん、新着：$feeling';
  }

  @override
  String overviewFriendStorySeen(String name, String feeling) {
    return '$nameさん：$feeling';
  }

  @override
  String filmPersonFeelings(String feelings) {
    return '感じたこと：$feelings';
  }

  @override
  String filmTakeComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'コメント$count件',
      zero: 'コメントなし',
    );
    return '$_temp0';
  }

  @override
  String get personBiography => '略歴';

  @override
  String get personFilmography => '映画';

  @override
  String get personHeight => '身長';

  @override
  String get personBorn => '生年月日';

  @override
  String get personDied => '没年月日';

  @override
  String get personNoFilms => 'この人の映画はまだ見つかりません。';

  @override
  String get personLoadFailed => 'この人のページを読み込めませんでした。';

  @override
  String personAsCharacter(String character) {
    return '$character役';
  }

  @override
  String get createScrollDown => '下へスクロール';

  @override
  String get reviewAlreadyShared => 'この感想はすでに投稿済みです。';

  @override
  String get reviewNeedsFeeling => '先にどう感じたかを選んでから、感想をシェアしてください。';

  @override
  String get reviewYourTake => 'あなたの感想（みんながリアクションします）';

  @override
  String get reviewBeFirstComment => 'この感想に最初にコメントしましょう。';

  @override
  String get takeMenuTooltip => 'その他のオプション';

  @override
  String get takeActionShare => '友達に送る';

  @override
  String get takeActionEdit => '編集';

  @override
  String get takeActionDelete => '削除';

  @override
  String get takeActionReport => '報告';

  @override
  String get takeEdited => '編集済み';

  @override
  String get takeCancel => 'キャンセル';

  @override
  String get takeEditTitle => '感想を編集';

  @override
  String get takeEditSave => '保存';

  @override
  String get takeEditSaved => '感想を更新しました。';

  @override
  String get takeEditFailed => '変更を保存できませんでした。もう一度お試しください。';

  @override
  String get takeDeleteTitle => 'この感想を削除しますか？';

  @override
  String get takeDeleteBody => 'コメントも含めて、全員の画面から削除されます。';

  @override
  String get takeDeleted => '感想を削除しました。';

  @override
  String get takeDeleteFailed => '削除できませんでした。もう一度お試しください。';

  @override
  String get takeReportTitle => 'この感想を報告';

  @override
  String get takeReportHint => '報告の理由は？報告を見られるのは管理者だけです。';

  @override
  String get takeReportSpam => 'スパム';

  @override
  String get takeReportHarassment => '嫌がらせ・いじめ';

  @override
  String get takeReportHate => 'ヘイトスピーチ';

  @override
  String get takeReportSpoiler => '表示のないネタバレ';

  @override
  String get takeReportOther => 'その他';

  @override
  String get takeReportDetailsHint => '詳細を追加（任意）';

  @override
  String get takeReportSend => '報告を送る';

  @override
  String get takeReportThanks => 'ありがとうございます。担当チームが確認します。';

  @override
  String get takeReportFailed => '報告を送れませんでした。もう一度お試しください。';

  @override
  String get takeShareTitle => '友達に送る';

  @override
  String get takeShareMessageHint => 'メッセージを追加（任意）';

  @override
  String get takeShareNoFriends => '感想を送るには友達を追加してください。';

  @override
  String get takeShareFriendsFailed => '友達を読み込めませんでした。';

  @override
  String get takeShareFailed => '送れませんでした。もう一度お試しください。';

  @override
  String get notificationTakeGone => 'この感想はもうありません。';

  @override
  String get mentionSuggestionsLabel => '友達をメンション';

  @override
  String takeShareSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '友達$count人に送る',
      zero: '送信',
    );
    return '$_temp0';
  }

  @override
  String takeShareSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '友達$count人に送りました',
    );
    return '$_temp0';
  }

  @override
  String notificationTakeShared(String name) {
    return '$nameさんから感想が届きました';
  }

  @override
  String get reviewVoteUp => '賛成';

  @override
  String get reviewVoteDraw => '引き分け';

  @override
  String get reviewVoteDown => '反対';

  @override
  String storyTake(String film) {
    return '$filmの感想をシェア';
  }

  @override
  String storyQuestion(String film) {
    return '$filmについて質問';
  }

  @override
  String storyDiscussion(String film) {
    return '$filmの議論を開始';
  }

  @override
  String storyPoll(String film) {
    return '$filmのアンケートを作成';
  }

  @override
  String storyScene(String film) {
    return '$filmのシーンをシェア';
  }

  @override
  String storyComment(String film) {
    return '$filmの投稿にコメント';
  }

  @override
  String get storyUnknownFilm => 'ある映画';

  @override
  String get storyOpen => '開く';

  @override
  String get storyClose => '閉じる';

  @override
  String storyRingLabel(String name) {
    return '$nameさんのストーリー';
  }

  @override
  String get storiesTitle => '友達のストーリー';

  @override
  String get inboxUnreadFilter => '未読';

  @override
  String get chatDraft => '下書き';

  @override
  String get chatNewMessages => '新着メッセージ';

  @override
  String get chatSearchHere => 'このチャットを検索';

  @override
  String get chatSearchPrevious => '前の結果';

  @override
  String get chatSearchNext => '次の結果';

  @override
  String get chatToNewest => '最新のメッセージへ';

  @override
  String get inboxSearch => '検索';

  @override
  String get inboxSearchHint => '会話を検索';

  @override
  String get inboxCloseSearch => '検索を閉じる';

  @override
  String get inboxUnreadOnly => '未読のみ表示';

  @override
  String get inboxAddFriend => '友達を追加';

  @override
  String get inboxCreate => '新しいチャット';

  @override
  String get inboxNewMessage => '新しいメッセージ';

  @override
  String get inboxCreateGroup => 'グループを作成';

  @override
  String get inboxAllChats => 'すべてのチャット';

  @override
  String get inboxAllFilter => 'すべて';

  @override
  String get inboxGroupsFilter => 'グループ';

  @override
  String get inboxEmptyTitle => 'まだ会話はありません';

  @override
  String get inboxEmptyBody => '友達にメッセージを送って始めましょう。';

  @override
  String get inboxNoResults => '会話が見つかりません';

  @override
  String get inboxLoadFailed => 'メッセージを読み込めませんでした。';

  @override
  String inboxYouSaid(String text) {
    return 'あなた：$text';
  }

  @override
  String get inboxNoMessagesYet => 'まだメッセージはありません';

  @override
  String get inboxGroupName => 'グループ名';

  @override
  String get inboxPickFriends => '友達を選ぶ';

  @override
  String get inboxPickFriend => '友達にメッセージ';

  @override
  String get inboxNoFriends => 'チャットするには、まず友達を追加してください。';

  @override
  String get inboxCreateAction => '作成';

  @override
  String get inboxCancel => 'キャンセル';

  @override
  String get inboxCreateFailed => '作成できませんでした。もう一度お試しください。';

  @override
  String inboxMembers(int count) {
    return 'メンバー$count人';
  }

  @override
  String get inboxGroupPhoto => 'グループの写真を追加';

  @override
  String get inboxGroupDescription => '説明（任意）';

  @override
  String get inboxPhotoFailed => '作成しましたが、写真をアップロードできませんでした。';

  @override
  String get chatOpenInfo => 'グループ情報';

  @override
  String get groupInfoTitle => 'グループ情報';

  @override
  String get groupInfoDescription => '説明';

  @override
  String get groupInfoNoDescription => 'まだ説明はありません。';

  @override
  String groupInfoMembers(int count) {
    return 'メンバー · $count';
  }

  @override
  String get groupInfoYou => 'あなた';

  @override
  String get groupInfoCreator => '作成者';

  @override
  String inboxUnreadLabel(int count) {
    return '未読$count件';
  }

  @override
  String get chatHint => 'メッセージを送る';

  @override
  String get chatSend => '送信';

  @override
  String get chatStart => '会話を始める';

  @override
  String get chatSendFailed => '送信できませんでした。もう一度お試しください。';

  @override
  String get inboxSelectChat => '会話を選んでチャットを始めましょう';

  @override
  String get chatMenu => 'グループメニュー';

  @override
  String get chatReport => '報告';

  @override
  String get chatLeaveGroup => 'グループを退出';

  @override
  String get chatShareBody => 'グループを会話に送ります。';

  @override
  String get chatReportTitle => 'このグループを報告';

  @override
  String get chatReportBody => '何が問題か教えてください。メンバーには通知されません。';

  @override
  String get chatReportSpam => 'スパム・詐欺';

  @override
  String get chatReportHarassment => '嫌がらせ';

  @override
  String get chatReportOther => 'その他';

  @override
  String get chatReportSent => '報告を送りました';

  @override
  String get chatCancel => 'キャンセル';

  @override
  String get chatClose => '閉じる';

  @override
  String get chatBack => '戻る';

  @override
  String get chatActionFailed => 'うまくいきませんでした。もう一度お試しください。';

  @override
  String get chatPinned => '固定済み';

  @override
  String chatPinnedCount(int count) {
    return '固定済み（$count）';
  }

  @override
  String get chatReply => '返信';

  @override
  String chatReplyingTo(String name) {
    return '$nameさんに返信中';
  }

  @override
  String get chatCancelReply => '返信をやめる';

  @override
  String get chatPin => 'メッセージを固定';

  @override
  String get chatUnpin => '固定を解除';

  @override
  String get chatMessagePinned => 'メッセージを固定しました';

  @override
  String get chatMessageUnpinned => '固定を解除しました';

  @override
  String chatMention(String name) {
    return '$nameさんをメンション';
  }

  @override
  String get chatViewProfile => 'プロフィールを見る';

  @override
  String get chatMoreReactions => 'その他のリアクション';

  @override
  String chatNotified(String names) {
    return '$namesさんに通知しました';
  }

  @override
  String get chatNoMatch => '該当者なし';

  @override
  String get chatAdd => '写真・動画・映画・アンケートを追加';

  @override
  String get chatEmojiButton => '絵文字・GIF・ステッカー';

  @override
  String get chatAddTitle => 'チャットに追加';

  @override
  String get chatPhoto => '写真';

  @override
  String get chatPhotoBody => '端末から写真を選びます。';

  @override
  String get chatVideo => '動画';

  @override
  String get chatVideoBody => '端末から動画を選びます。';

  @override
  String get chatMovie => '映画';

  @override
  String get chatMovieBody => '映画を検索してカードでシェアします。';

  @override
  String get chatPoll => 'アンケート';

  @override
  String get chatPollBody => 'グループに質問します。';

  @override
  String get chatSendPhoto => '写真を送る';

  @override
  String get chatSendVideo => '動画を送る';

  @override
  String get chatShareMovie => '映画をシェア';

  @override
  String get chatNewPoll => '新しいアンケート';

  @override
  String get chatCaption => '説明を追加';

  @override
  String get chatPollQuestion => '質問する';

  @override
  String chatPollOption(int number) {
    return '選択肢$number';
  }

  @override
  String get chatAddOption => '選択肢を追加';

  @override
  String get chatAllowedReactions => 'この投稿で使えるリアクション';

  @override
  String get chatAllowedReactionsBody =>
      '選んだ絵文字でメンバーがリアクションできます。メッセージを長押しすると表示されます。';

  @override
  String get chatPollInvalid => '質問と選択肢を2つ以上追加してください';

  @override
  String get chatFileTooBig => 'ファイルが大きすぎます（最大12 MB）';

  @override
  String get chatSearchMovie => '映画を検索';

  @override
  String get chatSearchMovieHint => '映画のタイトル';

  @override
  String get chatNoMovie => '映画が見つかりません。';

  @override
  String chatVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count票',
    );
    return '$_temp0';
  }

  @override
  String get chatPlayVideo => '動画を再生';

  @override
  String get chatGif => 'GIF';

  @override
  String get chatSticker => 'ステッカー';

  @override
  String get chatTabEmoji => '絵文字';

  @override
  String get chatTabGif => 'GIF';

  @override
  String get chatTabStickers => 'ステッカー';

  @override
  String get chatSearchEmoji => 'ぴったりの絵文字を探す';

  @override
  String get chatSearchGif => 'GIFを検索';

  @override
  String get chatSearchStickers => 'ステッカーを検索';

  @override
  String chatNothingFound(String query) {
    return '「$query」は見つかりませんでした。';
  }

  @override
  String get chatCatFrequent => 'よく使うもの';

  @override
  String get chatCatFaces => '顔';

  @override
  String get chatCatHands => '手';

  @override
  String get chatCatObjects => 'もの';

  @override
  String get chatCatSymbols => '記号';

  @override
  String get chatClosePicker => '選択を閉じる';

  @override
  String sysPinned(String name) {
    return '$nameさんがメッセージを固定しました';
  }

  @override
  String sysRemoved(String name, String target) {
    return '$nameさんが$targetさんをグループから外しました';
  }

  @override
  String sysLeft(String name) {
    return '$nameさんがグループを退出しました';
  }

  @override
  String sysHeritage(String name, String target) {
    return '$nameさんが$targetさんにグループを任せました';
  }

  @override
  String sysPassed(String name, String target) {
    return '$nameさんが$targetさんにグループを引き継いで退出しました';
  }

  @override
  String sysVoteStarted(String name) {
    return '$nameさんがグループを残すかどうかの投票を始めました';
  }

  @override
  String sysVoteCancelled(String name) {
    return '$nameさんが投票を中止しました';
  }

  @override
  String get sysVoteKeep => 'グループを残すことに決まりました。次は新しい管理者を選びましょう。';

  @override
  String sysVoteOwnerWon(String target) {
    return '$targetさんが投票で選ばれ、新しい管理者になりました';
  }

  @override
  String get voteKeepTitle => 'このグループを残しますか？';

  @override
  String voteKeepBody(String name, String time) {
    return '$nameさんが退出を希望しています。投票はあと$timeです。多数決で決まり、同数なら残ります。';
  }

  @override
  String get voteStay => '残す';

  @override
  String get voteDelete => '削除';

  @override
  String voteKeepTally(int stay, int delete) {
    return '残す $stay · 削除 $delete';
  }

  @override
  String get voteOwnPoll => '自分が始めた投票には参加できません。';

  @override
  String get voteCancel => '投票を中止して作成者を続ける';

  @override
  String get voteOwnerTitle => '誰がグループを管理しますか？';

  @override
  String voteOwnerBody(String time) {
    return 'グループは残ります。自分以外のメンバーを選んでください。残り$time。';
  }

  @override
  String get voteOwnerHint => 'メンバーをタップして投票します。';

  @override
  String get voteOwnerChange => '投票が終わるまで変更できます。';

  @override
  String voteTimeLeft(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String get voteRunning => 'すでに投票中です';

  @override
  String get leaveCreatorTitle => 'あなたが作成したグループです';

  @override
  String get leaveCreatorBody => '退出する前に、グループをどうするか選んでください。';

  @override
  String get leavePass => 'グループを引き継ぐ';

  @override
  String get leavePassBody => 'メンバーを選びます。すぐに引き継がれます。';

  @override
  String get leaveVote => 'グループで決める';

  @override
  String get leaveVoteBody => 'グループを残すか、続いて誰が管理するかをメンバーが投票します。各24時間です。';

  @override
  String get leavePickTitle => '誰に引き継ぎますか？';

  @override
  String get leavePickBody => 'グループの管理者になり、報告・シェア・ブーストができます。';

  @override
  String get leaveContinue => '続ける';

  @override
  String leavePassConfirmTitle(String name) {
    return '$nameさんに引き継いで退出しますか？';
  }

  @override
  String leavePassConfirmBody(String name) {
    return '$nameさんがすぐに管理者になります。あなたはグループを退出します。';
  }

  @override
  String get leavePassConfirm => '引き継いで退出';

  @override
  String get leaveVoteConfirmTitle => '投票を始めますか？';

  @override
  String get leaveVoteConfirmBody =>
      'ステップ1：グループを残すかどうかを24時間投票します。残す場合は、ステップ2で新しい管理者をさらに24時間で選びます。終わるまではあなたが作成者です。';

  @override
  String get leaveVoteConfirm => '投票を始める';

  @override
  String leaveSimpleTitle(String group) {
    return '$groupを退出しますか？';
  }

  @override
  String get leaveSimpleBody => 'このグループのメッセージは見られなくなります。';

  @override
  String confirmType(String name) {
    return '確認のため $name と入力してください';
  }

  @override
  String get groupInfoSearch => 'メンバーを検索';

  @override
  String groupInfoNoMatch(String query) {
    return '「$query」に一致するメンバーはいません。';
  }

  @override
  String get groupInfoHeritage => 'グループ管理者';

  @override
  String memberViewProfileBody(String name) {
    return '$nameさんの映画とコレクションを見ます。';
  }

  @override
  String get memberMakeHeritage => 'グループ管理者にする';

  @override
  String memberMakeHeritageBody(String name) {
    return '$nameさんがグループを引き継ぎます。あなたは通常のメンバーになります。';
  }

  @override
  String get memberRemove => 'グループから外す';

  @override
  String memberRemoveBody(String name) {
    return '$nameさんはグループとメッセージを見られなくなります。';
  }

  @override
  String memberMakeHeritageTitle(String name) {
    return '$nameさんを管理者にしますか？';
  }

  @override
  String memberMakeHeritageConfirmBody(String name) {
    return '$nameさんが管理者になり、報告・シェア・ブーストができます。あなたは通常のメンバーとして残ります。';
  }

  @override
  String memberRemoveTitle(String name) {
    return '$nameさんを外しますか？';
  }

  @override
  String memberRemoveConfirmBody(String name, String group) {
    return '$nameさんは$groupに入れなくなり、新しいメッセージも見られません。';
  }

  @override
  String memberRemoveConfirm(String name) {
    return '$nameさんを外す';
  }

  @override
  String get chatVideoFailed => 'この動画を再生できませんでした。';

  @override
  String get chatPauseVideo => '動画を一時停止';

  @override
  String get chatFullScreen => '全画面';

  @override
  String get chatMute => 'ミュート';

  @override
  String get chatUnmute => 'ミュート解除';

  @override
  String get chatMutedToast => 'チャットをミュートしました';

  @override
  String get chatUnmutedToast => 'ミュートを解除しました';

  @override
  String get chatPinChat => '一番上に固定';

  @override
  String get chatUnpinChat => '固定を外す';

  @override
  String get chatMarkUnread => '未読にする';

  @override
  String get chatMarkRead => '既読にする';

  @override
  String get chatClearHistory => '履歴を消去';

  @override
  String get chatClearTitle => '履歴を消去しますか？';

  @override
  String get chatClearBody => 'これまでのメッセージがあなたの画面から消えます。ほかの人には表示されたままです。';

  @override
  String get chatCleared => '履歴を消去しました';

  @override
  String get chatDeleteChat => 'チャットを削除';

  @override
  String get chatDeleteChatTitle => 'このチャットを削除しますか？';

  @override
  String chatDeleteChatBody(String name) {
    return '一覧から消え、あなたの履歴も消去されます。$nameさんからメッセージが来ると再び表示されます。';
  }

  @override
  String get chatChatDeleted => 'チャットを削除しました';

  @override
  String chatBlock(String name) {
    return '$nameさんをブロック';
  }

  @override
  String chatUnblock(String name) {
    return '$nameさんのブロックを解除';
  }

  @override
  String chatBlockTitle(String name) {
    return '$nameさんをブロックしますか？';
  }

  @override
  String get chatBlockBody => '解除するまで、お互いにメッセージを送れません。相手には知らされません。';

  @override
  String chatBlockedToast(String name) {
    return '$nameさんをブロックしました';
  }

  @override
  String chatUnblockedToast(String name) {
    return '$nameさんのブロックを解除しました';
  }

  @override
  String chatYouBlocked(String name) {
    return '$nameさんをブロックしています。';
  }

  @override
  String get chatBlockedYou => 'この会話には返信できません。';

  @override
  String get chatBlockedPeople => 'ブロックした人';

  @override
  String get chatNoBlocked => 'ブロックした人はいません。';

  @override
  String get chatUnblockShort => '解除';

  @override
  String get chatCopy => 'テキストをコピー';

  @override
  String get chatCopied => 'コピーしました';

  @override
  String get chatEdit => '編集';

  @override
  String get chatEditing => 'メッセージを編集中';

  @override
  String get chatCancelEdit => '編集をやめる';

  @override
  String get chatDeleteMessage => '削除';

  @override
  String get chatDeleteMessageTitle => 'このメッセージを削除しますか？';

  @override
  String get chatDeleteMessageBody => 'チャットの全員から削除されます。';

  @override
  String get chatMessageDeleted => 'このメッセージは削除されました';

  @override
  String get chatEdited => '編集済み';

  @override
  String get chatReportMessage => 'メッセージを報告';

  @override
  String get chatReportHate => 'ヘイトスピーチ';

  @override
  String get chatReportNsfw => '性的な内容';

  @override
  String get chatSeen => '既読';

  @override
  String get chatAddMembers => 'メンバーを追加';

  @override
  String chatAddMembersTitle(String name) {
    return '$nameに追加';
  }

  @override
  String get chatAddMembersNone => '友達は全員ここにいます。';

  @override
  String get chatAddSelected => '追加';

  @override
  String get chatMembersAdded => 'メンバーを追加しました';

  @override
  String get chatConfirm => 'Confirm';

  @override
  String get chatViewProfileMenu => 'プロフィールを見る';

  @override
  String inboxChatOptions(String name) {
    return 'Options for $name';
  }

  @override
  String get inboxPinnedLabel => '固定';

  @override
  String get inboxMutedLabel => 'ミュート中';

  @override
  String sysAdded(String name, String target) {
    return '$nameさんが$targetさんを追加しました';
  }

  @override
  String get homeTopicFirstReply => '最初に返信しましょう';

  @override
  String get homeFriendsActivityTitle => '友達のアクティビティ';

  @override
  String get homeFriendsActivityResize => '友達のアクティビティの大きさを変更';

  @override
  String get topicTitleHint => 'タイトル（任意）';

  @override
  String get topicSeeMore => 'もっと見る';

  @override
  String get topicCommentsExpand => 'Expand comments';

  @override
  String get topicCommentsShrink => 'Shrink comments';

  @override
  String get chatTakeShared => '感想をシェア';

  @override
  String get chatTopicShared => 'トピックをシェア';

  @override
  String get chatTaggedYou => 'コメントであなたをタグ付け';

  @override
  String get chatYouTagged => 'コメントで相手をタグ付けしました';

  @override
  String get chatTaggedThem => 'コメントで相手をタグ付け';

  @override
  String get chatYouSharedTopic => 'トピックをシェアしました';

  @override
  String get chatYouSharedTake => '感想をシェアしました';

  @override
  String get commentAddPhoto => '写真を追加';

  @override
  String get commentRemovePhoto => '写真を削除';

  @override
  String get takeFeltLabel => 'Felt';

  @override
  String homeEditList(String list) {
    return '$listを編集';
  }

  @override
  String get homeEditListAdd => '映画を追加';

  @override
  String homeEditListRemove(String title) {
    return '「$title」を削除';
  }

  @override
  String get homeEditListEmpty => 'まだ映画がありません。';

  @override
  String get homeEditListFull => 'トップ5がいっぱいです。追加するには1本外してください。';

  @override
  String get homeLensHint => 'カバーの上で指をすべらせてください';

  @override
  String homeLensOpen(String title) {
    return '「$title」を開く';
  }

  @override
  String get homeListMore => 'その他のオプション';

  @override
  String get homeListShare => 'リストをシェア';

  @override
  String get homeListRandom => 'ランダムに選ぶ';

  @override
  String get homeListShuffle => '別のものを選ぶ';

  @override
  String homeListShareText(String list) {
    return 'BFilmの私のリスト「$list」：';
  }

  @override
  String get takeHeartLike => 'いいね';

  @override
  String takeHeartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'いいね$count件',
      zero: 'いいねなし',
    );
    return '$_temp0';
  }

  @override
  String get myListsTitle => 'マイリスト';

  @override
  String get myListsHint => '作成して投稿したリスト';

  @override
  String get friendsListsTitle => '友達のリスト';

  @override
  String get friendsListsHint => '友達がまとめたリスト';

  @override
  String get listNew => 'リストを作成';

  @override
  String get listsEmptyMine => 'あなたの好みで、あなたのリストを。名前をつけて映画を追加しよう。';

  @override
  String get listCreateTitle => 'リストを作成';

  @override
  String get listNameLabel => 'List name';

  @override
  String get listNameHint => '最高の強盗映画';

  @override
  String get listSearchHint => '追加する映画を検索';

  @override
  String listAddFilm(String title) {
    return '「$title」を追加';
  }

  @override
  String listRemoveFilm(String title) {
    return '「$title」を削除';
  }

  @override
  String get listPost => 'リストを投稿';

  @override
  String listFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count本',
    );
    return '$_temp0';
  }

  @override
  String listBy(String name) {
    return '作成：$name';
  }

  @override
  String get exploreCollectionTag => 'リスト';

  @override
  String get exploreCollectionOpen => 'リストを開く';

  @override
  String get listCommentsTitle => 'コメント';

  @override
  String get listCommentHint => 'Add a comment';

  @override
  String get listCommentsEmpty => 'まだコメントはありません。このリストの感想を書きましょう。';

  @override
  String listCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'コメント$count件',
      zero: 'コメントなし',
    );
    return '$_temp0';
  }

  @override
  String get listFollowAction => 'フォロー';

  @override
  String get listFollowStatusFailed => 'フォロー状況を読み込めませんでした。';

  @override
  String get listDelete => 'リストを削除';

  @override
  String get listDeleteConfirm => 'このリストを削除しますか？元に戻せません。';

  @override
  String get listCancel => 'キャンセル';

  @override
  String get listPostFailed => 'リストを投稿できませんでした。もう一度お試しください。';

  @override
  String get listLoadFailed => 'リストを読み込めませんでした。';

  @override
  String listPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count本を選択',
      zero: 'まだ映画がありません',
    );
    return '$_temp0';
  }

  @override
  String get listSearchEmpty => '映画が見つかりません。';

  @override
  String get listSendFailed => '送れませんでした。もう一度お試しください。';

  @override
  String get takeActionSave => '保存';

  @override
  String get takeActionUnsave => '保存から外す';

  @override
  String get takeSavedToast => 'プロフィールに保存しました';

  @override
  String get takeUnsavedToast => '保存したトピックから外しました';

  @override
  String get takeSaveFailed => '保存できませんでした。もう一度お試しください。';

  @override
  String get profileSavedTitle => '保存済み';

  @override
  String get profileSavedEmpty => '保存したトピックがここに表示されます。';

  @override
  String get listShare => 'シェア';

  @override
  String listFilmSeeAllTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の感想をすべて見る',
      one: '感想を見る',
    );
    return '$_temp0';
  }

  @override
  String get listFilmFirstTake => 'まだ感想がありません。最初に書きましょう。';

  @override
  String get listFilmWriteTake => '感想を書く';

  @override
  String listShareText(String name, String owner) {
    return '$name：$ownerさんのリスト（BFilm）';
  }

  @override
  String get listSave => '保存';

  @override
  String get listSavedNow => '保存済み';

  @override
  String get listUnsave => '保存から外す';

  @override
  String listSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人が保存',
      zero: 'まだ保存されていません',
    );
    return '$_temp0';
  }

  @override
  String get listSavedToast => 'リストをプロフィールに保存しました';

  @override
  String get listUnsavedToast => '保存したリストから外しました';

  @override
  String get listSaveFailed => 'リストを保存できませんでした。もう一度お試しください。';

  @override
  String get listEdit => 'リストを編集';

  @override
  String get listEditTitle => 'リストを編集';

  @override
  String get listSaveChanges => '変更を保存';

  @override
  String get savedListsTitle => '保存したリスト';

  @override
  String get savedListsHint => 'ほかの人のリストで保存したもの';

  @override
  String get listMenuTooltip => 'その他';

  @override
  String get listShareNoFriends => 'リストを送るには友達を追加してください。';

  @override
  String get chatListShared => 'リストをシェア';

  @override
  String get chatYouSharedList => 'リストをシェアしました';

  @override
  String get notificationsMarkAllRead => 'すべて既読にする';

  @override
  String get notificationsTabAll => 'すべて';

  @override
  String get notificationsTabTakes => '感想';

  @override
  String get notificationsGroupNew => '新着';

  @override
  String get notificationsGroupEarlier => '以前';

  @override
  String get notificationsNowFriends => '友達になりました';

  @override
  String notificationsRequestDeclined(String name) {
    return '$nameさんの申請を拒否しました';
  }

  @override
  String get notificationsUndo => '元に戻す';

  @override
  String get notificationsTimeNow => '今';

  @override
  String notificationsTimeMinutes(int count) {
    return '$count分';
  }

  @override
  String notificationsTimeHours(int count) {
    return '$count時間';
  }

  @override
  String get notificationsTimeYesterday => '昨日';

  @override
  String notificationsTimeDays(int count) {
    return '$count日';
  }

  @override
  String notificationsUnreadCount(int count) {
    return '未読$count件';
  }

  @override
  String get profileFilterAll => 'All';

  @override
  String get profileFilterTakes => '感想';

  @override
  String get profileFilterLists => 'リスト';

  @override
  String get profileAddBio => '自己紹介を追加';

  @override
  String get profileSettingsTooltip => '設定';

  @override
  String get profileFollowersLower => 'フォロワー';

  @override
  String get profileFollowingLower => 'フォロー中';

  @override
  String get challengesTitle => '映画チャレンジ';

  @override
  String get challengesSearchHint => 'Search challenges or films';

  @override
  String get challengesClearSearch => '検索を消去';

  @override
  String get challengesLoadFailed => 'チャレンジを読み込めませんでした。';

  @override
  String get challengesEmpty => 'No challenges match.';

  @override
  String get challengesFilterAll => 'すべて';

  @override
  String get challengesFilterInProgress => 'In progress';

  @override
  String get challengesFilterCompleted => '達成済み';

  @override
  String get challengesFilterNotStarted => 'Not started';

  @override
  String get challengesFilterTrending => 'Trending';

  @override
  String challengesJoinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人が参加',
    );
    return '$_temp0';
  }

  @override
  String challengesJoinedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今週$count人が参加',
    );
    return '$_temp0';
  }

  @override
  String get challengeBatmanTitle => 'バットマン・サーガ';

  @override
  String get challengeBatmanBlurb => 'バットマン映画をすべて見よう。';

  @override
  String challengeProgress(int watched, int total) {
    return '$total本中$watched本を鑑賞';
  }

  @override
  String get challengeStart => 'チャレンジを始める';

  @override
  String challengeJoined(int count) {
    return '見たい映画に$count本追加しました';
  }

  @override
  String get challengeKeepGoing => '続きを見る';

  @override
  String get challengeCompleted => 'チャレンジ達成！';

  @override
  String get challengeWatched => '鑑賞済み';

  @override
  String get challengeQueued => '「観たい」に追加済み';

  @override
  String get challengeTodo => 'まだ見ていません';

  @override
  String get challengeLoadFailed => 'チャレンジを読み込めませんでした。';

  @override
  String get challengeJoinFailed => 'チャレンジを始められませんでした。もう一度お試しください。';

  @override
  String get challengeWizardingTitle => '魔法ワールド';

  @override
  String get challengeWizardingBlurb => 'ハリー・ポッター全8作を見よう。';

  @override
  String get challengeHungerGamesTitle => 'ハンガー・ゲーム';

  @override
  String get challengeHungerGamesBlurb => 'ハンガー・ゲーム全5作を生き抜こう。';

  @override
  String get profileConnectionsSearch => 'ユーザー名で検索';

  @override
  String get profileConnectionsNoMatch => '一致する人はいません。';

  @override
  String get takeActionCopyLink => 'リンクをコピー';

  @override
  String get takeLinkCopied => 'リンクをコピーしました';

  @override
  String get profileEditAction => 'プロフィールを編集';

  @override
  String get profileJoined => '登録';

  @override
  String get profileTopThree => 'Top 3';

  @override
  String get profileNothingSaved => 'Nothing saved yet';

  @override
  String get profileSavedHint => '保存した感想、トピック、リストがここに表示されます。';

  @override
  String get profileTopFive => 'お気に入りの映画';

  @override
  String get challengesGroupContinue => '続ける';

  @override
  String get challengesGroupNew => 'Start something new';

  @override
  String challengesContinueWith(String title) {
    return '次は「$title」';
  }

  @override
  String challengesToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$count本',
    );
    return '$_temp0';
  }

  @override
  String challengesMarkedWatched(String title) {
    return '「$title」を鑑賞済みにしました';
  }

  @override
  String challengesUnmarkedWatched(String title) {
    return '「$title」を鑑賞済みから外しました';
  }

  @override
  String get challengesMarkFailed => '鑑賞済みの映画を変更できませんでした。もう一度お試しください。';

  @override
  String get challengesUndo => '元に戻す';

  @override
  String challengesPosterLabel(String title, String status) {
    return '$title、$status';
  }

  @override
  String get challengesNoMatchHint =>
      'No challenges match. Clear the search or pick another filter.';

  @override
  String get proLabel => 'BFilm Pro';

  @override
  String get proBadge => 'PRO';

  @override
  String get proTitle => 'BFilm Proをはじめよう。';

  @override
  String get proBody => '広告なしのBFilm。';

  @override
  String get proPerkNoAds => '広告はずっとなし';

  @override
  String get proUpgrade => 'Proにする';

  @override
  String get proComingSoon => 'BFilm Proはもうすぐ登場します。';

  @override
  String get pricingTagPro => '広告なしで楽しみたい人に';

  @override
  String get pricingLeadPro => '無料プランのすべてを、広告なしで。';

  @override
  String get proOwned => 'BFilm Proをご利用中です';

  @override
  String get proSignInReason => 'BFilm Proを利用するにはログインしてください';

  @override
  String get proPaymentPending => 'お支払いを受け付けました。Proを有効にしています…';

  @override
  String get proWelcome => 'BFilm Proへようこそ。';

  @override
  String get proCheckoutFailed => '決済画面を開けませんでした。もう一度お試しください。';

  @override
  String get pricingTitleLead => '点数をつけるのは、もう終わり。';

  @override
  String get pricingTitleAccent => '言葉にしよう。';

  @override
  String get pricingSubtitle => '無料でもProでも、星も10点満点の点数もありません。';

  @override
  String get pricingYearlySaves => '年払いで30%お得';

  @override
  String get pricingBillingLabel => '支払い期間';

  @override
  String get pricingMonthly => '月払い';

  @override
  String get pricingYearly => '年払い';

  @override
  String get pricingPlanLabel => 'プラン';

  @override
  String get pricingPlanFree => '無料';

  @override
  String get pricingTagFree => '自分の声を見つけたい人に';

  @override
  String get pricingLeadFree => '映画について話し始めるのに必要なものがすべて。';

  @override
  String get pricingPerMonth => '/月';

  @override
  String get pricingPerYear => '/年';

  @override
  String get pricingBilledMonthly => '毎月のお支払い';

  @override
  String get pricingBilledYearly => '毎年のお支払い';

  @override
  String get pricingNoPayment => 'お支払い不要';

  @override
  String get pricingPanelFreeTitle => 'BFilm Free';

  @override
  String get pricingFeatNoStars => '星はなし。語るのはあなた。';

  @override
  String get pricingFeatTaggedAds => '広告あり（すべて「広告」と表示）';

  @override
  String get pricingFeatJoinChallenges => 'すべてのチャレンジに参加';

  @override
  String get pricingCtaFree => 'Freeを続ける';

  @override
  String get pricingFinePrint =>
      '価格は米ドル、税別です。プランは表示価格で更新されます。次の請求日までいつでも解約できます。';

  @override
  String get profileTabStats => '統計';

  @override
  String profileStatsWeekTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今週、感想を$count件投稿しました。',
      zero: '今週の感想はありません。',
    );
    return '$_temp0';
  }

  @override
  String profileStatsWeekReactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'これまでのリアクションは$count件です。',
      zero: 'まだリアクションはありません。',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsWeekEmpty => '感想を投稿して、みんなの反応を見てみましょう。';

  @override
  String profileStatsLastWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'その前の週は$count件。',
      zero: 'その前の週は0件。',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsTakesTitle => 'あなたの感想';

  @override
  String get profileStatsReactions => 'リアクション';

  @override
  String get profileStatsComments => 'コメント';

  @override
  String get profileStatsMostReacted => 'リアクションが一番多い感想';

  @override
  String profileStatsReactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'リアクション$count件',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsNoTakes => 'あなたの感想とみんなの反応がここに表示されます。';

  @override
  String get profileStatsCollectionsTitle => 'あなたのコレクション';

  @override
  String get profileStatsCollections => 'コレクション';

  @override
  String get profileStatsFilms => '映画';

  @override
  String get profileStatsLikesAndSaves => 'いいねと保存';

  @override
  String get profileStatsTrendingTop => 'コレクションの中で今一番人気';

  @override
  String profileStatsAddsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今週$count回追加',
    );
    return '$_temp0';
  }

  @override
  String profileStatsInCollection(String name) {
    return '$nameの中';
  }

  @override
  String get profileStatsTrendingMore => 'コレクションの中でほかに話題の映画';

  @override
  String get profileStatsTrendingNone => '今週はコレクションに人気の映画がありません。';

  @override
  String get profileStatsMostCollected => '最も多くのコレクションに入っている映画';

  @override
  String profileStatsInCollections(int count) {
    return '$count個のコレクションに入っています';
  }

  @override
  String get profileStatsTopCollection => '一番いいねされたコレクション';

  @override
  String profileStatsLikesSaves(int likes, int saves) {
    return 'いいね$likes件、保存$saves件';
  }

  @override
  String get profileStatsNoCollections => 'コレクションを作ると、どの映画が話題かわかります。';

  @override
  String get profileStatsInboxTitle => 'メッセージ';

  @override
  String get profileStatsInboxBody => 'よく話す相手、返信の速さ、喜ばれたおすすめ。';

  @override
  String get profileStatsInboxSoon => 'まだ利用できません。';

  @override
  String get profileStatsInboxRequest => '先行利用を申し込む';

  @override
  String get profileStatsInboxRequested => '申し込みを受け付けました。始まったらお知らせします。';

  @override
  String get profileStatsLoadFailed => '統計を読み込めませんでした。';

  @override
  String get profileStatsWatchingTitle => '鑑賞';

  @override
  String get profileStatsWatched => '鑑賞済み';

  @override
  String get profileStatsThisWeek => '今週';

  @override
  String get profileStatsLast30Days => '過去30日間';

  @override
  String profileStatsWatchlistBalance(int watched, int waiting) {
    return '鑑賞済み$watched本、見たい映画$waiting本';
  }

  @override
  String profileStatsWatchlistAddedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今週、見たい映画に$count本追加しました。',
      zero: '今週、見たい映画に追加はありません。',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsLastWatched => '最後に見た映画';

  @override
  String profileStatsWatchedOn(String date) {
    return '$dateに鑑賞';
  }

  @override
  String get profileStatsWaitingLongest => '一番長く待っている映画';

  @override
  String profileStatsAddedOn(String date) {
    return '$dateに追加';
  }

  @override
  String get profileStatsNoWatching => '映画を鑑賞済みにするか、見たい映画に追加すると表示されます。';

  @override
  String get profileStatsBiggestCollection => '一番大きいコレクション';

  @override
  String profileStatsFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count本',
    );
    return '$_temp0';
  }

  @override
  String get homeWhatsNew => 'いま気になる映画は？';

  @override
  String get challengeFriend => '友達に挑戦を送る';

  @override
  String get challengeRemindNote => '終えるか断るまで、数日ごとに友達へお知らせが届きます。';

  @override
  String challengeFrom(String name) {
    return '$nameさんから挑戦が届いています。';
  }

  @override
  String get challengeNoReminders => 'やめておく';

  @override
  String get viewAsList => 'リストで表示';

  @override
  String get viewAsCalendar => 'カレンダーで表示';

  @override
  String get calendarNothing => 'この日は何もありません。';

  @override
  String ageRatingNote(String code) {
    return 'アメリカでの区分：$code';
  }

  @override
  String get composerHelp => 'これは何？';

  @override
  String get composerHelpDiscussion => '映画や人について話を始めます。';

  @override
  String get composerHelpQuestion => '答えてほしいことを聞きます。';

  @override
  String get composerHelpPoll => '2〜4つの選択肢で投票してもらいます。';

  @override
  String get composerHelpScene => 'ひとつの場面を名前つきで語ります。';

  @override
  String get sagaGroupHeroes => 'スーパーヒーロー';

  @override
  String get sagaGroupScifi => 'SF・ファンタジー';

  @override
  String get sagaGroupAction => 'アクション・冒険';

  @override
  String get sagaGroupDrama => '犯罪・ドラマ';

  @override
  String get challengeNoFriends => 'まだ友達は参加していません。';

  @override
  String get challengeFriends => '友達';

  @override
  String get composerThink => 'どう思った？';

  @override
  String get composerSpoilers => 'ネタバレ';

  @override
  String get listNewTitle => '新しいリスト';

  @override
  String listStepOf(int step, int count) {
    return '$step / $count';
  }

  @override
  String get listAdd => '追加';

  @override
  String get listAdded => '追加済み';

  @override
  String get listStart => '映画を1本以上追加してください。「Batman」で試してみよう。';

  @override
  String get listYourName => 'リストに名前をつける';

  @override
  String get listDescription => '説明（任意）';

  @override
  String get listCreateNow => '作成';

  @override
  String unfollowConfirm(String name) {
    return '$nameさんのフォローを解除しますか？友達ではなくなります。';
  }

  @override
  String get settingsAccount => 'アカウント';

  @override
  String get settingsPhoto => '写真';

  @override
  String get settingsName => '名前';

  @override
  String get settingsCurrentPassword => '現在のパスワード';

  @override
  String get settingsNewPassword => '新しいパスワード';

  @override
  String get settingsSetPassword => '未設定';

  @override
  String get settingsWrongPassword => '現在のパスワードと一致しません。';

  @override
  String get settingsNameTaken => 'この名前は使われています。';

  @override
  String get settingsNameRules => '文字、数字、. _ - が使えます。空白は使えません。';

  @override
  String get settingsEmailTaken => 'このメールは別のアカウントで使われています。';

  @override
  String get settingsPasswordFirst => '先にパスワードを設定してください。その後メールを変更できます。';

  @override
  String get settingsPasswordNote => 'ほかの端末からはログアウトされます。';

  @override
  String get settingsTooMany => '試行回数が多すぎます。1時間お待ちください。';

  @override
  String get settingsSaved => '保存しました';

  @override
  String get randomOpen => '映画を見る';

  @override
  String statsSeen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'これまでに$count本の映画を観ました。',
    );
    return '$_temp0';
  }

  @override
  String statsHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '合計$count時間です。',
    );
    return '$_temp0';
  }

  @override
  String statsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '「観たい」にあと$count本あります。',
    );
    return '$_temp0';
  }

  @override
  String statsKnown(int known, int total) {
    return '$total本のうち$known本から集計しています。残りは作品ページを開くと加わります。';
  }

  @override
  String get statsGenres => 'ジャンル';

  @override
  String get statsDirectors => '監督';

  @override
  String get statsDecades => '年代';

  @override
  String statsDecade(int decade) {
    return '$decade年代';
  }

  @override
  String get statsRecords => '記録';

  @override
  String get statsLongest => '最も長い';

  @override
  String get statsShortest => '最も短い';

  @override
  String get statsOldest => '最も古い';

  @override
  String get statsNewest => '最も新しい';

  @override
  String get statsPosts => '感想とリスト';

  @override
  String get listReportTitle => 'このリストを報告';

  @override
  String get whoToFollow => 'おすすめユーザー';

  @override
  String get followOn => 'フォロー中';

  @override
  String get navLightMode => 'ライトモード';

  @override
  String get navDarkMode => 'ダークモード';

  @override
  String get collectionsActors => '俳優';

  @override
  String get collectionsStudios => 'スタジオ';

  @override
  String suggestionTitleFor(String title) {
    return '$title をすすめる';
  }

  @override
  String get suggestionChange => '変更';

  @override
  String get suggestionFindFriend => '友達を検索';

  @override
  String get suggestionNoFriendFound => 'その名前の友達はいません。';

  @override
  String filmTakeInvite(String title) {
    return '「$title」はどうでしたか？';
  }

  @override
  String get filmYourTake => 'あなたの感想';

  @override
  String get takeEditedMark => '編集済み';

  @override
  String get takeHistory => '編集履歴';

  @override
  String get takeHistoryNow => '現在';

  @override
  String get takeHistoryNone => '以前のバージョンは保存されていません。';

  @override
  String get takeHistoryFailed => '履歴を読み込めませんでした。もう一度お試しください。';

  @override
  String get gamesSoon => 'ゲームがここにやってきます';

  @override
  String get gamesSoonBody => '友達と遊ぶ映画ゲーム。まだ遊べるものはありません。';

  @override
  String get statsCountries => '国';

  @override
  String get statsMostDirectors => 'よく観た監督';

  @override
  String get statsActors => 'よく観た俳優';

  @override
  String get statsSubgenres => 'サブジャンル';

  @override
  String get statsFeelings => 'あなたの平均的な体験';

  @override
  String get statsHabits => '鑑賞の習慣';

  @override
  String get statsHabitsNote => '「観た」にした日で数えます。';

  @override
  String get statsMonths => '月';

  @override
  String get statsYears => '年';

  @override
  String get statsStreak => '最長連続';

  @override
  String get statsRewatch => '再鑑賞率';

  @override
  String get statsFavourite => '最も観た映画';

  @override
  String get statsReading => '映画の詳細を読み込み中です。1分後にもう一度ご覧ください。';

  @override
  String statsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String statsStreakNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '現在$count日',
    );
    return '$_temp0';
  }

  @override
  String statsFelt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '評価した$count本から',
    );
    return '$_temp0';
  }

  @override
  String statsRewatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count本をもう一度観ました',
      zero: 'まだ2回観た映画はありません',
    );
    return '$_temp0';
  }

  @override
  String get homePost => '投稿';

  @override
  String get homeSearchHint => 'Search films';

  @override
  String get homeThemeSwitch => 'ライトとダークを切り替え';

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
      other: '返信$count件',
      zero: '返信',
    );
    return '$_temp0';
  }

  @override
  String get homeAddWatchlist => '「観たい」に追加';

  @override
  String get homeOnWatchlist => '「観たい」に追加済み';

  @override
  String get homePeopleTalking => 'いま話題';

  @override
  String get homeSpoilerShow => '表示する';

  @override
  String homeKindOnFilm(String kind, String film) {
    return '$filmの$kind';
  }

  @override
  String homeFilmFeeling(String film, String feeling) {
    return '$film：$feeling';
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
  String get homeComposerPollHint => '質問する';

  @override
  String homeComposerChoice(int number) {
    return '選択肢$number';
  }

  @override
  String get homeComposerAddChoice => '選択肢を追加';

  @override
  String get homeComposerSpoilers => 'ネタバレあり';

  @override
  String get homeComposerNewList => 'リストを作成';

  @override
  String get homeComposerCancel => 'キャンセル';

  @override
  String get homeComposerPosting => '投稿中';

  @override
  String get linkGone => 'このページはもうないか、リンクが間違っています。';

  @override
  String get discussionWrite => '返信を書く';

  @override
  String get discussionKeys => 'キー操作：JとKで返信を移動、Rで返信、Escで入力欄から出ます。';

  @override
  String get discussionLike => 'いいね';

  @override
  String get discussionDislike => 'よくないね';

  @override
  String get discussionPhoto => '写真を開く';

  @override
  String get exploreFilterLists => 'リスト';

  @override
  String get exploreFilterEmpty => 'まだ何もありません。';

  @override
  String get exploreMoreFailed => '以前の投稿を読み込めませんでした。';

  @override
  String get searchAllHint => '映画、キャスト、スタッフ、映画ファンを検索';

  @override
  String get searchTabFilms => '映画';

  @override
  String get searchTabPeople => '人';

  @override
  String get searchSeeAllPeople => 'すべての人を見る';

  @override
  String searchNoFilms(String query) {
    return '「$query」の映画は見つかりません';
  }

  @override
  String get authReasonReact => 'ログインしていいねや投票をする';

  @override
  String get authReasonReply => 'ログインして返信する';

  @override
  String get authReasonSave => 'ログインして保存する';

  @override
  String get authReasonShare => 'ログインして友達に送る';

  @override
  String get authReasonReport => 'ログインして報告する';

  @override
  String get authReasonPost => 'ログインして感想をシェアする';

  @override
  String get authReasonPeople => 'ログインしてプロフィールを見る';

  @override
  String get authProfilesTitle => 'プロフィールはメンバー限定です';

  @override
  String get authProfilesBody => 'ログインして、みんなが見た映画やリスト、感想を見ましょう。';

  @override
  String get authUsernameNotEmail => 'ユーザー名は全員に見えます。メールアドレスは使わないでください';

  @override
  String get guestIntroTitle => '映画についてのみんなの声を読む';

  @override
  String get guestIntroBody => '読むのは無料で、誰でもできます。参加すると返信、見たい映画の保存、感想の投稿ができます。';

  @override
  String get homeSeeDiscussions => 'みんなの話題を見る';

  @override
  String get notificationsEmptyHint => 'まだ何もありません。返信、メンション、おすすめが届くとここに表示されます。';

  @override
  String get profileFindFilm => '話したい映画を見つける';

  @override
  String get challengesShowAll => 'Show all challenges';

  @override
  String get exploreFilterTopics => 'トピック';

  @override
  String get exploreFilterDiscussions => '議論';

  @override
  String get exploreTopicsAll => 'すべてのトピック';

  @override
  String get postKindTopic => 'トピック';

  @override
  String get composerTitle => 'タイトル';

  @override
  String get composerSubject => '映画やスタッフを検索';

  @override
  String get composerSubjectOptional => '映画または人（任意）';

  @override
  String get composerSceneFilm => 'どの映画のシーンですか？';

  @override
  String get composerSceneName => 'シーンの名前';

  @override
  String composerNothingFound(String query) {
    return '「$query」は見つかりませんでした';
  }

  @override
  String get composerMissingTitle => 'タイトルを追加してください';

  @override
  String get composerRemoveSubject => '別のものを選ぶ';

  @override
  String get composerRemovePhoto => '写真を削除';

  @override
  String get createSubjectPhotoShort => '写真';

  @override
  String get jobDirector => '監督';

  @override
  String get jobActor => '俳優';

  @override
  String get jobWriter => '脚本';

  @override
  String get jobProducer => '製作';

  @override
  String get jobCrew => 'スタッフ';

  @override
  String get topicAboutPerson => 'この人について';

  @override
  String get composerDetails => '詳細';

  @override
  String get composerMissingDetails => '詳細を追加してください';

  @override
  String get composerMissingSubject => '映画か人を選ぶか、動画を追加してください';

  @override
  String get composerVideoChecking => '動画を確認中';

  @override
  String get composerVideoKind => 'MP4、MOV、WebMの動画を使ってください。';

  @override
  String get composerVideoTooLarge => '動画は50 MBまでです。';

  @override
  String get composerVideoOpenFailed => '動画を開けませんでした。もう一度お試しください。';

  @override
  String get composerVideoUnplayable =>
      'この動画はここで再生できないため、ほかの人にも見えない可能性があります。MP4をお試しください。';

  @override
  String get composerRemoveVideo => '動画を削除';

  @override
  String get composerVideoUploading => '動画をアップロード中です。このページを開いたままにしてください。';

  @override
  String get topicVideoFailed => 'この動画を読み込めませんでした。';

  @override
  String get topicVideoMute => 'ミュート';

  @override
  String get topicVideoUnmute => 'ミュート解除';

  @override
  String get topicVideoExitFull => '全画面を終了';

  @override
  String get searchTabCrew => 'キャストとスタッフ';

  @override
  String get searchTabMembers => 'メンバー';

  @override
  String get searchRecent => '最近';

  @override
  String get searchClearRecent => '消去';

  @override
  String get searchBrowseFilms => '映画を探す';

  @override
  String get searchPopular => '人気';

  @override
  String get searchByYear => '年から';

  @override
  String get searchByGenre => 'ジャンルから';

  @override
  String get searchByStreaming => '配信サービスから';

  @override
  String get searchByCountry => '国から';

  @override
  String get searchByLanguage => '言語から';

  @override
  String searchSeeAll(String query) {
    return '「$query」の結果をすべて見る';
  }

  @override
  String get authYourAccount => 'あなたのアカウント';

  @override
  String get authChooseUsername => 'ユーザー名を決める';

  @override
  String get authChooseUsernameBody => 'この名前が感想の横に表示されます。';

  @override
  String get authEmailHint => 'メールアドレスを入力';

  @override
  String get authPasswordHint => 'パスワードを入力';

  @override
  String get authNewPasswordHint => 'パスワードを決める';

  @override
  String get authUsernameHint => '例：noir_fan';

  @override
  String get authEmailTaken => 'このメールアドレスはすでに登録されています。ログインするか、別のアドレスを使ってください。';

  @override
  String get authUsernameTaken => 'この名前はすでに使われています。別の名前をお試しください。';

  @override
  String get authNext => '次へ';

  @override
  String get onboardingFaceTitle => 'プロフィールに顔をつけよう';

  @override
  String get onboardingFaceBody => '自分だけのハチを着飾るか、写真をアップロードしましょう。';

  @override
  String get onboardingUploadPhoto => '写真をアップロード';

  @override
  String get onboardingUseBee => 'ハチを作る';

  @override
  String get onboardingBeeMood => '表情';

  @override
  String get onboardingBeeSkin => 'ハチ';

  @override
  String get onboardingBeeSurprise => 'おまかせ';

  @override
  String beeMoodName(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'open': 'おだやか',
        'happy': 'うれしい',
        'wink': 'ウインク',
        'sleepy': 'ねむい',
        'wide': 'びっくり',
        'love': 'メロメロ',
        'starry': 'きらきら',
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
        'ivory': 'アイボリー',
        'honey': 'ハニー',
        'rose': 'ピンク',
        'coral': 'コーラル',
        'mint': 'ミント',
        'sky': 'ブルー',
        'lilac': 'ライラック',
        'gold': 'ゴールド',
        'other': '$skin',
      },
    );
    return '$_temp0';
  }

  @override
  String get onboardingBeeColor => '背景';

  @override
  String get onboardingBeeProp => '衣装';

  @override
  String get onboardingGenresTitle => 'どんな映画が好きですか？';

  @override
  String get onboardingGenresBody => '1つ以上選んでください。トップ5の候補を表示するのに使います。';

  @override
  String get onboardingFindFilm => '映画を検索';

  @override
  String get onboardingNoFilms => '映画が見つかりません。つづりを確認してください。';

  @override
  String get onboardingPeopleTitle => 'フォローする人を見つけよう';

  @override
  String get onboardingPeopleBody => 'ハートをたくさん集めている人たちです。選んだ人をフォローします。';

  @override
  String get onboardingRequested => '申請済み';

  @override
  String get onboardingPeopleEmpty => 'あなたは最初のメンバーの一人です。あとでプロフィールから追加できます。';

  @override
  String get onboardingLoadFailed => '読み込めませんでした。接続を確認してください。';

  @override
  String get onboardingDoneTitle => '準備ができました';

  @override
  String get onboardingDoneBody => '映画を語る方法は2つあります。';

  @override
  String get onboardingTakeName => '感想';

  @override
  String get onboardingTakeBody => '映画を見てどう感じたか。';

  @override
  String get onboardingTakeSample => 'あのラストカットが今も頭から離れない。';

  @override
  String get onboardingTopicName => 'トピック';

  @override
  String get onboardingTopicBody => 'みんなが答える質問や議論。';

  @override
  String get onboardingTopicSample => '記憶を消してもう一度見たい映画は？';

  @override
  String get onboardingStart => 'はじめる';

  @override
  String onboardingTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '感想$count件',
    );
    return '$_temp0';
  }

  @override
  String beePropName(String prop) {
    String _temp0 = intl.Intl.selectLogic(
      prop,
      {
        'none': 'なし',
        'glasses3d': '3Dメガネ',
        'shades': 'サングラス',
        'heartGlasses': 'ハートのメガネ',
        'patch': '眼帯',
        'beret': 'ベレー帽',
        'crown': '王冠',
        'wizardHat': '魔法使いの帽子',
        'cowboyHat': 'カウボーイハット',
        'topHat': 'シルクハット',
        'partyHat': 'パーティーハット',
        'headphones': 'ヘッドホン',
        'bowTie': '蝶ネクタイ',
        'scarf': 'マフラー',
        'popcorn': 'ポップコーン',
        'clapper': 'カチンコ',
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
        'sunset': '夕焼け',
        'aurora': 'オーロラ',
        'ocean': 'オーシャン',
        'candy': 'キャンディ',
        'neon': 'ネオン',
        'lagoon': 'ラグーン',
        'sage': 'セージ',
        'night': 'ナイトブルー',
        'velvet': 'ベルベットレッド',
        'amber': 'アンバー',
        'plum': 'プラム',
        'ink': 'ブラック',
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
        'g1': 'アクション',
        'g2': 'アドベンチャー',
        'g3': 'アニメーション',
        'g33': 'アニメ',
        'g31': '伝記',
        'g4': 'コメディ',
        'g5': '犯罪',
        'g6': 'ドキュメンタリー',
        'g7': 'ドラマ',
        'g8': 'ファミリー',
        'g9': 'ファンタジー',
        'g10': '歴史',
        'g11': 'ホラー',
        'g12': '音楽',
        'g32': 'ミュージカル',
        'g13': 'ミステリー',
        'g14': 'ロマンス',
        'g15': 'SF',
        'g29': 'スポーツ',
        'g17': 'スリラー',
        'g18': '戦争',
        'g19': '西部劇',
        'other': '$fallback',
      },
    );
    return '$_temp0';
  }

  @override
  String get filmCast => 'キャスト';

  @override
  String get filmCrew => 'スタッフ';

  @override
  String get filmWatchCountry => 'アメリカのサービスと料金です。';

  @override
  String filmShowAll(int count) {
    return '$count件すべて表示';
  }

  @override
  String filmFeltBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人',
    );
    return '$_temp0';
  }

  @override
  String get collectionsEdit => '編集';

  @override
  String collectionsFind(int count) {
    return '$count本の映画から検索';
  }

  @override
  String get collectionsWatchedEmpty => '見た映画がここに残ります。';

  @override
  String get collectionsWatchlistEmpty => '何を見るか迷う夜のために、映画を保存しておきましょう。';

  @override
  String get challengesLead => 'シリーズ、俳優、監督、スタジオを友達と一緒に。';

  @override
  String get challengeNew => '新しいチャレンジ';

  @override
  String get challengesFind => '映画、俳優、監督、スタジオで検索';

  @override
  String get challengesFilterJoined => '参加中';

  @override
  String get challengesFilterMine => '自分で作成';

  @override
  String get challengesGroupInvites => '招待されています';

  @override
  String get challengesGroupPeople => 'みんなのチャレンジ';

  @override
  String get challengesPeopleEmpty => '参加できる公開チャレンジはまだありません。最初に作りましょう。';

  @override
  String get challengesNothingJoined => '参加したコレクションがここに表示されます。';

  @override
  String get challengesNothingMine => '映画を選んで名前をつけ、友達を招待しましょう。';

  @override
  String get challengesNothingDone => '達成したコレクションがここに表示されます。';

  @override
  String challengesNothingFound(String query) {
    return '「$query」は見つかりませんでした。';
  }

  @override
  String challengeNext(String title) {
    return '次：$title';
  }

  @override
  String challengeIncludes(String title) {
    return '「$title」を含む';
  }

  @override
  String get challengeJoin => '参加する';

  @override
  String get challengeDecline => '今はしない';

  @override
  String get challengeLeave => 'チャレンジをやめる';

  @override
  String get challengeLeaveConfirm => 'このチャレンジをやめますか？映画はリストに残ります。';

  @override
  String get challengeInvite => '友達を招待';

  @override
  String get challengeShare => 'シェア';

  @override
  String get challengeMenu => 'その他';

  @override
  String get challengeEdit => 'チャレンジを編集';

  @override
  String get challengeDelete => 'チャレンジを削除';

  @override
  String get challengeDeleteConfirm => 'このチャレンジを全員から削除しますか？';

  @override
  String get challengePrivate => '非公開';

  @override
  String get challengePublic => '公開';

  @override
  String get challengeJoinNote => '参加者には、あなたが見た対象の映画がわかります。';

  @override
  String get challengeFilms => '映画';

  @override
  String get challengePeople => 'メンバー';

  @override
  String get challengeActivity => 'アクティビティ';

  @override
  String get challengesActivityTitle => 'あなたのコレクションで';

  @override
  String get challengeActivityEmpty => '誰かが参加したり映画を見たりすると、ここに表示されます。';

  @override
  String get challengeYou => 'あなた';

  @override
  String challengeEventJoined(String name) {
    return '$nameさんが参加しました';
  }

  @override
  String challengeEventWatched(String name, String film) {
    return '$nameさんが$filmを見ました';
  }

  @override
  String challengeEventFinished(String name) {
    return '$nameさんが全作品を見ました';
  }

  @override
  String get challengeYouJoined => '参加しました';

  @override
  String challengeYouWatched(String film) {
    return '$filmを見ました';
  }

  @override
  String get challengeYouFinished => '全作品を見ました';

  @override
  String challengeMark(String title) {
    return '「$title」を鑑賞済みにする';
  }

  @override
  String challengeUnmark(String title) {
    return '「$title」を未鑑賞にする';
  }

  @override
  String get challengeFailed => 'うまくいきませんでした。もう一度お試しください。';

  @override
  String get challengeFormName => '名前';

  @override
  String get challengeFormNameHint => '1か月でスコセッシ';

  @override
  String get challengeFormAbout => 'どんなチャレンジか（任意）';

  @override
  String get challengeFormAboutHint => '週に2本見て、そのあと語り合う';

  @override
  String get challengeFormWho => '参加できる人';

  @override
  String get challengeFormPublic => '誰でも見つけて参加できます。';

  @override
  String get challengeFormPrivate => '招待した友達だけが見られます。';

  @override
  String get challengeFormSearch => '追加する映画を検索';

  @override
  String get challengeFormNeedsName => '名前をつける';

  @override
  String get challengeFormNeedsFilms => '映画を2本以上追加してください';

  @override
  String get challengeFormFull => '1つのチャレンジに入れられる映画は30本までです';

  @override
  String challengeFormRemove(String title) {
    return '「$title」を削除';
  }

  @override
  String get challengeFormCreate => 'チャレンジを作成';

  @override
  String get challengeFormDiscard => '保存せずに閉じますか？';

  @override
  String get chatChallengeShared => 'チャレンジをシェア';

  @override
  String get chatYouSharedChallenge => 'チャレンジをシェアしました';

  @override
  String get challengeSuggestPopular => '人気のチャレンジ';

  @override
  String challengeSuggestIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のチャレンジに参加中',
    );
    return '$_temp0';
  }

  @override
  String challengeSuggestMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'チャレンジを$count件作成',
    );
    return '$_temp0';
  }

  @override
  String get profileChangePhoto => '写真を変更';

  @override
  String get profileCoverLabel => 'カバー';

  @override
  String get profileAddCover => 'カバーを追加';

  @override
  String get profileChangeCover => 'カバーを変更';

  @override
  String get profileBioLabel => '自己紹介';

  @override
  String get profileBioPrompt => 'どんな映画が好きですか？';

  @override
  String get profileTheirNoTakes => 'まだ感想はありません。';

  @override
  String get profileTheirNoFilms => 'まだ映画もリストもありません。';

  @override
  String get aboutNewHere => 'はじめての方へ';

  @override
  String get aboutStory => '私たちのストーリー';

  @override
  String get aboutPrivacy => 'プライバシー';

  @override
  String get ourStoryTitle => '10点中7点って、何が？';

  @override
  String get ourStoryTenFeelings => '10点満点より、12の気持ち。';

  @override
  String get ourStoryTalk =>
      '私たちは映画が大好きで、映画の話ばかりしている2人組です。エンドロールが流れて明かりがつくころには、もうラストシーンについて言い合っています。帰り道も、翌日のメッセージでも続きます。';

  @override
  String get ourStoryNumber =>
      'そのあと、どちらかが感想を書こうとアプリを開くと、求められるのは数字でした。7点？8点？一晩中眠れなくなった映画も、火曜日には忘れていた映画と同じ点数になってしまう。';

  @override
  String get ourStoryScore => '点数でわかるのは「どれくらい」だけ。「何が」は決してわかりません。';

  @override
  String get ourStoryQuestion =>
      'だから、お互いに別の質問をするようになりました。「どれくらい良かった？」ではなく、「どう感じた？」。胸が張り裂けた。衝撃を受けた。笑って、笑ったことを申し訳なく思った。そんな答えなら、何時間でも話せました。';

  @override
  String get ourStoryPlace =>
      'そんな会話ができる場所がほしかったのです。映画好きが感じたことを伝え、自分の意見を大切にし、人を通じて映画と出会い、挑戦し合い、みんなが愛する映画でつながれる場所が。';

  @override
  String get ourStoryBuilt =>
      '見つからなかったので、自分たちで作りました。映画の見方ではなく、体験の分かち合い方を変えるために。';

  @override
  String get ourStoryBeeTitle => 'どうしてハチ？';

  @override
  String get ourStoryBee =>
      'ハチは出かけていって良いものを見つけ、戻って仲間に場所を教えます。私たちも映画で同じことをしています。';

  @override
  String get ourStoryEnd => '点数より、\n気持ちを。\nもっと映画を。';

  @override
  String get ourStorySigned => 'BFilmの2人より';

  @override
  String get guideTitle => '映画を見終わった。さて、次は？';

  @override
  String get guideLead =>
      'BFilmは、点数をつけずに映画を語る場所です。エンドロールからグループチャットまで、流れを紹介します。下の画面は実際に動くので、試してみてください。';

  @override
  String get guideFeelTitle => 'どう感じたかを伝える';

  @override
  String get guideFeel =>
      '「大好き」から「退屈」まで、12の気持ちから3つまで選べます。各映画のページで、ほかの人がどう感じたかもわかります。';

  @override
  String get guideTakeTitle => '感想を書く';

  @override
  String get guideTake =>
      '感想は、1本の映画について思ったこと。1行でも、1ページでもかまいません。ネタバレに印をつければ、うっかり読まれることもありません。';

  @override
  String get guideTakeSample => '結末を知っていたのに、息をのんだ。';

  @override
  String get guideTopicTitle => 'トピックを立てる';

  @override
  String get guideTopic =>
      'トピックは会話のきっかけです。質問、議論、アンケート、ひとつのシーン。映画についてでも、映画を作る人についてでもかまいません。';

  @override
  String get guideTopicSample => '2回目でようやくわかった映画は？';

  @override
  String get guideTopTitle => 'トップ5を選ぶ';

  @override
  String get guideTop =>
      'プロフィールを開くと、まずお気に入りの5本が表示されます。コレクションで選べます。鑑賞済み、見たい映画、リストもそこにあります。';

  @override
  String get guideRaceTitle => '友達と競う';

  @override
  String get guideRace => '2〜30本の映画でチャレンジを作り、友達を招待しましょう。1本見るごとに、フィルムの上を進みます。';

  @override
  String get guideRaceNext => 'もう1本見る';

  @override
  String get guideRaceAgain => '最初から';

  @override
  String get guideChatTitle => '語り合う';

  @override
  String get guideChat => '友達やグループとチャットして、感想やリスト、チャレンジを送りましょう。';

  @override
  String get guideChatOne => '今見終わった。聞きたいことがある。';

  @override
  String get guideChatTwo => 'ついに！まず結末から話そう。';

  @override
  String get guideChatThree => '立ち直るのに1時間ちょうだい。';

  @override
  String get guideEndGuest => '読むのは誰でも自由です。投稿、返信、チャットには無料のアカウントを作成してください。';

  @override
  String get guideEnd => 'これで全部です。あとは映画だけ。';

  @override
  String get privacyTitle => 'あなたのプライバシー';

  @override
  String get privacyLead =>
      '投稿は公開されます。チャットの内容は、あなたとチャットの相手だけのものです。BFilmには広告もアクセス解析もなく、データを売ることもありません。';

  @override
  String get privacyWho => '誰が何を見られるか';

  @override
  String get privacyEveryone => 'すべての人';

  @override
  String get privacyEveryoneNote => 'アカウントがなくても見られます';

  @override
  String get privacyEveryoneSees => '感想とトピック\nコメント\nリスト\nそれらに表示される名前と写真';

  @override
  String get privacyMembers => 'メンバー';

  @override
  String get privacyMembersNote => 'BFilmにログインしている人';

  @override
  String get privacyMembersSee =>
      'カバー、自己紹介、トップ5\n鑑賞済みと見たい映画\n参加中の公開チャレンジと進み具合\nポップコーンバケットの連続日数（非表示にもできます）';

  @override
  String get privacyChosen => 'あなたが選んだ人';

  @override
  String get privacyChosenNote => '友達と招待した人';

  @override
  String get privacyChosenSee => 'チャットと、そこで送ったもの\n非公開チャレンジ（参加者のみ）';

  @override
  String get privacyOnlyYou => 'あなただけ';

  @override
  String get privacyOnlyYouNote => 'ほかの人には表示されません';

  @override
  String get privacyOnlyYouSees => 'メールアドレス\n保存した投稿とリスト';

  @override
  String get privacyKeep => '保存する情報';

  @override
  String get privacyKeepAccount =>
      'アカウント：メールアドレス、ユーザー名、パスワード。パスワードは読めない形で保存されるため、私たちにも読めません。Googleでログインすると、メールアドレス、名前、次回あなたを見分けるためのIDを受け取ります。';

  @override
  String get privacyKeepAdded =>
      'あなたが追加したもの：写真と自己紹介、映画、気持ち、感想、トピック、コメント、リスト、チャレンジ、友達、保存したもの。';

  @override
  String get privacyKeepChats =>
      'チャットは、どの端末でも見られるように私たちのサーバーに保存されます。エンドツーエンドの暗号化はされていません。1対1のチャットでは、最後に読んだ時刻が相手にわかります。';

  @override
  String get privacyHelpers => 'BFilmを支える会社';

  @override
  String get privacyHelpersLead =>
      'それぞれが1つの役割を担っています。端末が直接つながると、ほかのウェブサイトと同じようにIPアドレスが伝わります。';

  @override
  String get privacyRender => 'サーバーとデータベースを動かします。';

  @override
  String get privacySupabase => 'アップロードされた写真と動画を保存します。';

  @override
  String get privacyGoogle => 'ログイン画面にボタンを表示し、選んだ場合にログインを行います。';

  @override
  String get privacyYoutube => '予告編を再生します。';

  @override
  String get privacyPosters => '映画のポスターと、俳優や監督の写真を届けます。';

  @override
  String get privacyTranslate =>
      'ウェブサイトをブラウザに届けます。アプリの通信をサーバーに届け、頼まれたときに投稿を翻訳します。翻訳機能が受け取るのは投稿の文章だけで、名前は受け取りません。登録やログインのときは、ブラウザの技術的な情報とインターネットアドレスを使って、人間かどうかを確認します。';

  @override
  String get privacyDevice => '端末に残るもの';

  @override
  String get privacyDeviceBody =>
      'ログイン状態、テーマと言語、ネタバレの表示設定、夜のお知らせ、最近の検索、見た友達のストーリーを端末に記憶します。ほかのサイトであなたを追跡することはありません。';

  @override
  String get privacyDelete => '変更と削除';

  @override
  String get privacyDeleteBody =>
      '感想、トピック、コメント、リスト、チャレンジ、メッセージはいつでも編集・削除でき、プロフィールも変更できます。削除したメッセージは、チャットの全員から消えます。';

  @override
  String get privacyDeleteAccount => 'アカウント全体を削除するボタンは、まだありません。';

  @override
  String privacyContact(String email) {
    return '$emailまでご連絡ください';
  }

  @override
  String get privacyChanges => '変更がある場合';

  @override
  String get privacyChangesBody => 'BFilmが新しい情報を集めたり共有したりするときは、このページでお知らせします。';

  @override
  String privacyChanged(String date) {
    return '最終更新：$date';
  }

  @override
  String get coverChoose => 'カバーを選ぶ';

  @override
  String get coverUpload => '自分の写真を使う';

  @override
  String get coverGradients => 'グラデーション';

  @override
  String get coverColors => '単色';

  @override
  String get coverRemove => 'カバーを削除';

  @override
  String coverColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(
      color,
      {
        'sand': 'サンド',
        'peach': 'ピーチ',
        'honey': 'ハニー',
        'sage': 'セージ',
        'sky': 'スカイブルー',
        'lilac': 'ライラック',
        'brick': 'レンガ色',
        'forest': 'フォレストグリーン',
        'navy': 'ネイビー',
        'graphite': 'グラファイト',
        'other': '$color',
      },
    );
    return '$_temp0';
  }

  @override
  String get spoilerAlert => 'ネタバレ注意';

  @override
  String get exploreFilter => '絞り込み';

  @override
  String get exploreFilterHint => '映画、俳優、スタッフ';

  @override
  String get exploreFilterDone => '完了';

  @override
  String get jobCinematographer => '撮影監督';

  @override
  String get jobComposer => '音楽';

  @override
  String get jobEditor => '編集';

  @override
  String exploreFilterClear(String name) {
    return '$nameでの絞り込みを解除';
  }

  @override
  String exploreFilterNothing(String name) {
    return '$nameについての投稿はまだありません。';
  }

  @override
  String get exploreFilterShowAll => 'すべて表示';

  @override
  String get spoilersShow => 'ネタバレを表示';

  @override
  String get spoilersShowNote => 'ネタバレを含む投稿を注意なしで表示します。';

  @override
  String get postSheetTakeBody => '映画を選んで、どう感じたか書く';

  @override
  String get postSheetTopic => 'トピック';

  @override
  String get postSheetTopicBody => '質問、議論、アンケートを始める';

  @override
  String get postSheetList => 'リスト';

  @override
  String get postSheetListBody => 'ひとつにまとめたい映画たち';

  @override
  String get postSheetChallenge => 'チャレンジ';

  @override
  String get postSheetChallengeBody => '友達と映画を見る';

  @override
  String get composerPageTitle => '新しい投稿';

  @override
  String get shelfPopular => '人気の映画';

  @override
  String get shelfFriends => '友達に人気';

  @override
  String get shelfSoon => '公開予定';

  @override
  String shelfFriendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '友達$count人',
    );
    return '$_temp0';
  }

  @override
  String get shelfFriendsEmpty => '友達が見た映画や保存した映画がここに表示されます。';

  @override
  String get shelfFindFriends => '友達を探す';

  @override
  String get shelfNext => '次の映画';

  @override
  String get shelfBack => '前の映画';

  @override
  String get activityTab => 'アクティビティ';

  @override
  String get activityToday => '今日';

  @override
  String activityShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '2人とも見た映画は$count本',
    );
    return '$_temp0';
  }

  @override
  String get activitySeenToo => 'あなたも';

  @override
  String activityWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count本を鑑賞',
      one: '鑑賞',
    );
    return '$_temp0';
  }

  @override
  String get activityWatchlist => '見たい映画に追加';

  @override
  String get activityTopFive => 'お気に入り5本に追加';

  @override
  String get activityPosted => '投稿';

  @override
  String activityReplied(String name) {
    return '$nameさんに返信';
  }

  @override
  String get activityRepliedYours => 'あなたに返信';

  @override
  String get activityRepliedOwn => '自分の投稿に返信';

  @override
  String activityLiked(String name) {
    return '$nameさんの投稿にいいね';
  }

  @override
  String get activityLikedYours => 'あなたの投稿にいいね';

  @override
  String get activityListMade => 'リストを作成';

  @override
  String activityListReplied(String name) {
    return '$nameさんのリストにコメント';
  }

  @override
  String get activityListRepliedYours => 'あなたのリストにコメント';

  @override
  String get activityListRepliedOwn => '自分のリストにコメント';

  @override
  String activityListLiked(String name) {
    return '$nameさんのリストにいいね';
  }

  @override
  String get activityListLikedYours => 'あなたのリストにいいね';

  @override
  String get activityOwnNote => '友達があなたのプロフィールで見る内容です。ほかの人には見えません。';

  @override
  String activityEmpty(String name) {
    return 'まだ何もありません。$nameさんが見たり、書いたり、いいねしたものがここに表示されます。';
  }

  @override
  String get activityEmptyOwn => 'まだ何もありません。あなたが見たり、書いたり、いいねしたものが友達に表示されます。';

  @override
  String get activityOlder => '以前のものを表示';

  @override
  String get translateAll => 'すべて翻訳';

  @override
  String get translateAllHint => '投稿とすべての返信を翻訳';

  @override
  String get translateAllBusy => '翻訳中…';

  @override
  String get translateNothing => 'すべてあなたの言語で書かれています。';

  @override
  String get translatePartly => '一部を翻訳できませんでした。';

  @override
  String get tourPick =>
      'ブンブン！BFilmのミツバチです。どの言葉でおしゃべりしますか？選んでくれたら、生まれつき話せるふりをします。';

  @override
  String get tourWelcome => 'ようこそ、大切な最初のユーザーさん！';

  @override
  String get tourAbout =>
      'BFilmは映画好きのおうちです。感想を言って、友だちの気持ちをのぞいて、リストを作り、今夜の一本を見つけましょう。最初に使ってもらえて本当にうれしいです。触角まで磨いてきました。';

  @override
  String get tourStart => 'ツアーを始める';

  @override
  String get tourNext => '次へ';

  @override
  String get tourBack => '戻る';

  @override
  String get tourMore => 'もっと教えて';

  @override
  String get tourSkip => '質問へ進む';

  @override
  String get tourSkipAll => 'ツアーを閉じる';

  @override
  String get tourReplay => 'ツアーを見る';

  @override
  String get tourComposeSay => 'すべてはこの一行から。タップして映画の感想を世界に伝えましょう。';

  @override
  String get tourComposeMore =>
      '感想、質問、投票、動画もOK。ネタバレは誰かが勇気を出すまでぼかし。昔、結末をばらして今も口をきいてもらえません。';

  @override
  String get tourSearchSay => '映画を探していますか？映画もスタッフもメンバーもここで。';

  @override
  String get tourSearchMore => '「/」キーを押せば、ここへ飛びます。ピクニックに向かう私より速いです。';

  @override
  String get tourFilmsSay => 'ポスターは一枚ずつが扉。あらすじ、出演者、配信先、予告編があります。';

  @override
  String get tourFilmsMore => '映画のページでは気持ちを3つまで。「空腹」はありません。確認しました。';

  @override
  String get tourInboxSay => '会話はここ。1対1でもグループでも。';

  @override
  String get tourInboxMore => '映画をそのまま会話へ。「これ絶対観て！」にやっとボタンができました。';

  @override
  String get tourListsSay => 'プロフィール：お気に入り、観た、観たい、自分のリスト。';

  @override
  String get tourListsMore => '今夜迷ったら、リストからおまかせで選んで私のせいにしてください。';

  @override
  String get tourChallengesSay => 'チャレンジ：シリーズを一本ずつ完走しましょう。';

  @override
  String get tourChallengesMore => '友だちに挑戦を送ればカードと通知が届きます。ポップコーンは付きません。食べました。';

  @override
  String get tourBellSay => 'ベルは返信、メンション、友だち申請をお知らせします。';

  @override
  String get tourBellMore => '赤い数字は、あなたの意見に意見がある人がいる印。';

  @override
  String get tourPostSay => '急いでいる？このボタンでどのページからでも投稿できます。';

  @override
  String get tourPostMore => '熱いうちに書きましょう。ハチミツと違って意見は古くなります。';

  @override
  String get tourThemeSay => '夜型ですか、朝型ですか？明暗はここで切り替え。';

  @override
  String get tourThemeMore => '映画館気分なら暗く、仕事のふりなら明るく。';

  @override
  String get tourProfileSay => 'そしてこれがあなた。感想、記録、カバー。';

  @override
  String get tourProfileMore => '映画への考えが変わったら、感想を編集しましょう。私には必要ありません。いつも正しいので。';

  @override
  String get tourAskTrip => '飛んでいく前に。旅はどうでしたか？';

  @override
  String get tourAskBetter => 'どこを直すべき？正直にどうぞ、針があるので。';

  @override
  String get tourAskHint => 'わかりにくい、足りない、微妙、好き…';

  @override
  String get tourAskFriend => '最後に：友だちを誘いますか？';

  @override
  String get tourYes => 'はい';

  @override
  String get tourMaybe => 'たぶん';

  @override
  String get tourNotYet => 'まだ';

  @override
  String get tourSend => '送る';

  @override
  String get tourBye =>
      'ありがとう！とても楽しい旅でした。アプリはもうあなたのもの。寂しくなったら小さなハチをタップしてね。ブンバイ！';

  @override
  String get tourCopy => '回答をコピー';

  @override
  String get tourCopied => 'コピーしました！招待してくれた人へのメッセージに貼ってください。';

  @override
  String get tourStay => 'アプリに残る';

  @override
  String get tourExploreSay => 'ここは「探す」、町の広場です。すべて、感想、話題、リストから好きな味をどうぞ。';

  @override
  String get tourExploreMore => '感想は映画への意見、話題は会話、リストは愛を込めて並べた映画。フィルターで絞れます。';

  @override
  String get tourWatchTask =>
      '最初のクエスト！検索で映画を見つけて開き、「観たい」を押してください。待ちます。おやつもあります。';

  @override
  String get tourWatchHint => '検索欄を押して Matrix などのタイトルを入力し、映画を選んで時計ボタンを押します。';

  @override
  String get tourWatchDone => 'お見事！保存しました。映画の夜まで、コレクションの「観たい」で待っています。';

  @override
  String get tourOpenTask => 'クエスト2：左の「コレクション」を開いてください。勇者はこちら。';

  @override
  String get tourOpenHint => '小さなカードの束のボタンです。見逃せません。';

  @override
  String get tourOpenDone => '闘技場を見つけましたね。シリーズがジャンル別に並んでいます。';

  @override
  String get tourJoinTask => 'クエスト3：好きなシリーズを選んで「参加」を押してください。';

  @override
  String get tourJoinHint => 'カードを開いて「参加」。作品は自動で「観たい」に入ります。';

  @override
  String get tourJoinDone => '参加完了！シリーズ全作が「観たい」に入りました。';

  @override
  String get tourPretendTask => 'では、1本観たことにしましょう。映画の小さな丸にチェックしてください。';

  @override
  String get tourPretendHint => 'あなたのアカウントに本当に記録されます。もう一度押すか「元に戻す」で取り消せます。';

  @override
  String get tourPretendDone => 'ドン！「観た」に移り、あなたの顔がフィルムの上で一歩進みました。';

  @override
  String get tourTrackSay => 'このフィルムがレースです。顔は観た本数の位置に立つので、誰が先頭か分かります。';

  @override
  String get tourTrackMore => '全部観れば勝ち。負けても…ポップコーンがあります。';

  @override
  String tourFriendTask(String name) {
    return '最後のクエスト：フォロー。$name を検索して、プロフィールで「フォロー」を押してください。';
  }

  @override
  String tourFriendHint(String name) {
    return '検索欄に $name と入力し、メンバーを選んで「フォロー」を押します。';
  }

  @override
  String tourFriendDone(String name) {
    return 'フォローしました！$name はきっと喜びます。私なら喜びます。';
  }

  @override
  String get tourSkipTask => 'このクエストを飛ばす';

  @override
  String get tourHide => '隠す';

  @override
  String get tourGuest => '一部のクエストにはアカウントが必要です。作成してから私を呼んでね。';

  @override
  String get tourSendNote => '回答はBFilmチームに届きます。ログイン中はユーザー名も一緒です。';

  @override
  String get tourSent => '回答はチームに届きました。✓';

  @override
  String get tourSendFailed => '送信できませんでした。もう一度試すか、コピーして招待してくれた人に送ってください。';

  @override
  String get tourRetry => '再送信';

  @override
  String get privacyKeepReview =>
      'ツアーの感想（送った場合）：回答と言語。ログイン中はアカウントも記録します。読むのはBFilmチームだけです。';

  @override
  String get randomPick => '映画を選んでもらう';

  @override
  String get randomHint => '長押しして動かし、指を離すと決定';

  @override
  String get randomClose => '閉じる';

  @override
  String get exploreFilterPopular => '人気';

  @override
  String get shelfThisWeek => '今週';

  @override
  String get shelfThisMonth => '今月';

  @override
  String get sideHide => '隠す';

  @override
  String get sideShow => '表示';

  @override
  String get favoritesFind => '追加する映画を検索';

  @override
  String get challengePickTitle => '一緒に何を観る？';

  @override
  String challengePickNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のコレクションで次へ',
      zero: 'コレクションを選ぶ',
    );
    return '$_temp0';
  }

  @override
  String get filmLogRewatch => '再鑑賞を記録';

  @override
  String get filmWatchHistory => '鑑賞履歴';

  @override
  String get filmRemoveWatched => '鑑賞済みから外す';

  @override
  String get filmRewatchLogged => '再鑑賞を記録しました';

  @override
  String filmLastWatched(String date) {
    return '最後に観た日: $date';
  }

  @override
  String get filmFirstWatch => '初めて';

  @override
  String get filmRewatch => '再鑑賞';

  @override
  String get authForgotTitle => 'パスワードをお忘れですか？';

  @override
  String get authForgotBody => 'メールアドレスを入力してください。新しいパスワードを決めるためのコードを送ります。';

  @override
  String get authForgotSend => 'コードを送る';

  @override
  String get authCodeTitle => 'メールを確認してください';

  @override
  String authCodeBody(String email) {
    return '$email の BFilm アカウントがあれば、6桁のコードが届きます。有効期限は15分です。迷惑メールも確認してください。';
  }

  @override
  String get authCodeLabel => '6桁のコード';

  @override
  String get authCodeWrong => 'コードが違うか、期限が切れています。';

  @override
  String get authCodeAgain => '新しいコードを送る';

  @override
  String authCodeAgainIn(int seconds) {
    return '$seconds秒後に新しいコードを送れます';
  }

  @override
  String get authNewPasswordTitle => '新しいパスワードを決める';

  @override
  String get authNewPasswordBody => 'この端末でログインし、ほかの端末からはログアウトします。';

  @override
  String get authNewPasswordSave => '保存してログイン';

  @override
  String get authNewPasswordDone => 'パスワードを変更しました';

  @override
  String get authResetUnavailable => '今はパスワードを再設定できません。あとでもう一度お試しください。';

  @override
  String get authResetTooMany => '試行回数が多すぎます。しばらくしてからお試しください。';

  @override
  String get collectionWatchAll => '全部観よう。';

  @override
  String filmYourTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あなたの感想',
    );
    return '$_temp0';
  }

  @override
  String get filmOtherTakes => 'ほかの人の感想';

  @override
  String get takeWriteAgain => 'ほかにも感想はありますか？';

  @override
  String get takeMissingFeeling => 'まず気持ちを選んでください';

  @override
  String takeEditLeftHours(int count) {
    return 'あと$count時間は編集できます';
  }

  @override
  String takeEditLeftMinutes(int count) {
    return 'あと$count分は編集できます';
  }

  @override
  String get takeEditClosed => '感想を編集できるのは24時間以内です。アーカイブと削除はいつでもできます。';

  @override
  String get takeActionArchive => 'アーカイブ';

  @override
  String get takeActionUnarchive => '元に戻す';

  @override
  String get takeArchived => 'アーカイブしました。見えるのは自分だけです。';

  @override
  String get takeBroughtBack => 'また全員に表示されます。';

  @override
  String get takeArchiveFailed => 'できませんでした。もう一度お試しください。';

  @override
  String takesArchived(int count) {
    return 'アーカイブ $count件';
  }

  @override
  String get takesArchivedNote => '自分だけに表示されます。';

  @override
  String get filmNoStory => 'あらすじはまだありません。';

  @override
  String get streakTitle => 'ポップコーンバケット';

  @override
  String streakDays(int count) {
    return '$count日';
  }

  @override
  String streakInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '日連続',
      one: '日',
    );
    return '$_temp0';
  }

  @override
  String streakRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日連続',
      one: '1日',
    );
    return '$_temp0';
  }

  @override
  String streakDayNumber(int count) {
    return '$count日目';
  }

  @override
  String get streakSpilled => 'ポップコーンがこぼれました。';

  @override
  String streakSpilledBody(int count) {
    return '$count日続きました。今日からまた入れていきましょう。';
  }

  @override
  String get streakEmpty => 'バケットは空っぽです。';

  @override
  String get streakEmptyBody => '今日なにかひとつすると、たまり始めます。';

  @override
  String get streakAtRisk => 'ポップコーンがこぼれそうです。';

  @override
  String streakAtRiskBody(int count) {
    return '0時までになにかひとつすれば、$count日の記録を守れます。';
  }

  @override
  String get streakNotYet => '今日なにかひとつして、続けましょう。';

  @override
  String get streakFull => 'バケットが満タンになりました！';

  @override
  String streakMoreShort(int count) {
    return 'あと$count日で満タン';
  }

  @override
  String get streakSafe => '今日の分は入りました';

  @override
  String get streakReact => 'リアクション';

  @override
  String get streakReactBody => '感想や映画に';

  @override
  String get streakComment => 'コメント';

  @override
  String get streakCommentBody => '議論に';

  @override
  String get streakLog => '映画を記録';

  @override
  String get streakLogBody => '（観た作品）';

  @override
  String get streakSavePicture => '画像を保存';

  @override
  String streakShareText(int count) {
    return 'BFilmのポップコーンバケットを$count日続けて満たしています。';
  }

  @override
  String get streakOnProfile => '名前の横に表示';

  @override
  String get streakRemind => '20時に知らせる';

  @override
  String get streakRemindWeb => 'ブラウザでBFilmを開いているあいだ届きます';

  @override
  String get streakRemindOff => 'BFilmの通知がオフです。先に設定で許可してください。';

  @override
  String get guideStreakTitle => '毎日のぞいてみよう';

  @override
  String get guideStreak => 'リアクション、コメント、映画の記録。1日ひとつで、ポップコーンバケットが満たされます。';

  @override
  String get guideStreakTry => 'タップして1日足す';

  @override
  String get privacyKeepStreak =>
      'ポップコーンバケット：リアクション、コメント、投稿、映画の記録をした日と、端末の時差。1日があなたの0時で終わるようにするためです。';

  @override
  String noticeOnePerson(String name) {
    return '$nameさん';
  }

  @override
  String noticeTwoPeople(String one, String two) {
    return '$oneさんと$twoさん';
  }

  @override
  String noticeManyPeople(String name, int count) {
    return '$nameさんと他$count人';
  }

  @override
  String noticeBothSeen(String film) {
    return '二人とも「$film」を観ています。';
  }

  @override
  String get noticeFriendsNow => '友達になりました。まずは映画をすすめてみましょう。';

  @override
  String noticePicked(String name, String film) {
    return '$nameさんが「$film」を選んでくれました';
  }

  @override
  String noticeSentTake(String name, String film) {
    return '$nameさんから「$film」の感想が届きました';
  }

  @override
  String noticeWatchedYours(String name, String film) {
    return '$nameさんがあなたのおすすめで「$film」を観ました';
  }

  @override
  String noticeTheyFelt(String feeling) {
    return '気持ち：$feeling';
  }

  @override
  String noticeSaving(String name) {
    return '$nameさんがあなたのおすすめを「観たい」に入れました';
  }

  @override
  String noticeOnTheirList(String film) {
    return '「$film」が観たいリストに入りました。';
  }

  @override
  String noticeWroteAbout(String name, String film) {
    return '$nameさんが「$film」について書きました';
  }

  @override
  String get noticeDoYouAgree => 'あなたも観た作品です。同じ意見ですか？';

  @override
  String noticeMadeList(String name, String list) {
    return '$nameさんがリスト「$list」を作りました';
  }

  @override
  String noticeListSeen(String films, int seen) {
    return '$films。うち$seen本は観ています。';
  }

  @override
  String noticeOpinion(String name) {
    return '$nameさんがあなたの意見を聞きたがっています';
  }

  @override
  String noticeAnsweredTake(int count, String who, String film) {
    return '$whoが「$film」の感想に返信しました';
  }

  @override
  String noticeAnsweredPost(int count, String who) {
    return '$whoがあなたの投稿に返信しました';
  }

  @override
  String noticeChangedMind(String name, String film) {
    return '$nameさんの「$film」への見方を変えました';
  }

  @override
  String noticeFairPoint(String name) {
    return '$nameさんは反対意見ですが、納得もしています';
  }

  @override
  String noticeReplied(String name) {
    return '$nameさんから返信がありました';
  }

  @override
  String noticeMentioned(String name) {
    return '$nameさんがあなたをメンションしました';
  }

  @override
  String noticeMentionedIn(String name, String list) {
    return '$nameさんが「$list」であなたをメンションしました';
  }

  @override
  String noticeLikedTake(int count, String who, String film) {
    return '$whoが「$film」の感想にいいねしました';
  }

  @override
  String noticeLikedPost(int count, String who) {
    return '$whoがあなたの投稿にいいねしました';
  }

  @override
  String noticeLikedComment(int count, String who) {
    return '$whoがあなたのコメントにいいねしました';
  }

  @override
  String noticeLikedList(int count, String who, String list) {
    return '$whoが「$list」にいいねしました';
  }

  @override
  String noticeListComment(int count, String who, String list) {
    return '$whoが「$list」にコメントしました';
  }

  @override
  String get noticeFirstAnswer => '質問に最初の回答が届きました';

  @override
  String get noticeTopicBusy => 'あなたのトピックが盛り上がっています';

  @override
  String noticeAnswersToday(int count) {
    return '今日$count件の返信';
  }

  @override
  String noticePollVotes(int count) {
    return 'あなたの投票に$count人が参加しました';
  }

  @override
  String noticeLeads(String option, int percent) {
    return '「$option」が$percent%でリード';
  }

  @override
  String noticeTakeSaves(int count) {
    return '$count人があなたの投稿を保存しました';
  }

  @override
  String noticeListSaves(int count, String list) {
    return '$count人が「$list」を保存しました';
  }

  @override
  String get noticeComeBack => 'また読みたいと思われています。';

  @override
  String get noticeNextFromYou => '次に観る映画は、あなたのリストからかもしれません。';

  @override
  String noticeTakeTop(String film) {
    return '「$film」であなたの感想が1位です';
  }

  @override
  String get noticeMostLiked => 'いちばん「いいね」されています。';

  @override
  String noticeFeltSame(String name, String film) {
    return '$nameさんも「$film」で同じ気持ちでした';
  }

  @override
  String noticeBothSaid(String feeling) {
    return '二人とも「$feeling」でした。';
  }

  @override
  String noticeYouLoved(String film, String name) {
    return 'あなたは「$film」が大好き。$nameさんは違うようです。';
  }

  @override
  String noticeTheyLoved(String name, String film) {
    return '$nameさんは「$film」が大好き。あなたは違うようです。';
  }

  @override
  String get noticeExplain => 'どちらかの説明が必要です。';

  @override
  String noticeJustWatched(String name, String film) {
    return '$nameさんがたった今「$film」を観ました';
  }

  @override
  String get noticeAskThem => 'あなたも観た作品です。感想を聞いてみましょう。';

  @override
  String noticeFriendsWatched(int count, String film) {
    return '今週、友達$count人が「$film」を観ました';
  }

  @override
  String get noticeNotYou => 'まだなのはあなただけです。';

  @override
  String noticeWatchedFromList(String name, String film) {
    return '$nameさんがあなたの観たい「$film」を観ました';
  }

  @override
  String noticeFilmMatch(String who, String film) {
    return 'あなたと$whoは「$film」を観たいと思っています';
  }

  @override
  String get noticeMovieNight => '一緒に映画ナイト？';

  @override
  String noticeFilmBusy(String film) {
    return '「$film」が話題です';
  }

  @override
  String noticeLastHour(int count) {
    return 'この1時間で$count件の返信';
  }

  @override
  String noticeChallenge(String name, String title) {
    return '$nameさんからの挑戦：$title';
  }

  @override
  String noticeWaiting(String name) {
    return '$nameさんが待っています';
  }

  @override
  String noticeTookChallenge(String name) {
    return '$nameさんが挑戦を受けました';
  }

  @override
  String noticePassed(String name) {
    return '$nameさんに抜かれました';
  }

  @override
  String get noticeOneLeft => 'あと1本です';

  @override
  String noticeFinishWith(String title, String film) {
    return '「$film」を観れば「$title」は完走です。';
  }

  @override
  String noticeFinished(String name, String title) {
    return '$nameさんが「$title」を完走しました';
  }

  @override
  String noticeToGo(int count) {
    return 'あなたはあと$count本です。';
  }

  @override
  String get noticeLastOne => 'あなた以外は全員完走しました';

  @override
  String noticeKeepSeat(String title) {
    return '「$title」。席を空けて待っています。';
  }

  @override
  String noticeYouFinished(String title) {
    return '「$title」を完走しました';
  }

  @override
  String get noticeBucketFull => 'バケットが満杯です！';

  @override
  String noticeShowOff(int count) {
    return '$count日連続です。みんなに見せましょう。';
  }

  @override
  String noticeWhy(String feeling) {
    return '「$feeling」と感じた理由は？';
  }

  @override
  String noticeStillFresh(String film) {
    return '「$film」の記憶が新しいうちに。';
  }

  @override
  String noticeWaits(String film) {
    return '「$film」がまだ待っています';
  }

  @override
  String noticeWeeks(int count) {
    return '観たいリストに入れて$count週間です。';
  }

  @override
  String noticeOnService(String film, String service) {
    return '「$film」が$serviceで観られます';
  }

  @override
  String get noticeItsOnYours => 'あなたの観たいリストの作品です。';

  @override
  String noticeOut(String film) {
    return '「$film」が公開されました';
  }

  @override
  String get noticeWaitedFor => 'お待ちかねの作品です。';

  @override
  String noticeYearAgo(String film) {
    return '1年前の今日「$film」を観ました';
  }

  @override
  String noticeStillTrue(String feeling) {
    return '当時は「$feeling」。今もそう思いますか？';
  }

  @override
  String get noticeSeeAgain => 'もう一度観てみませんか？';

  @override
  String noticeFilmCount(int count) {
    return '$count本に到達しました';
  }

  @override
  String noticeNumberWas(int count, String film) {
    return '$count本目は「$film」でした。';
  }

  @override
  String noticeTopThree(int rank) {
    return '先週は$rank位でした';
  }

  @override
  String get noticeAmongLiked => 'あなたの感想は特に人気でした。';

  @override
  String get noticeWeek => 'あなたの1週間の映画';

  @override
  String noticeWeekMostly(String films, String feeling) {
    return '$films、いちばん多かったのは「$feeling」。';
  }

  @override
  String noticeClosest(String name) {
    return 'いちばん近いのは$nameさん。';
  }

  @override
  String noticeFriendsAway(int count) {
    return '友達が$count本の映画を観ました';
  }

  @override
  String get noticeWhileAway => 'あなたがいない間に。';

  @override
  String noticeCameUp(String film, int count) {
    return '「$film」は$count回登場しました。';
  }

  @override
  String get noticeBetterTogether => '映画は友達と一緒ならもっと楽しい';

  @override
  String get noticeTrust => '趣味の合う人を見つけましょう。';

  @override
  String get noticeEditClosing => '感想を編集できるのはあと1時間です';

  @override
  String noticeStaysAsIs(String film) {
    return '「$film」の感想です。その後は変更できません。';
  }

  @override
  String noticeMinutesLeft(int count) {
    return '残り$count分';
  }

  @override
  String get noticePassword => 'パスワードが変更されました';

  @override
  String get noticeSecure => '心当たりがない場合は、アカウントを保護してください。';

  @override
  String get noticeEmail => 'メールアドレスが変更されました';

  @override
  String noticeEmailNow(String email) {
    return '現在は$emailです。心当たりはありますか？';
  }

  @override
  String get noticeAddToWatch => '観たいに追加';

  @override
  String get noticeOnToWatch => '観たいに入っています';

  @override
  String noticeKeptTold(String name) {
    return '観たいに入れました。$nameさんに伝わりました。';
  }

  @override
  String get noticeRead => '読む';

  @override
  String get noticeAsk => '聞いてみる';

  @override
  String get noticeTalk => '話してみる';

  @override
  String get noticeSeeList => 'リストを見る';

  @override
  String get noticeAnswer => '答える';

  @override
  String get noticeJoinIn => '参加する';

  @override
  String get noticeSeeResult => '結果を見る';

  @override
  String get noticePlan => '日を決める';

  @override
  String get noticeWatchNext => '次の作品へ';

  @override
  String get noticeSeeRace => 'レースを見る';

  @override
  String get noticeCatchUp => '追いつく';

  @override
  String get noticeCongratulate => 'お祝いを伝える';

  @override
  String get noticeSeeIt => '見る';

  @override
  String get noticeStartAgain => 'もう一度始める';

  @override
  String get noticeSaveBucket => '守る';

  @override
  String get noticeSeeFilm => '作品を見る';

  @override
  String get noticeSeeStats => '統計を見る';

  @override
  String get noticeSeeBoard => 'ランキングを見る';

  @override
  String get noticeNotMe => '自分ではない';

  @override
  String get noticeYouReplied => '返信しました';

  @override
  String get noticeYouAreIn => '参加中';

  @override
  String noticeDraftAsk(String film) {
    return '「$film」どうだった？';
  }

  @override
  String noticeDraftNight(String film) {
    return '「$film」を一緒に観ない？いつが空いてる？';
  }

  @override
  String noticeDraftWellDone(String title) {
    return '「$title」完走おめでとう！';
  }

  @override
  String get noticeTabAnswers => '返信';

  @override
  String get noticeTabYou => 'あなた';

  @override
  String get noticeFewer => 'このようなお知らせを減らす';

  @override
  String noticeQuietNow(String part) {
    return '「$part」は静かに届くようになりました';
  }

  @override
  String get noticeSettingsHint => 'オフにしても一覧には届きます。数字やバナーは出ません。';

  @override
  String get noticeSetFriends => '友達とおすすめ';

  @override
  String get noticeSetAnswers => '返信といいね';

  @override
  String get noticeSetCommon => '共通の映画';

  @override
  String get noticeSetChats => 'チャット';

  @override
  String get noticeSetMe => 'ポップコーン、リマインダー、まとめ';

  @override
  String get noticeSetMatch => '同じ映画を観たいとき';

  @override
  String get noticeSetMatchBody => '同じ映画が二人の観たいリストにあると知らせます。相手もオンにしている場合だけです。';

  @override
  String get noticeSafetyNote => 'アカウントの安全に関するお知らせは常にオンです。';

  @override
  String noticeNewMessages(int count) {
    return '新着メッセージ$count件';
  }

  @override
  String noticeAddedYou(String name, String group) {
    return '$nameさんがあなたを「$group」に追加しました';
  }

  @override
  String get noticeSayHello => 'あいさつする';

  @override
  String noticeChoosing(String group) {
    return '「$group」で投票中';
  }

  @override
  String get noticeVote => '投票する';

  @override
  String noticeReacted(String name) {
    return '$nameさんがあなたのメッセージにリアクションしました';
  }

  @override
  String noticeShouldStay(String group) {
    return '「$group」を残しますか？';
  }

  @override
  String get noticeOwnerLeaves => 'オーナーが退出を希望しています。24時間以内に投票を。';

  @override
  String noticeWhoOwns(String group) {
    return '「$group」を誰に任せますか？';
  }

  @override
  String get noticeGroupStays => 'グループは続きます。誰かを選んでください。';

  @override
  String noticeGroupYours(String group) {
    return '「$group」はあなたに任されました';
  }

  @override
  String get noticeHourToVote => '投票は残り1時間です';

  @override
  String get topicEditTitle => 'トピックを編集';

  @override
  String get commentEditTitle => 'コメントを編集';

  @override
  String get editSaved => '変更を保存しました。';

  @override
  String get commentDeleteTitle => 'このコメントを削除しますか？';

  @override
  String get commentDeleteBody => '返信も含めて、全員の画面から削除されます。';

  @override
  String get commentDeleted => 'コメントを削除しました。';

  @override
  String get composerCover => '映画または人';

  @override
  String get composerOptional => '任意';

  @override
  String get composerRemoveCover => '外す';

  @override
  String composerRemoveChoice(int number) {
    return '選択肢$numberを削除';
  }

  @override
  String get commentDeleteAlone => '全員の画面から削除されます。';

  @override
  String get editDiscardBody => '元のまま残ります。';

  @override
  String get editDropped => '変更を破棄しました。';

  @override
  String get takeDiscardTitle => 'この感想を破棄しますか？';
}
