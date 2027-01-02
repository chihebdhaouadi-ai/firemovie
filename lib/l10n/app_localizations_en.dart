// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get listStepFilms => 'Films';

  @override
  String get listStepName => 'Name';

  @override
  String get listFilmsLead => 'What goes in your list?';

  @override
  String get listFilmsSub =>
      'Search films and add them. The order you see is the order people get.';

  @override
  String get listSearchPrompt => 'Search for a film to add it';

  @override
  String get listSearchMore =>
      'Search for more films, or go on to name your list';

  @override
  String get listDragToReorder => 'Drag to reorder';

  @override
  String get listNameLead => 'Name your list';

  @override
  String get listNameSub => 'A short name people will recognise.';

  @override
  String get listEditFilms => 'Edit films';

  @override
  String get listMissingFilms => 'Add at least one film';

  @override
  String get listMissingName => 'Name your list to post it';

  @override
  String get listPreviewUntitled => 'Untitled list';

  @override
  String get listDiscardTitle => 'Discard this list?';

  @override
  String get listDiscardEditTitle => 'Discard your changes?';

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
  String get createStepWrite => 'Write';

  @override
  String get createStepStyle => 'Check';

  @override
  String get createFilmLead => 'Which film is it about?';

  @override
  String get createFilmSub =>
      'Every post is about a film or a photo. Polls stand on their own.';

  @override
  String get createStartPoll => 'Start a poll instead';

  @override
  String get createWriteSub => 'Choose a format, then write it.';

  @override
  String get createWritePollSub =>
      'Ask one question and give people 2 to 4 choices.';

  @override
  String get createStyleLead => 'Last touches';

  @override
  String get createStyleSub => 'Hide spoilers and check your post.';

  @override
  String get createSpoilerOnHint =>
      'Readers see it blurred until they tap to reveal.';

  @override
  String get createSpoilerOffHint => 'Everyone sees it straight away.';

  @override
  String get createLivePreview => 'Live preview';

  @override
  String get createSummaryNoFilm => 'No film: a poll';

  @override
  String get createSummarySpoiler => 'Hidden behind a spoiler warning';

  @override
  String get createSummaryVisible => 'Visible to everyone straight away';

  @override
  String get createMissingFilm => 'Pick a film to continue';

  @override
  String get createMissingPhoto => 'Choose a photo to continue';

  @override
  String get createMissingText => 'Write something to continue';

  @override
  String get createMissingScene => 'Name the scene to continue';

  @override
  String get createMissingFeeling => 'Pick how it made you feel';

  @override
  String get createMissingOptions => 'Add at least two choices';

  @override
  String get createBack => 'Back';

  @override
  String get createDiscardTitle => 'Discard this post?';

  @override
  String get createDiscardBody => 'What you wrote won’t be saved.';

  @override
  String get createDiscard => 'Discard';

  @override
  String get createKeepEditing => 'Keep editing';

  @override
  String get createPosted => 'Posted';

  @override
  String createStepOf(int number, int total, String name) {
    return 'Step $number of $total: $name';
  }

  @override
  String homePointsLabel(int points) {
    return '$points Points';
  }

  @override
  String get homeTop5Title => 'Favorite Films';

  @override
  String get homeTop5AddLabel => 'Add a film to your Top 5';

  @override
  String get homeCollectionsTitle => 'Collections';

  @override
  String get homeTabYou => 'You';

  @override
  String get homeTabFriends => 'Friends';

  @override
  String get homeTabExplore => 'Explore';

  @override
  String get homeTabFilms => 'Films';

  @override
  String get homePopularTakesTitle => 'Popular takes';

  @override
  String get homeTrendingTopicsTitle => 'Trending topics';

  @override
  String get homeTrendingEmpty => 'No questions or discussions this week yet.';

  @override
  String get homeLatestArticlesTitle => 'Latest articles';

  @override
  String get homeUpcomingThisMonthTitle => 'Upcoming Films';

  @override
  String upcomingNotOutYet(String title, String date) {
    return '$title is not out yet. It releases on $date.';
  }

  @override
  String get homePopularThisWeekTitle => 'Popular Films';

  @override
  String get homeFriendsFilmsTitle => 'Popular with Friends';

  @override
  String get homeFriendsReviewsTitle => 'Friends\' latest takes';

  @override
  String get homeMyTakesTitle => 'My Takes';

  @override
  String get homeComingSoon => 'Coming soon';

  @override
  String get homeInboxTitle => 'Inbox';

  @override
  String get homeInboxSoonTitle => 'Under construction';

  @override
  String get homeInboxSoonBody =>
      'Messages with your friends will land here soon.';

  @override
  String get homeFriendsReviewsEmpty =>
      'Your friends haven\'t posted any takes yet.';

  @override
  String get homeMyTakesEmpty => 'You haven\'t shared any takes yet.';

  @override
  String get homeUnderConstruction => 'This section is under construction.';

  @override
  String get exploreSkipStamp => 'SKIP';

  @override
  String get exploreOpenStamp => 'OPEN';

  @override
  String get exploreCaughtUp => 'You are all caught up';

  @override
  String get exploreReviewButton => 'Take';

  @override
  String get exploreSubtitle =>
      'Discover takes, conversations and questions about films.';

  @override
  String get createSceneMovieHint =>
      'Your scene appears in that movie\'s discussion.';

  @override
  String get createPollQuestionHint => 'What do you want to ask?';

  @override
  String get exploreFilterAll => 'All';

  @override
  String get exploreFilterConversations => 'Conversations';

  @override
  String get exploreFilterPolls => 'Polls';

  @override
  String get exploreFilterScenes => 'Scenes';

  @override
  String get exploreFilterQuestions => 'Questions';

  @override
  String get exploreFilterReviews => 'Takes';

  @override
  String get exploreSpoilerReveal => 'Tap to reveal';

  @override
  String get topicTagPoll => 'Poll';

  @override
  String get topicTagScene => 'Scene';

  @override
  String get topicSpoilerLabel => 'Contains spoilers';

  @override
  String get pollVoteHint => 'Tap an option to vote';

  @override
  String get pollChangeVoteHint => 'Tap another option to change your vote';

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
      'Let people vote between 2 and 4 options.';

  @override
  String get createTypeSceneSubtitle =>
      'Pick one moment from a film and explain why it works.';

  @override
  String get createWritePollTitle => 'Write your poll question';

  @override
  String get createPollOptionsTitle => 'Add the options';

  @override
  String get createPollOptionsHint => 'Give 2 to 4 choices. People pick one.';

  @override
  String createPollOptionLabel(int number) {
    return 'Option $number';
  }

  @override
  String get createPollAddOption => 'Add option';

  @override
  String get createPollRemoveOption => 'Remove option';

  @override
  String get createSceneTitle => 'Describe the scene';

  @override
  String get createSceneNameLabel => 'Scene';

  @override
  String get createSceneNameHint => 'The interrogation room';

  @override
  String get createSceneTimecodeLabel => 'Timecode (optional)';

  @override
  String get createSceneTimecodeHint => '1h 12m';

  @override
  String get createSceneExplainLabel => 'Why it works';

  @override
  String get createSceneExplainHint => 'Say what makes this moment special';

  @override
  String exploreRepliesButton(int count) {
    return 'View all $count replies';
  }

  @override
  String exploreViewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View all $count replies',
      one: 'View 1 reply',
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
      other: '$count replies',
      one: '1 reply',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoRepliesYet => 'No replies yet';

  @override
  String get exploreBeFirstRespond => 'Be the first to respond';

  @override
  String exploreReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replies',
      one: '1 reply',
      zero: 'Replies',
    );
    return '$_temp0';
  }

  @override
  String get exploreSortTop => 'Top';

  @override
  String get exploreSortNewest => 'Newest';

  @override
  String get exploreWriteReply => 'Write a reply…';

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
  String get exploreThanksVoting => 'Thanks for voting';

  @override
  String get exploreJoinConversation => 'Join the conversation';

  @override
  String get homeCollectionsResizeLabel => 'Resize collections';

  @override
  String get homeFeedTitle => 'Takes From Your Collections';

  @override
  String get homeFeedEmpty => 'No takes on the films in your collections yet.';

  @override
  String get homeFeedShowAsRow => 'Show as row';

  @override
  String get homeFeedShowAsColumn => 'Show as column';

  @override
  String get homeQuickActionsLabel => 'Quick actions';

  @override
  String get homeQuickActionSearch => 'Search';

  @override
  String get homeQuickActionAddFilm => 'Add film';

  @override
  String get homeWatchedTitle => 'Watched';

  @override
  String get homeWatchlistTitle => 'To Watch';

  @override
  String get homePopularTitle => 'Popular With Friends';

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
    return 'Add to $section';
  }

  @override
  String homeFilmTileSemantics(String title, String section) {
    return '$title, $section';
  }

  @override
  String homeRemoveFilm(String title) {
    return 'Remove $title';
  }

  @override
  String get homeSectionEmptyTitle => 'Nothing here yet';

  @override
  String get homeSectionEmptyAction => 'Add a film';

  @override
  String get homeSectionErrorTitle => 'Couldn\'t load this list';

  @override
  String get homeSectionErrorRetry => 'Retry';

  @override
  String homeRemovedSnackbar(String title) {
    return 'Removed $title';
  }

  @override
  String get homeUndo => 'Undo';

  @override
  String get homeTop5FullSnackbar => 'Your Top 5 is full. Remove a film first.';

  @override
  String get homeGenericErrorSnackbar =>
      'Something went wrong. Please try again.';

  @override
  String get findTitleTop5 => 'Add to Top 5';

  @override
  String get findTitleWatched => 'Add to Watched';

  @override
  String get findTitleWatchlist => 'Add to Watchlist';

  @override
  String get findTitleSearch => 'Find a film';

  @override
  String get findBodySearch => 'All films';

  @override
  String get findSearchHint => 'Name of film…';

  @override
  String get findSearchClear => 'Clear search';

  @override
  String get findSearchSubmit => 'Search';

  @override
  String get findMinCharsTitle => 'Keep typing';

  @override
  String get findMinCharsBody => 'Type at least 2 characters to search.';

  @override
  String get findLoadingTitle => 'Searching films…';

  @override
  String findEmptyTitle(String query) {
    return 'No results for “$query”';
  }

  @override
  String get findEmptyTip1 => 'Check the spelling or try another title.';

  @override
  String get findEmptyTip2 => 'Try a shorter keyword or a director’s name.';

  @override
  String get findErrorTitle => 'Couldn’t search right now';

  @override
  String get findErrorRetry => 'Retry';

  @override
  String get findOfflineTitle => 'You’re offline';

  @override
  String get findOfflineBody => 'Search and adding are disabled while offline.';

  @override
  String get findNoMoreResults => 'End of results';

  @override
  String get findLoadMore => 'Load more';

  @override
  String get findRecentTitle => 'Recent searches';

  @override
  String get findRecentClear => 'Clear';

  @override
  String get findRecentSwipeDelete => 'Remove recent search';

  @override
  String get findRecentEmpty => 'No recent searches yet.';

  @override
  String get findDirectedBy => 'Directed by';

  @override
  String get findGenreChip => 'Genre';

  @override
  String get findAddToTop5 => 'Add to Top 5';

  @override
  String get findAddToWatched => 'Add to Watched';

  @override
  String get findAddToWatchlist => 'Add to Watchlist';

  @override
  String findResultSemantics(
      String title, String year, String director, String action) {
    return '$title, $year, directed by $director. $action';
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
    return 'Added to $target';
  }

  @override
  String get findUndo => 'Undo';

  @override
  String findRemovedSnackbar(String target) {
    return 'Removed from $target';
  }

  @override
  String get collectionToastRemovedLabel => 'Removed';

  @override
  String get findMovedToWatched => 'Moved to Watched';

  @override
  String findReplaceSlotTitle(String current) {
    return 'Replace $current?';
  }

  @override
  String findReplaceSlotBody(String current, String replacement) {
    return 'This spot is already taken by $current. Replace it with $replacement?';
  }

  @override
  String get findReplace => 'Replace';

  @override
  String get findCancel => 'Cancel';

  @override
  String get findTop5FullTitle => 'Top 5 is full';

  @override
  String get findTop5FullBody => 'Remove a film before adding to your Top 5.';

  @override
  String get findAlreadyWatchedTitle => 'Already watched';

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
  String get findGenericErrorTitle => 'Something went wrong';

  @override
  String get findGenericErrorBody => 'Please try again.';

  @override
  String get findDetailsErrorTitle => 'Couldn’t load the film';

  @override
  String get findDetailsRetry => 'Retry';

  @override
  String get findDetailsCast => 'Cast';

  @override
  String get findDetailsOverview => 'Overview';

  @override
  String findDetailsRuntime(int minutes) {
    return '$minutes min';
  }

  @override
  String findDetailsVote(String value) {
    return '$value stars';
  }

  @override
  String get findWatchNow => 'Watch now';

  @override
  String get findAttribution =>
      'Film data and posters via TMDB. Streaming availability via JustWatch.';

  @override
  String get overviewBack => 'Back';

  @override
  String overviewRating(String value) {
    return '$value / 10';
  }

  @override
  String get overviewNoRating => 'No rating yet';

  @override
  String get overviewWhereToWatch => 'Where to watch?';

  @override
  String get overviewNoStreaming => 'No streaming providers found';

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
  String get overviewActivityTitle => 'Activity From Friends';

  @override
  String get overviewWantsToWatch => 'Wants to watch';

  @override
  String get overviewNoFriendActivity => 'No activity from your friends yet.';

  @override
  String get overviewShowMore => 'more';

  @override
  String get overviewShowLess => 'less';

  @override
  String get overviewReviewsTitle => 'Takes';

  @override
  String get overviewAddReviewHint => 'Add a take...';

  @override
  String get overviewYourReview => 'Your Take';

  @override
  String get overviewFriendsReviews => 'Friends\' Takes';

  @override
  String get overviewPopularReviews => 'Popular Takes';

  @override
  String get overviewSeeAll => 'See All';

  @override
  String get reviewTrustedLabel => 'from trusted viewers';

  @override
  String reviewEveryoneTogether(String value) {
    return 'Everyone together: $value';
  }

  @override
  String get reviewMostFelt => 'Most felt:';

  @override
  String get reviewWhatIsTrusted => 'What is “trusted”?';

  @override
  String get reviewTrustedNote =>
      'Viewers earn trust when others find their takes well argued. Their votes count a little more, so the score feels fair and thoughtful.';

  @override
  String get reviewReactionTitle => 'How did it make you feel?';

  @override
  String get reviewReactionHint => 'Tap the one that fits best.';

  @override
  String get reviewReactionLoved => 'Loved It';

  @override
  String get reviewReactionFeelGood => 'Feel-Good';

  @override
  String get reviewReactionThrilling => 'Thrilling';

  @override
  String get reviewReactionScary => 'Scary';

  @override
  String get reviewReactionDisturbing => 'Disturbing';

  @override
  String get reviewReactionBlewMind => 'Mind-Blown';

  @override
  String get reviewReactionMadeCry => 'Moved Me';

  @override
  String get reviewReactionMadeLaugh => 'Funny';

  @override
  String get reviewReactionBored => 'Boring';

  @override
  String get reviewReactionDisappointed => 'Disappointing';

  @override
  String get reviewReactionMadeThink => 'Thought-Provoking';

  @override
  String get reviewReactionMasterpiece => 'Masterpiece';

  @override
  String get reviewReactionTapToReact => 'Tap to react';

  @override
  String get reviewReactionChange => 'Change';

  @override
  String get reviewReactionPickOne => 'Pick one';

  @override
  String get reviewReactionClose => 'Close';

  @override
  String get reviewWhyPrompt => 'Want to add a line about why? It\'s optional.';

  @override
  String get reviewWhyHint => 'What stayed with you?';

  @override
  String get reviewShare => 'Share';

  @override
  String get reviewNoThanks => 'No thanks';

  @override
  String get reviewSharedThanks => 'Thanks for sharing your take!';

  @override
  String get reviewCountedThanks => 'Thanks! Your reaction is counted.';

  @override
  String get reviewReactionFailed => 'Couldn\'t save your reaction. Try again.';

  @override
  String get reviewSummaryFailed => 'Couldn\'t load the reactions.';

  @override
  String get reviewDetailTitle => 'Take';

  @override
  String get reviewTakesTitle => 'What people said';

  @override
  String get reviewTakesHint => 'Short takes from other viewers.';

  @override
  String get reviewMostHelpful => 'Most helpful take';

  @override
  String get sageNavUnread => 'Has unread';

  @override
  String get sageNavCloseMenu => 'Close menu';

  @override
  String get reviewWriterBadge => 'Writer';

  @override
  String reviewCommentsButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comments $count',
      zero: 'Comment',
    );
    return '$_temp0';
  }

  @override
  String get reviewCommentHint => 'Add a comment';

  @override
  String get reviewSend => 'Send';

  @override
  String get reviewCommentsFailed => 'Couldn\'t load comments.';

  @override
  String get reviewCommentFailed => 'Couldn\'t post that comment. Try again.';

  @override
  String get reviewReply => 'Reply';

  @override
  String reviewReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get reviewCancelReply => 'Cancel reply';

  @override
  String reviewShowReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count replies',
      one: 'Show 1 reply',
    );
    return '$_temp0';
  }

  @override
  String get reviewViewAllReplies => 'View all replies';

  @override
  String get reviewHideReplies => 'Hide replies';

  @override
  String get reviewTimeJustNow => 'Just now';

  @override
  String reviewTimeMinutes(int count) {
    return '${count}m ago';
  }

  @override
  String reviewTimeHours(int count) {
    return '${count}h ago';
  }

  @override
  String reviewTimeDays(int count) {
    return '${count}d ago';
  }

  @override
  String get reviewVoteChangedMyMind => 'Changed my mind';

  @override
  String get reviewVoteWellArgued => 'Well argued';

  @override
  String get reviewVoteDisagreeFair => 'Disagree but fair';

  @override
  String get reviewVoteFailed => 'Couldn\'t update that vote. Try again.';

  @override
  String get reviewTakeFailed => 'Couldn\'t post that. Try again.';

  @override
  String get reviewTakesEmpty => 'No takes here yet.';

  @override
  String get reviewTakesFailed => 'Couldn\'t load takes.';

  @override
  String get reviewRetry => 'Try again';

  @override
  String overviewReviewBy(String name, String date) {
    return 'Take by $name on $date';
  }

  @override
  String get homeOpenProfile => 'Open profile';

  @override
  String get profileBack => 'Back';

  @override
  String get profileSearchTooltip => 'Search';

  @override
  String get profileMoreTooltip => 'More options';

  @override
  String get profileLogout => 'Log out';

  @override
  String get profileFollowers => 'Followers';

  @override
  String get profileFollowing => 'Following';

  @override
  String get profileBioHint => 'Edit your bio…';

  @override
  String get profileChat => 'Chat';

  @override
  String get profileFollow => 'Follow';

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
  String get profileStatReviews => 'Takes';

  @override
  String profileTakesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'takes',
      one: 'take',
    );
    return '$_temp0';
  }

  @override
  String get profileBlockTitle => 'You want to block this user?';

  @override
  String get profileBlockReasonHint => 'Why?…';

  @override
  String get profileBlockYes => 'Yes';

  @override
  String get profileBlockNo => 'No';

  @override
  String get profileErrorTitle => 'We couldn\'t load your profile.';

  @override
  String get profileRetry => 'Try again';

  @override
  String get profileLanguageButton => 'Manage languages';

  @override
  String get profileLanguageDialogTitle => 'App language';

  @override
  String get profileLanguageSystem => 'System default';

  @override
  String get profileThemeButton => 'Appearance';

  @override
  String get profileThemeDialogTitle => 'Appearance';

  @override
  String get profileThemeSystem => 'Match system';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String onboardingStepCounter(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingSkip => 'Skip for now';

  @override
  String get onboardingSaveFailed =>
      'Couldn\'t save that. Check your connection and try again.';

  @override
  String get onboardingTop5Title => 'Choose your top 5 movies';

  @override
  String get onboardingTop5Body =>
      'Your favourite films, shown first on your profile.';

  @override
  String onboardingTop5Progress(int count) {
    return '$count of 5 chosen';
  }

  @override
  String get profileNotificationsTooltip => 'Notifications';

  @override
  String get profileEditPhoto => 'Edit photo';

  @override
  String get profileEditCover => 'Edit cover';

  @override
  String get profileEditBio => 'Edit bio';

  @override
  String get profileEditBioTitle => 'Edit your bio';

  @override
  String get profileSave => 'Save';

  @override
  String get profileCancel => 'Cancel';

  @override
  String get profileSaveFailed => 'Couldn\'t save that. Try again.';

  @override
  String get profileNoConnections => 'No one here yet.';

  @override
  String get friendAdd => 'Follow';

  @override
  String get friendCancelRequest => 'Unfollow';

  @override
  String get friendAccept => 'Follow back';

  @override
  String get friendDecline => 'Remove';

  @override
  String get friendFriends => 'Friends';

  @override
  String get friendRequestSent => 'Friend request sent.';

  @override
  String get friendActionFailed => 'Couldn\'t change that. Try again.';

  @override
  String get friendRequestGone => 'This request is no longer available.';

  @override
  String get friendAlreadyConnected =>
      'You\'re already friends or have a pending request.';

  @override
  String get searchPeopleTitle => 'Find people';

  @override
  String get searchPeopleResults => 'Results';

  @override
  String get searchPeopleHint => 'Search by username';

  @override
  String get searchPeopleMinChars => 'Type at least 2 characters.';

  @override
  String get searchPeopleEmpty => 'No users found.';

  @override
  String get searchPeopleFailed => 'Couldn\'t search right now. Try again.';

  @override
  String get suggestMovieAction => 'Recommend a movie';

  @override
  String get suggestionTitle => 'Recommend a movie';

  @override
  String get suggestionSearchHint => 'Search a movie title';

  @override
  String get suggestionSearchMinChars => 'Type at least 2 characters.';

  @override
  String get suggestionSearchEmpty => 'No movies found.';

  @override
  String get suggestionSearchFailed => 'Couldn\'t search right now. Try again.';

  @override
  String get suggestionMovieSection => 'Movie';

  @override
  String get suggestionPickMovie => 'Pick a movie to recommend.';

  @override
  String get suggestionChangeMovie => 'Change movie';

  @override
  String get suggestionRecipientsSection => 'Send to';

  @override
  String get suggestionSelectAll => 'Select all';

  @override
  String get suggestionNoFriends =>
      'Add friends first to recommend movies to them.';

  @override
  String get suggestionFriendsFailed => 'Couldn\'t load your friends.';

  @override
  String get suggestionCommentHint => 'Add a comment (optional)';

  @override
  String get suggestionSend => 'Send recommendation';

  @override
  String get suggestionSent => 'Recommendation sent.';

  @override
  String get suggestionFailed =>
      'Couldn\'t send the recommendation. Try again.';

  @override
  String get suggestionNotFriends =>
      'You can only recommend movies to friends. Update your selection and try again.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsFailed => 'Couldn\'t load notifications.';

  @override
  String notificationFriendRequest(String name) {
    return '$name followed you';
  }

  @override
  String notificationFriendAccepted(String name) {
    return '$name followed you back';
  }

  @override
  String get angelBirdQuestion =>
      'Want to join a debate about one of your top 5 movies? The BFilm community would love to hear your opinion.';

  @override
  String get angelBirdYes => 'Yes, let\'s debate';

  @override
  String get angelBirdNotNow => 'Not now';

  @override
  String get angelBirdPickFilm => 'Pick a film to debate';

  @override
  String get angelBirdEmptyTop5 =>
      'Your top 5 is empty. Add five films to start a debate.';

  @override
  String get angelBirdLoadFailed => 'Couldn\'t load your top 5.';

  @override
  String get angelBirdRetry => 'Try again';

  @override
  String get angelBirdReviewQuestion =>
      'Want to open a debate about this take? Pick someone from this conversation to talk with.';

  @override
  String get angelBirdPickPerson => 'Who do you want to debate with?';

  @override
  String get angelBirdNoPeople =>
      'Nobody to debate with yet. Wait for a comment on this take.';

  @override
  String get angelBirdPeopleFailed => 'Could not load the people in this take.';

  @override
  String debateWaitingTitle(String name) {
    return 'Waiting for $name';
  }

  @override
  String debateWaitingBody(String name) {
    return 'Your invite is sent. The debate starts as soon as $name accepts.';
  }

  @override
  String debateDeclined(String name) {
    return '$name can\'t debate right now. Try someone else from the conversation.';
  }

  @override
  String get debateInviteFailed => 'Couldn\'t send your invite. Try again.';

  @override
  String get debateLoadFailed => 'Couldn\'t load the questions. Try again.';

  @override
  String get debateSubmitFailed => 'Couldn\'t send your answers. Try again.';

  @override
  String get debateRetry => 'Try again';

  @override
  String get debateCancel => 'Cancel';

  @override
  String get debateDone => 'Done';

  @override
  String debateVsTitle(String name) {
    return 'You vs $name';
  }

  @override
  String debateQuestionCounter(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get debateResultWon => 'You won the debate!';

  @override
  String debateResultLost(String name) {
    return '$name won this round.';
  }

  @override
  String get debateResultTied => 'It\'s a tie.';

  @override
  String debateScoreLine(int mine, String name, int theirs) {
    return 'You $mine · $name $theirs';
  }

  @override
  String debateSagePointsWon(int points) {
    return '+$points BFilm points';
  }

  @override
  String debateSagePointsLost(int points, String name) {
    return '$points BFilm points go to $name.';
  }

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authNoAccountPrompt => 'Don\'t have an account?';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authUsername => 'Username';

  @override
  String get authHaveAccountPrompt => 'Already have an account?';

  @override
  String get authEmailRequired => 'Please enter your email';

  @override
  String get authEmailInvalid => 'Please enter a valid email';

  @override
  String get authPasswordRequired => 'Please enter your password';

  @override
  String get authPasswordTooShort => 'Password must be at least 6 characters';

  @override
  String get authUsernameRequired => 'Please enter a username';

  @override
  String get authUsernameTooShort => 'Username must be at least 6 characters';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authOr => 'or';

  @override
  String get authContinueWithApple => 'Continue with Apple';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authContinueWithReddit => 'Continue with Reddit';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authSignInSubtitle => 'Sign in to pick up where you left off.';

  @override
  String get authCreateAccountSubtitle =>
      'Join the community and start sharing your takes.';

  @override
  String get authMinLengthHint => 'At least 6 characters';

  @override
  String get authErrorInvalidCredentials =>
      'Incorrect email or password. Please try again.';

  @override
  String get authErrorRegisterFailed =>
      'Could not create your account. Please try again.';

  @override
  String get authErrorNetwork =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get authCaptchaPrompt => 'Confirm that you’re human to continue.';

  @override
  String get authErrorCaptcha =>
      'The security check did not work. Check your connection and try again.';

  @override
  String get authErrorGoogle =>
      'Could not sign in with Google. Please try again.';

  @override
  String get authErrorWrongPassword => 'Wrong password. Please try again.';

  @override
  String get authConnectGoogleTitle => 'Connect Google';

  @override
  String get authConnectGoogleBody =>
      'You already have a BFilm account with this email. Enter its password once to sign in with Google from now on.';

  @override
  String get authConnectGoogleAction => 'Connect';

  @override
  String get appWindowTitle => 'BFilm';

  @override
  String get navHome => 'Home';

  @override
  String get navProfile => 'Profile';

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
    return 'Open $name\'s profile';
  }

  @override
  String get authPromoLabel => 'What you can do on BFilm';

  @override
  String get authPromoPause => 'Pause the animation';

  @override
  String get authPromoPlay => 'Play the animation';

  @override
  String get authPromoTop5 => 'Build your Top 5';

  @override
  String get authPromoTop5Body =>
      'Pick your five favourite films. They come first on your profile.';

  @override
  String get authPromoCollections => 'Keep every film in its place';

  @override
  String get authPromoCollectionsBody =>
      'Save what you want to see. Once you’ve seen it, it moves to Watched.';

  @override
  String get authPromoChallenge => 'Race friends in a challenge';

  @override
  String get authPromoChallengeBody =>
      'Pick a set of films and invite friends, or open it to everyone.';

  @override
  String get authPromoTake => 'Just watched it? Post a take';

  @override
  String get authPromoTakeBody =>
      'Say what stayed with you and how the film made you feel.';

  @override
  String get authPromoChat => 'Talk about it together';

  @override
  String get authPromoChatBody =>
      'Message friends or groups, and share takes and topics in the chat.';

  @override
  String get authSlideshowPause => 'Pause the photos';

  @override
  String get authSlideshowPlay => 'Play the photos';

  @override
  String get findActionAdd => 'Add';

  @override
  String get findActionAdded => 'Added';

  @override
  String get reviewTranslate => 'Translate';

  @override
  String get reviewShowOriginal => 'Show original';

  @override
  String get reviewTranslateFailed => 'Couldn\'t translate this right now.';

  @override
  String reviewQuote(String body) {
    return '“$body”';
  }

  @override
  String get exploreCreateButton => 'Create';

  @override
  String get topicCreateTitle => 'Create topic';

  @override
  String get createPostTitle => 'Create post';

  @override
  String get createYou => 'You';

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
  String get topicSearchHint => 'Search movies';

  @override
  String get topicNoResults => 'No movies found';

  @override
  String get topicChangeMovie => 'Change';

  @override
  String get topicTypeLabel => 'Type';

  @override
  String get topicTagReview => 'Take';

  @override
  String get topicTagQuestion => 'Question';

  @override
  String get topicTagDiscussion => 'Discussion';

  @override
  String get topicReviewHint =>
      'Takes are about one movie and need how it made you feel.';

  @override
  String get topicBodyHint => 'Write your take, question or discussion';

  @override
  String get topicPostButton => 'Post';

  @override
  String get topicPostFailed => 'Could not post. Please try again.';

  @override
  String get topicSearchFailed => 'Search failed. Please try again.';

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
  String get leaderboardTabLabel => 'Leaderboard';

  @override
  String get leaderboardTitle => 'Top critics';

  @override
  String get leaderboardSubtitle => 'Ranked by reactions on their takes';

  @override
  String get leaderboardHowItWorks => 'How it works';

  @override
  String get leaderboardPeriodWeek => 'This week';

  @override
  String get leaderboardPeriodMonth => 'This month';

  @override
  String get leaderboardPeriodAll => 'All time';

  @override
  String get leaderboardReactionsLabel => 'reactions';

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
      other: '$count takes',
      one: '1 take',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardYouSuffix => '(you)';

  @override
  String get leaderboardEmpty => 'No reactions yet this period.';

  @override
  String get leaderboardLoadFailed => 'We couldn\'t load the leaderboard.';

  @override
  String get leaderboardRetry => 'Try again';

  @override
  String get howRankingTitle => 'How ranking works';

  @override
  String get howStep1Title => 'Write a take';

  @override
  String get howStep1Body =>
      'Share a take on any film. It shows up in Explore and Friends.';

  @override
  String get howStep2Title => 'Collect reactions';

  @override
  String get howStep2Body =>
      'Readers react to your take. Every reaction is worth one point.';

  @override
  String get howStep3Title => 'Climb the board';

  @override
  String get howStep3Body =>
      'The critics with the most reactions in the period take the podium.';

  @override
  String get howNoteReset =>
      'This week resets every Monday at 00:00. This month and All time keep counting.';

  @override
  String get howNoteOncePerReview =>
      'Each person can react once per take. Reacting to your own take doesn\'t count.';

  @override
  String get howNoteTie =>
      'If two critics tie, the one who reached the total first ranks higher.';

  @override
  String get badgeWellArguedTitle => 'Well argued';

  @override
  String get badgeChangedMindTitle => 'Changed my mind';

  @override
  String get badgeDisagreeTitle => 'Disagree but fair';

  @override
  String get profileStatComments => 'Comments';

  @override
  String get profileStatReactions => 'Reactions';

  @override
  String get topicDetailTitle => 'Topic';

  @override
  String topicCommentsHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
      zero: 'No comments yet',
    );
    return '$_temp0';
  }

  @override
  String get topicAboutFilm => 'About this movie';

  @override
  String get topicBeFirst => 'Be the first to answer.';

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
  String get browseSectionDiscover => 'Discover';

  @override
  String get browseTopTakes => 'Top 100 takes';

  @override
  String get browsePopularFilms => 'Most popular films';

  @override
  String get browseByYear => 'Browse by year';

  @override
  String get browseByStreaming => 'Browse by streaming service';

  @override
  String get browseSectionTopics => 'Most popular topics';

  @override
  String get browsePolls => 'Polls';

  @override
  String get browseConversations => 'Conversations';

  @override
  String get browseScenes => 'Scenes';

  @override
  String get browseQuestions => 'Questions';

  @override
  String get browseSectionFilmSage => 'BFilm';

  @override
  String get browseNewHere => 'New here?';

  @override
  String get browseSocialMedia => 'Social media';

  @override
  String get browseFollowUs => 'Follow us';

  @override
  String get browseGifts => 'Gifts';

  @override
  String get browseContact => 'Contact';

  @override
  String get browseTerms => 'Terms of use / Community policy';

  @override
  String get browseYearsTitle => 'Pick a year';

  @override
  String browseDecade(String decade) {
    return '${decade}s';
  }

  @override
  String get browseServicesTitle => 'Pick a streaming service';

  @override
  String get browseServicesEmpty => 'No streaming services available.';

  @override
  String get browseFilmsEmpty => 'No films here yet.';

  @override
  String get browseTakesEmpty => 'Nothing posted here yet.';

  @override
  String get browseComingSoonTitle => 'Coming soon';

  @override
  String get browseComingSoonBody =>
      'We\'re still working on this page. Check back soon.';

  @override
  String get browseByGenre => 'Browse by genre';

  @override
  String get browseByCountry => 'Browse by country';

  @override
  String get browseByLanguage => 'Browse by language';

  @override
  String get browseGenresTitle => 'Pick a genre';

  @override
  String get browseCountriesTitle => 'Pick a country';

  @override
  String get browseCountriesHint => 'Popular films streaming in each country.';

  @override
  String browseStreamingIn(String country) {
    return 'Streaming in $country';
  }

  @override
  String get browseLanguagesTitle => 'Pick a language';

  @override
  String get browsePickEmpty => 'Nothing to pick from right now.';

  @override
  String get browseLanguageEn => 'English';

  @override
  String get browseLanguageFr => 'French';

  @override
  String get browseLanguageEs => 'Spanish';

  @override
  String get browseLanguageIt => 'Italian';

  @override
  String get browseLanguageDe => 'German';

  @override
  String get browseLanguagePt => 'Portuguese';

  @override
  String get browseLanguageRu => 'Russian';

  @override
  String get browseLanguageAr => 'Arabic';

  @override
  String get browseLanguageTr => 'Turkish';

  @override
  String get browseLanguageHi => 'Hindi';

  @override
  String get browseLanguageKo => 'Korean';

  @override
  String get browseLanguageJa => 'Japanese';

  @override
  String get browseLanguageZh => 'Chinese';

  @override
  String get browseLanguageSv => 'Swedish';

  @override
  String get overviewPlayTrailer => 'Trailer';

  @override
  String get overviewTrailerUnavailable => 'Couldn\'t open the trailer.';

  @override
  String get overviewLoading => 'Loading…';

  @override
  String get overviewNoCastCrew => 'No cast and crew information yet.';

  @override
  String get overviewOfferStream => 'Stream';

  @override
  String get overviewOfferFree => 'Free';

  @override
  String get overviewOfferTvProvider => 'With a TV provider';

  @override
  String get overviewOfferRent => 'Rent';

  @override
  String get overviewOfferBuy => 'Buy';

  @override
  String get overviewCloseTrailer => 'Close trailer';

  @override
  String get filmToWatch => 'To Watch';

  @override
  String get filmSimilar => 'Similar Films';

  @override
  String get filmRelated => 'Related Films';

  @override
  String get filmSuggest => 'Recommend';

  @override
  String get filmListFailed => 'Couldn\'t update your list. Try again.';

  @override
  String get filmExperience => 'Your experience';

  @override
  String get filmFeelingsHint => 'Choose up to 3';

  @override
  String filmFeelingsCount(String count) {
    return '$count of 3 picked';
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
      other: '$count others felt it too',
      one: '1 other felt it too',
      zero: 'you\'re the first',
    );
    return '$feeling: $_temp0';
  }

  @override
  String get feelingNoRoom =>
      'Three is the most. Tap one of yours to take it off.';

  @override
  String get feelingSayWhy => 'Say why';

  @override
  String get filmAudiencePositive => 'enjoyed it';

  @override
  String get filmYourTakeTitle => 'Your take';

  @override
  String filmTakeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count takes',
      one: '1 take',
    );
    return '$_temp0';
  }

  @override
  String get filmTopTake => 'Hot Take';

  @override
  String filmShowMoreTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count more takes',
      one: 'Show 1 more take',
    );
    return '$_temp0';
  }

  @override
  String get filmShowLessTakes => 'Show less';

  @override
  String get filmShareYourTake => 'Share your take';

  @override
  String get filmAddTake => 'Add take';

  @override
  String overviewFriendStoryNew(String name, String feeling) {
    return '$name, new: $feeling';
  }

  @override
  String overviewFriendStorySeen(String name, String feeling) {
    return '$name: $feeling';
  }

  @override
  String filmPersonFeelings(String feelings) {
    return 'Felt: $feelings';
  }

  @override
  String filmTakeComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
      zero: 'No comments',
    );
    return '$_temp0';
  }

  @override
  String get personBiography => 'Biography';

  @override
  String get personFilmography => 'Movies';

  @override
  String get personHeight => 'Height';

  @override
  String get personBorn => 'Born';

  @override
  String get personDied => 'Died';

  @override
  String get personNoFilms => 'No movies found for this person yet.';

  @override
  String get personLoadFailed => 'Couldn\'t load this person\'s page.';

  @override
  String personAsCharacter(String character) {
    return 'as $character';
  }

  @override
  String get createScrollDown => 'Scroll down';

  @override
  String get reviewAlreadyShared => 'You already shared this take.';

  @override
  String get reviewNeedsFeeling =>
      'Pick how the film made you feel first, then share your take.';

  @override
  String get reviewYourTake => 'Your take — others react to it';

  @override
  String get reviewBeFirstComment => 'Be the first to comment on this take.';

  @override
  String get takeMenuTooltip => 'More options';

  @override
  String get takeActionShare => 'Send to friends';

  @override
  String get takeActionEdit => 'Edit';

  @override
  String get takeActionDelete => 'Delete';

  @override
  String get takeActionReport => 'Report';

  @override
  String get takeEdited => 'edited';

  @override
  String get takeCancel => 'Cancel';

  @override
  String get takeEditTitle => 'Edit your take';

  @override
  String get takeEditSave => 'Save';

  @override
  String get takeEditSaved => 'Your take was updated.';

  @override
  String get takeEditFailed => 'Couldn\'t save your changes. Try again.';

  @override
  String get takeDeleteTitle => 'Delete this take?';

  @override
  String get takeDeleteBody =>
      'It will be removed for everyone, along with its comments.';

  @override
  String get takeDeleted => 'Take deleted.';

  @override
  String get takeDeleteFailed => 'Couldn\'t delete it. Try again.';

  @override
  String get takeReportTitle => 'Report this take';

  @override
  String get takeReportHint =>
      'Why are you reporting it? Only moderators see reports.';

  @override
  String get takeReportSpam => 'Spam';

  @override
  String get takeReportHarassment => 'Harassment or bullying';

  @override
  String get takeReportHate => 'Hate speech';

  @override
  String get takeReportSpoiler => 'Unmarked spoiler';

  @override
  String get takeReportOther => 'Something else';

  @override
  String get takeReportDetailsHint => 'Add details (optional)';

  @override
  String get takeReportSend => 'Send report';

  @override
  String get takeReportThanks => 'Thanks. Our team will review it.';

  @override
  String get takeReportFailed => 'Couldn\'t send the report. Try again.';

  @override
  String get takeShareTitle => 'Send to friends';

  @override
  String get takeShareMessageHint => 'Add a message (optional)';

  @override
  String get takeShareNoFriends => 'Add friends to send them takes.';

  @override
  String get takeShareFriendsFailed => 'Couldn\'t load your friends.';

  @override
  String get takeShareFailed => 'Couldn\'t send it. Try again.';

  @override
  String get notificationTakeGone => 'This take is no longer available.';

  @override
  String get mentionSuggestionsLabel => 'Mention a friend';

  @override
  String takeShareSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send to $count friends',
      one: 'Send to 1 friend',
      zero: 'Send',
    );
    return '$_temp0';
  }

  @override
  String takeShareSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sent to $count friends',
      one: 'Sent to 1 friend',
    );
    return '$_temp0';
  }

  @override
  String notificationTakeShared(String name) {
    return '$name sent you a take';
  }

  @override
  String get reviewVoteUp => 'Up';

  @override
  String get reviewVoteDraw => 'Draw';

  @override
  String get reviewVoteDown => 'Down';

  @override
  String storyTake(String film) {
    return 'Shared a take on $film';
  }

  @override
  String storyQuestion(String film) {
    return 'Asked about $film';
  }

  @override
  String storyDiscussion(String film) {
    return 'Started a discussion on $film';
  }

  @override
  String storyPoll(String film) {
    return 'Made a poll about $film';
  }

  @override
  String storyScene(String film) {
    return 'Shared a scene from $film';
  }

  @override
  String storyComment(String film) {
    return 'Commented on a post about $film';
  }

  @override
  String get storyUnknownFilm => 'a film';

  @override
  String get storyOpen => 'Open';

  @override
  String get storyClose => 'Close';

  @override
  String storyRingLabel(String name) {
    return '$name\'s story';
  }

  @override
  String get storiesTitle => 'Friends\' stories';

  @override
  String get inboxUnreadFilter => 'Unread';

  @override
  String get chatDraft => 'Draft';

  @override
  String get chatNewMessages => 'New messages';

  @override
  String get chatSearchHere => 'Search in this chat';

  @override
  String get chatSearchPrevious => 'Previous result';

  @override
  String get chatSearchNext => 'Next result';

  @override
  String get chatToNewest => 'Go to the newest message';

  @override
  String get inboxSearch => 'Search';

  @override
  String get inboxSearchHint => 'Search conversations';

  @override
  String get inboxCloseSearch => 'Close search';

  @override
  String get inboxUnreadOnly => 'Show only unread';

  @override
  String get inboxAddFriend => 'Add friend';

  @override
  String get inboxCreate => 'New chat';

  @override
  String get inboxNewMessage => 'New message';

  @override
  String get inboxCreateGroup => 'Create a group';

  @override
  String get inboxAllChats => 'All chats';

  @override
  String get inboxAllFilter => 'All';

  @override
  String get inboxGroupsFilter => 'Groups';

  @override
  String get inboxEmptyTitle => 'No conversations yet';

  @override
  String get inboxEmptyBody => 'Message a friend to start chatting.';

  @override
  String get inboxNoResults => 'No conversations found';

  @override
  String get inboxLoadFailed => 'Couldn\'t load your messages.';

  @override
  String inboxYouSaid(String text) {
    return 'You: $text';
  }

  @override
  String get inboxNoMessagesYet => 'No messages yet';

  @override
  String get inboxGroupName => 'Group name';

  @override
  String get inboxPickFriends => 'Choose friends';

  @override
  String get inboxPickFriend => 'Message a friend';

  @override
  String get inboxNoFriends => 'Add friends first to chat with them.';

  @override
  String get inboxCreateAction => 'Create';

  @override
  String get inboxCancel => 'Cancel';

  @override
  String get inboxCreateFailed => 'Couldn\'t create it. Try again.';

  @override
  String inboxMembers(int count) {
    return '$count members';
  }

  @override
  String get inboxGroupPhoto => 'Add a group photo';

  @override
  String get inboxGroupDescription => 'Description (optional)';

  @override
  String get inboxPhotoFailed => 'Created, but the photo didn\'t upload.';

  @override
  String get chatOpenInfo => 'Group info';

  @override
  String get groupInfoTitle => 'Group info';

  @override
  String get groupInfoDescription => 'Description';

  @override
  String get groupInfoNoDescription => 'No description yet.';

  @override
  String groupInfoMembers(int count) {
    return 'Members · $count';
  }

  @override
  String get groupInfoYou => 'You';

  @override
  String get groupInfoCreator => 'Creator';

  @override
  String inboxUnreadLabel(int count) {
    return '$count unread';
  }

  @override
  String get chatHint => 'Send a message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatStart => 'Start the conversation';

  @override
  String get chatSendFailed => 'Message not sent. Try again.';

  @override
  String get inboxSelectChat => 'Pick a conversation to start chatting';

  @override
  String get chatMenu => 'Group menu';

  @override
  String get chatReport => 'Report';

  @override
  String get chatLeaveGroup => 'Leave group';

  @override
  String get chatShareBody => 'Send the group to a conversation.';

  @override
  String get chatReportTitle => 'Report this group';

  @override
  String get chatReportBody =>
      'Tell us what is wrong. Members are not notified.';

  @override
  String get chatReportSpam => 'Spam or scam';

  @override
  String get chatReportHarassment => 'Harassment';

  @override
  String get chatReportOther => 'Something else';

  @override
  String get chatReportSent => 'Report sent';

  @override
  String get chatCancel => 'Cancel';

  @override
  String get chatClose => 'Close';

  @override
  String get chatBack => 'Back';

  @override
  String get chatActionFailed => 'That didn\'t work. Try again.';

  @override
  String get chatPinned => 'Pinned';

  @override
  String chatPinnedCount(int count) {
    return 'Pinned ($count)';
  }

  @override
  String get chatReply => 'Reply';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatCancelReply => 'Cancel reply';

  @override
  String get chatPin => 'Pin message';

  @override
  String get chatUnpin => 'Unpin message';

  @override
  String get chatMessagePinned => 'Message pinned';

  @override
  String get chatMessageUnpinned => 'Message unpinned';

  @override
  String chatMention(String name) {
    return 'Mention $name';
  }

  @override
  String get chatViewProfile => 'View profile';

  @override
  String get chatMoreReactions => 'More reactions';

  @override
  String chatNotified(String names) {
    return 'Notified $names';
  }

  @override
  String get chatNoMatch => 'No one matches';

  @override
  String get chatAdd => 'Add photo, video, movie or poll';

  @override
  String get chatEmojiButton => 'Emoji, GIFs and stickers';

  @override
  String get chatAddTitle => 'Add to chat';

  @override
  String get chatPhoto => 'Photo';

  @override
  String get chatPhotoBody => 'Choose a photo from your device.';

  @override
  String get chatVideo => 'Video';

  @override
  String get chatVideoBody => 'Choose a video from your device.';

  @override
  String get chatMovie => 'Movie';

  @override
  String get chatMovieBody => 'Search a film and share it as a card.';

  @override
  String get chatPoll => 'Poll';

  @override
  String get chatPollBody => 'Ask the group a question.';

  @override
  String get chatSendPhoto => 'Send photo';

  @override
  String get chatSendVideo => 'Send video';

  @override
  String get chatShareMovie => 'Share movie';

  @override
  String get chatNewPoll => 'New poll';

  @override
  String get chatCaption => 'Add a caption';

  @override
  String get chatPollQuestion => 'Ask a question';

  @override
  String chatPollOption(int number) {
    return 'Option $number';
  }

  @override
  String get chatAddOption => 'Add option';

  @override
  String get chatAllowedReactions => 'Reactions allowed on this post';

  @override
  String get chatAllowedReactionsBody =>
      'Members can react with the emojis you choose. They hold a message to see them.';

  @override
  String get chatPollInvalid => 'Add a question and at least two options';

  @override
  String get chatFileTooBig => 'That file is too big (12 MB max)';

  @override
  String get chatSearchMovie => 'Search a movie';

  @override
  String get chatSearchMovieHint => 'Film title';

  @override
  String get chatNoMovie => 'No movie found.';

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
  String get chatPlayVideo => 'Play video';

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
  String get chatSearchEmoji => 'Find the perfect emoji';

  @override
  String get chatSearchGif => 'Search GIFs';

  @override
  String get chatSearchStickers => 'Search stickers';

  @override
  String chatNothingFound(String query) {
    return 'Nothing found for “$query”.';
  }

  @override
  String get chatCatFrequent => 'Frequently used';

  @override
  String get chatCatFaces => 'Faces';

  @override
  String get chatCatHands => 'Hands';

  @override
  String get chatCatObjects => 'Objects';

  @override
  String get chatCatSymbols => 'Symbols';

  @override
  String get chatClosePicker => 'Close picker';

  @override
  String sysPinned(String name) {
    return '$name pinned a message';
  }

  @override
  String sysRemoved(String name, String target) {
    return '$name removed $target from the group';
  }

  @override
  String sysLeft(String name) {
    return '$name left the group';
  }

  @override
  String sysHeritage(String name, String target) {
    return '$name made $target Heritage creator';
  }

  @override
  String sysPassed(String name, String target) {
    return '$name passed the creator tag to $target and left';
  }

  @override
  String sysVoteStarted(String name) {
    return '$name started a vote on keeping this group';
  }

  @override
  String sysVoteCancelled(String name) {
    return '$name cancelled the vote';
  }

  @override
  String get sysVoteKeep =>
      'Most members voted to keep the group. Now choose a new owner.';

  @override
  String sysVoteOwnerWon(String target) {
    return '$target won the vote and is now Heritage creator';
  }

  @override
  String get voteKeepTitle => 'Keep this group?';

  @override
  String voteKeepBody(String name, String time) {
    return '$name asked to leave. Members have $time left to vote. Most votes decide; a tie keeps the group.';
  }

  @override
  String get voteStay => 'Stay';

  @override
  String get voteDelete => 'Delete';

  @override
  String voteKeepTally(int stay, int delete) {
    return 'Stay $stay · Delete $delete';
  }

  @override
  String get voteOwnPoll => 'You can\'t vote on your own poll.';

  @override
  String get voteCancel => 'Cancel poll and stay creator';

  @override
  String get voteOwnerTitle => 'Who should own this group?';

  @override
  String voteOwnerBody(String time) {
    return 'The group is staying. Pick one member other than yourself. $time left.';
  }

  @override
  String get voteOwnerHint => 'Tap a member to vote.';

  @override
  String get voteOwnerChange => 'You can change your vote until the poll ends.';

  @override
  String voteTimeLeft(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get voteRunning => 'A vote is already running';

  @override
  String get leaveCreatorTitle => 'You created this group';

  @override
  String get leaveCreatorBody =>
      'Before you leave, choose what happens to the group.';

  @override
  String get leavePass => 'Pass the creator tag';

  @override
  String get leavePassBody => 'Pick a member. They take over right away.';

  @override
  String get leaveVote => 'Let the group decide';

  @override
  String get leaveVoteBody =>
      'Members vote on keeping or deleting the group, then on who owns it. Each vote takes 24 hours.';

  @override
  String get leavePickTitle => 'Who takes over?';

  @override
  String get leavePickBody =>
      'They get the Heritage creator tag and keep report, share and boost.';

  @override
  String get leaveContinue => 'Continue';

  @override
  String leavePassConfirmTitle(String name) {
    return 'Pass the tag to $name and leave?';
  }

  @override
  String leavePassConfirmBody(String name) {
    return '$name becomes Heritage creator right away. You will leave the group.';
  }

  @override
  String get leavePassConfirm => 'Pass tag and leave';

  @override
  String get leaveVoteConfirmTitle => 'Start the group vote?';

  @override
  String get leaveVoteConfirmBody =>
      'Step 1: members vote to keep or delete the group for 24 hours. If most vote Stay, step 2 lets them choose the new owner for another 24 hours. You stay creator until it ends.';

  @override
  String get leaveVoteConfirm => 'Start vote';

  @override
  String leaveSimpleTitle(String group) {
    return 'Leave $group?';
  }

  @override
  String get leaveSimpleBody =>
      'You will stop seeing messages from this group.';

  @override
  String confirmType(String name) {
    return 'To confirm, type $name';
  }

  @override
  String get groupInfoSearch => 'Search members';

  @override
  String groupInfoNoMatch(String query) {
    return 'No members match “$query”.';
  }

  @override
  String get groupInfoHeritage => 'Heritage creator';

  @override
  String memberViewProfileBody(String name) {
    return 'See $name\'s films and collections.';
  }

  @override
  String get memberMakeHeritage => 'Make Heritage creator';

  @override
  String memberMakeHeritageBody(String name) {
    return '$name takes over the group. You become a regular member.';
  }

  @override
  String get memberRemove => 'Remove from group';

  @override
  String memberRemoveBody(String name) {
    return '$name loses access to the group and its messages.';
  }

  @override
  String memberMakeHeritageTitle(String name) {
    return 'Make $name Heritage creator?';
  }

  @override
  String memberMakeHeritageConfirmBody(String name) {
    return '$name gets the Heritage creator tag and can report, share and boost the group. You stay in the group as a regular member.';
  }

  @override
  String memberRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String memberRemoveConfirmBody(String name, String group) {
    return '$name will lose access to $group and won\'t see new messages.';
  }

  @override
  String memberRemoveConfirm(String name) {
    return 'Remove $name';
  }

  @override
  String get chatVideoFailed => 'Couldn\'t play this video.';

  @override
  String get chatPauseVideo => 'Pause video';

  @override
  String get chatFullScreen => 'Full screen';

  @override
  String get chatMute => 'Mute';

  @override
  String get chatUnmute => 'Unmute';

  @override
  String get chatMutedToast => 'Chat muted';

  @override
  String get chatUnmutedToast => 'Chat unmuted';

  @override
  String get chatPinChat => 'Pin to top';

  @override
  String get chatUnpinChat => 'Unpin from top';

  @override
  String get chatMarkUnread => 'Mark as unread';

  @override
  String get chatMarkRead => 'Mark as read';

  @override
  String get chatClearHistory => 'Clear history';

  @override
  String get chatClearTitle => 'Clear the history?';

  @override
  String get chatClearBody =>
      'Every message so far disappears for you. The others still see them.';

  @override
  String get chatCleared => 'History cleared';

  @override
  String get chatDeleteChat => 'Delete chat';

  @override
  String get chatDeleteChatTitle => 'Delete this chat?';

  @override
  String chatDeleteChatBody(String name) {
    return 'It leaves your inbox and its history is cleared for you. It comes back if $name writes again.';
  }

  @override
  String get chatChatDeleted => 'Chat deleted';

  @override
  String chatBlock(String name) {
    return 'Block $name';
  }

  @override
  String chatUnblock(String name) {
    return 'Unblock $name';
  }

  @override
  String chatBlockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get chatBlockBody =>
      'Neither of you can message the other until you unblock them. They won\'t be told.';

  @override
  String chatBlockedToast(String name) {
    return '$name is blocked';
  }

  @override
  String chatUnblockedToast(String name) {
    return '$name is unblocked';
  }

  @override
  String chatYouBlocked(String name) {
    return 'You blocked $name.';
  }

  @override
  String get chatBlockedYou => 'You can\'t reply to this conversation.';

  @override
  String get chatBlockedPeople => 'Blocked people';

  @override
  String get chatNoBlocked => 'You haven\'t blocked anyone.';

  @override
  String get chatUnblockShort => 'Unblock';

  @override
  String get chatCopy => 'Copy text';

  @override
  String get chatCopied => 'Copied';

  @override
  String get chatEdit => 'Edit';

  @override
  String get chatEditing => 'Editing message';

  @override
  String get chatCancelEdit => 'Cancel editing';

  @override
  String get chatDeleteMessage => 'Delete';

  @override
  String get chatDeleteMessageTitle => 'Delete this message?';

  @override
  String get chatDeleteMessageBody => 'It\'s deleted for everyone in the chat.';

  @override
  String get chatMessageDeleted => 'This message was deleted';

  @override
  String get chatEdited => 'edited';

  @override
  String get chatReportMessage => 'Report message';

  @override
  String get chatReportHate => 'Hate speech';

  @override
  String get chatReportNsfw => 'Sexual content';

  @override
  String get chatSeen => 'Seen';

  @override
  String get chatAddMembers => 'Add members';

  @override
  String chatAddMembersTitle(String name) {
    return 'Add to $name';
  }

  @override
  String get chatAddMembersNone => 'All your friends are already here.';

  @override
  String get chatAddSelected => 'Add';

  @override
  String get chatMembersAdded => 'Members added';

  @override
  String get chatConfirm => 'Confirm';

  @override
  String get chatViewProfileMenu => 'View profile';

  @override
  String inboxChatOptions(String name) {
    return 'Options for $name';
  }

  @override
  String get inboxPinnedLabel => 'Pinned';

  @override
  String get inboxMutedLabel => 'Muted';

  @override
  String sysAdded(String name, String target) {
    return '$name added $target';
  }

  @override
  String get homeTopicFirstReply => 'Be the first to reply';

  @override
  String get homeFriendsActivityTitle => 'Friends Activity';

  @override
  String get homeFriendsActivityResize => 'Resize friends activity';

  @override
  String get topicTitleHint => 'Title (optional)';

  @override
  String get topicSeeMore => 'See more';

  @override
  String get topicCommentsExpand => 'Expand comments';

  @override
  String get topicCommentsShrink => 'Shrink comments';

  @override
  String get chatTakeShared => 'Shared a take';

  @override
  String get chatTopicShared => 'Shared a topic';

  @override
  String get chatTaggedYou => 'Tagged you in a comment';

  @override
  String get chatYouTagged => 'You tagged them in a comment';

  @override
  String get chatTaggedThem => 'Tagged them in a comment';

  @override
  String get chatYouSharedTopic => 'You shared a topic';

  @override
  String get chatYouSharedTake => 'You shared a take';

  @override
  String get commentAddPhoto => 'Add a photo';

  @override
  String get commentRemovePhoto => 'Remove photo';

  @override
  String get takeFeltLabel => 'Felt';

  @override
  String homeEditList(String list) {
    return 'Edit $list';
  }

  @override
  String get homeEditListAdd => 'Add a film';

  @override
  String homeEditListRemove(String title) {
    return 'Remove $title';
  }

  @override
  String get homeEditListEmpty => 'No films here yet.';

  @override
  String get homeEditListFull =>
      'Your Top 5 is full. Remove a film to add another.';

  @override
  String get homeLensHint => 'Drag your finger over the covers';

  @override
  String homeLensOpen(String title) {
    return 'Open $title';
  }

  @override
  String get homeListMore => 'More options';

  @override
  String get homeListShare => 'Share your list';

  @override
  String get homeListRandom => 'Pick at random';

  @override
  String get homeListShuffle => 'Pick another';

  @override
  String homeListShareText(String list) {
    return 'My $list on BFilm:';
  }

  @override
  String get takeHeartLike => 'Like';

  @override
  String takeHeartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count likes',
      one: '1 like',
      zero: 'No likes',
    );
    return '$_temp0';
  }

  @override
  String get myListsTitle => 'My Lists';

  @override
  String get myListsHint => 'Lists you made and posted';

  @override
  String get friendsListsTitle => 'Friends\' lists';

  @override
  String get friendsListsHint => 'What your friends put together';

  @override
  String get listNew => 'Create list';

  @override
  String get listsEmptyMine => 'Your taste, your list. Name it and add films.';

  @override
  String get listCreateTitle => 'Create list';

  @override
  String get listNameLabel => 'List name';

  @override
  String get listNameHint => 'Best heist films';

  @override
  String get listSearchHint => 'Search films to add';

  @override
  String listAddFilm(String title) {
    return 'Add $title';
  }

  @override
  String listRemoveFilm(String title) {
    return 'Remove $title';
  }

  @override
  String get listPost => 'Post list';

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
    return 'By $name';
  }

  @override
  String get exploreCollectionTag => 'List';

  @override
  String get exploreCollectionOpen => 'Open list';

  @override
  String get listCommentsTitle => 'Comments';

  @override
  String get listCommentHint => 'Add a comment';

  @override
  String get listCommentsEmpty =>
      'No comments yet. Say what you think of this list.';

  @override
  String listCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
      zero: 'No comments',
    );
    return '$_temp0';
  }

  @override
  String get listFollowAction => 'Follow';

  @override
  String get listFollowStatusFailed => 'Couldn\'t load follow status.';

  @override
  String get listDelete => 'Delete list';

  @override
  String get listDeleteConfirm => 'Delete this list? This can\'t be undone.';

  @override
  String get listCancel => 'Cancel';

  @override
  String get listPostFailed => 'Couldn\'t post the list. Try again.';

  @override
  String get listLoadFailed => 'Couldn\'t load lists.';

  @override
  String listPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count films picked',
      one: '1 film picked',
      zero: 'No films yet',
    );
    return '$_temp0';
  }

  @override
  String get listSearchEmpty => 'No films found.';

  @override
  String get listSendFailed => 'Couldn\'t send. Try again.';

  @override
  String get takeActionSave => 'Save';

  @override
  String get takeActionUnsave => 'Remove from saved';

  @override
  String get takeSavedToast => 'Saved to your profile';

  @override
  String get takeUnsavedToast => 'Removed from your saved topics';

  @override
  String get takeSaveFailed => 'Couldn\'t save. Try again.';

  @override
  String get profileSavedTitle => 'Saved';

  @override
  String get profileSavedEmpty => 'Topics you save show up here.';

  @override
  String get listShare => 'Share';

  @override
  String listFilmSeeAllTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See all $count takes',
      one: 'See the take',
    );
    return '$_temp0';
  }

  @override
  String get listFilmFirstTake =>
      'No takes yet. Be the first to give it a take.';

  @override
  String get listFilmWriteTake => 'Write a take';

  @override
  String listShareText(String name, String owner) {
    return '$name — a list by $owner on Film Wise';
  }

  @override
  String get listSave => 'Save';

  @override
  String get listSavedNow => 'Saved';

  @override
  String get listUnsave => 'Remove from saved';

  @override
  String listSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved by $count people',
      one: 'Saved by 1 person',
      zero: 'No saves yet',
    );
    return '$_temp0';
  }

  @override
  String get listSavedToast => 'List saved to your profile';

  @override
  String get listUnsavedToast => 'List removed from your saved lists';

  @override
  String get listSaveFailed => 'Couldn\'t save the list. Try again.';

  @override
  String get listEdit => 'Edit list';

  @override
  String get listEditTitle => 'Edit list';

  @override
  String get listSaveChanges => 'Save changes';

  @override
  String get savedListsTitle => 'Saved lists';

  @override
  String get savedListsHint => 'Lists you kept from others';

  @override
  String get listMenuTooltip => 'More';

  @override
  String get listShareNoFriends => 'Add friends to send them lists.';

  @override
  String get chatListShared => 'Shared a list';

  @override
  String get chatYouSharedList => 'You shared a list';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsTabAll => 'All';

  @override
  String get notificationsTabTakes => 'Takes';

  @override
  String get notificationsGroupNew => 'New';

  @override
  String get notificationsGroupEarlier => 'Earlier';

  @override
  String get notificationsNowFriends => 'You\'re now friends';

  @override
  String notificationsRequestDeclined(String name) {
    return 'Request from $name declined';
  }

  @override
  String get notificationsUndo => 'Undo';

  @override
  String get notificationsTimeNow => 'now';

  @override
  String notificationsTimeMinutes(int count) {
    return '${count}m';
  }

  @override
  String notificationsTimeHours(int count) {
    return '${count}h';
  }

  @override
  String get notificationsTimeYesterday => 'Yesterday';

  @override
  String notificationsTimeDays(int count) {
    return '${count}d';
  }

  @override
  String notificationsUnreadCount(int count) {
    return '$count unread';
  }

  @override
  String get profileFilterAll => 'All';

  @override
  String get profileFilterTakes => 'Takes';

  @override
  String get profileFilterLists => 'Lists';

  @override
  String get profileAddBio => 'Add a bio';

  @override
  String get profileSettingsTooltip => 'Settings';

  @override
  String get profileFollowersLower => 'followers';

  @override
  String get profileFollowingLower => 'following';

  @override
  String get challengesTitle => 'Watch Challenges';

  @override
  String get challengesSearchHint => 'Search challenges or films';

  @override
  String get challengesClearSearch => 'Clear search';

  @override
  String get challengesLoadFailed => 'Couldn\'t load challenges.';

  @override
  String get challengesEmpty => 'No challenges match.';

  @override
  String get challengesFilterAll => 'All';

  @override
  String get challengesFilterInProgress => 'In progress';

  @override
  String get challengesFilterCompleted => 'Completed';

  @override
  String get challengesFilterNotStarted => 'Not started';

  @override
  String get challengesFilterTrending => 'Trending';

  @override
  String challengesJoinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people joined',
      one: '1 person joined',
    );
    return '$_temp0';
  }

  @override
  String challengesJoinedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count joined this week',
      one: '1 joined this week',
    );
    return '$_temp0';
  }

  @override
  String get challengeBatmanTitle => 'The Batman Saga';

  @override
  String get challengeBatmanBlurb => 'Watch every Batman film.';

  @override
  String challengeProgress(int watched, int total) {
    return '$watched of $total watched';
  }

  @override
  String get challengeStart => 'Start challenge';

  @override
  String challengeJoined(int count) {
    return 'Added $count films to your watchlist';
  }

  @override
  String get challengeKeepGoing => 'Keep watching';

  @override
  String get challengeCompleted => 'Challenge complete!';

  @override
  String get challengeWatched => 'Watched';

  @override
  String get challengeQueued => 'In To Watch';

  @override
  String get challengeTodo => 'Not watched yet';

  @override
  String get challengeLoadFailed => 'Couldn\'t load the challenge.';

  @override
  String get challengeJoinFailed => 'Couldn\'t start the challenge. Try again.';

  @override
  String get challengeWizardingTitle => 'Wizarding World';

  @override
  String get challengeWizardingBlurb => 'Watch all 8 Harry Potter films.';

  @override
  String get challengeHungerGamesTitle => 'The Hunger Games';

  @override
  String get challengeHungerGamesBlurb => 'Survive all 5 Hunger Games films.';

  @override
  String get profileConnectionsSearch => 'Search by username';

  @override
  String get profileConnectionsNoMatch => 'No one matches that name.';

  @override
  String get takeActionCopyLink => 'Copy link';

  @override
  String get takeLinkCopied => 'Link copied';

  @override
  String get profileEditAction => 'Edit profile';

  @override
  String get profileJoined => 'Joined';

  @override
  String get profileTopThree => 'Top 3';

  @override
  String get profileNothingSaved => 'Nothing saved yet';

  @override
  String get profileSavedHint =>
      'Takes, topics and lists you save show up here.';

  @override
  String get profileTopFive => 'Favorite Films';

  @override
  String get challengesGroupContinue => 'Continue';

  @override
  String get challengesGroupNew => 'Start something new';

  @override
  String challengesContinueWith(String title) {
    return 'Continue with $title';
  }

  @override
  String challengesToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to go',
      one: '1 to go',
    );
    return '$_temp0';
  }

  @override
  String challengesMarkedWatched(String title) {
    return 'Marked $title as watched';
  }

  @override
  String challengesUnmarkedWatched(String title) {
    return 'Removed $title from watched';
  }

  @override
  String get challengesMarkFailed =>
      'Couldn\'t update your watched films. Try again.';

  @override
  String get challengesUndo => 'Undo';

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
  String get proTitle => 'Get BFilm Pro.';

  @override
  String get proBody => 'BFilm without ads.';

  @override
  String get proPerkNoAds => 'No ads, ever';

  @override
  String get proUpgrade => 'Upgrade to Pro';

  @override
  String get proComingSoon => 'BFilm Pro is coming soon.';

  @override
  String get pricingTagPro => 'For watching without ads';

  @override
  String get pricingLeadPro => 'Everything in Free, with no ads.';

  @override
  String get proOwned => 'You have BFilm Pro';

  @override
  String get proSignInReason => 'Sign in to get BFilm Pro';

  @override
  String get proPaymentPending => 'Payment received. Switching Pro on…';

  @override
  String get proWelcome => 'Welcome to BFilm Pro.';

  @override
  String get proCheckoutFailed => 'Could not open the checkout. Try again.';

  @override
  String get pricingTitleLead => 'Stop rating.';

  @override
  String get pricingTitleAccent => 'Start speaking.';

  @override
  String get pricingSubtitle =>
      'No stars and no scores out of ten, free or Pro.';

  @override
  String get pricingYearlySaves => 'Yearly: save 30%';

  @override
  String get pricingBillingLabel => 'Billing period';

  @override
  String get pricingMonthly => 'Monthly';

  @override
  String get pricingYearly => 'Yearly';

  @override
  String get pricingPlanLabel => 'Plan';

  @override
  String get pricingPlanFree => 'Free';

  @override
  String get pricingTagFree => 'For finding your voice';

  @override
  String get pricingLeadFree =>
      'Everything you need to start talking about film.';

  @override
  String get pricingPerMonth => '/mo';

  @override
  String get pricingPerYear => '/yr';

  @override
  String get pricingBilledMonthly => 'billed every month';

  @override
  String get pricingBilledYearly => 'billed every year';

  @override
  String get pricingNoPayment => 'no payment needed';

  @override
  String get pricingPanelFreeTitle => 'BFilm Free';

  @override
  String get pricingFeatNoStars => 'No star ratings. You speak.';

  @override
  String get pricingFeatTaggedAds => 'Ads, each one tagged “Ad”';

  @override
  String get pricingFeatJoinChallenges => 'Join every challenge';

  @override
  String get pricingCtaFree => 'Keep using Free';

  @override
  String get pricingFinePrint =>
      'Prices in US dollars, before any sales tax. Plans renew at the price shown. Cancel any time before your next billing date.';

  @override
  String get profileTabStats => 'Stats';

  @override
  String profileStatsWeekTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You posted $count takes this week.',
      one: 'You posted 1 take this week.',
      zero: 'No takes this week.',
    );
    return '$_temp0';
  }

  @override
  String profileStatsWeekReactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reactions on them so far.',
      one: '1 reaction on it so far.',
      zero: 'No reactions on them yet.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsWeekEmpty => 'Post a take and see how people react.';

  @override
  String profileStatsLastWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count the week before.',
      one: '1 the week before.',
      zero: 'None the week before.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsTakesTitle => 'Your takes';

  @override
  String get profileStatsReactions => 'Reactions';

  @override
  String get profileStatsComments => 'Comments';

  @override
  String get profileStatsMostReacted => 'Your most reacted take';

  @override
  String profileStatsReactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reactions',
      one: '1 reaction',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsNoTakes =>
      'Your takes and how people react to them will show here.';

  @override
  String get profileStatsCollectionsTitle => 'Your collections';

  @override
  String get profileStatsCollections => 'Collections';

  @override
  String get profileStatsFilms => 'Films';

  @override
  String get profileStatsLikesAndSaves => 'Likes and saves';

  @override
  String get profileStatsTrendingTop =>
      'Most popular right now in your collections';

  @override
  String profileStatsAddsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count times this week',
      one: 'Added once this week',
    );
    return '$_temp0';
  }

  @override
  String profileStatsInCollection(String name) {
    return 'In $name';
  }

  @override
  String get profileStatsTrendingMore => 'Also trending in your collections';

  @override
  String get profileStatsTrendingNone =>
      'None of your collection films are popular this week.';

  @override
  String get profileStatsMostCollected => 'In the most of your collections';

  @override
  String profileStatsInCollections(int count) {
    return 'In $count of your collections';
  }

  @override
  String get profileStatsTopCollection => 'Your most liked collection';

  @override
  String profileStatsLikesSaves(int likes, int saves) {
    return '$likes likes, $saves saves';
  }

  @override
  String get profileStatsNoCollections =>
      'Make a collection to see which of its films are trending.';

  @override
  String get profileStatsInboxTitle => 'Inbox';

  @override
  String get profileStatsInboxBody =>
      'Who you talk to most, how fast you reply and which suggestions landed.';

  @override
  String get profileStatsInboxSoon => 'Not available yet.';

  @override
  String get profileStatsInboxRequest => 'Request early access';

  @override
  String get profileStatsInboxRequested =>
      'You\'re on the list. We\'ll tell you when it opens.';

  @override
  String get profileStatsLoadFailed => 'Couldn\'t load your stats.';

  @override
  String get profileStatsWatchingTitle => 'Watching';

  @override
  String get profileStatsWatched => 'Watched';

  @override
  String get profileStatsThisWeek => 'This week';

  @override
  String get profileStatsLast30Days => 'Last 30 days';

  @override
  String profileStatsWatchlistBalance(int watched, int waiting) {
    return '$watched watched, $waiting waiting on your watchlist';
  }

  @override
  String profileStatsWatchlistAddedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count films added to your watchlist this week.',
      one: '1 film added to your watchlist this week.',
      zero: 'Nothing added to your watchlist this week.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsLastWatched => 'Last watched';

  @override
  String profileStatsWatchedOn(String date) {
    return 'Watched $date';
  }

  @override
  String get profileStatsWaitingLongest => 'Waiting longest on your watchlist';

  @override
  String profileStatsAddedOn(String date) {
    return 'Added $date';
  }

  @override
  String get profileStatsNoWatching =>
      'Mark films as watched or add them to your watchlist to see this.';

  @override
  String get profileStatsBiggestCollection => 'Your biggest collection';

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
  String get homeWhatsNew => 'What film is on your mind?';

  @override
  String get challengeFriend => 'Challenge your friend';

  @override
  String get challengeRemindNote =>
      'Your friend gets a reminder every few days until they finish or say no.';

  @override
  String challengeFrom(String name) {
    return '$name challenged you to watch this.';
  }

  @override
  String get challengeNoReminders => 'No thanks';

  @override
  String get viewAsList => 'Show as a list';

  @override
  String get viewAsCalendar => 'Show as a calendar';

  @override
  String get calendarNothing => 'Nothing on this day.';

  @override
  String ageRatingNote(String code) {
    return 'Rated $code in the United States';
  }

  @override
  String get composerHelp => 'What are these?';

  @override
  String get composerHelpDiscussion => 'Start a talk about a film or a person.';

  @override
  String get composerHelpQuestion => 'Ask something you want answered.';

  @override
  String get composerHelpPoll => 'Give 2 to 4 choices and let people vote.';

  @override
  String get composerHelpScene => 'Talk about one scene, with its name.';

  @override
  String get sagaGroupHeroes => 'Superheroes';

  @override
  String get sagaGroupScifi => 'Science fiction and fantasy';

  @override
  String get sagaGroupAction => 'Action and adventure';

  @override
  String get sagaGroupDrama => 'Crime and drama';

  @override
  String get challengeNoFriends => 'None of your friends have joined yet.';

  @override
  String get challengeFriends => 'Friends';

  @override
  String get composerThink => 'What did you think?';

  @override
  String get composerSpoilers => 'Spoilers';

  @override
  String get listNewTitle => 'New list';

  @override
  String listStepOf(int step, int count) {
    return '$step of $count';
  }

  @override
  String get listAdd => 'Add';

  @override
  String get listAdded => 'Added';

  @override
  String get listStart => 'Add at least one film. Try “Batman”.';

  @override
  String get listYourName => 'Name your list';

  @override
  String get listDescription => 'Description (optional)';

  @override
  String get listCreateNow => 'Create';

  @override
  String unfollowConfirm(String name) {
    return 'Unfollow $name? You will no longer be friends.';
  }

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsPhoto => 'Photo';

  @override
  String get settingsName => 'Name';

  @override
  String get settingsCurrentPassword => 'Current password';

  @override
  String get settingsNewPassword => 'New password';

  @override
  String get settingsSetPassword => 'Not set';

  @override
  String get settingsWrongPassword => 'That is not your current password.';

  @override
  String get settingsNameTaken => 'This name is taken.';

  @override
  String get settingsNameRules =>
      'Use letters, numbers and . _ - without spaces.';

  @override
  String get settingsEmailTaken => 'Another account uses this email.';

  @override
  String get settingsPasswordFirst =>
      'Set a password first. Then you can change your email.';

  @override
  String get settingsPasswordNote => 'Your other devices will be signed out.';

  @override
  String get settingsTooMany => 'Too many tries. Wait an hour.';

  @override
  String get settingsSaved => 'Saved';

  @override
  String get randomOpen => 'See the film';

  @override
  String statsSeen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have watched $count films.',
      one: 'You have watched 1 film.',
    );
    return '$_temp0';
  }

  @override
  String statsHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'That is $count hours of cinema.',
      one: 'That is 1 hour of cinema.',
    );
    return '$_temp0';
  }

  @override
  String statsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more are waiting in To Watch.',
      one: '1 more is waiting in To Watch.',
    );
    return '$_temp0';
  }

  @override
  String statsKnown(int known, int total) {
    return 'Counted from $known of your $total films. The others count once you open their page.';
  }

  @override
  String get statsGenres => 'Genres';

  @override
  String get statsDirectors => 'Directors';

  @override
  String get statsDecades => 'Decades';

  @override
  String statsDecade(int decade) {
    return '${decade}s';
  }

  @override
  String get statsRecords => 'Records';

  @override
  String get statsLongest => 'Longest';

  @override
  String get statsShortest => 'Shortest';

  @override
  String get statsOldest => 'Oldest';

  @override
  String get statsNewest => 'Newest';

  @override
  String get statsPosts => 'Takes and lists';

  @override
  String get listReportTitle => 'Report this list';

  @override
  String get whoToFollow => 'Who to follow';

  @override
  String get followOn => 'Following';

  @override
  String get navLightMode => 'Light mode';

  @override
  String get navDarkMode => 'Dark mode';

  @override
  String get collectionsActors => 'Actors';

  @override
  String get collectionsStudios => 'Studios';

  @override
  String suggestionTitleFor(String title) {
    return 'Recommend $title';
  }

  @override
  String get suggestionChange => 'Change';

  @override
  String get suggestionFindFriend => 'Search friends';

  @override
  String get suggestionNoFriendFound => 'No friend by that name.';

  @override
  String filmTakeInvite(String title) {
    return 'What did you think of $title?';
  }

  @override
  String get filmYourTake => 'Your take';

  @override
  String get takeEditedMark => 'Edited';

  @override
  String get takeHistory => 'Edit history';

  @override
  String get takeHistoryNow => 'Now';

  @override
  String get takeHistoryNone => 'Earlier versions of this take were not kept.';

  @override
  String get takeHistoryFailed => 'Couldn’t load the history. Try again.';

  @override
  String get gamesSoon => 'Games are coming here';

  @override
  String get gamesSoonBody =>
      'Film games to play with your friends. Nothing to play yet.';

  @override
  String get statsCountries => 'Countries';

  @override
  String get statsMostDirectors => 'Most watched directors';

  @override
  String get statsActors => 'Most watched actors';

  @override
  String get statsSubgenres => 'Subgenres';

  @override
  String get statsFeelings => 'Your average experience';

  @override
  String get statsHabits => 'Viewing habits';

  @override
  String get statsHabitsNote => 'Films count on the day you mark them watched.';

  @override
  String get statsMonths => 'Months';

  @override
  String get statsYears => 'Years';

  @override
  String get statsStreak => 'Longest streak';

  @override
  String get statsRewatch => 'Rewatch rate';

  @override
  String get statsFavourite => 'Watched most';

  @override
  String get statsReading =>
      'Still reading details of your films. Look again in a minute.';

  @override
  String statsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String statsStreakNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days right now',
      one: '1 day right now',
    );
    return '$_temp0';
  }

  @override
  String statsFelt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'From $count films you rated',
      one: 'From 1 film you rated',
    );
    return '$_temp0';
  }

  @override
  String statsRewatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count films seen again',
      one: '1 film seen again',
      zero: 'No film seen twice yet',
    );
    return '$_temp0';
  }

  @override
  String get homePost => 'Post';

  @override
  String get homeSearchHint => 'Search films';

  @override
  String get homeThemeSwitch => 'Switch between light and dark';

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
      other: '$count replies',
      one: '1 reply',
      zero: 'Reply',
    );
    return '$_temp0';
  }

  @override
  String get homeAddWatchlist => 'Add To Watch';

  @override
  String get homeOnWatchlist => 'In To Watch';

  @override
  String get homePeopleTalking => 'People are talking';

  @override
  String get homeSpoilerShow => 'Show it';

  @override
  String homeKindOnFilm(String kind, String film) {
    return '$kind on $film';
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
  String get homeComposerPollHint => 'Ask a question';

  @override
  String homeComposerChoice(int number) {
    return 'Choice $number';
  }

  @override
  String get homeComposerAddChoice => 'Add a choice';

  @override
  String get homeComposerSpoilers => 'Contains spoilers';

  @override
  String get homeComposerNewList => 'Create a List';

  @override
  String get homeComposerCancel => 'Cancel';

  @override
  String get homeComposerPosting => 'Posting';

  @override
  String get linkGone => 'This page isn’t here anymore, or the link is wrong.';

  @override
  String get discussionWrite => 'Write a reply';

  @override
  String get discussionKeys =>
      'Keys: J and K move between replies, R answers, Esc leaves the reply box.';

  @override
  String get discussionLike => 'Like';

  @override
  String get discussionDislike => 'Dislike';

  @override
  String get discussionPhoto => 'Open photo';

  @override
  String get exploreFilterLists => 'Lists';

  @override
  String get exploreFilterEmpty => 'Nothing here yet.';

  @override
  String get exploreMoreFailed => 'Couldn\'t load older posts.';

  @override
  String get searchAllHint => 'Search films, cast, crew and cinephiles';

  @override
  String get searchTabFilms => 'Films';

  @override
  String get searchTabPeople => 'People';

  @override
  String get searchSeeAllPeople => 'See all people';

  @override
  String searchNoFilms(String query) {
    return 'No films found for “$query”';
  }

  @override
  String get authReasonReact => 'Sign in to like and vote';

  @override
  String get authReasonReply => 'Sign in to reply';

  @override
  String get authReasonSave => 'Sign in to save this for later';

  @override
  String get authReasonShare => 'Sign in to send this to a friend';

  @override
  String get authReasonReport => 'Sign in to report this';

  @override
  String get authReasonPost => 'Sign in to share your take';

  @override
  String get authReasonPeople => 'Sign in to see people\'s profiles';

  @override
  String get authProfilesTitle => 'Profiles are for members';

  @override
  String get authProfilesBody =>
      'Sign in to see what people watch, their lists and their takes.';

  @override
  String get authUsernameNotEmail =>
      'Everyone sees your username, so don\'t use your email address';

  @override
  String get guestIntroTitle => 'Read what people say about films';

  @override
  String get guestIntroBody =>
      'Reading is free and open. Join to reply, keep a watchlist and share your own takes.';

  @override
  String get homeSeeDiscussions => 'See what people discuss';

  @override
  String get notificationsEmptyHint =>
      'Nothing yet. When someone answers, mentions you or sends you a film, it shows up here.';

  @override
  String get profileFindFilm => 'Find a film to talk about';

  @override
  String get challengesShowAll => 'Show all challenges';

  @override
  String get exploreFilterTopics => 'Topics';

  @override
  String get exploreFilterDiscussions => 'Discussions';

  @override
  String get exploreTopicsAll => 'All topics';

  @override
  String get postKindTopic => 'Topic';

  @override
  String get composerTitle => 'Title';

  @override
  String get composerSubject => 'Search a film or crew member';

  @override
  String get composerSubjectOptional => 'Film or person (optional)';

  @override
  String get composerSceneFilm => 'Which film is the scene from?';

  @override
  String get composerSceneName => 'Name of the scene';

  @override
  String composerNothingFound(String query) {
    return 'Nothing found for “$query”';
  }

  @override
  String get composerMissingTitle => 'Add a title';

  @override
  String get composerRemoveSubject => 'Choose something else';

  @override
  String get composerRemovePhoto => 'Remove photo';

  @override
  String get createSubjectPhotoShort => 'Photo';

  @override
  String get jobDirector => 'Director';

  @override
  String get jobActor => 'Actor';

  @override
  String get jobWriter => 'Writer';

  @override
  String get jobProducer => 'Producer';

  @override
  String get jobCrew => 'Film crew';

  @override
  String get topicAboutPerson => 'About this person';

  @override
  String get composerDetails => 'Details';

  @override
  String get composerMissingDetails => 'Add details';

  @override
  String get composerMissingSubject =>
      'Choose a film or a person, or add a video';

  @override
  String get composerVideoChecking => 'Checking the video';

  @override
  String get composerVideoKind => 'Use an MP4, MOV or WebM video.';

  @override
  String get composerVideoTooLarge => 'Videos can be up to 50 MB.';

  @override
  String get composerVideoOpenFailed =>
      'Could not open your videos. Please try again.';

  @override
  String get composerVideoUnplayable =>
      'This video can\'t be played here, so others may not see it. Try an MP4.';

  @override
  String get composerRemoveVideo => 'Remove video';

  @override
  String get composerVideoUploading =>
      'Uploading your video. Keep this page open.';

  @override
  String get topicVideoFailed => 'This video could not be loaded.';

  @override
  String get topicVideoMute => 'Mute';

  @override
  String get topicVideoUnmute => 'Unmute';

  @override
  String get topicVideoExitFull => 'Leave full screen';

  @override
  String get searchTabCrew => 'Cast and crew';

  @override
  String get searchTabMembers => 'Members';

  @override
  String get searchRecent => 'Recent';

  @override
  String get searchClearRecent => 'Clear';

  @override
  String get searchBrowseFilms => 'Browse films';

  @override
  String get searchPopular => 'Most popular';

  @override
  String get searchByYear => 'By year';

  @override
  String get searchByGenre => 'By genre';

  @override
  String get searchByStreaming => 'By streaming service';

  @override
  String get searchByCountry => 'By country';

  @override
  String get searchByLanguage => 'By language';

  @override
  String searchSeeAll(String query) {
    return 'See all results for “$query”';
  }

  @override
  String get authYourAccount => 'Your account';

  @override
  String get authChooseUsername => 'Choose your username';

  @override
  String get authChooseUsernameBody =>
      'People see this name next to your takes.';

  @override
  String get authEmailHint => 'Enter your email address';

  @override
  String get authPasswordHint => 'Enter your password';

  @override
  String get authNewPasswordHint => 'Choose a password';

  @override
  String get authUsernameHint => 'For example noir_fan';

  @override
  String get authEmailTaken =>
      'This email already has an account. Sign in, or use another email.';

  @override
  String get authUsernameTaken =>
      'Someone already uses this name. Try another one.';

  @override
  String get authNext => 'Next';

  @override
  String get onboardingFaceTitle => 'Give your profile a face';

  @override
  String get onboardingFaceBody => 'Dress up your own bee, or upload a photo.';

  @override
  String get onboardingUploadPhoto => 'Upload a photo';

  @override
  String get onboardingUseBee => 'Make a bee instead';

  @override
  String get onboardingBeeMood => 'Expression';

  @override
  String get onboardingBeeSkin => 'Bee';

  @override
  String get onboardingBeeSurprise => 'Surprise me';

  @override
  String beeMoodName(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'open': 'Calm',
        'happy': 'Happy',
        'wink': 'Wink',
        'sleepy': 'Sleepy',
        'wide': 'Surprised',
        'love': 'In love',
        'starry': 'Starstruck',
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
        'ivory': 'Ivory',
        'honey': 'Honey',
        'rose': 'Pink',
        'coral': 'Coral',
        'mint': 'Mint',
        'sky': 'Blue',
        'lilac': 'Lilac',
        'gold': 'Gold',
        'other': '$skin',
      },
    );
    return '$_temp0';
  }

  @override
  String get onboardingBeeColor => 'Background';

  @override
  String get onboardingBeeProp => 'Outfit';

  @override
  String get onboardingGenresTitle => 'What do you love to watch?';

  @override
  String get onboardingGenresBody =>
      'Pick at least one. We use it to show films for your top 5.';

  @override
  String get onboardingFindFilm => 'Search any film';

  @override
  String get onboardingNoFilms => 'No film found. Check the spelling.';

  @override
  String get onboardingPeopleTitle => 'Find people to follow';

  @override
  String get onboardingPeopleBody =>
      'Their takes get the most hearts. You follow the people you pick.';

  @override
  String get onboardingRequested => 'Requested';

  @override
  String get onboardingPeopleEmpty =>
      'You are one of the first here. Add people later from their profile.';

  @override
  String get onboardingLoadFailed =>
      'Couldn\'t load this. Check your connection.';

  @override
  String get onboardingDoneTitle => 'You\'re in';

  @override
  String get onboardingDoneBody =>
      'There are two ways to talk about films here.';

  @override
  String get onboardingTakeName => 'Take';

  @override
  String get onboardingTakeBody => 'How one film made you feel.';

  @override
  String get onboardingTakeSample => 'I still think about that last shot.';

  @override
  String get onboardingTopicName => 'Topic';

  @override
  String get onboardingTopicBody =>
      'A question or a debate that others answer.';

  @override
  String get onboardingTopicSample =>
      'Which film would you watch again for the first time?';

  @override
  String get onboardingStart => 'Start exploring';

  @override
  String onboardingTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count takes',
      one: '1 take',
    );
    return '$_temp0';
  }

  @override
  String beePropName(String prop) {
    String _temp0 = intl.Intl.selectLogic(
      prop,
      {
        'none': 'Nothing',
        'glasses3d': '3D glasses',
        'shades': 'Sunglasses',
        'heartGlasses': 'Heart glasses',
        'patch': 'Eye patch',
        'beret': 'Beret',
        'crown': 'Crown',
        'wizardHat': 'Wizard hat',
        'cowboyHat': 'Cowboy hat',
        'topHat': 'Top hat',
        'partyHat': 'Party hat',
        'headphones': 'Headphones',
        'bowTie': 'Bow tie',
        'scarf': 'Scarf',
        'popcorn': 'Popcorn',
        'clapper': 'Clapperboard',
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
        'sunset': 'Sunset',
        'aurora': 'Northern lights',
        'ocean': 'Ocean',
        'candy': 'Candy',
        'neon': 'Neon',
        'lagoon': 'Lagoon',
        'sage': 'Sage',
        'night': 'Night blue',
        'velvet': 'Velvet red',
        'amber': 'Amber',
        'plum': 'Plum',
        'ink': 'Black',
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
        'g2': 'Adventure',
        'g3': 'Animation',
        'g33': 'Anime',
        'g31': 'Biography',
        'g4': 'Comedy',
        'g5': 'Crime',
        'g6': 'Documentary',
        'g7': 'Drama',
        'g8': 'Family',
        'g9': 'Fantasy',
        'g10': 'History',
        'g11': 'Horror',
        'g12': 'Music',
        'g32': 'Musical',
        'g13': 'Mystery',
        'g14': 'Romance',
        'g15': 'Science fiction',
        'g29': 'Sports',
        'g17': 'Thriller',
        'g18': 'War',
        'g19': 'Western',
        'other': '$fallback',
      },
    );
    return '$_temp0';
  }

  @override
  String get filmCast => 'Cast';

  @override
  String get filmCrew => 'Crew';

  @override
  String get filmWatchCountry => 'Services and prices in the United States.';

  @override
  String filmShowAll(int count) {
    return 'Show all $count';
  }

  @override
  String filmFeltBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get collectionsEdit => 'Edit';

  @override
  String collectionsFind(int count) {
    return 'Find in $count films';
  }

  @override
  String get collectionsWatchedEmpty => 'Films you have seen are kept here.';

  @override
  String get collectionsWatchlistEmpty =>
      'Save films here for the evenings you don’t know what to watch.';

  @override
  String get challengesLead =>
      'Sagas, actors, directors and studios to watch with friends.';

  @override
  String get challengeNew => 'New challenge';

  @override
  String get challengesFind => 'Search by film, actor, director, studio';

  @override
  String get challengesFilterJoined => 'Joined';

  @override
  String get challengesFilterMine => 'Made by you';

  @override
  String get challengesGroupInvites => 'You’re invited';

  @override
  String get challengesGroupPeople => 'From people';

  @override
  String get challengesPeopleEmpty =>
      'No public challenges to join yet. Make the first one.';

  @override
  String get challengesNothingJoined => 'Collections you join will be here.';

  @override
  String get challengesNothingMine =>
      'Pick a few films, give it a name and invite your friends.';

  @override
  String get challengesNothingDone => 'Collections you finish will be here.';

  @override
  String challengesNothingFound(String query) {
    return 'Nothing found for “$query”.';
  }

  @override
  String challengeNext(String title) {
    return 'Next: $title';
  }

  @override
  String challengeIncludes(String title) {
    return 'Includes $title';
  }

  @override
  String get challengeJoin => 'Join';

  @override
  String get challengeDecline => 'No thanks';

  @override
  String get challengeLeave => 'Leave challenge';

  @override
  String get challengeLeaveConfirm =>
      'Leave this challenge? Its films stay on your lists.';

  @override
  String get challengeInvite => 'Invite friends';

  @override
  String get challengeShare => 'Share';

  @override
  String get challengeMenu => 'More';

  @override
  String get challengeEdit => 'Edit challenge';

  @override
  String get challengeDelete => 'Delete challenge';

  @override
  String get challengeDeleteConfirm =>
      'Delete this challenge for everyone in it?';

  @override
  String get challengePrivate => 'Private';

  @override
  String get challengePublic => 'Public';

  @override
  String get challengeJoinNote =>
      'People in it will see which of its films you watch.';

  @override
  String get challengeFilms => 'Films';

  @override
  String get challengePeople => 'People';

  @override
  String get challengeActivity => 'Activity';

  @override
  String get challengesActivityTitle => 'In your collections';

  @override
  String get challengeActivityEmpty =>
      'When people join or watch a film, you’ll see it here.';

  @override
  String get challengeYou => 'You';

  @override
  String challengeEventJoined(String name) {
    return '$name joined';
  }

  @override
  String challengeEventWatched(String name, String film) {
    return '$name watched $film';
  }

  @override
  String challengeEventFinished(String name) {
    return '$name watched every film';
  }

  @override
  String get challengeYouJoined => 'You joined';

  @override
  String challengeYouWatched(String film) {
    return 'You watched $film';
  }

  @override
  String get challengeYouFinished => 'You watched every film';

  @override
  String challengeMark(String title) {
    return 'Mark $title as watched';
  }

  @override
  String challengeUnmark(String title) {
    return 'Mark $title as not watched';
  }

  @override
  String get challengeFailed => 'That didn’t work. Try again.';

  @override
  String get challengeFormName => 'Name';

  @override
  String get challengeFormNameHint => 'Scorsese in a month';

  @override
  String get challengeFormAbout => 'What it’s about (optional)';

  @override
  String get challengeFormAboutHint => 'Two films a week, then we argue';

  @override
  String get challengeFormWho => 'Who can join';

  @override
  String get challengeFormPublic => 'Anyone can find it and join.';

  @override
  String get challengeFormPrivate => 'Only friends you invite can see it.';

  @override
  String get challengeFormSearch => 'Search for a film to add';

  @override
  String get challengeFormNeedsName => 'Give it a name';

  @override
  String get challengeFormNeedsFilms => 'Add at least 2 films';

  @override
  String get challengeFormFull => '30 films is the most a challenge can hold';

  @override
  String challengeFormRemove(String title) {
    return 'Remove $title';
  }

  @override
  String get challengeFormCreate => 'Create challenge';

  @override
  String get challengeFormDiscard => 'Leave without saving?';

  @override
  String get chatChallengeShared => 'Shared a challenge';

  @override
  String get chatYouSharedChallenge => 'You shared a challenge';

  @override
  String get challengeSuggestPopular => 'Popular challenges';

  @override
  String challengeSuggestIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count challenges',
      one: 'In 1 challenge',
    );
    return '$_temp0';
  }

  @override
  String challengeSuggestMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Made $count challenges',
      one: 'Made 1 challenge',
    );
    return '$_temp0';
  }

  @override
  String get profileChangePhoto => 'Change photo';

  @override
  String get profileCoverLabel => 'Cover';

  @override
  String get profileAddCover => 'Add a cover';

  @override
  String get profileChangeCover => 'Change cover';

  @override
  String get profileBioLabel => 'Bio';

  @override
  String get profileBioPrompt => 'What do you love to watch?';

  @override
  String get profileTheirNoTakes => 'No takes yet.';

  @override
  String get profileTheirNoFilms => 'No films or lists here yet.';

  @override
  String get aboutNewHere => 'New Here?';

  @override
  String get aboutStory => 'Our Story';

  @override
  String get aboutPrivacy => 'Privacy';

  @override
  String get ourStoryTitle => 'Seven out of ten what?';

  @override
  String get ourStoryTenFeelings => 'Twelve feelings instead of ten points.';

  @override
  String get ourStoryTalk =>
      'We’re two guys who love cinema and talk about films way too much. The credits roll, the lights come up, and we’re already arguing about the last scene. We argue on the way out, on the way home, and in messages the next day.';

  @override
  String get ourStoryNumber =>
      'Then one of us would open an app to say what he thought, and the app would ask for a number. Seven? Eight? A film could keep us awake all night and still end up with the same score as one we’d forgotten by Tuesday.';

  @override
  String get ourStoryScore =>
      'A score tells you how much. It never tells you what.';

  @override
  String get ourStoryQuestion =>
      'So we started asking each other a different question. Not “how good was it?” but “what did it do to you?” It broke my heart. It blew my mind. I laughed, then felt bad for laughing. Those were answers we could talk about for hours.';

  @override
  String get ourStoryPlace =>
      'We wanted a place for that conversation. Somewhere cinephiles can share what they felt, stand by their takes, discover films through people, challenge each other, and connect over the one thing we all love: cinema.';

  @override
  String get ourStoryBuilt =>
      'We couldn’t find it, so we built it. Not to change how people watch movies, but to change how we share the experience.';

  @override
  String get ourStoryBeeTitle => 'Why a bee?';

  @override
  String get ourStoryBee =>
      'A bee goes out, finds something good, and comes back to tell the others where it is. We do the same with films.';

  @override
  String get ourStoryEnd => 'Less rating.\nMore feeling.\nMore cinema.';

  @override
  String get ourStorySigned => 'The two of us, BFilm';

  @override
  String get guideTitle => 'You just watched a film. Now what?';

  @override
  String get guideLead =>
      'BFilm is a place to talk about films without giving them a score. This is how it goes, from the end credits to the group chat. The frames work, so try them.';

  @override
  String get guideFeelTitle => 'Say how it felt';

  @override
  String get guideFeel =>
      'There are twelve feelings, from “Loved It” to “Boring”. Pick up to three. Every film’s page shows what it did to other people.';

  @override
  String get guideTakeTitle => 'Write a take';

  @override
  String get guideTake =>
      'A take is what you think of one film, in a line or a whole page. Mark your spoilers, and nobody reads them by accident.';

  @override
  String get guideTakeSample =>
      'I knew how it ended and I still held my breath.';

  @override
  String get guideTopicTitle => 'Open a topic';

  @override
  String get guideTopic =>
      'A topic starts a conversation: a question, a debate, a poll or a single scene. It can be about a film or about someone who makes them.';

  @override
  String get guideTopicSample =>
      'Which film did you only understand the second time?';

  @override
  String get guideTopTitle => 'Choose your top 5';

  @override
  String get guideTop =>
      'Everyone who opens your profile sees your five favourites first. You pick them in Collections, where Watched, your Watchlist and your lists are too.';

  @override
  String get guideRaceTitle => 'Race your friends';

  @override
  String get guideRace =>
      'Make a challenge from 2 to 30 films and invite your friends. Everyone moves along the strip with each film they watch.';

  @override
  String get guideRaceNext => 'Watch one more film';

  @override
  String get guideRaceAgain => 'Start again';

  @override
  String get guideChatTitle => 'Talk it over';

  @override
  String get guideChat =>
      'Chat with a friend or a group, and send them a take, a list or a challenge.';

  @override
  String get guideChatOne => 'Just finished it. I have questions.';

  @override
  String get guideChatTwo => 'Finally! Start with the ending.';

  @override
  String get guideChatThree => 'Give me an hour to recover.';

  @override
  String get guideEndGuest =>
      'Reading is open to everyone. To post, answer and chat, create a free account.';

  @override
  String get guideEnd => 'That’s all of it. The rest is films.';

  @override
  String get privacyTitle => 'Your privacy';

  @override
  String get privacyLead =>
      'What you post is public. What you chat stays between you and the people in the chat. BFilm has no ads and no analytics, and we don’t sell your data.';

  @override
  String get privacyWho => 'Who can see what';

  @override
  String get privacyEveryone => 'Everyone';

  @override
  String get privacyEveryoneNote => 'Even without an account';

  @override
  String get privacyEveryoneSees =>
      'Your takes and topics\nYour comments\nYour lists\nYour name and photo beside them';

  @override
  String get privacyMembers => 'Members';

  @override
  String get privacyMembersNote => 'Anyone signed in to BFilm';

  @override
  String get privacyMembersSee =>
      'Your cover, bio and top 5\nWhat you watched and your watchlist\nPublic challenges you’re in and how far you are\nHow many days in a row your popcorn bucket is filled, unless you hide it';

  @override
  String get privacyChosen => 'People you choose';

  @override
  String get privacyChosenNote => 'Friends and people you invite';

  @override
  String get privacyChosenSee =>
      'Your chats, and what you send in them\nPrivate challenges, for the people in them';

  @override
  String get privacyOnlyYou => 'Only you';

  @override
  String get privacyOnlyYouNote => 'Not shown to anyone else';

  @override
  String get privacyOnlyYouSees =>
      'Your email address\nThe posts and lists you saved';

  @override
  String get privacyKeep => 'What we keep';

  @override
  String get privacyKeepAccount =>
      'Your account: your email, your username and your password. The password is stored scrambled, so we can’t read it. If you sign in with Google, we receive your email, your first name and an ID that recognises you next time.';

  @override
  String get privacyKeepAdded =>
      'What you add: your photos and bio, your films, feelings, takes, topics, comments, lists and challenges, who your friends are, and what you save.';

  @override
  String get privacyKeepChats =>
      'Your chats are stored on our server, so that you find them on every device. They are not end-to-end encrypted. In a direct chat, the other person can see when you last read it.';

  @override
  String get privacyHelpers => 'Who helps us run BFilm';

  @override
  String get privacyHelpersLead =>
      'These companies do one job each. When your device talks to one of them directly, it sees your IP address, as any website does.';

  @override
  String get privacyRender => 'Runs our server and our database.';

  @override
  String get privacySupabase => 'Stores the photos and videos people upload.';

  @override
  String get privacyGoogle =>
      'Shows its button on the sign-in page, and signs you in if you choose it.';

  @override
  String get privacyYoutube => 'Plays the trailers.';

  @override
  String get privacyPosters =>
      'Send the film posters and the photos of actors and directors.';

  @override
  String get privacyTranslate =>
      'Delivers the website to your browser. Passes the app’s requests to our server, and translates a post when you ask for it. The translator receives the text of the post, not your name. When you sign up or sign in, it checks that you are a person, using technical details of your browser and your internet address.';

  @override
  String get privacyDevice => 'What stays on your device';

  @override
  String get privacyDeviceBody =>
      'BFilm remembers there that you’re signed in, your theme and language, whether spoilers show, whether to remind you in the evening, your recent searches, and which friends’ stories you’ve seen. None of it is used to follow you on other websites.';

  @override
  String get privacyDelete => 'Changing and deleting';

  @override
  String get privacyDeleteBody =>
      'You can edit or delete your takes, topics, comments, lists, challenges and messages, and change your profile, whenever you like. A message you delete is erased for everyone in the chat.';

  @override
  String get privacyDeleteAccount =>
      'There is no button yet to delete your whole account.';

  @override
  String privacyContact(String email) {
    return 'Write to $email';
  }

  @override
  String get privacyChanges => 'If this changes';

  @override
  String get privacyChangesBody =>
      'When BFilm starts to collect or share something new, we will say so on this page.';

  @override
  String privacyChanged(String date) {
    return 'Last changed on $date';
  }

  @override
  String get coverChoose => 'Choose a cover';

  @override
  String get coverUpload => 'Use your own photo';

  @override
  String get coverGradients => 'Gradients';

  @override
  String get coverColors => 'Plain colours';

  @override
  String get coverRemove => 'Remove cover';

  @override
  String coverColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(
      color,
      {
        'sand': 'Sand',
        'peach': 'Peach',
        'honey': 'Honey',
        'sage': 'Sage',
        'sky': 'Sky blue',
        'lilac': 'Lilac',
        'brick': 'Brick red',
        'forest': 'Forest green',
        'navy': 'Navy blue',
        'graphite': 'Graphite',
        'other': '$color',
      },
    );
    return '$_temp0';
  }

  @override
  String get spoilerAlert => 'Spoiler alert';

  @override
  String get exploreFilter => 'Filter';

  @override
  String get exploreFilterHint => 'Film, actor or crew member';

  @override
  String get exploreFilterDone => 'Done';

  @override
  String get jobCinematographer => 'Cinematographer';

  @override
  String get jobComposer => 'Composer';

  @override
  String get jobEditor => 'Editor';

  @override
  String exploreFilterClear(String name) {
    return 'Stop filtering by $name';
  }

  @override
  String exploreFilterNothing(String name) {
    return 'Nothing about $name yet.';
  }

  @override
  String get exploreFilterShowAll => 'Show everything';

  @override
  String get spoilersShow => 'Show spoilers';

  @override
  String get spoilersShowNote => 'Posts with spoilers open without a warning.';

  @override
  String get postSheetTakeBody => 'Pick a film and say how it felt';

  @override
  String get postSheetTopic => 'Topic';

  @override
  String get postSheetTopicBody =>
      'Ask something, start a discussion or a poll';

  @override
  String get postSheetList => 'List';

  @override
  String get postSheetListBody => 'Films that belong together';

  @override
  String get postSheetChallenge => 'Challenge';

  @override
  String get postSheetChallengeBody => 'Watch a set of films with friends';

  @override
  String get composerPageTitle => 'New post';

  @override
  String get shelfPopular => 'Popular Films';

  @override
  String get shelfFriends => 'With Friends';

  @override
  String get shelfSoon => 'Upcoming';

  @override
  String shelfFriendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends',
      one: '1 friend',
    );
    return '$_temp0';
  }

  @override
  String get shelfFriendsEmpty =>
      'Films your friends watch and save show up here.';

  @override
  String get shelfFindFriends => 'Find friends';

  @override
  String get shelfNext => 'More films';

  @override
  String get shelfBack => 'Previous films';

  @override
  String get activityTab => 'Activity';

  @override
  String get activityToday => 'Today';

  @override
  String activityShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You both watched $count films',
      one: 'You both watched 1 film',
    );
    return '$_temp0';
  }

  @override
  String get activitySeenToo => 'You too';

  @override
  String activityWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Watched $count films',
      one: 'Watched',
    );
    return '$_temp0';
  }

  @override
  String get activityWatchlist => 'Wants to watch';

  @override
  String get activityTopFive => 'Added to the five faves';

  @override
  String get activityPosted => 'Posted';

  @override
  String activityReplied(String name) {
    return 'Replied to $name';
  }

  @override
  String get activityRepliedYours => 'Replied to you';

  @override
  String get activityRepliedOwn => 'Replied under own post';

  @override
  String activityLiked(String name) {
    return 'Liked a post by $name';
  }

  @override
  String get activityLikedYours => 'Liked your post';

  @override
  String get activityListMade => 'Made a list';

  @override
  String activityListReplied(String name) {
    return 'Commented on a list by $name';
  }

  @override
  String get activityListRepliedYours => 'Commented on your list';

  @override
  String get activityListRepliedOwn => 'Commented on own list';

  @override
  String activityListLiked(String name) {
    return 'Liked a list by $name';
  }

  @override
  String get activityListLikedYours => 'Liked your list';

  @override
  String get activityOwnNote =>
      'This is what your friends see on your profile. Nobody else does.';

  @override
  String activityEmpty(String name) {
    return 'Nothing yet. What $name watches, writes and likes will show up here.';
  }

  @override
  String get activityEmptyOwn =>
      'Nothing yet. What you watch, write and like shows up here for your friends.';

  @override
  String get activityOlder => 'Show older';

  @override
  String get translateAll => 'Translate all';

  @override
  String get translateAllHint => 'Translate the post and every reply';

  @override
  String get translateAllBusy => 'Translating…';

  @override
  String get translateNothing => 'All of this is already in your language.';

  @override
  String get translatePartly => 'Some of this couldn\'t be translated.';

  @override
  String get tourPick =>
      'Bzzz! I\'m the BFilm bee. Which language shall we chat in? Choose, and I\'ll pretend I was born speaking it.';

  @override
  String get tourWelcome => 'Welcome, honoured first users!';

  @override
  String get tourAbout =>
      'BFilm is a home for people who love films: say what you think, see what friends felt, keep your lists and find tonight\'s movie. We are so happy you\'re the very first to try it. I even polished my antennae.';

  @override
  String get tourStart => 'Start the tour';

  @override
  String get tourNext => 'Next';

  @override
  String get tourBack => 'Back';

  @override
  String get tourMore => 'Tell me more';

  @override
  String get tourSkip => 'Skip to the questions';

  @override
  String get tourSkipAll => 'Close the tour';

  @override
  String get tourReplay => 'Take the tour';

  @override
  String get tourComposeSay =>
      'This line is where stories begin. Tap it and tell the world what you thought of a film.';

  @override
  String get tourComposeMore =>
      'A take, a question, a poll, even a video. Spoilers stay blurred until someone dares to tap. I once spoiled an ending. They still don\'t talk to me.';

  @override
  String get tourSearchSay =>
      'Lost a film? Search here: films, crew and members, all in one place.';

  @override
  String get tourSearchMore =>
      'Press the / key and I\'ll jump straight to it. Faster than me chasing a picnic.';

  @override
  String get tourFilmsSay =>
      'These posters are a door each. Behind it: the story, the cast, where to watch and the trailer.';

  @override
  String get tourFilmsMore =>
      'On a film\'s page you can pick up to 3 feelings. “Hungry” is not one. I asked.';

  @override
  String get tourInboxSay => 'Your chats live here, one to one or in groups.';

  @override
  String get tourInboxMore =>
      'Send a film straight into a chat. “You HAVE to see this” finally has a button.';

  @override
  String get tourListsSay =>
      'Your profile: your favorite films, what you watched, what you\'ll watch and your own lists.';

  @override
  String get tourListsMore =>
      'Can\'t decide tonight? Pick at random from your watchlist and blame me.';

  @override
  String get tourChallengesSay =>
      'Challenges: finish a whole film saga, one film at a time.';

  @override
  String get tourChallengesMore =>
      'Dare a friend. They get a card, then reminders. Popcorn not included. I ate it.';

  @override
  String get tourBellSay =>
      'The bell tells you who answered, who mentioned you and who wants to be friends.';

  @override
  String get tourBellMore =>
      'A red number means someone has thoughts about your thoughts.';

  @override
  String get tourPostSay =>
      'In a hurry? This button opens the composer from any page.';

  @override
  String get tourPostMore =>
      'Write it while it\'s hot. Unlike honey, opinions go stale.';

  @override
  String get tourThemeSay =>
      'Night owl or early bee? This switches light and dark.';

  @override
  String get tourThemeMore =>
      'Dark for the cinema, light for pretending you\'re working.';

  @override
  String get tourProfileSay => 'And this is you: takes, stats and your cover.';

  @override
  String get tourProfileMore =>
      'Changed your mind about a film? Edit your take. I never have to. I\'m always right.';

  @override
  String get tourAskTrip => 'Before I buzz off: how was the journey?';

  @override
  String get tourAskBetter =>
      'What should we improve? Honesty only, I have a stinger.';

  @override
  String get tourAskHint => 'Confusing, missing, ugly, lovely…';

  @override
  String get tourAskFriend => 'Last one: would you invite a friend?';

  @override
  String get tourYes => 'Yes';

  @override
  String get tourMaybe => 'Maybe';

  @override
  String get tourNotYet => 'Not yet';

  @override
  String get tourSend => 'Send';

  @override
  String get tourBye =>
      'Thank you! You were wonderful company. The app is yours now. If you miss me, tap the little bee. Bzz-bye!';

  @override
  String get tourCopy => 'Copy my answers';

  @override
  String get tourCopied =>
      'Copied! Paste it in a message to whoever invited you.';

  @override
  String get tourStay => 'Stay in the app';

  @override
  String get tourExploreSay =>
      'This is Explore, the town square. All, Takes, Topics and Lists: pick your flavour.';

  @override
  String get tourExploreMore =>
      'Takes are opinions on films, Topics are conversations, Lists are films someone stacked with love. The filter narrows it all down.';

  @override
  String get tourWatchTask =>
      'Your first quest! Find any film with the search bar, open it and press “To watch”. I\'ll wait. I have snacks.';

  @override
  String get tourWatchHint =>
      'Click the search bar, type a title such as Matrix, pick the film, then press the clock button.';

  @override
  String get tourWatchDone =>
      'Look at you! It\'s saved. It waits in Collections, under To watch, until movie night.';

  @override
  String get tourOpenTask =>
      'Quest two: open Collections, on the left. Heroes this way.';

  @override
  String get tourOpenHint => 'It\'s the little stack of cards. Hard to miss.';

  @override
  String get tourOpenDone => 'You found the arena. Sagas, sorted by kind.';

  @override
  String get tourJoinTask =>
      'Quest three: pick a saga you like and press Join.';

  @override
  String get tourJoinHint =>
      'Open a card, then press the Join button. Its films drop into your watchlist by themselves.';

  @override
  String get tourJoinDone =>
      'You\'re in! Every film of that saga is now on your To watch list.';

  @override
  String get tourPretendTask =>
      'Now let\'s pretend you watched one. Tick the little circle on a film.';

  @override
  String get tourPretendHint =>
      'It really marks the film on your account. Tick it again, or press Undo, to take it back.';

  @override
  String get tourPretendDone =>
      'Boom! It moved to Watched, and your face just walked forward on the film strip.';

  @override
  String get tourTrackSay =>
      'This strip is the race. Each face stands at the number of films watched, so you see who\'s ahead.';

  @override
  String get tourTrackMore =>
      'Finish every film and you\'ve won. Lose and… well, there is popcorn.';

  @override
  String tourFriendTask(String name) {
    return 'Last quest: follow someone. Search for $name, open the profile and press Follow.';
  }

  @override
  String tourFriendHint(String name) {
    return 'Type $name in the search bar, pick the member, then press Follow.';
  }

  @override
  String tourFriendDone(String name) {
    return 'Followed! $name will be thrilled. Probably. I\'d be.';
  }

  @override
  String get tourSkipTask => 'Skip this task';

  @override
  String get tourHide => 'Hide';

  @override
  String get tourGuest =>
      'Some quests need an account. Create one and call me back to play them all.';

  @override
  String get tourSendNote =>
      'Your answers go to the BFilm team, with your username if you\'re signed in.';

  @override
  String get tourSent => 'Your answers reached the team. ✓';

  @override
  String get tourSendFailed =>
      'I couldn\'t send your answers. Try again, or copy them and send them to whoever invited you.';

  @override
  String get tourRetry => 'Try again';

  @override
  String get privacyKeepReview =>
      'A review of the guided tour, if you send one: your answers and language, with your account if you\'re signed in. Only the BFilm team reads it.';

  @override
  String get randomPick => 'Pick a film for me';

  @override
  String get randomHint => 'Hold, move, and let go to pick';

  @override
  String get randomClose => 'Close';

  @override
  String get exploreFilterPopular => 'Popular';

  @override
  String get shelfThisWeek => 'This Week';

  @override
  String get shelfThisMonth => 'This Month';

  @override
  String get sideHide => 'Hide';

  @override
  String get sideShow => 'Show';

  @override
  String get favoritesFind => 'Search a film to add';

  @override
  String get challengePickTitle => 'What will you watch together?';

  @override
  String challengePickNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continue with $count collections',
      one: 'Continue with 1 collection',
      zero: 'Choose a collection',
    );
    return '$_temp0';
  }

  @override
  String get filmLogRewatch => 'Log a rewatch';

  @override
  String get filmWatchHistory => 'Watch history';

  @override
  String get filmRemoveWatched => 'Remove from watched';

  @override
  String get filmRewatchLogged => 'Rewatch logged';

  @override
  String filmLastWatched(String date) {
    return 'Last watched $date';
  }

  @override
  String get filmFirstWatch => 'First watch';

  @override
  String get filmRewatch => 'Rewatch';

  @override
  String get authForgotTitle => 'Forgot your password?';

  @override
  String get authForgotBody =>
      'Enter your email. We’ll send you a code to choose a new one.';

  @override
  String get authForgotSend => 'Send code';

  @override
  String get authCodeTitle => 'Check your email';

  @override
  String authCodeBody(String email) {
    return 'If $email has a BFilm account, a 6-digit code is on its way. It works for 15 minutes. Look in spam too.';
  }

  @override
  String get authCodeLabel => '6-digit code';

  @override
  String get authCodeWrong => 'That code is wrong or has expired.';

  @override
  String get authCodeAgain => 'Send a new code';

  @override
  String authCodeAgainIn(int seconds) {
    return 'Send a new code in ${seconds}s';
  }

  @override
  String get authNewPasswordTitle => 'Choose a new password';

  @override
  String get authNewPasswordBody =>
      'You’ll be signed in here and signed out on your other devices.';

  @override
  String get authNewPasswordSave => 'Save and sign in';

  @override
  String get authNewPasswordDone => 'Password changed';

  @override
  String get authResetUnavailable =>
      'Password reset isn’t available right now. Try again later.';

  @override
  String get authResetTooMany =>
      'Too many tries. Wait a while, then try again.';

  @override
  String get collectionWatchAll => 'Watch them all.';

  @override
  String filmYourTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your takes',
      one: 'Your take',
    );
    return '$_temp0';
  }

  @override
  String get filmOtherTakes => 'Other takes';

  @override
  String get takeWriteAgain => 'Something else to say?';

  @override
  String get takeMissingFeeling => 'Choose a feeling first';

  @override
  String takeEditLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more hours',
      one: '1 more hour',
    );
    return 'You can edit it for $_temp0';
  }

  @override
  String takeEditLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more minutes',
      one: '1 more minute',
    );
    return 'You can edit it for $_temp0';
  }

  @override
  String get takeEditClosed =>
      'A take can be edited for 24 hours. You can still archive or delete it.';

  @override
  String get takeActionArchive => 'Archive';

  @override
  String get takeActionUnarchive => 'Bring back';

  @override
  String get takeArchived => 'Archived. Only you see it now.';

  @override
  String get takeBroughtBack => 'Everyone can see it again.';

  @override
  String get takeArchiveFailed => 'That didn’t work. Try again.';

  @override
  String takesArchived(int count) {
    return '$count archived';
  }

  @override
  String get takesArchivedNote => 'Only you see these.';

  @override
  String get filmNoStory => 'No description yet.';

  @override
  String get streakTitle => 'Popcorn Bucket';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String streakInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days in a row',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String streakRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String streakDayNumber(int count) {
    return 'Day $count';
  }

  @override
  String get streakSpilled => 'Your popcorn spilled.';

  @override
  String streakSpilledBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You kept it for $count days.',
      one: 'You kept it for 1 day.',
    );
    return '$_temp0 Start filling again today.';
  }

  @override
  String get streakEmpty => 'Your bucket is empty.';

  @override
  String get streakEmptyBody =>
      'Do one small thing today and it starts to fill.';

  @override
  String get streakAtRisk => 'Your popcorn is about to spill.';

  @override
  String streakAtRiskBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'One small thing before midnight saves your $count days.',
      one: 'One small thing before midnight saves your first day.',
    );
    return '$_temp0';
  }

  @override
  String get streakNotYet => 'Do one small thing today to keep it.';

  @override
  String get streakFull => 'Your bucket is full!';

  @override
  String streakMoreShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more days to a full bucket',
      one: '1 more day to a full bucket',
    );
    return '$_temp0';
  }

  @override
  String get streakSafe => 'Filled for today';

  @override
  String get streakReact => 'React';

  @override
  String get streakReactBody => 'to a take or a film';

  @override
  String get streakComment => 'Comment';

  @override
  String get streakCommentBody => 'on a discussion';

  @override
  String get streakLog => 'Log a film';

  @override
  String get streakLogBody => 'you watched';

  @override
  String get streakSavePicture => 'Save picture';

  @override
  String streakShareText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I’ve kept my popcorn bucket filled for $count days on BFilm.',
      one: 'I’ve kept my popcorn bucket filled for 1 day on BFilm.',
    );
    return '$_temp0';
  }

  @override
  String get streakOnProfile => 'Show it next to your name';

  @override
  String get streakRemind => 'Remind me at 8 p.m.';

  @override
  String get streakRemindWeb => 'Works while BFilm is open in your browser';

  @override
  String get streakRemindOff =>
      'Notifications are off for BFilm. Allow them in your settings first.';

  @override
  String get guideStreakTitle => 'Show up every day';

  @override
  String get guideStreak =>
      'React, comment or log a film. One small thing a day keeps your popcorn bucket filled.';

  @override
  String get guideStreakTry => 'Tap it to add a day';

  @override
  String get privacyKeepStreak =>
      'Your popcorn bucket: the days on which you reacted, commented, posted or logged a film, and how far your clock is from world time, so that a day ends at your midnight.';

  @override
  String noticeOnePerson(String name) {
    return '$name';
  }

  @override
  String noticeTwoPeople(String one, String two) {
    return '$one and $two';
  }

  @override
  String noticeManyPeople(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count others',
      one: '1 other',
    );
    return '$name and $_temp0';
  }

  @override
  String noticeBothSeen(String film) {
    return 'You\'ve both seen $film.';
  }

  @override
  String get noticeFriendsNow =>
      'You\'re friends now. Break the ice with a film.';

  @override
  String noticePicked(String name, String film) {
    return '$name picked $film for you';
  }

  @override
  String noticeSentTake(String name, String film) {
    return '$name sent you a take on $film';
  }

  @override
  String noticeWatchedYours(String name, String film) {
    return '$name watched $film because of you';
  }

  @override
  String noticeTheyFelt(String feeling) {
    return 'They felt: $feeling';
  }

  @override
  String noticeSaving(String name) {
    return '$name is saving your pick for later';
  }

  @override
  String noticeOnTheirList(String film) {
    return '$film is on their To Watch.';
  }

  @override
  String noticeWroteAbout(String name, String film) {
    return '$name wrote about $film';
  }

  @override
  String get noticeDoYouAgree => 'You\'ve seen it too. Do you agree?';

  @override
  String noticeMadeList(String name, String list) {
    return '$name made a list: $list';
  }

  @override
  String noticeListSeen(String films, int seen) {
    return '$films. You\'ve seen $seen.';
  }

  @override
  String noticeOpinion(String name) {
    return '$name wants your opinion';
  }

  @override
  String noticeAnsweredTake(int count, String who, String film) {
    return '$who answered your take on $film';
  }

  @override
  String noticeAnsweredPost(int count, String who) {
    return '$who answered your post';
  }

  @override
  String noticeChangedMind(String name, String film) {
    return 'You changed $name\'s mind about $film';
  }

  @override
  String noticeFairPoint(String name) {
    return '$name disagrees, but calls it fair';
  }

  @override
  String noticeReplied(String name) {
    return '$name replied to you';
  }

  @override
  String noticeMentioned(String name) {
    return '$name mentioned you';
  }

  @override
  String noticeMentionedIn(String name, String list) {
    return '$name mentioned you in $list';
  }

  @override
  String noticeLikedTake(int count, String who, String film) {
    return '$who liked your take on $film';
  }

  @override
  String noticeLikedPost(int count, String who) {
    return '$who liked your post';
  }

  @override
  String noticeLikedComment(int count, String who) {
    return '$who liked your comment';
  }

  @override
  String noticeLikedList(int count, String who, String list) {
    return '$who liked $list';
  }

  @override
  String noticeListComment(int count, String who, String list) {
    return '$who commented on $list';
  }

  @override
  String get noticeFirstAnswer => 'Your question got its first answer';

  @override
  String get noticeTopicBusy => 'Your topic has people talking';

  @override
  String noticeAnswersToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count answers today',
      one: '1 answer today',
    );
    return '$_temp0';
  }

  @override
  String noticePollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people voted in your poll',
      one: '1 person voted in your poll',
    );
    return '$_temp0';
  }

  @override
  String noticeLeads(String option, int percent) {
    return '$option leads with $percent%';
  }

  @override
  String noticeTakeSaves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people saved your post',
      one: '1 person saved your post',
    );
    return '$_temp0';
  }

  @override
  String noticeListSaves(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people saved $list',
      one: '1 person saved $list',
    );
    return '$_temp0';
  }

  @override
  String get noticeComeBack => 'They want to come back to it.';

  @override
  String get noticeNextFromYou => 'Their next film may come from you.';

  @override
  String noticeTakeTop(String film) {
    return 'Your take is number one on $film';
  }

  @override
  String get noticeMostLiked => 'Readers like it most.';

  @override
  String noticeFeltSame(String name, String film) {
    return '$name felt the same about $film';
  }

  @override
  String noticeBothSaid(String feeling) {
    return 'You both said $feeling.';
  }

  @override
  String noticeYouLoved(String film, String name) {
    return 'You loved $film. $name didn\'t.';
  }

  @override
  String noticeTheyLoved(String name, String film) {
    return '$name loved $film. You didn\'t.';
  }

  @override
  String get noticeExplain => 'One of you has to explain.';

  @override
  String noticeJustWatched(String name, String film) {
    return '$name just watched $film';
  }

  @override
  String get noticeAskThem => 'You\'ve seen it. Ask what they thought.';

  @override
  String noticeFriendsWatched(int count, String film) {
    return '$count friends watched $film this week';
  }

  @override
  String get noticeNotYou => 'You\'re the one who hasn\'t.';

  @override
  String noticeWatchedFromList(String name, String film) {
    return '$name watched $film, from your To Watch';
  }

  @override
  String noticeFilmMatch(String who, String film) {
    return 'You and $who both want to see $film';
  }

  @override
  String get noticeMovieNight => 'Movie night?';

  @override
  String noticeFilmBusy(String film) {
    return 'People are talking about $film';
  }

  @override
  String noticeLastHour(int count) {
    return '$count answers in the last hour';
  }

  @override
  String noticeChallenge(String name, String title) {
    return '$name challenges you: $title';
  }

  @override
  String noticeWaiting(String name) {
    return '$name is waiting for you';
  }

  @override
  String noticeTookChallenge(String name) {
    return '$name took your challenge';
  }

  @override
  String noticePassed(String name) {
    return '$name just passed you';
  }

  @override
  String get noticeOneLeft => 'One film left';

  @override
  String noticeFinishWith(String title, String film) {
    return 'Finish $title with $film.';
  }

  @override
  String noticeFinished(String name, String title) {
    return '$name finished $title';
  }

  @override
  String noticeToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count films to go.',
      one: 'You have 1 film to go.',
    );
    return '$_temp0';
  }

  @override
  String get noticeLastOne => 'Everyone has finished but you';

  @override
  String noticeKeepSeat(String title) {
    return '$title. They\'re keeping your seat.';
  }

  @override
  String noticeYouFinished(String title) {
    return 'You finished $title';
  }

  @override
  String get noticeBucketFull => 'Your bucket is full!';

  @override
  String noticeShowOff(int count) {
    return '$count days in a row. Show it off.';
  }

  @override
  String noticeWhy(String feeling) {
    return 'You said $feeling. Why?';
  }

  @override
  String noticeStillFresh(String film) {
    return '$film is still fresh.';
  }

  @override
  String noticeWaits(String film) {
    return '$film is still waiting for you';
  }

  @override
  String noticeWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: 'a week',
    );
    return 'On your To Watch for $_temp0.';
  }

  @override
  String noticeOnService(String film, String service) {
    return '$film is on $service now';
  }

  @override
  String get noticeItsOnYours => 'It\'s on your To Watch.';

  @override
  String noticeOut(String film) {
    return '$film is out';
  }

  @override
  String get noticeWaitedFor => 'You\'ve been waiting for it.';

  @override
  String noticeYearAgo(String film) {
    return 'A year ago you watched $film';
  }

  @override
  String noticeStillTrue(String feeling) {
    return 'You said $feeling. Still true?';
  }

  @override
  String get noticeSeeAgain => 'Time to see it again?';

  @override
  String noticeFilmCount(int count) {
    return 'That\'s $count films';
  }

  @override
  String noticeNumberWas(int count, String film) {
    return 'Number $count was $film.';
  }

  @override
  String noticeTopThree(int rank) {
    return 'You were number $rank last week';
  }

  @override
  String get noticeAmongLiked => 'Your takes were among the most liked.';

  @override
  String get noticeWeek => 'Your week in films';

  @override
  String noticeWeekMostly(String films, String feeling) {
    return '$films, mostly $feeling.';
  }

  @override
  String noticeClosest(String name) {
    return 'Closest to you: $name.';
  }

  @override
  String noticeFriendsAway(int count) {
    return 'Your friends watched $count films';
  }

  @override
  String get noticeWhileAway => 'While you were away.';

  @override
  String noticeCameUp(String film, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      two: 'twice',
    );
    return '$film came up $_temp0.';
  }

  @override
  String get noticeBetterTogether => 'Films are better with friends';

  @override
  String get noticeTrust => 'Find someone whose taste you trust.';

  @override
  String get noticeEditClosing => 'Last hour to edit your take';

  @override
  String noticeStaysAsIs(String film) {
    return 'On $film. After that it stays as it is.';
  }

  @override
  String noticeMinutesLeft(int count) {
    return '$count min left';
  }

  @override
  String get noticePassword => 'Your password was changed';

  @override
  String get noticeSecure => 'Wasn\'t you? Secure your account.';

  @override
  String get noticeEmail => 'Your email was changed';

  @override
  String noticeEmailNow(String email) {
    return 'It is now $email. Wasn\'t you?';
  }

  @override
  String get noticeAddToWatch => 'Add to To Watch';

  @override
  String get noticeOnToWatch => 'On your To Watch';

  @override
  String noticeKeptTold(String name) {
    return 'On your To Watch. $name knows.';
  }

  @override
  String get noticeRead => 'Read it';

  @override
  String get noticeAsk => 'Ask about it';

  @override
  String get noticeTalk => 'Talk about it';

  @override
  String get noticeSeeList => 'See the list';

  @override
  String get noticeAnswer => 'Answer';

  @override
  String get noticeJoinIn => 'Join in';

  @override
  String get noticeSeeResult => 'See the result';

  @override
  String get noticePlan => 'Pick an evening';

  @override
  String get noticeWatchNext => 'Watch the next one';

  @override
  String get noticeSeeRace => 'See the race';

  @override
  String get noticeCatchUp => 'Catch up';

  @override
  String get noticeCongratulate => 'Say well done';

  @override
  String get noticeSeeIt => 'See it';

  @override
  String get noticeStartAgain => 'Start again';

  @override
  String get noticeSaveBucket => 'Save it';

  @override
  String get noticeSeeFilm => 'See the film';

  @override
  String get noticeSeeStats => 'See your stats';

  @override
  String get noticeSeeBoard => 'See the board';

  @override
  String get noticeNotMe => 'It wasn\'t me';

  @override
  String get noticeYouReplied => 'You replied';

  @override
  String get noticeYouAreIn => 'You\'re in';

  @override
  String noticeDraftAsk(String film) {
    return 'What did you think of $film?';
  }

  @override
  String noticeDraftNight(String film) {
    return 'Movie night for $film? Which evening suits you?';
  }

  @override
  String noticeDraftWellDone(String title) {
    return 'Well done with $title!';
  }

  @override
  String get noticeTabAnswers => 'Answers';

  @override
  String get noticeTabYou => 'You';

  @override
  String get noticeFewer => 'Fewer like this';

  @override
  String noticeQuietNow(String part) {
    return '$part: quiet from now on';
  }

  @override
  String get noticeSettingsHint =>
      'What is off still waits in the list, without a number or a banner.';

  @override
  String get noticeSetFriends => 'Friends and suggestions';

  @override
  String get noticeSetAnswers => 'Answers and likes';

  @override
  String get noticeSetCommon => 'Films in common';

  @override
  String get noticeSetChats => 'Chats';

  @override
  String get noticeSetMe => 'Popcorn, reminders and recaps';

  @override
  String get noticeSetMatch => 'When you both want to see it';

  @override
  String get noticeSetMatchBody =>
      'Tells you and a friend when the same film is on both your To Watch. Only with friends who turn this on too.';

  @override
  String get noticeSafetyNote => 'Account safety is always on.';

  @override
  String noticeNewMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new messages',
      one: '1 new message',
    );
    return '$_temp0';
  }

  @override
  String noticeAddedYou(String name, String group) {
    return '$name added you to $group';
  }

  @override
  String get noticeSayHello => 'Say hello';

  @override
  String noticeChoosing(String group) {
    return '$group is choosing';
  }

  @override
  String get noticeVote => 'Vote';

  @override
  String noticeReacted(String name) {
    return '$name reacted to your message';
  }

  @override
  String noticeShouldStay(String group) {
    return 'Should $group stay?';
  }

  @override
  String get noticeOwnerLeaves =>
      'The owner wants to leave. You have 24 hours.';

  @override
  String noticeWhoOwns(String group) {
    return 'Who should own $group?';
  }

  @override
  String get noticeGroupStays => 'The group stays. Choose someone.';

  @override
  String noticeGroupYours(String group) {
    return '$group is yours now';
  }

  @override
  String get noticeHourToVote => '1 hour left to vote';

  @override
  String get topicEditTitle => 'Edit your topic';

  @override
  String get commentEditTitle => 'Edit your comment';

  @override
  String get editSaved => 'Changes saved.';

  @override
  String get commentDeleteTitle => 'Delete this comment?';

  @override
  String get commentDeleteBody =>
      'It will be removed for everyone, along with its replies.';

  @override
  String get commentDeleted => 'Comment deleted.';

  @override
  String get composerCover => 'Film or person';

  @override
  String get composerOptional => 'Optional';

  @override
  String get composerRemoveCover => 'Remove';

  @override
  String composerRemoveChoice(int number) {
    return 'Remove choice $number';
  }

  @override
  String get commentDeleteAlone => 'It will be removed for everyone.';

  @override
  String get editDiscardBody => 'It stays as it was.';

  @override
  String get editDropped => 'Changes discarded.';

  @override
  String get takeDiscardTitle => 'Discard this take?';
}
