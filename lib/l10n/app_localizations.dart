import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('de'),
    Locale('es'),
    Locale('pt'),
    Locale('ru'),
    Locale('ar'),
    Locale('ja'),
    Locale('ko')
  ];

  /// No description provided for @listStepFilms.
  ///
  /// In en, this message translates to:
  /// **'Films'**
  String get listStepFilms;

  /// No description provided for @listStepName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get listStepName;

  /// No description provided for @listFilmsLead.
  ///
  /// In en, this message translates to:
  /// **'What goes in your list?'**
  String get listFilmsLead;

  /// No description provided for @listFilmsSub.
  ///
  /// In en, this message translates to:
  /// **'Search films and add them. The order you see is the order people get.'**
  String get listFilmsSub;

  /// No description provided for @listSearchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search for a film to add it'**
  String get listSearchPrompt;

  /// No description provided for @listSearchMore.
  ///
  /// In en, this message translates to:
  /// **'Search for more films, or go on to name your list'**
  String get listSearchMore;

  /// No description provided for @listDragToReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get listDragToReorder;

  /// No description provided for @listNameLead.
  ///
  /// In en, this message translates to:
  /// **'Name your list'**
  String get listNameLead;

  /// No description provided for @listNameSub.
  ///
  /// In en, this message translates to:
  /// **'A short name people will recognise.'**
  String get listNameSub;

  /// No description provided for @listEditFilms.
  ///
  /// In en, this message translates to:
  /// **'Edit films'**
  String get listEditFilms;

  /// No description provided for @listMissingFilms.
  ///
  /// In en, this message translates to:
  /// **'Add at least one film'**
  String get listMissingFilms;

  /// No description provided for @listMissingName.
  ///
  /// In en, this message translates to:
  /// **'Name your list to post it'**
  String get listMissingName;

  /// No description provided for @listPreviewUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled list'**
  String get listPreviewUntitled;

  /// No description provided for @listDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this list?'**
  String get listDiscardTitle;

  /// No description provided for @listDiscardEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get listDiscardEditTitle;

  /// No description provided for @navCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get navCreate;

  /// No description provided for @navCreateTake.
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get navCreateTake;

  /// No description provided for @navCreateTakeHint.
  ///
  /// In en, this message translates to:
  /// **'A take, question, poll or scene'**
  String get navCreateTakeHint;

  /// No description provided for @navCreateList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get navCreateList;

  /// No description provided for @navCreateListHint.
  ///
  /// In en, this message translates to:
  /// **'Films you pick, in one collection'**
  String get navCreateListHint;

  /// No description provided for @createStepFilm.
  ///
  /// In en, this message translates to:
  /// **'Film'**
  String get createStepFilm;

  /// No description provided for @createStepWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get createStepWrite;

  /// No description provided for @createStepStyle.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get createStepStyle;

  /// No description provided for @createFilmLead.
  ///
  /// In en, this message translates to:
  /// **'Which film is it about?'**
  String get createFilmLead;

  /// No description provided for @createFilmSub.
  ///
  /// In en, this message translates to:
  /// **'Every post is about a film or a photo. Polls stand on their own.'**
  String get createFilmSub;

  /// No description provided for @createStartPoll.
  ///
  /// In en, this message translates to:
  /// **'Start a poll instead'**
  String get createStartPoll;

  /// No description provided for @createWriteSub.
  ///
  /// In en, this message translates to:
  /// **'Choose a format, then write it.'**
  String get createWriteSub;

  /// No description provided for @createWritePollSub.
  ///
  /// In en, this message translates to:
  /// **'Ask one question and give people 2 to 4 choices.'**
  String get createWritePollSub;

  /// No description provided for @createStyleLead.
  ///
  /// In en, this message translates to:
  /// **'Last touches'**
  String get createStyleLead;

  /// No description provided for @createStyleSub.
  ///
  /// In en, this message translates to:
  /// **'Hide spoilers and check your post.'**
  String get createStyleSub;

  /// No description provided for @createSpoilerOnHint.
  ///
  /// In en, this message translates to:
  /// **'Readers see it blurred until they tap to reveal.'**
  String get createSpoilerOnHint;

  /// No description provided for @createSpoilerOffHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone sees it straight away.'**
  String get createSpoilerOffHint;

  /// No description provided for @createLivePreview.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get createLivePreview;

  /// No description provided for @createSummaryNoFilm.
  ///
  /// In en, this message translates to:
  /// **'No film: a poll'**
  String get createSummaryNoFilm;

  /// No description provided for @createSummarySpoiler.
  ///
  /// In en, this message translates to:
  /// **'Hidden behind a spoiler warning'**
  String get createSummarySpoiler;

  /// No description provided for @createSummaryVisible.
  ///
  /// In en, this message translates to:
  /// **'Visible to everyone straight away'**
  String get createSummaryVisible;

  /// No description provided for @createMissingFilm.
  ///
  /// In en, this message translates to:
  /// **'Pick a film to continue'**
  String get createMissingFilm;

  /// No description provided for @createMissingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo to continue'**
  String get createMissingPhoto;

  /// No description provided for @createMissingText.
  ///
  /// In en, this message translates to:
  /// **'Write something to continue'**
  String get createMissingText;

  /// No description provided for @createMissingScene.
  ///
  /// In en, this message translates to:
  /// **'Name the scene to continue'**
  String get createMissingScene;

  /// No description provided for @createMissingFeeling.
  ///
  /// In en, this message translates to:
  /// **'Pick how it made you feel'**
  String get createMissingFeeling;

  /// No description provided for @createMissingOptions.
  ///
  /// In en, this message translates to:
  /// **'Add at least two choices'**
  String get createMissingOptions;

  /// No description provided for @createBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get createBack;

  /// No description provided for @createDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this post?'**
  String get createDiscardTitle;

  /// No description provided for @createDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'What you wrote won’t be saved.'**
  String get createDiscardBody;

  /// No description provided for @createDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get createDiscard;

  /// No description provided for @createKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get createKeepEditing;

  /// No description provided for @createPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get createPosted;

  /// Screen-reader label of a step in the post composer's step bar.
  ///
  /// In en, this message translates to:
  /// **'Step {number} of {total}: {name}'**
  String createStepOf(int number, int total, String name);

  /// No description provided for @homePointsLabel.
  ///
  /// In en, this message translates to:
  /// **'{points} Points'**
  String homePointsLabel(int points);

  /// No description provided for @homeTop5Title.
  ///
  /// In en, this message translates to:
  /// **'Favorite Films'**
  String get homeTop5Title;

  /// No description provided for @homeTop5AddLabel.
  ///
  /// In en, this message translates to:
  /// **'Add a film to your Top 5'**
  String get homeTop5AddLabel;

  /// No description provided for @homeCollectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get homeCollectionsTitle;

  /// No description provided for @homeTabYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get homeTabYou;

  /// No description provided for @homeTabFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get homeTabFriends;

  /// No description provided for @homeTabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get homeTabExplore;

  /// No description provided for @homeTabFilms.
  ///
  /// In en, this message translates to:
  /// **'Films'**
  String get homeTabFilms;

  /// No description provided for @homePopularTakesTitle.
  ///
  /// In en, this message translates to:
  /// **'Popular takes'**
  String get homePopularTakesTitle;

  /// No description provided for @homeTrendingTopicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trending topics'**
  String get homeTrendingTopicsTitle;

  /// No description provided for @homeTrendingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No questions or discussions this week yet.'**
  String get homeTrendingEmpty;

  /// No description provided for @homeLatestArticlesTitle.
  ///
  /// In en, this message translates to:
  /// **'Latest articles'**
  String get homeLatestArticlesTitle;

  /// No description provided for @homeUpcomingThisMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Films'**
  String get homeUpcomingThisMonthTitle;

  /// No description provided for @upcomingNotOutYet.
  ///
  /// In en, this message translates to:
  /// **'{title} is not out yet. It releases on {date}.'**
  String upcomingNotOutYet(String title, String date);

  /// No description provided for @homePopularThisWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Popular Films'**
  String get homePopularThisWeekTitle;

  /// No description provided for @homeFriendsFilmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Popular with Friends'**
  String get homeFriendsFilmsTitle;

  /// No description provided for @homeFriendsReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Friends\' latest takes'**
  String get homeFriendsReviewsTitle;

  /// No description provided for @homeMyTakesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Takes'**
  String get homeMyTakesTitle;

  /// No description provided for @homeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get homeComingSoon;

  /// Friends tab heading for the messaging inbox
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get homeInboxTitle;

  /// Shown while messaging is not built yet
  ///
  /// In en, this message translates to:
  /// **'Under construction'**
  String get homeInboxSoonTitle;

  /// No description provided for @homeInboxSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Messages with your friends will land here soon.'**
  String get homeInboxSoonBody;

  /// No description provided for @homeFriendsReviewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your friends haven\'t posted any takes yet.'**
  String get homeFriendsReviewsEmpty;

  /// No description provided for @homeMyTakesEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t shared any takes yet.'**
  String get homeMyTakesEmpty;

  /// No description provided for @homeUnderConstruction.
  ///
  /// In en, this message translates to:
  /// **'This section is under construction.'**
  String get homeUnderConstruction;

  /// No description provided for @exploreSkipStamp.
  ///
  /// In en, this message translates to:
  /// **'SKIP'**
  String get exploreSkipStamp;

  /// No description provided for @exploreOpenStamp.
  ///
  /// In en, this message translates to:
  /// **'OPEN'**
  String get exploreOpenStamp;

  /// No description provided for @exploreCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up'**
  String get exploreCaughtUp;

  /// No description provided for @exploreReviewButton.
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get exploreReviewButton;

  /// No description provided for @exploreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover takes, conversations and questions about films.'**
  String get exploreSubtitle;

  /// No description provided for @createSceneMovieHint.
  ///
  /// In en, this message translates to:
  /// **'Your scene appears in that movie\'s discussion.'**
  String get createSceneMovieHint;

  /// No description provided for @createPollQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'What do you want to ask?'**
  String get createPollQuestionHint;

  /// No description provided for @exploreFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get exploreFilterAll;

  /// No description provided for @exploreFilterConversations.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get exploreFilterConversations;

  /// No description provided for @exploreFilterPolls.
  ///
  /// In en, this message translates to:
  /// **'Polls'**
  String get exploreFilterPolls;

  /// No description provided for @exploreFilterScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get exploreFilterScenes;

  /// No description provided for @exploreFilterQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get exploreFilterQuestions;

  /// No description provided for @exploreFilterReviews.
  ///
  /// In en, this message translates to:
  /// **'Takes'**
  String get exploreFilterReviews;

  /// No description provided for @exploreSpoilerReveal.
  ///
  /// In en, this message translates to:
  /// **'Tap to reveal'**
  String get exploreSpoilerReveal;

  /// No description provided for @topicTagPoll.
  ///
  /// In en, this message translates to:
  /// **'Poll'**
  String get topicTagPoll;

  /// No description provided for @topicTagScene.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get topicTagScene;

  /// No description provided for @topicSpoilerLabel.
  ///
  /// In en, this message translates to:
  /// **'Contains spoilers'**
  String get topicSpoilerLabel;

  /// No description provided for @pollVoteHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an option to vote'**
  String get pollVoteHint;

  /// No description provided for @pollChangeVoteHint.
  ///
  /// In en, this message translates to:
  /// **'Tap another option to change your vote'**
  String get pollChangeVoteHint;

  /// No description provided for @pollVoteCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 vote} other{{count} votes}}'**
  String pollVoteCount(int count);

  /// No description provided for @createTypePollSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let people vote between 2 and 4 options.'**
  String get createTypePollSubtitle;

  /// No description provided for @createTypeSceneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick one moment from a film and explain why it works.'**
  String get createTypeSceneSubtitle;

  /// No description provided for @createWritePollTitle.
  ///
  /// In en, this message translates to:
  /// **'Write your poll question'**
  String get createWritePollTitle;

  /// No description provided for @createPollOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add the options'**
  String get createPollOptionsTitle;

  /// No description provided for @createPollOptionsHint.
  ///
  /// In en, this message translates to:
  /// **'Give 2 to 4 choices. People pick one.'**
  String get createPollOptionsHint;

  /// No description provided for @createPollOptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Option {number}'**
  String createPollOptionLabel(int number);

  /// No description provided for @createPollAddOption.
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get createPollAddOption;

  /// No description provided for @createPollRemoveOption.
  ///
  /// In en, this message translates to:
  /// **'Remove option'**
  String get createPollRemoveOption;

  /// No description provided for @createSceneTitle.
  ///
  /// In en, this message translates to:
  /// **'Describe the scene'**
  String get createSceneTitle;

  /// No description provided for @createSceneNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get createSceneNameLabel;

  /// No description provided for @createSceneNameHint.
  ///
  /// In en, this message translates to:
  /// **'The interrogation room'**
  String get createSceneNameHint;

  /// No description provided for @createSceneTimecodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Timecode (optional)'**
  String get createSceneTimecodeLabel;

  /// No description provided for @createSceneTimecodeHint.
  ///
  /// In en, this message translates to:
  /// **'1h 12m'**
  String get createSceneTimecodeHint;

  /// No description provided for @createSceneExplainLabel.
  ///
  /// In en, this message translates to:
  /// **'Why it works'**
  String get createSceneExplainLabel;

  /// No description provided for @createSceneExplainHint.
  ///
  /// In en, this message translates to:
  /// **'Say what makes this moment special'**
  String get createSceneExplainHint;

  /// No description provided for @exploreRepliesButton.
  ///
  /// In en, this message translates to:
  /// **'View all {count} replies'**
  String exploreRepliesButton(int count);

  /// Link under an Explore post's reply preview that opens all replies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{View 1 reply} other{View all {count} replies}}'**
  String exploreViewReplies(int count);

  /// No description provided for @exploreStripConversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get exploreStripConversation;

  /// No description provided for @exploreRepliesShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 reply} other{{count} replies}}'**
  String exploreRepliesShort(int count);

  /// No description provided for @exploreNoRepliesYet.
  ///
  /// In en, this message translates to:
  /// **'No replies yet'**
  String get exploreNoRepliesYet;

  /// No description provided for @exploreBeFirstRespond.
  ///
  /// In en, this message translates to:
  /// **'Be the first to respond'**
  String get exploreBeFirstRespond;

  /// No description provided for @exploreReplyCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Replies} =1{1 reply} other{{count} replies}}'**
  String exploreReplyCount(int count);

  /// No description provided for @exploreSortTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get exploreSortTop;

  /// No description provided for @exploreSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get exploreSortNewest;

  /// No description provided for @exploreWriteReply.
  ///
  /// In en, this message translates to:
  /// **'Write a reply…'**
  String get exploreWriteReply;

  /// No description provided for @explorePeopleTalking.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person talking} other{{count} people talking}}'**
  String explorePeopleTalking(int count);

  /// No description provided for @exploreLastReply.
  ///
  /// In en, this message translates to:
  /// **'last reply {time}'**
  String exploreLastReply(String time);

  /// No description provided for @explorePickedBy.
  ///
  /// In en, this message translates to:
  /// **'picked by {name}'**
  String explorePickedBy(String name);

  /// No description provided for @exploreThanksVoting.
  ///
  /// In en, this message translates to:
  /// **'Thanks for voting'**
  String get exploreThanksVoting;

  /// No description provided for @exploreJoinConversation.
  ///
  /// In en, this message translates to:
  /// **'Join the conversation'**
  String get exploreJoinConversation;

  /// No description provided for @homeCollectionsResizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Resize collections'**
  String get homeCollectionsResizeLabel;

  /// No description provided for @homeFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Takes From Your Collections'**
  String get homeFeedTitle;

  /// No description provided for @homeFeedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No takes on the films in your collections yet.'**
  String get homeFeedEmpty;

  /// No description provided for @homeFeedShowAsRow.
  ///
  /// In en, this message translates to:
  /// **'Show as row'**
  String get homeFeedShowAsRow;

  /// No description provided for @homeFeedShowAsColumn.
  ///
  /// In en, this message translates to:
  /// **'Show as column'**
  String get homeFeedShowAsColumn;

  /// No description provided for @homeQuickActionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeQuickActionsLabel;

  /// No description provided for @homeQuickActionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get homeQuickActionSearch;

  /// No description provided for @homeQuickActionAddFilm.
  ///
  /// In en, this message translates to:
  /// **'Add film'**
  String get homeQuickActionAddFilm;

  /// No description provided for @homeWatchedTitle.
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get homeWatchedTitle;

  /// No description provided for @homeWatchlistTitle.
  ///
  /// In en, this message translates to:
  /// **'To Watch'**
  String get homeWatchlistTitle;

  /// No description provided for @homePopularTitle.
  ///
  /// In en, this message translates to:
  /// **'Popular With Friends'**
  String get homePopularTitle;

  /// No description provided for @homeFilmCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 film} other{{count} films}}'**
  String homeFilmCount(int count);

  /// No description provided for @homeAddTileLabel.
  ///
  /// In en, this message translates to:
  /// **'Add to {section}'**
  String homeAddTileLabel(String section);

  /// No description provided for @homeFilmTileSemantics.
  ///
  /// In en, this message translates to:
  /// **'{title}, {section}'**
  String homeFilmTileSemantics(String title, String section);

  /// No description provided for @homeRemoveFilm.
  ///
  /// In en, this message translates to:
  /// **'Remove {title}'**
  String homeRemoveFilm(String title);

  /// No description provided for @homeSectionEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get homeSectionEmptyTitle;

  /// No description provided for @homeSectionEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Add a film'**
  String get homeSectionEmptyAction;

  /// No description provided for @homeSectionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this list'**
  String get homeSectionErrorTitle;

  /// No description provided for @homeSectionErrorRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get homeSectionErrorRetry;

  /// No description provided for @homeRemovedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Removed {title}'**
  String homeRemovedSnackbar(String title);

  /// No description provided for @homeUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get homeUndo;

  /// No description provided for @homeTop5FullSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Your Top 5 is full. Remove a film first.'**
  String get homeTop5FullSnackbar;

  /// No description provided for @homeGenericErrorSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get homeGenericErrorSnackbar;

  /// No description provided for @findTitleTop5.
  ///
  /// In en, this message translates to:
  /// **'Add to Top 5'**
  String get findTitleTop5;

  /// No description provided for @findTitleWatched.
  ///
  /// In en, this message translates to:
  /// **'Add to Watched'**
  String get findTitleWatched;

  /// No description provided for @findTitleWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Add to Watchlist'**
  String get findTitleWatchlist;

  /// No description provided for @findTitleSearch.
  ///
  /// In en, this message translates to:
  /// **'Find a film'**
  String get findTitleSearch;

  /// No description provided for @findBodySearch.
  ///
  /// In en, this message translates to:
  /// **'All films'**
  String get findBodySearch;

  /// No description provided for @findSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name of film…'**
  String get findSearchHint;

  /// No description provided for @findSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get findSearchClear;

  /// No description provided for @findSearchSubmit.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get findSearchSubmit;

  /// No description provided for @findMinCharsTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep typing'**
  String get findMinCharsTitle;

  /// No description provided for @findMinCharsBody.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters to search.'**
  String get findMinCharsBody;

  /// No description provided for @findLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Searching films…'**
  String get findLoadingTitle;

  /// No description provided for @findEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”'**
  String findEmptyTitle(String query);

  /// No description provided for @findEmptyTip1.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling or try another title.'**
  String get findEmptyTip1;

  /// No description provided for @findEmptyTip2.
  ///
  /// In en, this message translates to:
  /// **'Try a shorter keyword or a director’s name.'**
  String get findEmptyTip2;

  /// No description provided for @findErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t search right now'**
  String get findErrorTitle;

  /// No description provided for @findErrorRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get findErrorRetry;

  /// No description provided for @findOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You’re offline'**
  String get findOfflineTitle;

  /// No description provided for @findOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Search and adding are disabled while offline.'**
  String get findOfflineBody;

  /// No description provided for @findNoMoreResults.
  ///
  /// In en, this message translates to:
  /// **'End of results'**
  String get findNoMoreResults;

  /// No description provided for @findLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get findLoadMore;

  /// No description provided for @findRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get findRecentTitle;

  /// No description provided for @findRecentClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get findRecentClear;

  /// No description provided for @findRecentSwipeDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove recent search'**
  String get findRecentSwipeDelete;

  /// No description provided for @findRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recent searches yet.'**
  String get findRecentEmpty;

  /// No description provided for @findDirectedBy.
  ///
  /// In en, this message translates to:
  /// **'Directed by'**
  String get findDirectedBy;

  /// No description provided for @findGenreChip.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get findGenreChip;

  /// No description provided for @findAddToTop5.
  ///
  /// In en, this message translates to:
  /// **'Add to Top 5'**
  String get findAddToTop5;

  /// No description provided for @findAddToWatched.
  ///
  /// In en, this message translates to:
  /// **'Add to Watched'**
  String get findAddToWatched;

  /// No description provided for @findAddToWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Add to Watchlist'**
  String get findAddToWatchlist;

  /// No description provided for @findResultSemantics.
  ///
  /// In en, this message translates to:
  /// **'{title}, {year}, directed by {director}. {action}'**
  String findResultSemantics(
      String title, String year, String director, String action);

  /// No description provided for @findAddedSemantics.
  ///
  /// In en, this message translates to:
  /// **'{title} is already in {target}'**
  String findAddedSemantics(String title, String target);

  /// No description provided for @findResultDetailsAction.
  ///
  /// In en, this message translates to:
  /// **'Open details for {title}'**
  String findResultDetailsAction(String title);

  /// No description provided for @findViewDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get findViewDetails;

  /// No description provided for @findSendToFriend.
  ///
  /// In en, this message translates to:
  /// **'Send to a friend'**
  String get findSendToFriend;

  /// No description provided for @findAddedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Added to {target}'**
  String findAddedSnackbar(String target);

  /// No description provided for @findUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get findUndo;

  /// No description provided for @findRemovedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Removed from {target}'**
  String findRemovedSnackbar(String target);

  /// No description provided for @collectionToastRemovedLabel.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get collectionToastRemovedLabel;

  /// No description provided for @findMovedToWatched.
  ///
  /// In en, this message translates to:
  /// **'Moved to Watched'**
  String get findMovedToWatched;

  /// No description provided for @findReplaceSlotTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace {current}?'**
  String findReplaceSlotTitle(String current);

  /// No description provided for @findReplaceSlotBody.
  ///
  /// In en, this message translates to:
  /// **'This spot is already taken by {current}. Replace it with {replacement}?'**
  String findReplaceSlotBody(String current, String replacement);

  /// No description provided for @findReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get findReplace;

  /// No description provided for @findCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get findCancel;

  /// No description provided for @findTop5FullTitle.
  ///
  /// In en, this message translates to:
  /// **'Top 5 is full'**
  String get findTop5FullTitle;

  /// No description provided for @findTop5FullBody.
  ///
  /// In en, this message translates to:
  /// **'Remove a film before adding to your Top 5.'**
  String get findTop5FullBody;

  /// No description provided for @findAlreadyWatchedTitle.
  ///
  /// In en, this message translates to:
  /// **'Already watched'**
  String get findAlreadyWatchedTitle;

  /// No description provided for @findAlreadyWatchedBody.
  ///
  /// In en, this message translates to:
  /// **'You can’t add an already-watched film to your Watchlist.'**
  String get findAlreadyWatchedBody;

  /// No description provided for @findAlreadyInListTitle.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get findAlreadyInListTitle;

  /// No description provided for @findAlreadyInListBody.
  ///
  /// In en, this message translates to:
  /// **'{title} is already in {target}.'**
  String findAlreadyInListBody(String title, String target);

  /// No description provided for @findGenericErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get findGenericErrorTitle;

  /// No description provided for @findGenericErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get findGenericErrorBody;

  /// No description provided for @findDetailsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the film'**
  String get findDetailsErrorTitle;

  /// No description provided for @findDetailsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get findDetailsRetry;

  /// No description provided for @findDetailsCast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get findDetailsCast;

  /// No description provided for @findDetailsOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get findDetailsOverview;

  /// No description provided for @findDetailsRuntime.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String findDetailsRuntime(int minutes);

  /// No description provided for @findDetailsVote.
  ///
  /// In en, this message translates to:
  /// **'{value} stars'**
  String findDetailsVote(String value);

  /// No description provided for @findWatchNow.
  ///
  /// In en, this message translates to:
  /// **'Watch now'**
  String get findWatchNow;

  /// No description provided for @findAttribution.
  ///
  /// In en, this message translates to:
  /// **'Film data and posters via TMDB. Streaming availability via JustWatch.'**
  String get findAttribution;

  /// No description provided for @overviewBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get overviewBack;

  /// No description provided for @overviewRating.
  ///
  /// In en, this message translates to:
  /// **'{value} / 10'**
  String overviewRating(String value);

  /// No description provided for @overviewNoRating.
  ///
  /// In en, this message translates to:
  /// **'No rating yet'**
  String get overviewNoRating;

  /// No description provided for @overviewWhereToWatch.
  ///
  /// In en, this message translates to:
  /// **'Where to watch?'**
  String get overviewWhereToWatch;

  /// No description provided for @overviewNoStreaming.
  ///
  /// In en, this message translates to:
  /// **'No streaming providers found'**
  String get overviewNoStreaming;

  /// No description provided for @overviewRatingsCount.
  ///
  /// In en, this message translates to:
  /// **'Ratings: {count} BFilm'**
  String overviewRatingsCount(int count);

  /// No description provided for @overviewStarsValue.
  ///
  /// In en, this message translates to:
  /// **'{value} out of 5 stars'**
  String overviewStarsValue(String value);

  /// No description provided for @overviewTrailer.
  ///
  /// In en, this message translates to:
  /// **'Trailer'**
  String get overviewTrailer;

  /// No description provided for @overviewNoGenres.
  ///
  /// In en, this message translates to:
  /// **'No genres listed'**
  String get overviewNoGenres;

  /// No description provided for @overviewTabGenres.
  ///
  /// In en, this message translates to:
  /// **'GENRES'**
  String get overviewTabGenres;

  /// No description provided for @overviewTabProd.
  ///
  /// In en, this message translates to:
  /// **'PROD'**
  String get overviewTabProd;

  /// No description provided for @overviewActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity From Friends'**
  String get overviewActivityTitle;

  /// No description provided for @overviewWantsToWatch.
  ///
  /// In en, this message translates to:
  /// **'Wants to watch'**
  String get overviewWantsToWatch;

  /// No description provided for @overviewNoFriendActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity from your friends yet.'**
  String get overviewNoFriendActivity;

  /// No description provided for @overviewShowMore.
  ///
  /// In en, this message translates to:
  /// **'more'**
  String get overviewShowMore;

  /// No description provided for @overviewShowLess.
  ///
  /// In en, this message translates to:
  /// **'less'**
  String get overviewShowLess;

  /// No description provided for @overviewReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Takes'**
  String get overviewReviewsTitle;

  /// No description provided for @overviewAddReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Add a take...'**
  String get overviewAddReviewHint;

  /// No description provided for @overviewYourReview.
  ///
  /// In en, this message translates to:
  /// **'Your Take'**
  String get overviewYourReview;

  /// No description provided for @overviewFriendsReviews.
  ///
  /// In en, this message translates to:
  /// **'Friends\' Takes'**
  String get overviewFriendsReviews;

  /// No description provided for @overviewPopularReviews.
  ///
  /// In en, this message translates to:
  /// **'Popular Takes'**
  String get overviewPopularReviews;

  /// No description provided for @overviewSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get overviewSeeAll;

  /// No description provided for @reviewTrustedLabel.
  ///
  /// In en, this message translates to:
  /// **'from trusted viewers'**
  String get reviewTrustedLabel;

  /// No description provided for @reviewEveryoneTogether.
  ///
  /// In en, this message translates to:
  /// **'Everyone together: {value}'**
  String reviewEveryoneTogether(String value);

  /// No description provided for @reviewMostFelt.
  ///
  /// In en, this message translates to:
  /// **'Most felt:'**
  String get reviewMostFelt;

  /// No description provided for @reviewWhatIsTrusted.
  ///
  /// In en, this message translates to:
  /// **'What is “trusted”?'**
  String get reviewWhatIsTrusted;

  /// No description provided for @reviewTrustedNote.
  ///
  /// In en, this message translates to:
  /// **'Viewers earn trust when others find their takes well argued. Their votes count a little more, so the score feels fair and thoughtful.'**
  String get reviewTrustedNote;

  /// No description provided for @reviewReactionTitle.
  ///
  /// In en, this message translates to:
  /// **'How did it make you feel?'**
  String get reviewReactionTitle;

  /// No description provided for @reviewReactionHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the one that fits best.'**
  String get reviewReactionHint;

  /// No description provided for @reviewReactionLoved.
  ///
  /// In en, this message translates to:
  /// **'Loved It'**
  String get reviewReactionLoved;

  /// No description provided for @reviewReactionFeelGood.
  ///
  /// In en, this message translates to:
  /// **'Feel-Good'**
  String get reviewReactionFeelGood;

  /// No description provided for @reviewReactionThrilling.
  ///
  /// In en, this message translates to:
  /// **'Thrilling'**
  String get reviewReactionThrilling;

  /// No description provided for @reviewReactionScary.
  ///
  /// In en, this message translates to:
  /// **'Scary'**
  String get reviewReactionScary;

  /// No description provided for @reviewReactionDisturbing.
  ///
  /// In en, this message translates to:
  /// **'Disturbing'**
  String get reviewReactionDisturbing;

  /// No description provided for @reviewReactionBlewMind.
  ///
  /// In en, this message translates to:
  /// **'Mind-Blown'**
  String get reviewReactionBlewMind;

  /// No description provided for @reviewReactionMadeCry.
  ///
  /// In en, this message translates to:
  /// **'Moved Me'**
  String get reviewReactionMadeCry;

  /// No description provided for @reviewReactionMadeLaugh.
  ///
  /// In en, this message translates to:
  /// **'Funny'**
  String get reviewReactionMadeLaugh;

  /// No description provided for @reviewReactionBored.
  ///
  /// In en, this message translates to:
  /// **'Boring'**
  String get reviewReactionBored;

  /// No description provided for @reviewReactionDisappointed.
  ///
  /// In en, this message translates to:
  /// **'Disappointing'**
  String get reviewReactionDisappointed;

  /// No description provided for @reviewReactionMadeThink.
  ///
  /// In en, this message translates to:
  /// **'Thought-Provoking'**
  String get reviewReactionMadeThink;

  /// No description provided for @reviewReactionMasterpiece.
  ///
  /// In en, this message translates to:
  /// **'Masterpiece'**
  String get reviewReactionMasterpiece;

  /// No description provided for @reviewReactionTapToReact.
  ///
  /// In en, this message translates to:
  /// **'Tap to react'**
  String get reviewReactionTapToReact;

  /// No description provided for @reviewReactionChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get reviewReactionChange;

  /// No description provided for @reviewReactionPickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick one'**
  String get reviewReactionPickOne;

  /// No description provided for @reviewReactionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get reviewReactionClose;

  /// No description provided for @reviewWhyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Want to add a line about why? It\'s optional.'**
  String get reviewWhyPrompt;

  /// No description provided for @reviewWhyHint.
  ///
  /// In en, this message translates to:
  /// **'What stayed with you?'**
  String get reviewWhyHint;

  /// No description provided for @reviewShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get reviewShare;

  /// No description provided for @reviewNoThanks.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get reviewNoThanks;

  /// No description provided for @reviewSharedThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks for sharing your take!'**
  String get reviewSharedThanks;

  /// No description provided for @reviewCountedThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your reaction is counted.'**
  String get reviewCountedThanks;

  /// No description provided for @reviewReactionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your reaction. Try again.'**
  String get reviewReactionFailed;

  /// No description provided for @reviewSummaryFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the reactions.'**
  String get reviewSummaryFailed;

  /// No description provided for @reviewDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get reviewDetailTitle;

  /// No description provided for @reviewTakesTitle.
  ///
  /// In en, this message translates to:
  /// **'What people said'**
  String get reviewTakesTitle;

  /// No description provided for @reviewTakesHint.
  ///
  /// In en, this message translates to:
  /// **'Short takes from other viewers.'**
  String get reviewTakesHint;

  /// No description provided for @reviewMostHelpful.
  ///
  /// In en, this message translates to:
  /// **'Most helpful take'**
  String get reviewMostHelpful;

  /// No description provided for @sageNavUnread.
  ///
  /// In en, this message translates to:
  /// **'Has unread'**
  String get sageNavUnread;

  /// No description provided for @sageNavCloseMenu.
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get sageNavCloseMenu;

  /// No description provided for @reviewWriterBadge.
  ///
  /// In en, this message translates to:
  /// **'Writer'**
  String get reviewWriterBadge;

  /// No description provided for @reviewCommentsButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Comment} other{Comments {count}}}'**
  String reviewCommentsButton(int count);

  /// No description provided for @reviewCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment'**
  String get reviewCommentHint;

  /// No description provided for @reviewSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get reviewSend;

  /// No description provided for @reviewCommentsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load comments.'**
  String get reviewCommentsFailed;

  /// No description provided for @reviewCommentFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t post that comment. Try again.'**
  String get reviewCommentFailed;

  /// No description provided for @reviewReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reviewReply;

  /// No description provided for @reviewReplyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String reviewReplyingTo(String name);

  /// No description provided for @reviewCancelReply.
  ///
  /// In en, this message translates to:
  /// **'Cancel reply'**
  String get reviewCancelReply;

  /// No description provided for @reviewShowReplies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 reply} other{Show {count} replies}}'**
  String reviewShowReplies(int count);

  /// No description provided for @reviewViewAllReplies.
  ///
  /// In en, this message translates to:
  /// **'View all replies'**
  String get reviewViewAllReplies;

  /// No description provided for @reviewHideReplies.
  ///
  /// In en, this message translates to:
  /// **'Hide replies'**
  String get reviewHideReplies;

  /// No description provided for @reviewTimeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get reviewTimeJustNow;

  /// No description provided for @reviewTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String reviewTimeMinutes(int count);

  /// No description provided for @reviewTimeHours.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String reviewTimeHours(int count);

  /// No description provided for @reviewTimeDays.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String reviewTimeDays(int count);

  /// No description provided for @reviewVoteChangedMyMind.
  ///
  /// In en, this message translates to:
  /// **'Changed my mind'**
  String get reviewVoteChangedMyMind;

  /// No description provided for @reviewVoteWellArgued.
  ///
  /// In en, this message translates to:
  /// **'Well argued'**
  String get reviewVoteWellArgued;

  /// No description provided for @reviewVoteDisagreeFair.
  ///
  /// In en, this message translates to:
  /// **'Disagree but fair'**
  String get reviewVoteDisagreeFair;

  /// No description provided for @reviewVoteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update that vote. Try again.'**
  String get reviewVoteFailed;

  /// No description provided for @reviewTakeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t post that. Try again.'**
  String get reviewTakeFailed;

  /// No description provided for @reviewTakesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No takes here yet.'**
  String get reviewTakesEmpty;

  /// No description provided for @reviewTakesFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load takes.'**
  String get reviewTakesFailed;

  /// No description provided for @reviewRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get reviewRetry;

  /// No description provided for @overviewReviewBy.
  ///
  /// In en, this message translates to:
  /// **'Take by {name} on {date}'**
  String overviewReviewBy(String name, String date);

  /// No description provided for @homeOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get homeOpenProfile;

  /// No description provided for @profileBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get profileBack;

  /// No description provided for @profileSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get profileSearchTooltip;

  /// No description provided for @profileMoreTooltip.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get profileMoreTooltip;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileLogout;

  /// No description provided for @profileFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get profileFollowers;

  /// No description provided for @profileFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get profileFollowing;

  /// No description provided for @profileBioHint.
  ///
  /// In en, this message translates to:
  /// **'Edit your bio…'**
  String get profileBioHint;

  /// No description provided for @profileChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get profileChat;

  /// No description provided for @profileFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get profileFollow;

  /// No description provided for @profileSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get profileSend;

  /// No description provided for @profileClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get profileClaim;

  /// No description provided for @profileStatisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get profileStatisticsTitle;

  /// No description provided for @profileStatWatched.
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get profileStatWatched;

  /// No description provided for @profileStatWatchlist.
  ///
  /// In en, this message translates to:
  /// **'To Watch'**
  String get profileStatWatchlist;

  /// No description provided for @profileStatReviews.
  ///
  /// In en, this message translates to:
  /// **'Takes'**
  String get profileStatReviews;

  /// Word after the takes count in the profile header.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{take} other{takes}}'**
  String profileTakesWord(int count);

  /// No description provided for @profileBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'You want to block this user?'**
  String get profileBlockTitle;

  /// No description provided for @profileBlockReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Why?…'**
  String get profileBlockReasonHint;

  /// No description provided for @profileBlockYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get profileBlockYes;

  /// No description provided for @profileBlockNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get profileBlockNo;

  /// No description provided for @profileErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your profile.'**
  String get profileErrorTitle;

  /// No description provided for @profileRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get profileRetry;

  /// No description provided for @profileLanguageButton.
  ///
  /// In en, this message translates to:
  /// **'Manage languages'**
  String get profileLanguageButton;

  /// No description provided for @profileLanguageDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get profileLanguageDialogTitle;

  /// No description provided for @profileLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get profileLanguageSystem;

  /// Profile: button that opens the light / dark appearance picker.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileThemeButton;

  /// Title of the appearance (light / dark) picker dialog.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileThemeDialogTitle;

  /// Appearance option that follows the device light or dark setting.
  ///
  /// In en, this message translates to:
  /// **'Match system'**
  String get profileThemeSystem;

  /// Appearance option: light mode.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get profileThemeLight;

  /// Appearance option: dark mode.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get profileThemeDark;

  /// No description provided for @onboardingStepCounter.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepCounter(int current, int total);

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingSkip;

  /// No description provided for @onboardingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save that. Check your connection and try again.'**
  String get onboardingSaveFailed;

  /// No description provided for @onboardingTop5Title.
  ///
  /// In en, this message translates to:
  /// **'Choose your top 5 movies'**
  String get onboardingTop5Title;

  /// No description provided for @onboardingTop5Body.
  ///
  /// In en, this message translates to:
  /// **'Your favourite films, shown first on your profile.'**
  String get onboardingTop5Body;

  /// No description provided for @onboardingTop5Progress.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5 chosen'**
  String onboardingTop5Progress(int count);

  /// No description provided for @profileNotificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotificationsTooltip;

  /// No description provided for @profileEditPhoto.
  ///
  /// In en, this message translates to:
  /// **'Edit photo'**
  String get profileEditPhoto;

  /// No description provided for @profileEditCover.
  ///
  /// In en, this message translates to:
  /// **'Edit cover'**
  String get profileEditCover;

  /// No description provided for @profileEditBio.
  ///
  /// In en, this message translates to:
  /// **'Edit bio'**
  String get profileEditBio;

  /// No description provided for @profileEditBioTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit your bio'**
  String get profileEditBioTitle;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSave;

  /// No description provided for @profileCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profileCancel;

  /// No description provided for @profileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save that. Try again.'**
  String get profileSaveFailed;

  /// No description provided for @profileNoConnections.
  ///
  /// In en, this message translates to:
  /// **'No one here yet.'**
  String get profileNoConnections;

  /// No description provided for @friendAdd.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get friendAdd;

  /// No description provided for @friendCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get friendCancelRequest;

  /// No description provided for @friendAccept.
  ///
  /// In en, this message translates to:
  /// **'Follow back'**
  String get friendAccept;

  /// No description provided for @friendDecline.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get friendDecline;

  /// No description provided for @friendFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friendFriends;

  /// No description provided for @friendRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Friend request sent.'**
  String get friendRequestSent;

  /// No description provided for @friendActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change that. Try again.'**
  String get friendActionFailed;

  /// No description provided for @friendRequestGone.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer available.'**
  String get friendRequestGone;

  /// No description provided for @friendAlreadyConnected.
  ///
  /// In en, this message translates to:
  /// **'You\'re already friends or have a pending request.'**
  String get friendAlreadyConnected;

  /// No description provided for @searchPeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'Find people'**
  String get searchPeopleTitle;

  /// No description provided for @searchPeopleResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get searchPeopleResults;

  /// No description provided for @searchPeopleHint.
  ///
  /// In en, this message translates to:
  /// **'Search by username'**
  String get searchPeopleHint;

  /// No description provided for @searchPeopleMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters.'**
  String get searchPeopleMinChars;

  /// No description provided for @searchPeopleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get searchPeopleEmpty;

  /// No description provided for @searchPeopleFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search right now. Try again.'**
  String get searchPeopleFailed;

  /// No description provided for @suggestMovieAction.
  ///
  /// In en, this message translates to:
  /// **'Recommend a movie'**
  String get suggestMovieAction;

  /// No description provided for @suggestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommend a movie'**
  String get suggestionTitle;

  /// No description provided for @suggestionSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a movie title'**
  String get suggestionSearchHint;

  /// No description provided for @suggestionSearchMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters.'**
  String get suggestionSearchMinChars;

  /// No description provided for @suggestionSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No movies found.'**
  String get suggestionSearchEmpty;

  /// No description provided for @suggestionSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search right now. Try again.'**
  String get suggestionSearchFailed;

  /// No description provided for @suggestionMovieSection.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get suggestionMovieSection;

  /// No description provided for @suggestionPickMovie.
  ///
  /// In en, this message translates to:
  /// **'Pick a movie to recommend.'**
  String get suggestionPickMovie;

  /// No description provided for @suggestionChangeMovie.
  ///
  /// In en, this message translates to:
  /// **'Change movie'**
  String get suggestionChangeMovie;

  /// No description provided for @suggestionRecipientsSection.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get suggestionRecipientsSection;

  /// No description provided for @suggestionSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get suggestionSelectAll;

  /// No description provided for @suggestionNoFriends.
  ///
  /// In en, this message translates to:
  /// **'Add friends first to recommend movies to them.'**
  String get suggestionNoFriends;

  /// No description provided for @suggestionFriendsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your friends.'**
  String get suggestionFriendsFailed;

  /// No description provided for @suggestionCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment (optional)'**
  String get suggestionCommentHint;

  /// No description provided for @suggestionSend.
  ///
  /// In en, this message translates to:
  /// **'Send recommendation'**
  String get suggestionSend;

  /// No description provided for @suggestionSent.
  ///
  /// In en, this message translates to:
  /// **'Recommendation sent.'**
  String get suggestionSent;

  /// No description provided for @suggestionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the recommendation. Try again.'**
  String get suggestionFailed;

  /// No description provided for @suggestionNotFriends.
  ///
  /// In en, this message translates to:
  /// **'You can only recommend movies to friends. Update your selection and try again.'**
  String get suggestionNotFriends;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notifications.'**
  String get notificationsFailed;

  /// No description provided for @notificationFriendRequest.
  ///
  /// In en, this message translates to:
  /// **'{name} followed you'**
  String notificationFriendRequest(String name);

  /// No description provided for @notificationFriendAccepted.
  ///
  /// In en, this message translates to:
  /// **'{name} followed you back'**
  String notificationFriendAccepted(String name);

  /// No description provided for @angelBirdQuestion.
  ///
  /// In en, this message translates to:
  /// **'Want to join a debate about one of your top 5 movies? The BFilm community would love to hear your opinion.'**
  String get angelBirdQuestion;

  /// No description provided for @angelBirdYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, let\'s debate'**
  String get angelBirdYes;

  /// No description provided for @angelBirdNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get angelBirdNotNow;

  /// No description provided for @angelBirdPickFilm.
  ///
  /// In en, this message translates to:
  /// **'Pick a film to debate'**
  String get angelBirdPickFilm;

  /// No description provided for @angelBirdEmptyTop5.
  ///
  /// In en, this message translates to:
  /// **'Your top 5 is empty. Add five films to start a debate.'**
  String get angelBirdEmptyTop5;

  /// No description provided for @angelBirdLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your top 5.'**
  String get angelBirdLoadFailed;

  /// No description provided for @angelBirdRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get angelBirdRetry;

  /// No description provided for @angelBirdReviewQuestion.
  ///
  /// In en, this message translates to:
  /// **'Want to open a debate about this take? Pick someone from this conversation to talk with.'**
  String get angelBirdReviewQuestion;

  /// No description provided for @angelBirdPickPerson.
  ///
  /// In en, this message translates to:
  /// **'Who do you want to debate with?'**
  String get angelBirdPickPerson;

  /// No description provided for @angelBirdNoPeople.
  ///
  /// In en, this message translates to:
  /// **'Nobody to debate with yet. Wait for a comment on this take.'**
  String get angelBirdNoPeople;

  /// No description provided for @angelBirdPeopleFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the people in this take.'**
  String get angelBirdPeopleFailed;

  /// No description provided for @debateWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}'**
  String debateWaitingTitle(String name);

  /// No description provided for @debateWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'Your invite is sent. The debate starts as soon as {name} accepts.'**
  String debateWaitingBody(String name);

  /// No description provided for @debateDeclined.
  ///
  /// In en, this message translates to:
  /// **'{name} can\'t debate right now. Try someone else from the conversation.'**
  String debateDeclined(String name);

  /// No description provided for @debateInviteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your invite. Try again.'**
  String get debateInviteFailed;

  /// No description provided for @debateLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the questions. Try again.'**
  String get debateLoadFailed;

  /// No description provided for @debateSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your answers. Try again.'**
  String get debateSubmitFailed;

  /// No description provided for @debateRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get debateRetry;

  /// No description provided for @debateCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get debateCancel;

  /// No description provided for @debateDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get debateDone;

  /// No description provided for @debateVsTitle.
  ///
  /// In en, this message translates to:
  /// **'You vs {name}'**
  String debateVsTitle(String name);

  /// No description provided for @debateQuestionCounter.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String debateQuestionCounter(int current, int total);

  /// No description provided for @debateResultWon.
  ///
  /// In en, this message translates to:
  /// **'You won the debate!'**
  String get debateResultWon;

  /// No description provided for @debateResultLost.
  ///
  /// In en, this message translates to:
  /// **'{name} won this round.'**
  String debateResultLost(String name);

  /// No description provided for @debateResultTied.
  ///
  /// In en, this message translates to:
  /// **'It\'s a tie.'**
  String get debateResultTied;

  /// No description provided for @debateScoreLine.
  ///
  /// In en, this message translates to:
  /// **'You {mine} · {name} {theirs}'**
  String debateScoreLine(int mine, String name, int theirs);

  /// No description provided for @debateSagePointsWon.
  ///
  /// In en, this message translates to:
  /// **'+{points} BFilm points'**
  String debateSagePointsWon(int points);

  /// No description provided for @debateSagePointsLost.
  ///
  /// In en, this message translates to:
  /// **'{points} BFilm points go to {name}.'**
  String debateSagePointsLost(int points, String name);

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authNoAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccountPrompt;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authSignUp;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authUsername;

  /// No description provided for @authHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccountPrompt;

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get authPasswordRequired;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get authPasswordTooShort;

  /// No description provided for @authUsernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a username'**
  String get authUsernameRequired;

  /// No description provided for @authUsernameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 6 characters'**
  String get authUsernameTooShort;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authContinueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authContinueWithApple;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authContinueWithReddit.
  ///
  /// In en, this message translates to:
  /// **'Continue with Reddit'**
  String get authContinueWithReddit;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBack;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to pick up where you left off.'**
  String get authSignInSubtitle;

  /// No description provided for @authCreateAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join the community and start sharing your takes.'**
  String get authCreateAccountSubtitle;

  /// No description provided for @authMinLengthHint.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get authMinLengthHint;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password. Please try again.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorRegisterFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create your account. Please try again.'**
  String get authErrorRegisterFailed;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authCaptchaPrompt.
  ///
  /// In en, this message translates to:
  /// **'Confirm that you’re human to continue.'**
  String get authCaptchaPrompt;

  /// No description provided for @authErrorCaptcha.
  ///
  /// In en, this message translates to:
  /// **'The security check did not work. Check your connection and try again.'**
  String get authErrorCaptcha;

  /// No description provided for @authErrorGoogle.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in with Google. Please try again.'**
  String get authErrorGoogle;

  /// No description provided for @authErrorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password. Please try again.'**
  String get authErrorWrongPassword;

  /// No description provided for @authConnectGoogleTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect Google'**
  String get authConnectGoogleTitle;

  /// No description provided for @authConnectGoogleBody.
  ///
  /// In en, this message translates to:
  /// **'You already have a BFilm account with this email. Enter its password once to sign in with Google from now on.'**
  String get authConnectGoogleBody;

  /// No description provided for @authConnectGoogleAction.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get authConnectGoogleAction;

  /// Browser tab and window title.
  ///
  /// In en, this message translates to:
  /// **'BFilm'**
  String get appWindowTitle;

  /// Side navigation on wide screens: the home feed.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Side navigation on wide screens: your profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navChallenges.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get navChallenges;

  /// Small caps line on the wide Home banner: how many friends took this film.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend watched} other{{count} friends watched}}'**
  String youHeroFriendsWatched(int count);

  /// Button on the wide Home banner: shows friends' takes.
  ///
  /// In en, this message translates to:
  /// **'See their takes'**
  String get youHeroSeeTakes;

  /// Wide Home tab: popular takes picked for you.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get youTabForYou;

  /// Wide Home tab: the most hearted and discussed takes.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get youTabTrending;

  /// Screen reader label for an author's photo or name in Explore; opens their profile.
  ///
  /// In en, this message translates to:
  /// **'Open {name}\'s profile'**
  String exploreOpenProfile(String name);

  /// Screen readers: names the moving banner on the sign-in page.
  ///
  /// In en, this message translates to:
  /// **'What you can do on BFilm'**
  String get authPromoLabel;

  /// Button under the sign-in banner: stops it.
  ///
  /// In en, this message translates to:
  /// **'Pause the animation'**
  String get authPromoPause;

  /// Same button once stopped.
  ///
  /// In en, this message translates to:
  /// **'Play the animation'**
  String get authPromoPlay;

  /// Sign-in banner, title of a scene.
  ///
  /// In en, this message translates to:
  /// **'Build your Top 5'**
  String get authPromoTop5;

  /// Under authPromoTop5.
  ///
  /// In en, this message translates to:
  /// **'Pick your five favourite films. They come first on your profile.'**
  String get authPromoTop5Body;

  /// Sign-in banner, title of a scene: watchlist and watched films.
  ///
  /// In en, this message translates to:
  /// **'Keep every film in its place'**
  String get authPromoCollections;

  /// Under authPromoCollections.
  ///
  /// In en, this message translates to:
  /// **'Save what you want to see. Once you’ve seen it, it moves to Watched.'**
  String get authPromoCollectionsBody;

  /// Sign-in banner, title of a scene: watch challenges.
  ///
  /// In en, this message translates to:
  /// **'Race friends in a challenge'**
  String get authPromoChallenge;

  /// Under authPromoChallenge.
  ///
  /// In en, this message translates to:
  /// **'Pick a set of films and invite friends, or open it to everyone.'**
  String get authPromoChallengeBody;

  /// Sign-in banner, title of a scene, after guideTitle. A take is a short review.
  ///
  /// In en, this message translates to:
  /// **'Just watched it? Post a take'**
  String get authPromoTake;

  /// Under authPromoTake.
  ///
  /// In en, this message translates to:
  /// **'Say what stayed with you and how the film made you feel.'**
  String get authPromoTakeBody;

  /// Sign-in banner, title of a scene: chats.
  ///
  /// In en, this message translates to:
  /// **'Talk about it together'**
  String get authPromoChat;

  /// Under authPromoChat.
  ///
  /// In en, this message translates to:
  /// **'Message friends or groups, and share takes and topics in the chat.'**
  String get authPromoChatBody;

  /// Button over the changing film photos on the wide sign-in page: stops them changing.
  ///
  /// In en, this message translates to:
  /// **'Pause the photos'**
  String get authSlideshowPause;

  /// Same button once paused: the photos change again.
  ///
  /// In en, this message translates to:
  /// **'Play the photos'**
  String get authSlideshowPlay;

  /// No description provided for @findActionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get findActionAdd;

  /// No description provided for @findActionAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get findActionAdded;

  /// No description provided for @reviewTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get reviewTranslate;

  /// No description provided for @reviewShowOriginal.
  ///
  /// In en, this message translates to:
  /// **'Show original'**
  String get reviewShowOriginal;

  /// No description provided for @reviewTranslateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t translate this right now.'**
  String get reviewTranslateFailed;

  /// No description provided for @reviewQuote.
  ///
  /// In en, this message translates to:
  /// **'“{body}”'**
  String reviewQuote(String body);

  /// No description provided for @exploreCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get exploreCreateButton;

  /// No description provided for @topicCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create topic'**
  String get topicCreateTitle;

  /// No description provided for @createPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Create post'**
  String get createPostTitle;

  /// No description provided for @createYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get createYou;

  /// No description provided for @createAudience.
  ///
  /// In en, this message translates to:
  /// **'Public · Explore'**
  String get createAudience;

  /// No description provided for @createPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get createPreviewTitle;

  /// No description provided for @exploreComposerHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind about a film, {name}?'**
  String exploreComposerHint(String name);

  /// No description provided for @exploreComposerHintGuest.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind about a film?'**
  String get exploreComposerHintGuest;

  /// No description provided for @topicFindMovie.
  ///
  /// In en, this message translates to:
  /// **'Find a movie'**
  String get topicFindMovie;

  /// No description provided for @topicSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search movies'**
  String get topicSearchHint;

  /// No description provided for @topicNoResults.
  ///
  /// In en, this message translates to:
  /// **'No movies found'**
  String get topicNoResults;

  /// No description provided for @topicChangeMovie.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get topicChangeMovie;

  /// No description provided for @topicTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get topicTypeLabel;

  /// No description provided for @topicTagReview.
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get topicTagReview;

  /// No description provided for @topicTagQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get topicTagQuestion;

  /// No description provided for @topicTagDiscussion.
  ///
  /// In en, this message translates to:
  /// **'Discussion'**
  String get topicTagDiscussion;

  /// No description provided for @topicReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Takes are about one movie and need how it made you feel.'**
  String get topicReviewHint;

  /// No description provided for @topicBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Write your take, question or discussion'**
  String get topicBodyHint;

  /// No description provided for @topicPostButton.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get topicPostButton;

  /// No description provided for @topicPostFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not post. Please try again.'**
  String get topicPostFailed;

  /// No description provided for @topicSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed. Please try again.'**
  String get topicSearchFailed;

  /// No description provided for @createTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what you want to share.'**
  String get createTypeTitle;

  /// No description provided for @createTypeReviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell people how a movie made you feel.'**
  String get createTypeReviewSubtitle;

  /// No description provided for @createTypeQuestionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask about a movie or share a photo.'**
  String get createTypeQuestionSubtitle;

  /// No description provided for @createTypeDiscussionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation about a movie or a photo.'**
  String get createTypeDiscussionSubtitle;

  /// No description provided for @createWriteReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Write your take'**
  String get createWriteReviewTitle;

  /// No description provided for @createWriteQuestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Write your question'**
  String get createWriteQuestionTitle;

  /// No description provided for @createWriteDiscussionTitle.
  ///
  /// In en, this message translates to:
  /// **'Start the discussion'**
  String get createWriteDiscussionTitle;

  /// No description provided for @createReviewMovieTitle.
  ///
  /// In en, this message translates to:
  /// **'Which movie is it about?'**
  String get createReviewMovieTitle;

  /// No description provided for @createReviewMovieHint.
  ///
  /// In en, this message translates to:
  /// **'Your take appears on that movie\'s page.'**
  String get createReviewMovieHint;

  /// No description provided for @createFeelTitle.
  ///
  /// In en, this message translates to:
  /// **'How did it make you feel?'**
  String get createFeelTitle;

  /// No description provided for @createFeelHint.
  ///
  /// In en, this message translates to:
  /// **'Pick one reaction. It shows with your take.'**
  String get createFeelHint;

  /// No description provided for @createSubjectTitle.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get createSubjectTitle;

  /// No description provided for @createSubjectMovie.
  ///
  /// In en, this message translates to:
  /// **'A movie'**
  String get createSubjectMovie;

  /// No description provided for @createSubjectPhoto.
  ///
  /// In en, this message translates to:
  /// **'A photo'**
  String get createSubjectPhoto;

  /// No description provided for @createAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get createAddPhoto;

  /// No description provided for @createChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get createChangePhoto;

  /// No description provided for @createPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open your photos. Please try again.'**
  String get createPhotoFailed;

  /// No description provided for @createNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get createNext;

  /// No description provided for @leaderboardTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboardTabLabel;

  /// No description provided for @leaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Top critics'**
  String get leaderboardTitle;

  /// No description provided for @leaderboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ranked by reactions on their takes'**
  String get leaderboardSubtitle;

  /// No description provided for @leaderboardHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get leaderboardHowItWorks;

  /// No description provided for @leaderboardPeriodWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get leaderboardPeriodWeek;

  /// No description provided for @leaderboardPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get leaderboardPeriodMonth;

  /// No description provided for @leaderboardPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get leaderboardPeriodAll;

  /// No description provided for @leaderboardReactionsLabel.
  ///
  /// In en, this message translates to:
  /// **'reactions'**
  String get leaderboardReactionsLabel;

  /// No description provided for @leaderboardReactionsWord.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{reaction} other{reactions}}'**
  String leaderboardReactionsWord(int count);

  /// No description provided for @leaderboardReviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 take} other{{count} takes}}'**
  String leaderboardReviewsCount(int count);

  /// No description provided for @leaderboardYouSuffix.
  ///
  /// In en, this message translates to:
  /// **'(you)'**
  String get leaderboardYouSuffix;

  /// No description provided for @leaderboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reactions yet this period.'**
  String get leaderboardEmpty;

  /// No description provided for @leaderboardLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the leaderboard.'**
  String get leaderboardLoadFailed;

  /// No description provided for @leaderboardRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get leaderboardRetry;

  /// No description provided for @howRankingTitle.
  ///
  /// In en, this message translates to:
  /// **'How ranking works'**
  String get howRankingTitle;

  /// No description provided for @howStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Write a take'**
  String get howStep1Title;

  /// No description provided for @howStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Share a take on any film. It shows up in Explore and Friends.'**
  String get howStep1Body;

  /// No description provided for @howStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Collect reactions'**
  String get howStep2Title;

  /// No description provided for @howStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Readers react to your take. Every reaction is worth one point.'**
  String get howStep2Body;

  /// No description provided for @howStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Climb the board'**
  String get howStep3Title;

  /// No description provided for @howStep3Body.
  ///
  /// In en, this message translates to:
  /// **'The critics with the most reactions in the period take the podium.'**
  String get howStep3Body;

  /// No description provided for @howNoteReset.
  ///
  /// In en, this message translates to:
  /// **'This week resets every Monday at 00:00. This month and All time keep counting.'**
  String get howNoteReset;

  /// No description provided for @howNoteOncePerReview.
  ///
  /// In en, this message translates to:
  /// **'Each person can react once per take. Reacting to your own take doesn\'t count.'**
  String get howNoteOncePerReview;

  /// No description provided for @howNoteTie.
  ///
  /// In en, this message translates to:
  /// **'If two critics tie, the one who reached the total first ranks higher.'**
  String get howNoteTie;

  /// No description provided for @badgeWellArguedTitle.
  ///
  /// In en, this message translates to:
  /// **'Well argued'**
  String get badgeWellArguedTitle;

  /// No description provided for @badgeChangedMindTitle.
  ///
  /// In en, this message translates to:
  /// **'Changed my mind'**
  String get badgeChangedMindTitle;

  /// No description provided for @badgeDisagreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Disagree but fair'**
  String get badgeDisagreeTitle;

  /// No description provided for @profileStatComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get profileStatComments;

  /// No description provided for @profileStatReactions.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get profileStatReactions;

  /// No description provided for @topicDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get topicDetailTitle;

  /// No description provided for @topicCommentsHeading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No comments yet} =1{1 comment} other{{count} comments}}'**
  String topicCommentsHeading(int count);

  /// No description provided for @topicAboutFilm.
  ///
  /// In en, this message translates to:
  /// **'About this movie'**
  String get topicAboutFilm;

  /// No description provided for @topicBeFirst.
  ///
  /// In en, this message translates to:
  /// **'Be the first to answer.'**
  String get topicBeFirst;

  /// No description provided for @authClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get authClose;

  /// No description provided for @authReasonSearch.
  ///
  /// In en, this message translates to:
  /// **'Sign in to search and add films'**
  String get authReasonSearch;

  /// No description provided for @authReasonProfile.
  ///
  /// In en, this message translates to:
  /// **'Sign in to open your profile'**
  String get authReasonProfile;

  /// No description provided for @authReasonChallenges.
  ///
  /// In en, this message translates to:
  /// **'Sign in to join watch challenges'**
  String get authReasonChallenges;

  /// No description provided for @authReasonExplore.
  ///
  /// In en, this message translates to:
  /// **'Sign in to explore takes and topics'**
  String get authReasonExplore;

  /// No description provided for @authReasonNotifications.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your notifications'**
  String get authReasonNotifications;

  /// No description provided for @authReasonFilm.
  ///
  /// In en, this message translates to:
  /// **'Sign in to open film details'**
  String get authReasonFilm;

  /// No description provided for @authReasonHome.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your films, friends and takes'**
  String get authReasonHome;

  /// No description provided for @authGuestPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your films and friends'**
  String get authGuestPromptTitle;

  /// No description provided for @authGuestPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Upcoming films and news are open to everyone. Sign in to build your lists and join the conversation.'**
  String get authGuestPromptBody;

  /// No description provided for @browseSectionDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get browseSectionDiscover;

  /// No description provided for @browseTopTakes.
  ///
  /// In en, this message translates to:
  /// **'Top 100 takes'**
  String get browseTopTakes;

  /// No description provided for @browsePopularFilms.
  ///
  /// In en, this message translates to:
  /// **'Most popular films'**
  String get browsePopularFilms;

  /// No description provided for @browseByYear.
  ///
  /// In en, this message translates to:
  /// **'Browse by year'**
  String get browseByYear;

  /// No description provided for @browseByStreaming.
  ///
  /// In en, this message translates to:
  /// **'Browse by streaming service'**
  String get browseByStreaming;

  /// No description provided for @browseSectionTopics.
  ///
  /// In en, this message translates to:
  /// **'Most popular topics'**
  String get browseSectionTopics;

  /// No description provided for @browsePolls.
  ///
  /// In en, this message translates to:
  /// **'Polls'**
  String get browsePolls;

  /// No description provided for @browseConversations.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get browseConversations;

  /// No description provided for @browseScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get browseScenes;

  /// No description provided for @browseQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get browseQuestions;

  /// No description provided for @browseSectionFilmSage.
  ///
  /// In en, this message translates to:
  /// **'BFilm'**
  String get browseSectionFilmSage;

  /// No description provided for @browseNewHere.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get browseNewHere;

  /// No description provided for @browseSocialMedia.
  ///
  /// In en, this message translates to:
  /// **'Social media'**
  String get browseSocialMedia;

  /// No description provided for @browseFollowUs.
  ///
  /// In en, this message translates to:
  /// **'Follow us'**
  String get browseFollowUs;

  /// No description provided for @browseGifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get browseGifts;

  /// No description provided for @browseContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get browseContact;

  /// No description provided for @browseTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use / Community policy'**
  String get browseTerms;

  /// No description provided for @browseYearsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a year'**
  String get browseYearsTitle;

  /// Decade heading on the Browse by year page, e.g. 1990s.
  ///
  /// In en, this message translates to:
  /// **'{decade}s'**
  String browseDecade(String decade);

  /// No description provided for @browseServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a streaming service'**
  String get browseServicesTitle;

  /// No description provided for @browseServicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No streaming services available.'**
  String get browseServicesEmpty;

  /// No description provided for @browseFilmsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No films here yet.'**
  String get browseFilmsEmpty;

  /// No description provided for @browseTakesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing posted here yet.'**
  String get browseTakesEmpty;

  /// No description provided for @browseComingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get browseComingSoonTitle;

  /// No description provided for @browseComingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'We\'re still working on this page. Check back soon.'**
  String get browseComingSoonBody;

  /// No description provided for @browseByGenre.
  ///
  /// In en, this message translates to:
  /// **'Browse by genre'**
  String get browseByGenre;

  /// No description provided for @browseByCountry.
  ///
  /// In en, this message translates to:
  /// **'Browse by country'**
  String get browseByCountry;

  /// No description provided for @browseByLanguage.
  ///
  /// In en, this message translates to:
  /// **'Browse by language'**
  String get browseByLanguage;

  /// No description provided for @browseGenresTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a genre'**
  String get browseGenresTitle;

  /// No description provided for @browseCountriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a country'**
  String get browseCountriesTitle;

  /// No description provided for @browseCountriesHint.
  ///
  /// In en, this message translates to:
  /// **'Popular films streaming in each country.'**
  String get browseCountriesHint;

  /// Title of the film list for one country.
  ///
  /// In en, this message translates to:
  /// **'Streaming in {country}'**
  String browseStreamingIn(String country);

  /// No description provided for @browseLanguagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a language'**
  String get browseLanguagesTitle;

  /// No description provided for @browsePickEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pick from right now.'**
  String get browsePickEmpty;

  /// No description provided for @browseLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get browseLanguageEn;

  /// No description provided for @browseLanguageFr.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get browseLanguageFr;

  /// No description provided for @browseLanguageEs.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get browseLanguageEs;

  /// No description provided for @browseLanguageIt.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get browseLanguageIt;

  /// No description provided for @browseLanguageDe.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get browseLanguageDe;

  /// No description provided for @browseLanguagePt.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get browseLanguagePt;

  /// No description provided for @browseLanguageRu.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get browseLanguageRu;

  /// No description provided for @browseLanguageAr.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get browseLanguageAr;

  /// No description provided for @browseLanguageTr.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get browseLanguageTr;

  /// No description provided for @browseLanguageHi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get browseLanguageHi;

  /// No description provided for @browseLanguageKo.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get browseLanguageKo;

  /// No description provided for @browseLanguageJa.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get browseLanguageJa;

  /// No description provided for @browseLanguageZh.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get browseLanguageZh;

  /// No description provided for @browseLanguageSv.
  ///
  /// In en, this message translates to:
  /// **'Swedish'**
  String get browseLanguageSv;

  /// No description provided for @overviewPlayTrailer.
  ///
  /// In en, this message translates to:
  /// **'Trailer'**
  String get overviewPlayTrailer;

  /// No description provided for @overviewTrailerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the trailer.'**
  String get overviewTrailerUnavailable;

  /// No description provided for @overviewLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get overviewLoading;

  /// No description provided for @overviewNoCastCrew.
  ///
  /// In en, this message translates to:
  /// **'No cast and crew information yet.'**
  String get overviewNoCastCrew;

  /// No description provided for @overviewOfferStream.
  ///
  /// In en, this message translates to:
  /// **'Stream'**
  String get overviewOfferStream;

  /// No description provided for @overviewOfferFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get overviewOfferFree;

  /// No description provided for @overviewOfferTvProvider.
  ///
  /// In en, this message translates to:
  /// **'With a TV provider'**
  String get overviewOfferTvProvider;

  /// No description provided for @overviewOfferRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get overviewOfferRent;

  /// No description provided for @overviewOfferBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get overviewOfferBuy;

  /// No description provided for @overviewCloseTrailer.
  ///
  /// In en, this message translates to:
  /// **'Close trailer'**
  String get overviewCloseTrailer;

  /// Film page: puts the film on the watchlist. As short as Watched.
  ///
  /// In en, this message translates to:
  /// **'To Watch'**
  String get filmToWatch;

  /// Film page: a row of films.
  ///
  /// In en, this message translates to:
  /// **'Similar Films'**
  String get filmSimilar;

  /// Film page: a row of films.
  ///
  /// In en, this message translates to:
  /// **'Related Films'**
  String get filmRelated;

  /// No description provided for @filmSuggest.
  ///
  /// In en, this message translates to:
  /// **'Recommend'**
  String get filmSuggest;

  /// No description provided for @filmListFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update your list. Try again.'**
  String get filmListFailed;

  /// No description provided for @filmExperience.
  ///
  /// In en, this message translates to:
  /// **'Your experience'**
  String get filmExperience;

  /// No description provided for @filmFeelingsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose up to 3'**
  String get filmFeelingsHint;

  /// No description provided for @filmFeelingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 3 picked'**
  String filmFeelingsCount(String count);

  /// No description provided for @filmFeelingsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get filmFeelingsSave;

  /// No description provided for @filmFeelingsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get filmFeelingsClear;

  /// No description provided for @feelingOthers.
  ///
  /// In en, this message translates to:
  /// **'{feeling}: {count, plural, =0{you\'re the first} =1{1 other felt it too} other{{count} others felt it too}}'**
  String feelingOthers(String feeling, int count);

  /// No description provided for @feelingNoRoom.
  ///
  /// In en, this message translates to:
  /// **'Three is the most. Tap one of yours to take it off.'**
  String get feelingNoRoom;

  /// No description provided for @feelingSayWhy.
  ///
  /// In en, this message translates to:
  /// **'Say why'**
  String get feelingSayWhy;

  /// No description provided for @filmAudiencePositive.
  ///
  /// In en, this message translates to:
  /// **'enjoyed it'**
  String get filmAudiencePositive;

  /// No description provided for @filmYourTakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your take'**
  String get filmYourTakeTitle;

  /// No description provided for @filmTakeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 take} other{{count} takes}}'**
  String filmTakeCount(int count);

  /// No description provided for @filmTopTake.
  ///
  /// In en, this message translates to:
  /// **'Hot Take'**
  String get filmTopTake;

  /// No description provided for @filmShowMoreTakes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 more take} other{Show {count} more takes}}'**
  String filmShowMoreTakes(int count);

  /// No description provided for @filmShowLessTakes.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get filmShowLessTakes;

  /// No description provided for @filmShareYourTake.
  ///
  /// In en, this message translates to:
  /// **'Share your take'**
  String get filmShareYourTake;

  /// No description provided for @filmAddTake.
  ///
  /// In en, this message translates to:
  /// **'Add take'**
  String get filmAddTake;

  /// No description provided for @overviewFriendStoryNew.
  ///
  /// In en, this message translates to:
  /// **'{name}, new: {feeling}'**
  String overviewFriendStoryNew(String name, String feeling);

  /// No description provided for @overviewFriendStorySeen.
  ///
  /// In en, this message translates to:
  /// **'{name}: {feeling}'**
  String overviewFriendStorySeen(String name, String feeling);

  /// No description provided for @filmPersonFeelings.
  ///
  /// In en, this message translates to:
  /// **'Felt: {feelings}'**
  String filmPersonFeelings(String feelings);

  /// No description provided for @filmTakeComments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No comments} =1{1 comment} other{{count} comments}}'**
  String filmTakeComments(int count);

  /// No description provided for @personBiography.
  ///
  /// In en, this message translates to:
  /// **'Biography'**
  String get personBiography;

  /// No description provided for @personFilmography.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get personFilmography;

  /// No description provided for @personHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get personHeight;

  /// No description provided for @personBorn.
  ///
  /// In en, this message translates to:
  /// **'Born'**
  String get personBorn;

  /// No description provided for @personDied.
  ///
  /// In en, this message translates to:
  /// **'Died'**
  String get personDied;

  /// No description provided for @personNoFilms.
  ///
  /// In en, this message translates to:
  /// **'No movies found for this person yet.'**
  String get personNoFilms;

  /// No description provided for @personLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this person\'s page.'**
  String get personLoadFailed;

  /// No description provided for @personAsCharacter.
  ///
  /// In en, this message translates to:
  /// **'as {character}'**
  String personAsCharacter(String character);

  /// No description provided for @createScrollDown.
  ///
  /// In en, this message translates to:
  /// **'Scroll down'**
  String get createScrollDown;

  /// No description provided for @reviewAlreadyShared.
  ///
  /// In en, this message translates to:
  /// **'You already shared this take.'**
  String get reviewAlreadyShared;

  /// No description provided for @reviewNeedsFeeling.
  ///
  /// In en, this message translates to:
  /// **'Pick how the film made you feel first, then share your take.'**
  String get reviewNeedsFeeling;

  /// No description provided for @reviewYourTake.
  ///
  /// In en, this message translates to:
  /// **'Your take — others react to it'**
  String get reviewYourTake;

  /// No description provided for @reviewBeFirstComment.
  ///
  /// In en, this message translates to:
  /// **'Be the first to comment on this take.'**
  String get reviewBeFirstComment;

  /// No description provided for @takeMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get takeMenuTooltip;

  /// No description provided for @takeActionShare.
  ///
  /// In en, this message translates to:
  /// **'Send to friends'**
  String get takeActionShare;

  /// No description provided for @takeActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get takeActionEdit;

  /// No description provided for @takeActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get takeActionDelete;

  /// No description provided for @takeActionReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get takeActionReport;

  /// No description provided for @takeEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get takeEdited;

  /// No description provided for @takeCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get takeCancel;

  /// No description provided for @takeEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit your take'**
  String get takeEditTitle;

  /// No description provided for @takeEditSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get takeEditSave;

  /// No description provided for @takeEditSaved.
  ///
  /// In en, this message translates to:
  /// **'Your take was updated.'**
  String get takeEditSaved;

  /// No description provided for @takeEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your changes. Try again.'**
  String get takeEditFailed;

  /// No description provided for @takeDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this take?'**
  String get takeDeleteTitle;

  /// No description provided for @takeDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed for everyone, along with its comments.'**
  String get takeDeleteBody;

  /// No description provided for @takeDeleted.
  ///
  /// In en, this message translates to:
  /// **'Take deleted.'**
  String get takeDeleted;

  /// No description provided for @takeDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete it. Try again.'**
  String get takeDeleteFailed;

  /// No description provided for @takeReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this take'**
  String get takeReportTitle;

  /// No description provided for @takeReportHint.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting it? Only moderators see reports.'**
  String get takeReportHint;

  /// No description provided for @takeReportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get takeReportSpam;

  /// No description provided for @takeReportHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment or bullying'**
  String get takeReportHarassment;

  /// No description provided for @takeReportHate.
  ///
  /// In en, this message translates to:
  /// **'Hate speech'**
  String get takeReportHate;

  /// No description provided for @takeReportSpoiler.
  ///
  /// In en, this message translates to:
  /// **'Unmarked spoiler'**
  String get takeReportSpoiler;

  /// No description provided for @takeReportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get takeReportOther;

  /// No description provided for @takeReportDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Add details (optional)'**
  String get takeReportDetailsHint;

  /// No description provided for @takeReportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get takeReportSend;

  /// No description provided for @takeReportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks. Our team will review it.'**
  String get takeReportThanks;

  /// No description provided for @takeReportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the report. Try again.'**
  String get takeReportFailed;

  /// No description provided for @takeShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Send to friends'**
  String get takeShareTitle;

  /// No description provided for @takeShareMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Add a message (optional)'**
  String get takeShareMessageHint;

  /// No description provided for @takeShareNoFriends.
  ///
  /// In en, this message translates to:
  /// **'Add friends to send them takes.'**
  String get takeShareNoFriends;

  /// No description provided for @takeShareFriendsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your friends.'**
  String get takeShareFriendsFailed;

  /// No description provided for @takeShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send it. Try again.'**
  String get takeShareFailed;

  /// No description provided for @notificationTakeGone.
  ///
  /// In en, this message translates to:
  /// **'This take is no longer available.'**
  String get notificationTakeGone;

  /// No description provided for @mentionSuggestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Mention a friend'**
  String get mentionSuggestionsLabel;

  /// No description provided for @takeShareSend.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Send} =1{Send to 1 friend} other{Send to {count} friends}}'**
  String takeShareSend(int count);

  /// No description provided for @takeShareSent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sent to 1 friend} other{Sent to {count} friends}}'**
  String takeShareSent(int count);

  /// No description provided for @notificationTakeShared.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you a take'**
  String notificationTakeShared(String name);

  /// Name of a review vote, read by screen readers and tooltips; the button shows only an icon.
  ///
  /// In en, this message translates to:
  /// **'Up'**
  String get reviewVoteUp;

  /// Name of a review vote, read by screen readers and tooltips; the button shows only an icon.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get reviewVoteDraw;

  /// Name of a review vote, read by screen readers and tooltips; the button shows only an icon.
  ///
  /// In en, this message translates to:
  /// **'Down'**
  String get reviewVoteDown;

  /// No description provided for @storyTake.
  ///
  /// In en, this message translates to:
  /// **'Shared a take on {film}'**
  String storyTake(String film);

  /// No description provided for @storyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Asked about {film}'**
  String storyQuestion(String film);

  /// No description provided for @storyDiscussion.
  ///
  /// In en, this message translates to:
  /// **'Started a discussion on {film}'**
  String storyDiscussion(String film);

  /// No description provided for @storyPoll.
  ///
  /// In en, this message translates to:
  /// **'Made a poll about {film}'**
  String storyPoll(String film);

  /// No description provided for @storyScene.
  ///
  /// In en, this message translates to:
  /// **'Shared a scene from {film}'**
  String storyScene(String film);

  /// No description provided for @storyComment.
  ///
  /// In en, this message translates to:
  /// **'Commented on a post about {film}'**
  String storyComment(String film);

  /// No description provided for @storyUnknownFilm.
  ///
  /// In en, this message translates to:
  /// **'a film'**
  String get storyUnknownFilm;

  /// No description provided for @storyOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get storyOpen;

  /// No description provided for @storyClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get storyClose;

  /// No description provided for @storyRingLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s story'**
  String storyRingLabel(String name);

  /// No description provided for @storiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Friends\' stories'**
  String get storiesTitle;

  /// No description provided for @inboxUnreadFilter.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get inboxUnreadFilter;

  /// No description provided for @chatDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get chatDraft;

  /// No description provided for @chatNewMessages.
  ///
  /// In en, this message translates to:
  /// **'New messages'**
  String get chatNewMessages;

  /// No description provided for @chatSearchHere.
  ///
  /// In en, this message translates to:
  /// **'Search in this chat'**
  String get chatSearchHere;

  /// No description provided for @chatSearchPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous result'**
  String get chatSearchPrevious;

  /// No description provided for @chatSearchNext.
  ///
  /// In en, this message translates to:
  /// **'Next result'**
  String get chatSearchNext;

  /// No description provided for @chatToNewest.
  ///
  /// In en, this message translates to:
  /// **'Go to the newest message'**
  String get chatToNewest;

  /// No description provided for @inboxSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get inboxSearch;

  /// No description provided for @inboxSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search conversations'**
  String get inboxSearchHint;

  /// No description provided for @inboxCloseSearch.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get inboxCloseSearch;

  /// No description provided for @inboxUnreadOnly.
  ///
  /// In en, this message translates to:
  /// **'Show only unread'**
  String get inboxUnreadOnly;

  /// No description provided for @inboxAddFriend.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get inboxAddFriend;

  /// No description provided for @inboxCreate.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get inboxCreate;

  /// No description provided for @inboxNewMessage.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get inboxNewMessage;

  /// No description provided for @inboxCreateGroup.
  ///
  /// In en, this message translates to:
  /// **'Create a group'**
  String get inboxCreateGroup;

  /// No description provided for @inboxAllChats.
  ///
  /// In en, this message translates to:
  /// **'All chats'**
  String get inboxAllChats;

  /// No description provided for @inboxAllFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inboxAllFilter;

  /// No description provided for @inboxGroupsFilter.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get inboxGroupsFilter;

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Message a friend to start chatting.'**
  String get inboxEmptyBody;

  /// No description provided for @inboxNoResults.
  ///
  /// In en, this message translates to:
  /// **'No conversations found'**
  String get inboxNoResults;

  /// No description provided for @inboxLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your messages.'**
  String get inboxLoadFailed;

  /// No description provided for @inboxYouSaid.
  ///
  /// In en, this message translates to:
  /// **'You: {text}'**
  String inboxYouSaid(String text);

  /// No description provided for @inboxNoMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get inboxNoMessagesYet;

  /// No description provided for @inboxGroupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get inboxGroupName;

  /// No description provided for @inboxPickFriends.
  ///
  /// In en, this message translates to:
  /// **'Choose friends'**
  String get inboxPickFriends;

  /// No description provided for @inboxPickFriend.
  ///
  /// In en, this message translates to:
  /// **'Message a friend'**
  String get inboxPickFriend;

  /// No description provided for @inboxNoFriends.
  ///
  /// In en, this message translates to:
  /// **'Add friends first to chat with them.'**
  String get inboxNoFriends;

  /// No description provided for @inboxCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get inboxCreateAction;

  /// No description provided for @inboxCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get inboxCancel;

  /// No description provided for @inboxCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create it. Try again.'**
  String get inboxCreateFailed;

  /// No description provided for @inboxMembers.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String inboxMembers(int count);

  /// No description provided for @inboxGroupPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a group photo'**
  String get inboxGroupPhoto;

  /// No description provided for @inboxGroupDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get inboxGroupDescription;

  /// No description provided for @inboxPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Created, but the photo didn\'t upload.'**
  String get inboxPhotoFailed;

  /// No description provided for @chatOpenInfo.
  ///
  /// In en, this message translates to:
  /// **'Group info'**
  String get chatOpenInfo;

  /// No description provided for @groupInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Group info'**
  String get groupInfoTitle;

  /// No description provided for @groupInfoDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get groupInfoDescription;

  /// No description provided for @groupInfoNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description yet.'**
  String get groupInfoNoDescription;

  /// No description provided for @groupInfoMembers.
  ///
  /// In en, this message translates to:
  /// **'Members · {count}'**
  String groupInfoMembers(int count);

  /// No description provided for @groupInfoYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get groupInfoYou;

  /// No description provided for @groupInfoCreator.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get groupInfoCreator;

  /// No description provided for @inboxUnreadLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String inboxUnreadLabel(int count);

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Send a message'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatStart.
  ///
  /// In en, this message translates to:
  /// **'Start the conversation'**
  String get chatStart;

  /// No description provided for @chatSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Message not sent. Try again.'**
  String get chatSendFailed;

  /// No description provided for @inboxSelectChat.
  ///
  /// In en, this message translates to:
  /// **'Pick a conversation to start chatting'**
  String get inboxSelectChat;

  /// No description provided for @chatMenu.
  ///
  /// In en, this message translates to:
  /// **'Group menu'**
  String get chatMenu;

  /// No description provided for @chatReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get chatReport;

  /// No description provided for @chatLeaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get chatLeaveGroup;

  /// No description provided for @chatShareBody.
  ///
  /// In en, this message translates to:
  /// **'Send the group to a conversation.'**
  String get chatShareBody;

  /// No description provided for @chatReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this group'**
  String get chatReportTitle;

  /// No description provided for @chatReportBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us what is wrong. Members are not notified.'**
  String get chatReportBody;

  /// No description provided for @chatReportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or scam'**
  String get chatReportSpam;

  /// No description provided for @chatReportHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get chatReportHarassment;

  /// No description provided for @chatReportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get chatReportOther;

  /// No description provided for @chatReportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent'**
  String get chatReportSent;

  /// No description provided for @chatCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get chatCancel;

  /// No description provided for @chatClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get chatClose;

  /// No description provided for @chatBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get chatBack;

  /// No description provided for @chatActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try again.'**
  String get chatActionFailed;

  /// No description provided for @chatPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get chatPinned;

  /// No description provided for @chatPinnedCount.
  ///
  /// In en, this message translates to:
  /// **'Pinned ({count})'**
  String chatPinnedCount(int count);

  /// No description provided for @chatReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get chatReply;

  /// No description provided for @chatReplyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String chatReplyingTo(String name);

  /// No description provided for @chatCancelReply.
  ///
  /// In en, this message translates to:
  /// **'Cancel reply'**
  String get chatCancelReply;

  /// No description provided for @chatPin.
  ///
  /// In en, this message translates to:
  /// **'Pin message'**
  String get chatPin;

  /// No description provided for @chatUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin message'**
  String get chatUnpin;

  /// No description provided for @chatMessagePinned.
  ///
  /// In en, this message translates to:
  /// **'Message pinned'**
  String get chatMessagePinned;

  /// No description provided for @chatMessageUnpinned.
  ///
  /// In en, this message translates to:
  /// **'Message unpinned'**
  String get chatMessageUnpinned;

  /// No description provided for @chatMention.
  ///
  /// In en, this message translates to:
  /// **'Mention {name}'**
  String chatMention(String name);

  /// No description provided for @chatViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get chatViewProfile;

  /// No description provided for @chatMoreReactions.
  ///
  /// In en, this message translates to:
  /// **'More reactions'**
  String get chatMoreReactions;

  /// No description provided for @chatNotified.
  ///
  /// In en, this message translates to:
  /// **'Notified {names}'**
  String chatNotified(String names);

  /// No description provided for @chatNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No one matches'**
  String get chatNoMatch;

  /// No description provided for @chatAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photo, video, movie or poll'**
  String get chatAdd;

  /// No description provided for @chatEmojiButton.
  ///
  /// In en, this message translates to:
  /// **'Emoji, GIFs and stickers'**
  String get chatEmojiButton;

  /// No description provided for @chatAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to chat'**
  String get chatAddTitle;

  /// No description provided for @chatPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chatPhoto;

  /// No description provided for @chatPhotoBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo from your device.'**
  String get chatPhotoBody;

  /// No description provided for @chatVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get chatVideo;

  /// No description provided for @chatVideoBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a video from your device.'**
  String get chatVideoBody;

  /// No description provided for @chatMovie.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get chatMovie;

  /// No description provided for @chatMovieBody.
  ///
  /// In en, this message translates to:
  /// **'Search a film and share it as a card.'**
  String get chatMovieBody;

  /// No description provided for @chatPoll.
  ///
  /// In en, this message translates to:
  /// **'Poll'**
  String get chatPoll;

  /// No description provided for @chatPollBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the group a question.'**
  String get chatPollBody;

  /// No description provided for @chatSendPhoto.
  ///
  /// In en, this message translates to:
  /// **'Send photo'**
  String get chatSendPhoto;

  /// No description provided for @chatSendVideo.
  ///
  /// In en, this message translates to:
  /// **'Send video'**
  String get chatSendVideo;

  /// No description provided for @chatShareMovie.
  ///
  /// In en, this message translates to:
  /// **'Share movie'**
  String get chatShareMovie;

  /// No description provided for @chatNewPoll.
  ///
  /// In en, this message translates to:
  /// **'New poll'**
  String get chatNewPoll;

  /// No description provided for @chatCaption.
  ///
  /// In en, this message translates to:
  /// **'Add a caption'**
  String get chatCaption;

  /// No description provided for @chatPollQuestion.
  ///
  /// In en, this message translates to:
  /// **'Ask a question'**
  String get chatPollQuestion;

  /// No description provided for @chatPollOption.
  ///
  /// In en, this message translates to:
  /// **'Option {number}'**
  String chatPollOption(int number);

  /// No description provided for @chatAddOption.
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get chatAddOption;

  /// No description provided for @chatAllowedReactions.
  ///
  /// In en, this message translates to:
  /// **'Reactions allowed on this post'**
  String get chatAllowedReactions;

  /// No description provided for @chatAllowedReactionsBody.
  ///
  /// In en, this message translates to:
  /// **'Members can react with the emojis you choose. They hold a message to see them.'**
  String get chatAllowedReactionsBody;

  /// No description provided for @chatPollInvalid.
  ///
  /// In en, this message translates to:
  /// **'Add a question and at least two options'**
  String get chatPollInvalid;

  /// No description provided for @chatFileTooBig.
  ///
  /// In en, this message translates to:
  /// **'That file is too big (12 MB max)'**
  String get chatFileTooBig;

  /// No description provided for @chatSearchMovie.
  ///
  /// In en, this message translates to:
  /// **'Search a movie'**
  String get chatSearchMovie;

  /// No description provided for @chatSearchMovieHint.
  ///
  /// In en, this message translates to:
  /// **'Film title'**
  String get chatSearchMovieHint;

  /// No description provided for @chatNoMovie.
  ///
  /// In en, this message translates to:
  /// **'No movie found.'**
  String get chatNoMovie;

  /// No description provided for @chatVotes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 vote} other{{count} votes}}'**
  String chatVotes(int count);

  /// No description provided for @chatPlayVideo.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get chatPlayVideo;

  /// No description provided for @chatGif.
  ///
  /// In en, this message translates to:
  /// **'GIF'**
  String get chatGif;

  /// No description provided for @chatSticker.
  ///
  /// In en, this message translates to:
  /// **'Sticker'**
  String get chatSticker;

  /// No description provided for @chatTabEmoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get chatTabEmoji;

  /// No description provided for @chatTabGif.
  ///
  /// In en, this message translates to:
  /// **'GIF'**
  String get chatTabGif;

  /// No description provided for @chatTabStickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get chatTabStickers;

  /// No description provided for @chatSearchEmoji.
  ///
  /// In en, this message translates to:
  /// **'Find the perfect emoji'**
  String get chatSearchEmoji;

  /// No description provided for @chatSearchGif.
  ///
  /// In en, this message translates to:
  /// **'Search GIFs'**
  String get chatSearchGif;

  /// No description provided for @chatSearchStickers.
  ///
  /// In en, this message translates to:
  /// **'Search stickers'**
  String get chatSearchStickers;

  /// No description provided for @chatNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{query}”.'**
  String chatNothingFound(String query);

  /// No description provided for @chatCatFrequent.
  ///
  /// In en, this message translates to:
  /// **'Frequently used'**
  String get chatCatFrequent;

  /// No description provided for @chatCatFaces.
  ///
  /// In en, this message translates to:
  /// **'Faces'**
  String get chatCatFaces;

  /// No description provided for @chatCatHands.
  ///
  /// In en, this message translates to:
  /// **'Hands'**
  String get chatCatHands;

  /// No description provided for @chatCatObjects.
  ///
  /// In en, this message translates to:
  /// **'Objects'**
  String get chatCatObjects;

  /// No description provided for @chatCatSymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols'**
  String get chatCatSymbols;

  /// No description provided for @chatClosePicker.
  ///
  /// In en, this message translates to:
  /// **'Close picker'**
  String get chatClosePicker;

  /// No description provided for @sysPinned.
  ///
  /// In en, this message translates to:
  /// **'{name} pinned a message'**
  String sysPinned(String name);

  /// No description provided for @sysRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed {target} from the group'**
  String sysRemoved(String name, String target);

  /// No description provided for @sysLeft.
  ///
  /// In en, this message translates to:
  /// **'{name} left the group'**
  String sysLeft(String name);

  /// No description provided for @sysHeritage.
  ///
  /// In en, this message translates to:
  /// **'{name} made {target} Heritage creator'**
  String sysHeritage(String name, String target);

  /// No description provided for @sysPassed.
  ///
  /// In en, this message translates to:
  /// **'{name} passed the creator tag to {target} and left'**
  String sysPassed(String name, String target);

  /// No description provided for @sysVoteStarted.
  ///
  /// In en, this message translates to:
  /// **'{name} started a vote on keeping this group'**
  String sysVoteStarted(String name);

  /// No description provided for @sysVoteCancelled.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled the vote'**
  String sysVoteCancelled(String name);

  /// No description provided for @sysVoteKeep.
  ///
  /// In en, this message translates to:
  /// **'Most members voted to keep the group. Now choose a new owner.'**
  String get sysVoteKeep;

  /// No description provided for @sysVoteOwnerWon.
  ///
  /// In en, this message translates to:
  /// **'{target} won the vote and is now Heritage creator'**
  String sysVoteOwnerWon(String target);

  /// No description provided for @voteKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep this group?'**
  String get voteKeepTitle;

  /// No description provided for @voteKeepBody.
  ///
  /// In en, this message translates to:
  /// **'{name} asked to leave. Members have {time} left to vote. Most votes decide; a tie keeps the group.'**
  String voteKeepBody(String name, String time);

  /// No description provided for @voteStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get voteStay;

  /// No description provided for @voteDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get voteDelete;

  /// No description provided for @voteKeepTally.
  ///
  /// In en, this message translates to:
  /// **'Stay {stay} · Delete {delete}'**
  String voteKeepTally(int stay, int delete);

  /// No description provided for @voteOwnPoll.
  ///
  /// In en, this message translates to:
  /// **'You can\'t vote on your own poll.'**
  String get voteOwnPoll;

  /// No description provided for @voteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel poll and stay creator'**
  String get voteCancel;

  /// No description provided for @voteOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Who should own this group?'**
  String get voteOwnerTitle;

  /// No description provided for @voteOwnerBody.
  ///
  /// In en, this message translates to:
  /// **'The group is staying. Pick one member other than yourself. {time} left.'**
  String voteOwnerBody(String time);

  /// No description provided for @voteOwnerHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a member to vote.'**
  String get voteOwnerHint;

  /// No description provided for @voteOwnerChange.
  ///
  /// In en, this message translates to:
  /// **'You can change your vote until the poll ends.'**
  String get voteOwnerChange;

  /// No description provided for @voteTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String voteTimeLeft(int hours, int minutes);

  /// No description provided for @voteRunning.
  ///
  /// In en, this message translates to:
  /// **'A vote is already running'**
  String get voteRunning;

  /// No description provided for @leaveCreatorTitle.
  ///
  /// In en, this message translates to:
  /// **'You created this group'**
  String get leaveCreatorTitle;

  /// No description provided for @leaveCreatorBody.
  ///
  /// In en, this message translates to:
  /// **'Before you leave, choose what happens to the group.'**
  String get leaveCreatorBody;

  /// No description provided for @leavePass.
  ///
  /// In en, this message translates to:
  /// **'Pass the creator tag'**
  String get leavePass;

  /// No description provided for @leavePassBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a member. They take over right away.'**
  String get leavePassBody;

  /// No description provided for @leaveVote.
  ///
  /// In en, this message translates to:
  /// **'Let the group decide'**
  String get leaveVote;

  /// No description provided for @leaveVoteBody.
  ///
  /// In en, this message translates to:
  /// **'Members vote on keeping or deleting the group, then on who owns it. Each vote takes 24 hours.'**
  String get leaveVoteBody;

  /// No description provided for @leavePickTitle.
  ///
  /// In en, this message translates to:
  /// **'Who takes over?'**
  String get leavePickTitle;

  /// No description provided for @leavePickBody.
  ///
  /// In en, this message translates to:
  /// **'They get the Heritage creator tag and keep report, share and boost.'**
  String get leavePickBody;

  /// No description provided for @leaveContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get leaveContinue;

  /// No description provided for @leavePassConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Pass the tag to {name} and leave?'**
  String leavePassConfirmTitle(String name);

  /// No description provided for @leavePassConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{name} becomes Heritage creator right away. You will leave the group.'**
  String leavePassConfirmBody(String name);

  /// No description provided for @leavePassConfirm.
  ///
  /// In en, this message translates to:
  /// **'Pass tag and leave'**
  String get leavePassConfirm;

  /// No description provided for @leaveVoteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Start the group vote?'**
  String get leaveVoteConfirmTitle;

  /// No description provided for @leaveVoteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Step 1: members vote to keep or delete the group for 24 hours. If most vote Stay, step 2 lets them choose the new owner for another 24 hours. You stay creator until it ends.'**
  String get leaveVoteConfirmBody;

  /// No description provided for @leaveVoteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Start vote'**
  String get leaveVoteConfirm;

  /// No description provided for @leaveSimpleTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave {group}?'**
  String leaveSimpleTitle(String group);

  /// No description provided for @leaveSimpleBody.
  ///
  /// In en, this message translates to:
  /// **'You will stop seeing messages from this group.'**
  String get leaveSimpleBody;

  /// No description provided for @confirmType.
  ///
  /// In en, this message translates to:
  /// **'To confirm, type {name}'**
  String confirmType(String name);

  /// No description provided for @groupInfoSearch.
  ///
  /// In en, this message translates to:
  /// **'Search members'**
  String get groupInfoSearch;

  /// No description provided for @groupInfoNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No members match “{query}”.'**
  String groupInfoNoMatch(String query);

  /// No description provided for @groupInfoHeritage.
  ///
  /// In en, this message translates to:
  /// **'Heritage creator'**
  String get groupInfoHeritage;

  /// No description provided for @memberViewProfileBody.
  ///
  /// In en, this message translates to:
  /// **'See {name}\'s films and collections.'**
  String memberViewProfileBody(String name);

  /// No description provided for @memberMakeHeritage.
  ///
  /// In en, this message translates to:
  /// **'Make Heritage creator'**
  String get memberMakeHeritage;

  /// No description provided for @memberMakeHeritageBody.
  ///
  /// In en, this message translates to:
  /// **'{name} takes over the group. You become a regular member.'**
  String memberMakeHeritageBody(String name);

  /// No description provided for @memberRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from group'**
  String get memberRemove;

  /// No description provided for @memberRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'{name} loses access to the group and its messages.'**
  String memberRemoveBody(String name);

  /// No description provided for @memberMakeHeritageTitle.
  ///
  /// In en, this message translates to:
  /// **'Make {name} Heritage creator?'**
  String memberMakeHeritageTitle(String name);

  /// No description provided for @memberMakeHeritageConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{name} gets the Heritage creator tag and can report, share and boost the group. You stay in the group as a regular member.'**
  String memberMakeHeritageConfirmBody(String name);

  /// No description provided for @memberRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String memberRemoveTitle(String name);

  /// No description provided for @memberRemoveConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will lose access to {group} and won\'t see new messages.'**
  String memberRemoveConfirmBody(String name, String group);

  /// No description provided for @memberRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String memberRemoveConfirm(String name);

  /// No description provided for @chatVideoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play this video.'**
  String get chatVideoFailed;

  /// No description provided for @chatPauseVideo.
  ///
  /// In en, this message translates to:
  /// **'Pause video'**
  String get chatPauseVideo;

  /// No description provided for @chatFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get chatFullScreen;

  /// No description provided for @chatMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get chatMute;

  /// No description provided for @chatUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get chatUnmute;

  /// No description provided for @chatMutedToast.
  ///
  /// In en, this message translates to:
  /// **'Chat muted'**
  String get chatMutedToast;

  /// No description provided for @chatUnmutedToast.
  ///
  /// In en, this message translates to:
  /// **'Chat unmuted'**
  String get chatUnmutedToast;

  /// No description provided for @chatPinChat.
  ///
  /// In en, this message translates to:
  /// **'Pin to top'**
  String get chatPinChat;

  /// No description provided for @chatUnpinChat.
  ///
  /// In en, this message translates to:
  /// **'Unpin from top'**
  String get chatUnpinChat;

  /// No description provided for @chatMarkUnread.
  ///
  /// In en, this message translates to:
  /// **'Mark as unread'**
  String get chatMarkUnread;

  /// No description provided for @chatMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get chatMarkRead;

  /// No description provided for @chatClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get chatClearHistory;

  /// No description provided for @chatClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the history?'**
  String get chatClearTitle;

  /// No description provided for @chatClearBody.
  ///
  /// In en, this message translates to:
  /// **'Every message so far disappears for you. The others still see them.'**
  String get chatClearBody;

  /// No description provided for @chatCleared.
  ///
  /// In en, this message translates to:
  /// **'History cleared'**
  String get chatCleared;

  /// No description provided for @chatDeleteChat.
  ///
  /// In en, this message translates to:
  /// **'Delete chat'**
  String get chatDeleteChat;

  /// No description provided for @chatDeleteChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this chat?'**
  String get chatDeleteChatTitle;

  /// No description provided for @chatDeleteChatBody.
  ///
  /// In en, this message translates to:
  /// **'It leaves your inbox and its history is cleared for you. It comes back if {name} writes again.'**
  String chatDeleteChatBody(String name);

  /// No description provided for @chatChatDeleted.
  ///
  /// In en, this message translates to:
  /// **'Chat deleted'**
  String get chatChatDeleted;

  /// No description provided for @chatBlock.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String chatBlock(String name);

  /// No description provided for @chatUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock {name}'**
  String chatUnblock(String name);

  /// No description provided for @chatBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String chatBlockTitle(String name);

  /// No description provided for @chatBlockBody.
  ///
  /// In en, this message translates to:
  /// **'Neither of you can message the other until you unblock them. They won\'t be told.'**
  String get chatBlockBody;

  /// No description provided for @chatBlockedToast.
  ///
  /// In en, this message translates to:
  /// **'{name} is blocked'**
  String chatBlockedToast(String name);

  /// No description provided for @chatUnblockedToast.
  ///
  /// In en, this message translates to:
  /// **'{name} is unblocked'**
  String chatUnblockedToast(String name);

  /// No description provided for @chatYouBlocked.
  ///
  /// In en, this message translates to:
  /// **'You blocked {name}.'**
  String chatYouBlocked(String name);

  /// No description provided for @chatBlockedYou.
  ///
  /// In en, this message translates to:
  /// **'You can\'t reply to this conversation.'**
  String get chatBlockedYou;

  /// No description provided for @chatBlockedPeople.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get chatBlockedPeople;

  /// No description provided for @chatNoBlocked.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone.'**
  String get chatNoBlocked;

  /// No description provided for @chatUnblockShort.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get chatUnblockShort;

  /// No description provided for @chatCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get chatCopy;

  /// No description provided for @chatCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get chatCopied;

  /// No description provided for @chatEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get chatEdit;

  /// No description provided for @chatEditing.
  ///
  /// In en, this message translates to:
  /// **'Editing message'**
  String get chatEditing;

  /// No description provided for @chatCancelEdit.
  ///
  /// In en, this message translates to:
  /// **'Cancel editing'**
  String get chatCancelEdit;

  /// No description provided for @chatDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatDeleteMessage;

  /// No description provided for @chatDeleteMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this message?'**
  String get chatDeleteMessageTitle;

  /// No description provided for @chatDeleteMessageBody.
  ///
  /// In en, this message translates to:
  /// **'It\'s deleted for everyone in the chat.'**
  String get chatDeleteMessageBody;

  /// No description provided for @chatMessageDeleted.
  ///
  /// In en, this message translates to:
  /// **'This message was deleted'**
  String get chatMessageDeleted;

  /// No description provided for @chatEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get chatEdited;

  /// No description provided for @chatReportMessage.
  ///
  /// In en, this message translates to:
  /// **'Report message'**
  String get chatReportMessage;

  /// No description provided for @chatReportHate.
  ///
  /// In en, this message translates to:
  /// **'Hate speech'**
  String get chatReportHate;

  /// No description provided for @chatReportNsfw.
  ///
  /// In en, this message translates to:
  /// **'Sexual content'**
  String get chatReportNsfw;

  /// No description provided for @chatSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get chatSeen;

  /// No description provided for @chatAddMembers.
  ///
  /// In en, this message translates to:
  /// **'Add members'**
  String get chatAddMembers;

  /// No description provided for @chatAddMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to {name}'**
  String chatAddMembersTitle(String name);

  /// No description provided for @chatAddMembersNone.
  ///
  /// In en, this message translates to:
  /// **'All your friends are already here.'**
  String get chatAddMembersNone;

  /// No description provided for @chatAddSelected.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get chatAddSelected;

  /// No description provided for @chatMembersAdded.
  ///
  /// In en, this message translates to:
  /// **'Members added'**
  String get chatMembersAdded;

  /// No description provided for @chatConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get chatConfirm;

  /// No description provided for @chatViewProfileMenu.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get chatViewProfileMenu;

  /// No description provided for @inboxChatOptions.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String inboxChatOptions(String name);

  /// No description provided for @inboxPinnedLabel.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get inboxPinnedLabel;

  /// No description provided for @inboxMutedLabel.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get inboxMutedLabel;

  /// No description provided for @sysAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added {target}'**
  String sysAdded(String name, String target);

  /// No description provided for @homeTopicFirstReply.
  ///
  /// In en, this message translates to:
  /// **'Be the first to reply'**
  String get homeTopicFirstReply;

  /// No description provided for @homeFriendsActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Friends Activity'**
  String get homeFriendsActivityTitle;

  /// No description provided for @homeFriendsActivityResize.
  ///
  /// In en, this message translates to:
  /// **'Resize friends activity'**
  String get homeFriendsActivityResize;

  /// No description provided for @topicTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get topicTitleHint;

  /// No description provided for @topicSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get topicSeeMore;

  /// No description provided for @topicCommentsExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand comments'**
  String get topicCommentsExpand;

  /// No description provided for @topicCommentsShrink.
  ///
  /// In en, this message translates to:
  /// **'Shrink comments'**
  String get topicCommentsShrink;

  /// No description provided for @chatTakeShared.
  ///
  /// In en, this message translates to:
  /// **'Shared a take'**
  String get chatTakeShared;

  /// No description provided for @chatTopicShared.
  ///
  /// In en, this message translates to:
  /// **'Shared a topic'**
  String get chatTopicShared;

  /// No description provided for @chatTaggedYou.
  ///
  /// In en, this message translates to:
  /// **'Tagged you in a comment'**
  String get chatTaggedYou;

  /// No description provided for @chatYouTagged.
  ///
  /// In en, this message translates to:
  /// **'You tagged them in a comment'**
  String get chatYouTagged;

  /// No description provided for @chatTaggedThem.
  ///
  /// In en, this message translates to:
  /// **'Tagged them in a comment'**
  String get chatTaggedThem;

  /// No description provided for @chatYouSharedTopic.
  ///
  /// In en, this message translates to:
  /// **'You shared a topic'**
  String get chatYouSharedTopic;

  /// No description provided for @chatYouSharedTake.
  ///
  /// In en, this message translates to:
  /// **'You shared a take'**
  String get chatYouSharedTake;

  /// No description provided for @commentAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get commentAddPhoto;

  /// No description provided for @commentRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get commentRemovePhoto;

  /// No description provided for @takeFeltLabel.
  ///
  /// In en, this message translates to:
  /// **'Felt'**
  String get takeFeltLabel;

  /// Title and pen-button label for editing a home film list.
  ///
  /// In en, this message translates to:
  /// **'Edit {list}'**
  String homeEditList(String list);

  /// Edit film list page.
  ///
  /// In en, this message translates to:
  /// **'Add a film'**
  String get homeEditListAdd;

  /// Remove button label on the edit list page.
  ///
  /// In en, this message translates to:
  /// **'Remove {title}'**
  String homeEditListRemove(String title);

  /// Edit film list page.
  ///
  /// In en, this message translates to:
  /// **'No films here yet.'**
  String get homeEditListEmpty;

  /// Edit film list page.
  ///
  /// In en, this message translates to:
  /// **'Your Top 5 is full. Remove a film to add another.'**
  String get homeEditListFull;

  /// Hint on the Watchlist edit page's cover wall before the first touch.
  ///
  /// In en, this message translates to:
  /// **'Drag your finger over the covers'**
  String get homeLensHint;

  /// Open button for the picked film on the cover wall.
  ///
  /// In en, this message translates to:
  /// **'Open {title}'**
  String homeLensOpen(String title);

  /// Tooltip of the ⋮ menu on the edit list page.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get homeListMore;

  /// Menu item that shares the list as text.
  ///
  /// In en, this message translates to:
  /// **'Share your list'**
  String get homeListShare;

  /// Menu item and page title: the cover wall that lands on a random film.
  ///
  /// In en, this message translates to:
  /// **'Pick at random'**
  String get homeListRandom;

  /// Button on the random page that picks another film.
  ///
  /// In en, this message translates to:
  /// **'Pick another'**
  String get homeListShuffle;

  /// First line of a shared list.
  ///
  /// In en, this message translates to:
  /// **'My {list} on BFilm:'**
  String homeListShareText(String list);

  /// The heart reaction on takes and topics (tooltip and screen reader).
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get takeHeartLike;

  /// Screen reader count of hearts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No likes} =1{1 like} other{{count} likes}}'**
  String takeHeartCount(int count);

  /// Movie lists: myListsTitle
  ///
  /// In en, this message translates to:
  /// **'My Lists'**
  String get myListsTitle;

  /// Movie lists: myListsHint
  ///
  /// In en, this message translates to:
  /// **'Lists you made and posted'**
  String get myListsHint;

  /// Movie lists: friendsListsTitle
  ///
  /// In en, this message translates to:
  /// **'Friends\' lists'**
  String get friendsListsTitle;

  /// Movie lists: friendsListsHint
  ///
  /// In en, this message translates to:
  /// **'What your friends put together'**
  String get friendsListsHint;

  /// Movie lists: listNew
  ///
  /// In en, this message translates to:
  /// **'Create list'**
  String get listNew;

  /// Movie lists: listsEmptyMine
  ///
  /// In en, this message translates to:
  /// **'Your taste, your list. Name it and add films.'**
  String get listsEmptyMine;

  /// Movie lists: listCreateTitle
  ///
  /// In en, this message translates to:
  /// **'Create list'**
  String get listCreateTitle;

  /// Movie lists: listNameLabel
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get listNameLabel;

  /// Movie lists: listNameHint
  ///
  /// In en, this message translates to:
  /// **'Best heist films'**
  String get listNameHint;

  /// Movie lists: listSearchHint
  ///
  /// In en, this message translates to:
  /// **'Search films to add'**
  String get listSearchHint;

  /// Movie lists: listAddFilm
  ///
  /// In en, this message translates to:
  /// **'Add {title}'**
  String listAddFilm(String title);

  /// Movie lists: listRemoveFilm
  ///
  /// In en, this message translates to:
  /// **'Remove {title}'**
  String listRemoveFilm(String title);

  /// Movie lists: listPost
  ///
  /// In en, this message translates to:
  /// **'Post list'**
  String get listPost;

  /// Movie lists: listFilmCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 film} other{{count} films}}'**
  String listFilmCount(int count);

  /// Movie lists: listBy
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String listBy(String name);

  /// Tag identifying a movie-list post in Explore
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get exploreCollectionTag;

  /// Explore movie-list overflow action
  ///
  /// In en, this message translates to:
  /// **'Open list'**
  String get exploreCollectionOpen;

  /// Movie lists: listCommentsTitle
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get listCommentsTitle;

  /// Movie lists: listCommentHint
  ///
  /// In en, this message translates to:
  /// **'Add a comment'**
  String get listCommentHint;

  /// Movie lists: listCommentsEmpty
  ///
  /// In en, this message translates to:
  /// **'No comments yet. Say what you think of this list.'**
  String get listCommentsEmpty;

  /// Movie lists: listCommentCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No comments} =1{1 comment} other{{count} comments}}'**
  String listCommentCount(int count);

  /// Follow the owner of a movie list.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get listFollowAction;

  /// Error shown when a list owner's relationship status cannot load.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load follow status.'**
  String get listFollowStatusFailed;

  /// Movie lists: listDelete
  ///
  /// In en, this message translates to:
  /// **'Delete list'**
  String get listDelete;

  /// Movie lists: listDeleteConfirm
  ///
  /// In en, this message translates to:
  /// **'Delete this list? This can\'t be undone.'**
  String get listDeleteConfirm;

  /// Movie lists: listCancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get listCancel;

  /// Movie lists: listPostFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t post the list. Try again.'**
  String get listPostFailed;

  /// Movie lists: listLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load lists.'**
  String get listLoadFailed;

  /// Movie lists: listPicked
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No films yet} =1{1 film picked} other{{count} films picked}}'**
  String listPicked(int count);

  /// Movie lists: listSearchEmpty
  ///
  /// In en, this message translates to:
  /// **'No films found.'**
  String get listSearchEmpty;

  /// Movie lists: listSendFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send. Try again.'**
  String get listSendFailed;

  /// Top-right button on a topic you did not write: save it to your profile.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get takeActionSave;

  /// Tooltip of the Save button once the topic is saved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get takeActionUnsave;

  /// Shown after saving a topic.
  ///
  /// In en, this message translates to:
  /// **'Saved to your profile'**
  String get takeSavedToast;

  /// Shown after unsaving a topic.
  ///
  /// In en, this message translates to:
  /// **'Removed from your saved topics'**
  String get takeUnsavedToast;

  /// Shown when saving a topic failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get takeSaveFailed;

  /// Profile section with the topics you saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get profileSavedTitle;

  /// Empty state of the saved topics section.
  ///
  /// In en, this message translates to:
  /// **'Topics you save show up here.'**
  String get profileSavedEmpty;

  /// Top-right button on a list page: share it.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get listShare;

  /// No description provided for @listFilmSeeAllTakes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{See the take} other{See all {count} takes}}'**
  String listFilmSeeAllTakes(int count);

  /// No description provided for @listFilmFirstTake.
  ///
  /// In en, this message translates to:
  /// **'No takes yet. Be the first to give it a take.'**
  String get listFilmFirstTake;

  /// No description provided for @listFilmWriteTake.
  ///
  /// In en, this message translates to:
  /// **'Write a take'**
  String get listFilmWriteTake;

  /// First line of the shared text of a list; the films follow, one per line.
  ///
  /// In en, this message translates to:
  /// **'{name} — a list by {owner} on Film Wise'**
  String listShareText(String name, String owner);

  /// Top-right button on someone else's list: save it to your profile.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get listSave;

  /// The Save button on a list once it is saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get listSavedNow;

  /// Tooltip of the Save button once the list is saved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get listUnsave;

  /// Screen-reader label for the save count on your own list card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No saves yet} =1{Saved by 1 person} other{Saved by {count} people}}'**
  String listSaveCount(int count);

  /// Shown after saving a list.
  ///
  /// In en, this message translates to:
  /// **'List saved to your profile'**
  String get listSavedToast;

  /// Shown after unsaving a list.
  ///
  /// In en, this message translates to:
  /// **'List removed from your saved lists'**
  String get listUnsavedToast;

  /// Shown when saving a list failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the list. Try again.'**
  String get listSaveFailed;

  /// Top-right button on your own list: edit it.
  ///
  /// In en, this message translates to:
  /// **'Edit list'**
  String get listEdit;

  /// Title of the screen that edits a list.
  ///
  /// In en, this message translates to:
  /// **'Edit list'**
  String get listEditTitle;

  /// Button that saves the edited list.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get listSaveChanges;

  /// Profile section with the lists you saved.
  ///
  /// In en, this message translates to:
  /// **'Saved lists'**
  String get savedListsTitle;

  /// Subtitle of the saved lists section.
  ///
  /// In en, this message translates to:
  /// **'Lists you kept from others'**
  String get savedListsHint;

  /// Tooltip of the ⋮ menu on a list page (Share, Edit, Delete, Save).
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get listMenuTooltip;

  /// Share sheet of a list when you have no friends yet.
  ///
  /// In en, this message translates to:
  /// **'Add friends to send them lists.'**
  String get listShareNoFriends;

  /// Label on a list card a friend sent you in the chat.
  ///
  /// In en, this message translates to:
  /// **'Shared a list'**
  String get chatListShared;

  /// Label on a list card you sent in the chat.
  ///
  /// In en, this message translates to:
  /// **'You shared a list'**
  String get chatYouSharedList;

  /// Notifications: top-right action that marks every notification read.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// Notifications: filter tab showing everything.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notificationsTabAll;

  /// Notifications: filter tab for takes friends sent you.
  ///
  /// In en, this message translates to:
  /// **'Takes'**
  String get notificationsTabTakes;

  /// Notifications: section heading over unread notifications.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get notificationsGroupNew;

  /// Notifications: section heading over read notifications.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsGroupEarlier;

  /// Notifications: shown on a friend request after accepting it.
  ///
  /// In en, this message translates to:
  /// **'You\'re now friends'**
  String get notificationsNowFriends;

  /// Notifications: toast after declining a friend request, with Undo.
  ///
  /// In en, this message translates to:
  /// **'Request from {name} declined'**
  String notificationsRequestDeclined(String name);

  /// Notifications: action on the decline toast that brings the request back.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get notificationsUndo;

  /// Notifications: short time for something under a minute old.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get notificationsTimeNow;

  /// Notifications: short time in minutes, like 5m.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String notificationsTimeMinutes(int count);

  /// Notifications: short time in hours, like 3h.
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String notificationsTimeHours(int count);

  /// Notifications: time for something from yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notificationsTimeYesterday;

  /// Notifications: short time in days, like 4d.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String notificationsTimeDays(int count);

  /// Notifications: screen-reader label for a tab's unread count.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String notificationsUnreadCount(int count);

  /// No description provided for @profileFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get profileFilterAll;

  /// No description provided for @profileFilterTakes.
  ///
  /// In en, this message translates to:
  /// **'Takes'**
  String get profileFilterTakes;

  /// No description provided for @profileFilterLists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get profileFilterLists;

  /// No description provided for @profileAddBio.
  ///
  /// In en, this message translates to:
  /// **'Add a bio'**
  String get profileAddBio;

  /// No description provided for @profileSettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettingsTooltip;

  /// No description provided for @profileFollowersLower.
  ///
  /// In en, this message translates to:
  /// **'followers'**
  String get profileFollowersLower;

  /// No description provided for @profileFollowingLower.
  ///
  /// In en, this message translates to:
  /// **'following'**
  String get profileFollowingLower;

  /// No description provided for @challengesTitle.
  ///
  /// In en, this message translates to:
  /// **'Watch Challenges'**
  String get challengesTitle;

  /// No description provided for @challengesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search challenges or films'**
  String get challengesSearchHint;

  /// No description provided for @challengesClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get challengesClearSearch;

  /// No description provided for @challengesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load challenges.'**
  String get challengesLoadFailed;

  /// No description provided for @challengesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No challenges match.'**
  String get challengesEmpty;

  /// No description provided for @challengesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get challengesFilterAll;

  /// No description provided for @challengesFilterInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get challengesFilterInProgress;

  /// No description provided for @challengesFilterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get challengesFilterCompleted;

  /// No description provided for @challengesFilterNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get challengesFilterNotStarted;

  /// No description provided for @challengesFilterTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get challengesFilterTrending;

  /// No description provided for @challengesJoinedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person joined} other{{count} people joined}}'**
  String challengesJoinedCount(int count);

  /// No description provided for @challengesJoinedThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 joined this week} other{{count} joined this week}}'**
  String challengesJoinedThisWeek(int count);

  /// No description provided for @challengeBatmanTitle.
  ///
  /// In en, this message translates to:
  /// **'The Batman Saga'**
  String get challengeBatmanTitle;

  /// No description provided for @challengeBatmanBlurb.
  ///
  /// In en, this message translates to:
  /// **'Watch every Batman film.'**
  String get challengeBatmanBlurb;

  /// No description provided for @challengeProgress.
  ///
  /// In en, this message translates to:
  /// **'{watched} of {total} watched'**
  String challengeProgress(int watched, int total);

  /// No description provided for @challengeStart.
  ///
  /// In en, this message translates to:
  /// **'Start challenge'**
  String get challengeStart;

  /// No description provided for @challengeJoined.
  ///
  /// In en, this message translates to:
  /// **'Added {count} films to your watchlist'**
  String challengeJoined(int count);

  /// No description provided for @challengeKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep watching'**
  String get challengeKeepGoing;

  /// No description provided for @challengeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Challenge complete!'**
  String get challengeCompleted;

  /// No description provided for @challengeWatched.
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get challengeWatched;

  /// No description provided for @challengeQueued.
  ///
  /// In en, this message translates to:
  /// **'In To Watch'**
  String get challengeQueued;

  /// No description provided for @challengeTodo.
  ///
  /// In en, this message translates to:
  /// **'Not watched yet'**
  String get challengeTodo;

  /// No description provided for @challengeLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the challenge.'**
  String get challengeLoadFailed;

  /// No description provided for @challengeJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the challenge. Try again.'**
  String get challengeJoinFailed;

  /// No description provided for @challengeWizardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Wizarding World'**
  String get challengeWizardingTitle;

  /// No description provided for @challengeWizardingBlurb.
  ///
  /// In en, this message translates to:
  /// **'Watch all 8 Harry Potter films.'**
  String get challengeWizardingBlurb;

  /// No description provided for @challengeHungerGamesTitle.
  ///
  /// In en, this message translates to:
  /// **'The Hunger Games'**
  String get challengeHungerGamesTitle;

  /// No description provided for @challengeHungerGamesBlurb.
  ///
  /// In en, this message translates to:
  /// **'Survive all 5 Hunger Games films.'**
  String get challengeHungerGamesBlurb;

  /// Hint in the followers/following sheet search bar.
  ///
  /// In en, this message translates to:
  /// **'Search by username'**
  String get profileConnectionsSearch;

  /// Shown when no follower or following matches the search.
  ///
  /// In en, this message translates to:
  /// **'No one matches that name.'**
  String get profileConnectionsNoMatch;

  /// Post menu action that copies a link to the post.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get takeActionCopyLink;

  /// Snackbar after the post link is copied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get takeLinkCopied;

  /// No description provided for @profileEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditAction;

  /// No description provided for @profileJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get profileJoined;

  /// No description provided for @profileTopThree.
  ///
  /// In en, this message translates to:
  /// **'Top 3'**
  String get profileTopThree;

  /// No description provided for @profileNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get profileNothingSaved;

  /// No description provided for @profileSavedHint.
  ///
  /// In en, this message translates to:
  /// **'Takes, topics and lists you save show up here.'**
  String get profileSavedHint;

  /// No description provided for @profileTopFive.
  ///
  /// In en, this message translates to:
  /// **'Favorite Films'**
  String get profileTopFive;

  /// No description provided for @challengesGroupContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get challengesGroupContinue;

  /// No description provided for @challengesGroupNew.
  ///
  /// In en, this message translates to:
  /// **'Start something new'**
  String get challengesGroupNew;

  /// No description provided for @challengesContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Continue with {title}'**
  String challengesContinueWith(String title);

  /// No description provided for @challengesToGo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to go} other{{count} to go}}'**
  String challengesToGo(int count);

  /// No description provided for @challengesMarkedWatched.
  ///
  /// In en, this message translates to:
  /// **'Marked {title} as watched'**
  String challengesMarkedWatched(String title);

  /// No description provided for @challengesUnmarkedWatched.
  ///
  /// In en, this message translates to:
  /// **'Removed {title} from watched'**
  String challengesUnmarkedWatched(String title);

  /// No description provided for @challengesMarkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update your watched films. Try again.'**
  String get challengesMarkFailed;

  /// No description provided for @challengesUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get challengesUndo;

  /// Screen reader label for a challenge poster: film title and whether it is watched.
  ///
  /// In en, this message translates to:
  /// **'{title}, {status}'**
  String challengesPosterLabel(String title, String status);

  /// No description provided for @challengesNoMatchHint.
  ///
  /// In en, this message translates to:
  /// **'No challenges match. Clear the search or pick another filter.'**
  String get challengesNoMatchHint;

  /// No description provided for @proLabel.
  ///
  /// In en, this message translates to:
  /// **'BFilm Pro'**
  String get proLabel;

  /// No description provided for @proBadge.
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get proBadge;

  /// No description provided for @proTitle.
  ///
  /// In en, this message translates to:
  /// **'Get BFilm Pro.'**
  String get proTitle;

  /// No description provided for @proBody.
  ///
  /// In en, this message translates to:
  /// **'BFilm without ads.'**
  String get proBody;

  /// No description provided for @proPerkNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads, ever'**
  String get proPerkNoAds;

  /// No description provided for @proUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get proUpgrade;

  /// Shown when Upgrade to Pro is tapped; there is no Pro purchase yet.
  ///
  /// In en, this message translates to:
  /// **'BFilm Pro is coming soon.'**
  String get proComingSoon;

  /// No description provided for @pricingTagPro.
  ///
  /// In en, this message translates to:
  /// **'For watching without ads'**
  String get pricingTagPro;

  /// No description provided for @pricingLeadPro.
  ///
  /// In en, this message translates to:
  /// **'Everything in Free, with no ads.'**
  String get pricingLeadPro;

  /// No description provided for @proOwned.
  ///
  /// In en, this message translates to:
  /// **'You have BFilm Pro'**
  String get proOwned;

  /// No description provided for @proSignInReason.
  ///
  /// In en, this message translates to:
  /// **'Sign in to get BFilm Pro'**
  String get proSignInReason;

  /// No description provided for @proPaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Payment received. Switching Pro on…'**
  String get proPaymentPending;

  /// No description provided for @proWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to BFilm Pro.'**
  String get proWelcome;

  /// No description provided for @proCheckoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the checkout. Try again.'**
  String get proCheckoutFailed;

  /// First line of the pricing screen headline.
  ///
  /// In en, this message translates to:
  /// **'Stop rating.'**
  String get pricingTitleLead;

  /// Second, gold line of the pricing screen headline.
  ///
  /// In en, this message translates to:
  /// **'Start speaking.'**
  String get pricingTitleAccent;

  /// No description provided for @pricingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No stars and no scores out of ten, free or Pro.'**
  String get pricingSubtitle;

  /// No description provided for @pricingYearlySaves.
  ///
  /// In en, this message translates to:
  /// **'Yearly: save 30%'**
  String get pricingYearlySaves;

  /// No description provided for @pricingBillingLabel.
  ///
  /// In en, this message translates to:
  /// **'Billing period'**
  String get pricingBillingLabel;

  /// No description provided for @pricingMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get pricingMonthly;

  /// No description provided for @pricingYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get pricingYearly;

  /// No description provided for @pricingPlanLabel.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get pricingPlanLabel;

  /// No description provided for @pricingPlanFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get pricingPlanFree;

  /// No description provided for @pricingTagFree.
  ///
  /// In en, this message translates to:
  /// **'For finding your voice'**
  String get pricingTagFree;

  /// No description provided for @pricingLeadFree.
  ///
  /// In en, this message translates to:
  /// **'Everything you need to start talking about film.'**
  String get pricingLeadFree;

  /// Suffix after a monthly price, e.g. $4.99/mo.
  ///
  /// In en, this message translates to:
  /// **'/mo'**
  String get pricingPerMonth;

  /// Suffix after a yearly price, e.g. $49.90/yr.
  ///
  /// In en, this message translates to:
  /// **'/yr'**
  String get pricingPerYear;

  /// No description provided for @pricingBilledMonthly.
  ///
  /// In en, this message translates to:
  /// **'billed every month'**
  String get pricingBilledMonthly;

  /// No description provided for @pricingBilledYearly.
  ///
  /// In en, this message translates to:
  /// **'billed every year'**
  String get pricingBilledYearly;

  /// No description provided for @pricingNoPayment.
  ///
  /// In en, this message translates to:
  /// **'no payment needed'**
  String get pricingNoPayment;

  /// No description provided for @pricingPanelFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'BFilm Free'**
  String get pricingPanelFreeTitle;

  /// No description provided for @pricingFeatNoStars.
  ///
  /// In en, this message translates to:
  /// **'No star ratings. You speak.'**
  String get pricingFeatNoStars;

  /// No description provided for @pricingFeatTaggedAds.
  ///
  /// In en, this message translates to:
  /// **'Ads, each one tagged “Ad”'**
  String get pricingFeatTaggedAds;

  /// No description provided for @pricingFeatJoinChallenges.
  ///
  /// In en, this message translates to:
  /// **'Join every challenge'**
  String get pricingFeatJoinChallenges;

  /// No description provided for @pricingCtaFree.
  ///
  /// In en, this message translates to:
  /// **'Keep using Free'**
  String get pricingCtaFree;

  /// No description provided for @pricingFinePrint.
  ///
  /// In en, this message translates to:
  /// **'Prices in US dollars, before any sales tax. Plans renew at the price shown. Cancel any time before your next billing date.'**
  String get pricingFinePrint;

  /// No description provided for @profileTabStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get profileTabStats;

  /// No description provided for @profileStatsWeekTakes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No takes this week.} =1{You posted 1 take this week.} other{You posted {count} takes this week.}}'**
  String profileStatsWeekTakes(int count);

  /// No description provided for @profileStatsWeekReactions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No reactions on them yet.} =1{1 reaction on it so far.} other{{count} reactions on them so far.}}'**
  String profileStatsWeekReactions(int count);

  /// No description provided for @profileStatsWeekEmpty.
  ///
  /// In en, this message translates to:
  /// **'Post a take and see how people react.'**
  String get profileStatsWeekEmpty;

  /// No description provided for @profileStatsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None the week before.} =1{1 the week before.} other{{count} the week before.}}'**
  String profileStatsLastWeek(int count);

  /// No description provided for @profileStatsTakesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your takes'**
  String get profileStatsTakesTitle;

  /// No description provided for @profileStatsReactions.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get profileStatsReactions;

  /// No description provided for @profileStatsComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get profileStatsComments;

  /// No description provided for @profileStatsMostReacted.
  ///
  /// In en, this message translates to:
  /// **'Your most reacted take'**
  String get profileStatsMostReacted;

  /// No description provided for @profileStatsReactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 reaction} other{{count} reactions}}'**
  String profileStatsReactionCount(int count);

  /// No description provided for @profileStatsNoTakes.
  ///
  /// In en, this message translates to:
  /// **'Your takes and how people react to them will show here.'**
  String get profileStatsNoTakes;

  /// No description provided for @profileStatsCollectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your collections'**
  String get profileStatsCollectionsTitle;

  /// No description provided for @profileStatsCollections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get profileStatsCollections;

  /// No description provided for @profileStatsFilms.
  ///
  /// In en, this message translates to:
  /// **'Films'**
  String get profileStatsFilms;

  /// No description provided for @profileStatsLikesAndSaves.
  ///
  /// In en, this message translates to:
  /// **'Likes and saves'**
  String get profileStatsLikesAndSaves;

  /// No description provided for @profileStatsTrendingTop.
  ///
  /// In en, this message translates to:
  /// **'Most popular right now in your collections'**
  String get profileStatsTrendingTop;

  /// No description provided for @profileStatsAddsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added once this week} other{Added {count} times this week}}'**
  String profileStatsAddsThisWeek(int count);

  /// No description provided for @profileStatsInCollection.
  ///
  /// In en, this message translates to:
  /// **'In {name}'**
  String profileStatsInCollection(String name);

  /// No description provided for @profileStatsTrendingMore.
  ///
  /// In en, this message translates to:
  /// **'Also trending in your collections'**
  String get profileStatsTrendingMore;

  /// No description provided for @profileStatsTrendingNone.
  ///
  /// In en, this message translates to:
  /// **'None of your collection films are popular this week.'**
  String get profileStatsTrendingNone;

  /// No description provided for @profileStatsMostCollected.
  ///
  /// In en, this message translates to:
  /// **'In the most of your collections'**
  String get profileStatsMostCollected;

  /// No description provided for @profileStatsInCollections.
  ///
  /// In en, this message translates to:
  /// **'In {count} of your collections'**
  String profileStatsInCollections(int count);

  /// No description provided for @profileStatsTopCollection.
  ///
  /// In en, this message translates to:
  /// **'Your most liked collection'**
  String get profileStatsTopCollection;

  /// No description provided for @profileStatsLikesSaves.
  ///
  /// In en, this message translates to:
  /// **'{likes} likes, {saves} saves'**
  String profileStatsLikesSaves(int likes, int saves);

  /// No description provided for @profileStatsNoCollections.
  ///
  /// In en, this message translates to:
  /// **'Make a collection to see which of its films are trending.'**
  String get profileStatsNoCollections;

  /// No description provided for @profileStatsInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get profileStatsInboxTitle;

  /// No description provided for @profileStatsInboxBody.
  ///
  /// In en, this message translates to:
  /// **'Who you talk to most, how fast you reply and which suggestions landed.'**
  String get profileStatsInboxBody;

  /// No description provided for @profileStatsInboxSoon.
  ///
  /// In en, this message translates to:
  /// **'Not available yet.'**
  String get profileStatsInboxSoon;

  /// No description provided for @profileStatsInboxRequest.
  ///
  /// In en, this message translates to:
  /// **'Request early access'**
  String get profileStatsInboxRequest;

  /// No description provided for @profileStatsInboxRequested.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the list. We\'ll tell you when it opens.'**
  String get profileStatsInboxRequested;

  /// No description provided for @profileStatsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your stats.'**
  String get profileStatsLoadFailed;

  /// No description provided for @profileStatsWatchingTitle.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get profileStatsWatchingTitle;

  /// No description provided for @profileStatsWatched.
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get profileStatsWatched;

  /// No description provided for @profileStatsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get profileStatsThisWeek;

  /// No description provided for @profileStatsLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get profileStatsLast30Days;

  /// No description provided for @profileStatsWatchlistBalance.
  ///
  /// In en, this message translates to:
  /// **'{watched} watched, {waiting} waiting on your watchlist'**
  String profileStatsWatchlistBalance(int watched, int waiting);

  /// No description provided for @profileStatsWatchlistAddedThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing added to your watchlist this week.} =1{1 film added to your watchlist this week.} other{{count} films added to your watchlist this week.}}'**
  String profileStatsWatchlistAddedThisWeek(int count);

  /// No description provided for @profileStatsLastWatched.
  ///
  /// In en, this message translates to:
  /// **'Last watched'**
  String get profileStatsLastWatched;

  /// No description provided for @profileStatsWatchedOn.
  ///
  /// In en, this message translates to:
  /// **'Watched {date}'**
  String profileStatsWatchedOn(String date);

  /// No description provided for @profileStatsWaitingLongest.
  ///
  /// In en, this message translates to:
  /// **'Waiting longest on your watchlist'**
  String get profileStatsWaitingLongest;

  /// No description provided for @profileStatsAddedOn.
  ///
  /// In en, this message translates to:
  /// **'Added {date}'**
  String profileStatsAddedOn(String date);

  /// No description provided for @profileStatsNoWatching.
  ///
  /// In en, this message translates to:
  /// **'Mark films as watched or add them to your watchlist to see this.'**
  String get profileStatsNoWatching;

  /// No description provided for @profileStatsBiggestCollection.
  ///
  /// In en, this message translates to:
  /// **'Your biggest collection'**
  String get profileStatsBiggestCollection;

  /// No description provided for @profileStatsFilmCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 film} other{{count} films}}'**
  String profileStatsFilmCount(int count);

  /// No description provided for @homeWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What film is on your mind?'**
  String get homeWhatsNew;

  /// No description provided for @challengeFriend.
  ///
  /// In en, this message translates to:
  /// **'Challenge your friend'**
  String get challengeFriend;

  /// No description provided for @challengeRemindNote.
  ///
  /// In en, this message translates to:
  /// **'Your friend gets a reminder every few days until they finish or say no.'**
  String get challengeRemindNote;

  /// No description provided for @challengeFrom.
  ///
  /// In en, this message translates to:
  /// **'{name} challenged you to watch this.'**
  String challengeFrom(String name);

  /// No description provided for @challengeNoReminders.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get challengeNoReminders;

  /// No description provided for @viewAsList.
  ///
  /// In en, this message translates to:
  /// **'Show as a list'**
  String get viewAsList;

  /// No description provided for @viewAsCalendar.
  ///
  /// In en, this message translates to:
  /// **'Show as a calendar'**
  String get viewAsCalendar;

  /// No description provided for @calendarNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this day.'**
  String get calendarNothing;

  /// No description provided for @ageRatingNote.
  ///
  /// In en, this message translates to:
  /// **'Rated {code} in the United States'**
  String ageRatingNote(String code);

  /// No description provided for @composerHelp.
  ///
  /// In en, this message translates to:
  /// **'What are these?'**
  String get composerHelp;

  /// No description provided for @composerHelpDiscussion.
  ///
  /// In en, this message translates to:
  /// **'Start a talk about a film or a person.'**
  String get composerHelpDiscussion;

  /// No description provided for @composerHelpQuestion.
  ///
  /// In en, this message translates to:
  /// **'Ask something you want answered.'**
  String get composerHelpQuestion;

  /// No description provided for @composerHelpPoll.
  ///
  /// In en, this message translates to:
  /// **'Give 2 to 4 choices and let people vote.'**
  String get composerHelpPoll;

  /// No description provided for @composerHelpScene.
  ///
  /// In en, this message translates to:
  /// **'Talk about one scene, with its name.'**
  String get composerHelpScene;

  /// No description provided for @sagaGroupHeroes.
  ///
  /// In en, this message translates to:
  /// **'Superheroes'**
  String get sagaGroupHeroes;

  /// No description provided for @sagaGroupScifi.
  ///
  /// In en, this message translates to:
  /// **'Science fiction and fantasy'**
  String get sagaGroupScifi;

  /// No description provided for @sagaGroupAction.
  ///
  /// In en, this message translates to:
  /// **'Action and adventure'**
  String get sagaGroupAction;

  /// No description provided for @sagaGroupDrama.
  ///
  /// In en, this message translates to:
  /// **'Crime and drama'**
  String get sagaGroupDrama;

  /// No description provided for @challengeNoFriends.
  ///
  /// In en, this message translates to:
  /// **'None of your friends have joined yet.'**
  String get challengeNoFriends;

  /// No description provided for @challengeFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get challengeFriends;

  /// No description provided for @composerThink.
  ///
  /// In en, this message translates to:
  /// **'What did you think?'**
  String get composerThink;

  /// No description provided for @composerSpoilers.
  ///
  /// In en, this message translates to:
  /// **'Spoilers'**
  String get composerSpoilers;

  /// No description provided for @listNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get listNewTitle;

  /// No description provided for @listStepOf.
  ///
  /// In en, this message translates to:
  /// **'{step} of {count}'**
  String listStepOf(int step, int count);

  /// No description provided for @listAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get listAdd;

  /// No description provided for @listAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get listAdded;

  /// No description provided for @listStart.
  ///
  /// In en, this message translates to:
  /// **'Add at least one film. Try “Batman”.'**
  String get listStart;

  /// No description provided for @listYourName.
  ///
  /// In en, this message translates to:
  /// **'Name your list'**
  String get listYourName;

  /// No description provided for @listDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get listDescription;

  /// No description provided for @listCreateNow.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get listCreateNow;

  /// No description provided for @unfollowConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unfollow {name}? You will no longer be friends.'**
  String unfollowConfirm(String name);

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get settingsPhoto;

  /// No description provided for @settingsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settingsName;

  /// No description provided for @settingsCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get settingsCurrentPassword;

  /// No description provided for @settingsNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get settingsNewPassword;

  /// No description provided for @settingsSetPassword.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsSetPassword;

  /// No description provided for @settingsWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That is not your current password.'**
  String get settingsWrongPassword;

  /// No description provided for @settingsNameTaken.
  ///
  /// In en, this message translates to:
  /// **'This name is taken.'**
  String get settingsNameTaken;

  /// No description provided for @settingsNameRules.
  ///
  /// In en, this message translates to:
  /// **'Use letters, numbers and . _ - without spaces.'**
  String get settingsNameRules;

  /// No description provided for @settingsEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'Another account uses this email.'**
  String get settingsEmailTaken;

  /// No description provided for @settingsPasswordFirst.
  ///
  /// In en, this message translates to:
  /// **'Set a password first. Then you can change your email.'**
  String get settingsPasswordFirst;

  /// No description provided for @settingsPasswordNote.
  ///
  /// In en, this message translates to:
  /// **'Your other devices will be signed out.'**
  String get settingsPasswordNote;

  /// No description provided for @settingsTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait an hour.'**
  String get settingsTooMany;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get settingsSaved;

  /// Pick at random: opens the page of the film it landed on.
  ///
  /// In en, this message translates to:
  /// **'See the film'**
  String get randomOpen;

  /// No description provided for @statsSeen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have watched 1 film.} other{You have watched {count} films.}}'**
  String statsSeen(int count);

  /// No description provided for @statsHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{That is 1 hour of cinema.} other{That is {count} hours of cinema.}}'**
  String statsHours(int count);

  /// No description provided for @statsWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more is waiting in To Watch.} other{{count} more are waiting in To Watch.}}'**
  String statsWaiting(int count);

  /// No description provided for @statsKnown.
  ///
  /// In en, this message translates to:
  /// **'Counted from {known} of your {total} films. The others count once you open their page.'**
  String statsKnown(int known, int total);

  /// No description provided for @statsGenres.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get statsGenres;

  /// No description provided for @statsDirectors.
  ///
  /// In en, this message translates to:
  /// **'Directors'**
  String get statsDirectors;

  /// No description provided for @statsDecades.
  ///
  /// In en, this message translates to:
  /// **'Decades'**
  String get statsDecades;

  /// No description provided for @statsDecade.
  ///
  /// In en, this message translates to:
  /// **'{decade}s'**
  String statsDecade(int decade);

  /// No description provided for @statsRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get statsRecords;

  /// No description provided for @statsLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get statsLongest;

  /// No description provided for @statsShortest.
  ///
  /// In en, this message translates to:
  /// **'Shortest'**
  String get statsShortest;

  /// No description provided for @statsOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get statsOldest;

  /// No description provided for @statsNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get statsNewest;

  /// No description provided for @statsPosts.
  ///
  /// In en, this message translates to:
  /// **'Takes and lists'**
  String get statsPosts;

  /// No description provided for @listReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this list'**
  String get listReportTitle;

  /// No description provided for @whoToFollow.
  ///
  /// In en, this message translates to:
  /// **'Who to follow'**
  String get whoToFollow;

  /// No description provided for @followOn.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followOn;

  /// No description provided for @navLightMode.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get navLightMode;

  /// No description provided for @navDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get navDarkMode;

  /// No description provided for @collectionsActors.
  ///
  /// In en, this message translates to:
  /// **'Actors'**
  String get collectionsActors;

  /// No description provided for @collectionsStudios.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get collectionsStudios;

  /// No description provided for @suggestionTitleFor.
  ///
  /// In en, this message translates to:
  /// **'Recommend {title}'**
  String suggestionTitleFor(String title);

  /// No description provided for @suggestionChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get suggestionChange;

  /// No description provided for @suggestionFindFriend.
  ///
  /// In en, this message translates to:
  /// **'Search friends'**
  String get suggestionFindFriend;

  /// No description provided for @suggestionNoFriendFound.
  ///
  /// In en, this message translates to:
  /// **'No friend by that name.'**
  String get suggestionNoFriendFound;

  /// No description provided for @filmTakeInvite.
  ///
  /// In en, this message translates to:
  /// **'What did you think of {title}?'**
  String filmTakeInvite(String title);

  /// No description provided for @filmYourTake.
  ///
  /// In en, this message translates to:
  /// **'Your take'**
  String get filmYourTake;

  /// No description provided for @takeEditedMark.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get takeEditedMark;

  /// No description provided for @takeHistory.
  ///
  /// In en, this message translates to:
  /// **'Edit history'**
  String get takeHistory;

  /// No description provided for @takeHistoryNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get takeHistoryNow;

  /// No description provided for @takeHistoryNone.
  ///
  /// In en, this message translates to:
  /// **'Earlier versions of this take were not kept.'**
  String get takeHistoryNone;

  /// No description provided for @takeHistoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the history. Try again.'**
  String get takeHistoryFailed;

  /// No description provided for @gamesSoon.
  ///
  /// In en, this message translates to:
  /// **'Games are coming here'**
  String get gamesSoon;

  /// No description provided for @gamesSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Film games to play with your friends. Nothing to play yet.'**
  String get gamesSoonBody;

  /// No description provided for @statsCountries.
  ///
  /// In en, this message translates to:
  /// **'Countries'**
  String get statsCountries;

  /// No description provided for @statsMostDirectors.
  ///
  /// In en, this message translates to:
  /// **'Most watched directors'**
  String get statsMostDirectors;

  /// No description provided for @statsActors.
  ///
  /// In en, this message translates to:
  /// **'Most watched actors'**
  String get statsActors;

  /// No description provided for @statsSubgenres.
  ///
  /// In en, this message translates to:
  /// **'Subgenres'**
  String get statsSubgenres;

  /// No description provided for @statsFeelings.
  ///
  /// In en, this message translates to:
  /// **'Your average experience'**
  String get statsFeelings;

  /// No description provided for @statsHabits.
  ///
  /// In en, this message translates to:
  /// **'Viewing habits'**
  String get statsHabits;

  /// No description provided for @statsHabitsNote.
  ///
  /// In en, this message translates to:
  /// **'Films count on the day you mark them watched.'**
  String get statsHabitsNote;

  /// No description provided for @statsMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get statsMonths;

  /// No description provided for @statsYears.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get statsYears;

  /// No description provided for @statsStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get statsStreak;

  /// No description provided for @statsRewatch.
  ///
  /// In en, this message translates to:
  /// **'Rewatch rate'**
  String get statsRewatch;

  /// No description provided for @statsFavourite.
  ///
  /// In en, this message translates to:
  /// **'Watched most'**
  String get statsFavourite;

  /// No description provided for @statsReading.
  ///
  /// In en, this message translates to:
  /// **'Still reading details of your films. Look again in a minute.'**
  String get statsReading;

  /// No description provided for @statsDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String statsDays(int count);

  /// No description provided for @statsStreakNow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day right now} other{{count} days right now}}'**
  String statsStreakNow(int count);

  /// No description provided for @statsFelt.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{From 1 film you rated} other{From {count} films you rated}}'**
  String statsFelt(int count);

  /// No description provided for @statsRewatched.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No film seen twice yet} =1{1 film seen again} other{{count} films seen again}}'**
  String statsRewatched(int count);

  /// No description provided for @homePost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get homePost;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search films'**
  String get homeSearchHint;

  /// No description provided for @homeThemeSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch between light and dark'**
  String get homeThemeSwitch;

  /// No description provided for @homeReadReplies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Read the reply} other{Read all {count} replies}}'**
  String homeReadReplies(int count);

  /// No description provided for @homeReplies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Reply} =1{1 reply} other{{count} replies}}'**
  String homeReplies(int count);

  /// No description provided for @homeAddWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Add To Watch'**
  String get homeAddWatchlist;

  /// No description provided for @homeOnWatchlist.
  ///
  /// In en, this message translates to:
  /// **'In To Watch'**
  String get homeOnWatchlist;

  /// No description provided for @homePeopleTalking.
  ///
  /// In en, this message translates to:
  /// **'People are talking'**
  String get homePeopleTalking;

  /// No description provided for @homeSpoilerShow.
  ///
  /// In en, this message translates to:
  /// **'Show it'**
  String get homeSpoilerShow;

  /// No description provided for @homeKindOnFilm.
  ///
  /// In en, this message translates to:
  /// **'{kind} on {film}'**
  String homeKindOnFilm(String kind, String film);

  /// No description provided for @homeFilmFeeling.
  ///
  /// In en, this message translates to:
  /// **'{film}: {feeling}'**
  String homeFilmFeeling(String film, String feeling);

  /// No description provided for @homeListDetails.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{List of 1 film} other{List of {count} films}}'**
  String homeListDetails(int count);

  /// No description provided for @homeEmptySeePopular.
  ///
  /// In en, this message translates to:
  /// **'See what people are talking about'**
  String get homeEmptySeePopular;

  /// No description provided for @homeFeedQuiet.
  ///
  /// In en, this message translates to:
  /// **'No posts yet. Write the first one.'**
  String get homeFeedQuiet;

  /// No description provided for @homeComposerPollHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a question'**
  String get homeComposerPollHint;

  /// No description provided for @homeComposerChoice.
  ///
  /// In en, this message translates to:
  /// **'Choice {number}'**
  String homeComposerChoice(int number);

  /// No description provided for @homeComposerAddChoice.
  ///
  /// In en, this message translates to:
  /// **'Add a choice'**
  String get homeComposerAddChoice;

  /// No description provided for @homeComposerSpoilers.
  ///
  /// In en, this message translates to:
  /// **'Contains spoilers'**
  String get homeComposerSpoilers;

  /// No description provided for @homeComposerNewList.
  ///
  /// In en, this message translates to:
  /// **'Create a List'**
  String get homeComposerNewList;

  /// No description provided for @homeComposerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get homeComposerCancel;

  /// No description provided for @homeComposerPosting.
  ///
  /// In en, this message translates to:
  /// **'Posting'**
  String get homeComposerPosting;

  /// No description provided for @linkGone.
  ///
  /// In en, this message translates to:
  /// **'This page isn’t here anymore, or the link is wrong.'**
  String get linkGone;

  /// No description provided for @discussionWrite.
  ///
  /// In en, this message translates to:
  /// **'Write a reply'**
  String get discussionWrite;

  /// No description provided for @discussionKeys.
  ///
  /// In en, this message translates to:
  /// **'Keys: J and K move between replies, R answers, Esc leaves the reply box.'**
  String get discussionKeys;

  /// No description provided for @discussionLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get discussionLike;

  /// No description provided for @discussionDislike.
  ///
  /// In en, this message translates to:
  /// **'Dislike'**
  String get discussionDislike;

  /// No description provided for @discussionPhoto.
  ///
  /// In en, this message translates to:
  /// **'Open photo'**
  String get discussionPhoto;

  /// No description provided for @exploreFilterLists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get exploreFilterLists;

  /// No description provided for @exploreFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get exploreFilterEmpty;

  /// No description provided for @exploreMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load older posts.'**
  String get exploreMoreFailed;

  /// No description provided for @searchAllHint.
  ///
  /// In en, this message translates to:
  /// **'Search films, cast, crew and cinephiles'**
  String get searchAllHint;

  /// No description provided for @searchTabFilms.
  ///
  /// In en, this message translates to:
  /// **'Films'**
  String get searchTabFilms;

  /// No description provided for @searchTabPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get searchTabPeople;

  /// No description provided for @searchSeeAllPeople.
  ///
  /// In en, this message translates to:
  /// **'See all people'**
  String get searchSeeAllPeople;

  /// No description provided for @searchNoFilms.
  ///
  /// In en, this message translates to:
  /// **'No films found for “{query}”'**
  String searchNoFilms(String query);

  /// No description provided for @authReasonReact.
  ///
  /// In en, this message translates to:
  /// **'Sign in to like and vote'**
  String get authReasonReact;

  /// No description provided for @authReasonReply.
  ///
  /// In en, this message translates to:
  /// **'Sign in to reply'**
  String get authReasonReply;

  /// No description provided for @authReasonSave.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save this for later'**
  String get authReasonSave;

  /// No description provided for @authReasonShare.
  ///
  /// In en, this message translates to:
  /// **'Sign in to send this to a friend'**
  String get authReasonShare;

  /// No description provided for @authReasonReport.
  ///
  /// In en, this message translates to:
  /// **'Sign in to report this'**
  String get authReasonReport;

  /// No description provided for @authReasonPost.
  ///
  /// In en, this message translates to:
  /// **'Sign in to share your take'**
  String get authReasonPost;

  /// No description provided for @authReasonPeople.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see people\'s profiles'**
  String get authReasonPeople;

  /// No description provided for @authProfilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Profiles are for members'**
  String get authProfilesTitle;

  /// No description provided for @authProfilesBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see what people watch, their lists and their takes.'**
  String get authProfilesBody;

  /// No description provided for @authUsernameNotEmail.
  ///
  /// In en, this message translates to:
  /// **'Everyone sees your username, so don\'t use your email address'**
  String get authUsernameNotEmail;

  /// No description provided for @guestIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Read what people say about films'**
  String get guestIntroTitle;

  /// No description provided for @guestIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Reading is free and open. Join to reply, keep a watchlist and share your own takes.'**
  String get guestIntroBody;

  /// No description provided for @homeSeeDiscussions.
  ///
  /// In en, this message translates to:
  /// **'See what people discuss'**
  String get homeSeeDiscussions;

  /// No description provided for @notificationsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. When someone answers, mentions you or sends you a film, it shows up here.'**
  String get notificationsEmptyHint;

  /// No description provided for @profileFindFilm.
  ///
  /// In en, this message translates to:
  /// **'Find a film to talk about'**
  String get profileFindFilm;

  /// No description provided for @challengesShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all challenges'**
  String get challengesShowAll;

  /// No description provided for @exploreFilterTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get exploreFilterTopics;

  /// No description provided for @exploreFilterDiscussions.
  ///
  /// In en, this message translates to:
  /// **'Discussions'**
  String get exploreFilterDiscussions;

  /// No description provided for @exploreTopicsAll.
  ///
  /// In en, this message translates to:
  /// **'All topics'**
  String get exploreTopicsAll;

  /// No description provided for @postKindTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get postKindTopic;

  /// No description provided for @composerTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get composerTitle;

  /// No description provided for @composerSubject.
  ///
  /// In en, this message translates to:
  /// **'Search a film or crew member'**
  String get composerSubject;

  /// No description provided for @composerSubjectOptional.
  ///
  /// In en, this message translates to:
  /// **'Film or person (optional)'**
  String get composerSubjectOptional;

  /// No description provided for @composerSceneFilm.
  ///
  /// In en, this message translates to:
  /// **'Which film is the scene from?'**
  String get composerSceneFilm;

  /// No description provided for @composerSceneName.
  ///
  /// In en, this message translates to:
  /// **'Name of the scene'**
  String get composerSceneName;

  /// No description provided for @composerNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{query}”'**
  String composerNothingFound(String query);

  /// No description provided for @composerMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a title'**
  String get composerMissingTitle;

  /// No description provided for @composerRemoveSubject.
  ///
  /// In en, this message translates to:
  /// **'Choose something else'**
  String get composerRemoveSubject;

  /// No description provided for @composerRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get composerRemovePhoto;

  /// No description provided for @createSubjectPhotoShort.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get createSubjectPhotoShort;

  /// No description provided for @jobDirector.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get jobDirector;

  /// No description provided for @jobActor.
  ///
  /// In en, this message translates to:
  /// **'Actor'**
  String get jobActor;

  /// No description provided for @jobWriter.
  ///
  /// In en, this message translates to:
  /// **'Writer'**
  String get jobWriter;

  /// No description provided for @jobProducer.
  ///
  /// In en, this message translates to:
  /// **'Producer'**
  String get jobProducer;

  /// No description provided for @jobCrew.
  ///
  /// In en, this message translates to:
  /// **'Film crew'**
  String get jobCrew;

  /// No description provided for @topicAboutPerson.
  ///
  /// In en, this message translates to:
  /// **'About this person'**
  String get topicAboutPerson;

  /// No description provided for @composerDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get composerDetails;

  /// No description provided for @composerMissingDetails.
  ///
  /// In en, this message translates to:
  /// **'Add details'**
  String get composerMissingDetails;

  /// No description provided for @composerMissingSubject.
  ///
  /// In en, this message translates to:
  /// **'Choose a film or a person, or add a video'**
  String get composerMissingSubject;

  /// No description provided for @composerVideoChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the video'**
  String get composerVideoChecking;

  /// No description provided for @composerVideoKind.
  ///
  /// In en, this message translates to:
  /// **'Use an MP4, MOV or WebM video.'**
  String get composerVideoKind;

  /// No description provided for @composerVideoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Videos can be up to 50 MB.'**
  String get composerVideoTooLarge;

  /// No description provided for @composerVideoOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open your videos. Please try again.'**
  String get composerVideoOpenFailed;

  /// No description provided for @composerVideoUnplayable.
  ///
  /// In en, this message translates to:
  /// **'This video can\'t be played here, so others may not see it. Try an MP4.'**
  String get composerVideoUnplayable;

  /// No description provided for @composerRemoveVideo.
  ///
  /// In en, this message translates to:
  /// **'Remove video'**
  String get composerRemoveVideo;

  /// No description provided for @composerVideoUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading your video. Keep this page open.'**
  String get composerVideoUploading;

  /// No description provided for @topicVideoFailed.
  ///
  /// In en, this message translates to:
  /// **'This video could not be loaded.'**
  String get topicVideoFailed;

  /// No description provided for @topicVideoMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get topicVideoMute;

  /// No description provided for @topicVideoUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get topicVideoUnmute;

  /// No description provided for @topicVideoExitFull.
  ///
  /// In en, this message translates to:
  /// **'Leave full screen'**
  String get topicVideoExitFull;

  /// No description provided for @searchTabCrew.
  ///
  /// In en, this message translates to:
  /// **'Cast and crew'**
  String get searchTabCrew;

  /// No description provided for @searchTabMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get searchTabMembers;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get searchRecent;

  /// No description provided for @searchClearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchClearRecent;

  /// No description provided for @searchBrowseFilms.
  ///
  /// In en, this message translates to:
  /// **'Browse films'**
  String get searchBrowseFilms;

  /// No description provided for @searchPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get searchPopular;

  /// No description provided for @searchByYear.
  ///
  /// In en, this message translates to:
  /// **'By year'**
  String get searchByYear;

  /// No description provided for @searchByGenre.
  ///
  /// In en, this message translates to:
  /// **'By genre'**
  String get searchByGenre;

  /// No description provided for @searchByStreaming.
  ///
  /// In en, this message translates to:
  /// **'By streaming service'**
  String get searchByStreaming;

  /// No description provided for @searchByCountry.
  ///
  /// In en, this message translates to:
  /// **'By country'**
  String get searchByCountry;

  /// No description provided for @searchByLanguage.
  ///
  /// In en, this message translates to:
  /// **'By language'**
  String get searchByLanguage;

  /// No description provided for @searchSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all results for “{query}”'**
  String searchSeeAll(String query);

  /// No description provided for @authYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get authYourAccount;

  /// No description provided for @authChooseUsername.
  ///
  /// In en, this message translates to:
  /// **'Choose your username'**
  String get authChooseUsername;

  /// No description provided for @authChooseUsernameBody.
  ///
  /// In en, this message translates to:
  /// **'People see this name next to your takes.'**
  String get authChooseUsernameBody;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get authEmailHint;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authPasswordHint;

  /// No description provided for @authNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a password'**
  String get authNewPasswordHint;

  /// No description provided for @authUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'For example noir_fan'**
  String get authUsernameHint;

  /// No description provided for @authEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Sign in, or use another email.'**
  String get authEmailTaken;

  /// No description provided for @authUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'Someone already uses this name. Try another one.'**
  String get authUsernameTaken;

  /// No description provided for @authNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get authNext;

  /// No description provided for @onboardingFaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Give your profile a face'**
  String get onboardingFaceTitle;

  /// No description provided for @onboardingFaceBody.
  ///
  /// In en, this message translates to:
  /// **'Dress up your own bee, or upload a photo.'**
  String get onboardingFaceBody;

  /// No description provided for @onboardingUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload a photo'**
  String get onboardingUploadPhoto;

  /// No description provided for @onboardingUseBee.
  ///
  /// In en, this message translates to:
  /// **'Make a bee instead'**
  String get onboardingUseBee;

  /// No description provided for @onboardingBeeMood.
  ///
  /// In en, this message translates to:
  /// **'Expression'**
  String get onboardingBeeMood;

  /// No description provided for @onboardingBeeSkin.
  ///
  /// In en, this message translates to:
  /// **'Bee'**
  String get onboardingBeeSkin;

  /// No description provided for @onboardingBeeSurprise.
  ///
  /// In en, this message translates to:
  /// **'Surprise me'**
  String get onboardingBeeSurprise;

  /// No description provided for @beeMoodName.
  ///
  /// In en, this message translates to:
  /// **'{mood, select, open{Calm} happy{Happy} wink{Wink} sleepy{Sleepy} wide{Surprised} love{In love} starry{Starstruck} other{{mood}}}'**
  String beeMoodName(String mood);

  /// No description provided for @beeSkinName.
  ///
  /// In en, this message translates to:
  /// **'{skin, select, ivory{Ivory} honey{Honey} rose{Pink} coral{Coral} mint{Mint} sky{Blue} lilac{Lilac} gold{Gold} other{{skin}}}'**
  String beeSkinName(String skin);

  /// No description provided for @onboardingBeeColor.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get onboardingBeeColor;

  /// No description provided for @onboardingBeeProp.
  ///
  /// In en, this message translates to:
  /// **'Outfit'**
  String get onboardingBeeProp;

  /// No description provided for @onboardingGenresTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you love to watch?'**
  String get onboardingGenresTitle;

  /// No description provided for @onboardingGenresBody.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one. We use it to show films for your top 5.'**
  String get onboardingGenresBody;

  /// No description provided for @onboardingFindFilm.
  ///
  /// In en, this message translates to:
  /// **'Search any film'**
  String get onboardingFindFilm;

  /// No description provided for @onboardingNoFilms.
  ///
  /// In en, this message translates to:
  /// **'No film found. Check the spelling.'**
  String get onboardingNoFilms;

  /// No description provided for @onboardingPeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'Find people to follow'**
  String get onboardingPeopleTitle;

  /// No description provided for @onboardingPeopleBody.
  ///
  /// In en, this message translates to:
  /// **'Their takes get the most hearts. You follow the people you pick.'**
  String get onboardingPeopleBody;

  /// No description provided for @onboardingRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get onboardingRequested;

  /// No description provided for @onboardingPeopleEmpty.
  ///
  /// In en, this message translates to:
  /// **'You are one of the first here. Add people later from their profile.'**
  String get onboardingPeopleEmpty;

  /// No description provided for @onboardingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this. Check your connection.'**
  String get onboardingLoadFailed;

  /// No description provided for @onboardingDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re in'**
  String get onboardingDoneTitle;

  /// No description provided for @onboardingDoneBody.
  ///
  /// In en, this message translates to:
  /// **'There are two ways to talk about films here.'**
  String get onboardingDoneBody;

  /// No description provided for @onboardingTakeName.
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get onboardingTakeName;

  /// No description provided for @onboardingTakeBody.
  ///
  /// In en, this message translates to:
  /// **'How one film made you feel.'**
  String get onboardingTakeBody;

  /// No description provided for @onboardingTakeSample.
  ///
  /// In en, this message translates to:
  /// **'I still think about that last shot.'**
  String get onboardingTakeSample;

  /// No description provided for @onboardingTopicName.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get onboardingTopicName;

  /// No description provided for @onboardingTopicBody.
  ///
  /// In en, this message translates to:
  /// **'A question or a debate that others answer.'**
  String get onboardingTopicBody;

  /// No description provided for @onboardingTopicSample.
  ///
  /// In en, this message translates to:
  /// **'Which film would you watch again for the first time?'**
  String get onboardingTopicSample;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Start exploring'**
  String get onboardingStart;

  /// No description provided for @onboardingTakes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 take} other{{count} takes}}'**
  String onboardingTakes(int count);

  /// No description provided for @beePropName.
  ///
  /// In en, this message translates to:
  /// **'{prop, select, none{Nothing} glasses3d{3D glasses} shades{Sunglasses} heartGlasses{Heart glasses} patch{Eye patch} beret{Beret} crown{Crown} wizardHat{Wizard hat} cowboyHat{Cowboy hat} topHat{Top hat} partyHat{Party hat} headphones{Headphones} bowTie{Bow tie} scarf{Scarf} popcorn{Popcorn} clapper{Clapperboard} other{{prop}}}'**
  String beePropName(String prop);

  /// No description provided for @beeColorName.
  ///
  /// In en, this message translates to:
  /// **'{color, select, sunset{Sunset} aurora{Northern lights} ocean{Ocean} candy{Candy} neon{Neon} lagoon{Lagoon} sage{Sage} night{Night blue} velvet{Velvet red} amber{Amber} plum{Plum} ink{Black} other{{color}}}'**
  String beeColorName(String color);

  /// No description provided for @genreName.
  ///
  /// In en, this message translates to:
  /// **'{genre, select, g1{Action} g2{Adventure} g3{Animation} g33{Anime} g31{Biography} g4{Comedy} g5{Crime} g6{Documentary} g7{Drama} g8{Family} g9{Fantasy} g10{History} g11{Horror} g12{Music} g32{Musical} g13{Mystery} g14{Romance} g15{Science fiction} g29{Sports} g17{Thriller} g18{War} g19{Western} other{{fallback}}}'**
  String genreName(String genre, String fallback);

  /// No description provided for @filmCast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get filmCast;

  /// No description provided for @filmCrew.
  ///
  /// In en, this message translates to:
  /// **'Crew'**
  String get filmCrew;

  /// No description provided for @filmWatchCountry.
  ///
  /// In en, this message translates to:
  /// **'Services and prices in the United States.'**
  String get filmWatchCountry;

  /// No description provided for @filmShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String filmShowAll(int count);

  /// No description provided for @filmFeltBy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String filmFeltBy(int count);

  /// No description provided for @collectionsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get collectionsEdit;

  /// No description provided for @collectionsFind.
  ///
  /// In en, this message translates to:
  /// **'Find in {count} films'**
  String collectionsFind(int count);

  /// No description provided for @collectionsWatchedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Films you have seen are kept here.'**
  String get collectionsWatchedEmpty;

  /// No description provided for @collectionsWatchlistEmpty.
  ///
  /// In en, this message translates to:
  /// **'Save films here for the evenings you don’t know what to watch.'**
  String get collectionsWatchlistEmpty;

  /// No description provided for @challengesLead.
  ///
  /// In en, this message translates to:
  /// **'Sagas, actors, directors and studios to watch with friends.'**
  String get challengesLead;

  /// No description provided for @challengeNew.
  ///
  /// In en, this message translates to:
  /// **'New challenge'**
  String get challengeNew;

  /// No description provided for @challengesFind.
  ///
  /// In en, this message translates to:
  /// **'Search by film, actor, director, studio'**
  String get challengesFind;

  /// No description provided for @challengesFilterJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get challengesFilterJoined;

  /// No description provided for @challengesFilterMine.
  ///
  /// In en, this message translates to:
  /// **'Made by you'**
  String get challengesFilterMine;

  /// No description provided for @challengesGroupInvites.
  ///
  /// In en, this message translates to:
  /// **'You’re invited'**
  String get challengesGroupInvites;

  /// No description provided for @challengesGroupPeople.
  ///
  /// In en, this message translates to:
  /// **'From people'**
  String get challengesGroupPeople;

  /// No description provided for @challengesPeopleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No public challenges to join yet. Make the first one.'**
  String get challengesPeopleEmpty;

  /// No description provided for @challengesNothingJoined.
  ///
  /// In en, this message translates to:
  /// **'Collections you join will be here.'**
  String get challengesNothingJoined;

  /// No description provided for @challengesNothingMine.
  ///
  /// In en, this message translates to:
  /// **'Pick a few films, give it a name and invite your friends.'**
  String get challengesNothingMine;

  /// No description provided for @challengesNothingDone.
  ///
  /// In en, this message translates to:
  /// **'Collections you finish will be here.'**
  String get challengesNothingDone;

  /// No description provided for @challengesNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{query}”.'**
  String challengesNothingFound(String query);

  /// No description provided for @challengeNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {title}'**
  String challengeNext(String title);

  /// No description provided for @challengeIncludes.
  ///
  /// In en, this message translates to:
  /// **'Includes {title}'**
  String challengeIncludes(String title);

  /// No description provided for @challengeJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get challengeJoin;

  /// No description provided for @challengeDecline.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get challengeDecline;

  /// No description provided for @challengeLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave challenge'**
  String get challengeLeave;

  /// No description provided for @challengeLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave this challenge? Its films stay on your lists.'**
  String get challengeLeaveConfirm;

  /// No description provided for @challengeInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get challengeInvite;

  /// No description provided for @challengeShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get challengeShare;

  /// No description provided for @challengeMenu.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get challengeMenu;

  /// No description provided for @challengeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit challenge'**
  String get challengeEdit;

  /// No description provided for @challengeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete challenge'**
  String get challengeDelete;

  /// No description provided for @challengeDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this challenge for everyone in it?'**
  String get challengeDeleteConfirm;

  /// No description provided for @challengePrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get challengePrivate;

  /// No description provided for @challengePublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get challengePublic;

  /// No description provided for @challengeJoinNote.
  ///
  /// In en, this message translates to:
  /// **'People in it will see which of its films you watch.'**
  String get challengeJoinNote;

  /// No description provided for @challengeFilms.
  ///
  /// In en, this message translates to:
  /// **'Films'**
  String get challengeFilms;

  /// No description provided for @challengePeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get challengePeople;

  /// No description provided for @challengeActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get challengeActivity;

  /// No description provided for @challengesActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'In your collections'**
  String get challengesActivityTitle;

  /// No description provided for @challengeActivityEmpty.
  ///
  /// In en, this message translates to:
  /// **'When people join or watch a film, you’ll see it here.'**
  String get challengeActivityEmpty;

  /// No description provided for @challengeYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get challengeYou;

  /// No description provided for @challengeEventJoined.
  ///
  /// In en, this message translates to:
  /// **'{name} joined'**
  String challengeEventJoined(String name);

  /// No description provided for @challengeEventWatched.
  ///
  /// In en, this message translates to:
  /// **'{name} watched {film}'**
  String challengeEventWatched(String name, String film);

  /// No description provided for @challengeEventFinished.
  ///
  /// In en, this message translates to:
  /// **'{name} watched every film'**
  String challengeEventFinished(String name);

  /// No description provided for @challengeYouJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined'**
  String get challengeYouJoined;

  /// No description provided for @challengeYouWatched.
  ///
  /// In en, this message translates to:
  /// **'You watched {film}'**
  String challengeYouWatched(String film);

  /// No description provided for @challengeYouFinished.
  ///
  /// In en, this message translates to:
  /// **'You watched every film'**
  String get challengeYouFinished;

  /// No description provided for @challengeMark.
  ///
  /// In en, this message translates to:
  /// **'Mark {title} as watched'**
  String challengeMark(String title);

  /// No description provided for @challengeUnmark.
  ///
  /// In en, this message translates to:
  /// **'Mark {title} as not watched'**
  String challengeUnmark(String title);

  /// No description provided for @challengeFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn’t work. Try again.'**
  String get challengeFailed;

  /// No description provided for @challengeFormName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get challengeFormName;

  /// No description provided for @challengeFormNameHint.
  ///
  /// In en, this message translates to:
  /// **'Scorsese in a month'**
  String get challengeFormNameHint;

  /// No description provided for @challengeFormAbout.
  ///
  /// In en, this message translates to:
  /// **'What it’s about (optional)'**
  String get challengeFormAbout;

  /// No description provided for @challengeFormAboutHint.
  ///
  /// In en, this message translates to:
  /// **'Two films a week, then we argue'**
  String get challengeFormAboutHint;

  /// No description provided for @challengeFormWho.
  ///
  /// In en, this message translates to:
  /// **'Who can join'**
  String get challengeFormWho;

  /// No description provided for @challengeFormPublic.
  ///
  /// In en, this message translates to:
  /// **'Anyone can find it and join.'**
  String get challengeFormPublic;

  /// No description provided for @challengeFormPrivate.
  ///
  /// In en, this message translates to:
  /// **'Only friends you invite can see it.'**
  String get challengeFormPrivate;

  /// No description provided for @challengeFormSearch.
  ///
  /// In en, this message translates to:
  /// **'Search for a film to add'**
  String get challengeFormSearch;

  /// No description provided for @challengeFormNeedsName.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get challengeFormNeedsName;

  /// No description provided for @challengeFormNeedsFilms.
  ///
  /// In en, this message translates to:
  /// **'Add at least 2 films'**
  String get challengeFormNeedsFilms;

  /// No description provided for @challengeFormFull.
  ///
  /// In en, this message translates to:
  /// **'30 films is the most a challenge can hold'**
  String get challengeFormFull;

  /// No description provided for @challengeFormRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {title}'**
  String challengeFormRemove(String title);

  /// No description provided for @challengeFormCreate.
  ///
  /// In en, this message translates to:
  /// **'Create challenge'**
  String get challengeFormCreate;

  /// No description provided for @challengeFormDiscard.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get challengeFormDiscard;

  /// No description provided for @chatChallengeShared.
  ///
  /// In en, this message translates to:
  /// **'Shared a challenge'**
  String get chatChallengeShared;

  /// No description provided for @chatYouSharedChallenge.
  ///
  /// In en, this message translates to:
  /// **'You shared a challenge'**
  String get chatYouSharedChallenge;

  /// No description provided for @challengeSuggestPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular challenges'**
  String get challengeSuggestPopular;

  /// No description provided for @challengeSuggestIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 challenge} other{In {count} challenges}}'**
  String challengeSuggestIn(int count);

  /// No description provided for @challengeSuggestMade.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Made 1 challenge} other{Made {count} challenges}}'**
  String challengeSuggestMade(int count);

  /// No description provided for @profileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profileChangePhoto;

  /// No description provided for @profileCoverLabel.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get profileCoverLabel;

  /// No description provided for @profileAddCover.
  ///
  /// In en, this message translates to:
  /// **'Add a cover'**
  String get profileAddCover;

  /// No description provided for @profileChangeCover.
  ///
  /// In en, this message translates to:
  /// **'Change cover'**
  String get profileChangeCover;

  /// No description provided for @profileBioLabel.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get profileBioLabel;

  /// No description provided for @profileBioPrompt.
  ///
  /// In en, this message translates to:
  /// **'What do you love to watch?'**
  String get profileBioPrompt;

  /// No description provided for @profileTheirNoTakes.
  ///
  /// In en, this message translates to:
  /// **'No takes yet.'**
  String get profileTheirNoTakes;

  /// No description provided for @profileTheirNoFilms.
  ///
  /// In en, this message translates to:
  /// **'No films or lists here yet.'**
  String get profileTheirNoFilms;

  /// No description provided for @aboutNewHere.
  ///
  /// In en, this message translates to:
  /// **'New Here?'**
  String get aboutNewHere;

  /// No description provided for @aboutStory.
  ///
  /// In en, this message translates to:
  /// **'Our Story'**
  String get aboutStory;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get aboutPrivacy;

  /// No description provided for @ourStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Seven out of ten what?'**
  String get ourStoryTitle;

  /// No description provided for @ourStoryTenFeelings.
  ///
  /// In en, this message translates to:
  /// **'Twelve feelings instead of ten points.'**
  String get ourStoryTenFeelings;

  /// No description provided for @ourStoryTalk.
  ///
  /// In en, this message translates to:
  /// **'We’re two guys who love cinema and talk about films way too much. The credits roll, the lights come up, and we’re already arguing about the last scene. We argue on the way out, on the way home, and in messages the next day.'**
  String get ourStoryTalk;

  /// No description provided for @ourStoryNumber.
  ///
  /// In en, this message translates to:
  /// **'Then one of us would open an app to say what he thought, and the app would ask for a number. Seven? Eight? A film could keep us awake all night and still end up with the same score as one we’d forgotten by Tuesday.'**
  String get ourStoryNumber;

  /// No description provided for @ourStoryScore.
  ///
  /// In en, this message translates to:
  /// **'A score tells you how much. It never tells you what.'**
  String get ourStoryScore;

  /// No description provided for @ourStoryQuestion.
  ///
  /// In en, this message translates to:
  /// **'So we started asking each other a different question. Not “how good was it?” but “what did it do to you?” It broke my heart. It blew my mind. I laughed, then felt bad for laughing. Those were answers we could talk about for hours.'**
  String get ourStoryQuestion;

  /// No description provided for @ourStoryPlace.
  ///
  /// In en, this message translates to:
  /// **'We wanted a place for that conversation. Somewhere cinephiles can share what they felt, stand by their takes, discover films through people, challenge each other, and connect over the one thing we all love: cinema.'**
  String get ourStoryPlace;

  /// No description provided for @ourStoryBuilt.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find it, so we built it. Not to change how people watch movies, but to change how we share the experience.'**
  String get ourStoryBuilt;

  /// No description provided for @ourStoryBeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Why a bee?'**
  String get ourStoryBeeTitle;

  /// No description provided for @ourStoryBee.
  ///
  /// In en, this message translates to:
  /// **'A bee goes out, finds something good, and comes back to tell the others where it is. We do the same with films.'**
  String get ourStoryBee;

  /// No description provided for @ourStoryEnd.
  ///
  /// In en, this message translates to:
  /// **'Less rating.\nMore feeling.\nMore cinema.'**
  String get ourStoryEnd;

  /// No description provided for @ourStorySigned.
  ///
  /// In en, this message translates to:
  /// **'The two of us, BFilm'**
  String get ourStorySigned;

  /// No description provided for @guideTitle.
  ///
  /// In en, this message translates to:
  /// **'You just watched a film. Now what?'**
  String get guideTitle;

  /// No description provided for @guideLead.
  ///
  /// In en, this message translates to:
  /// **'BFilm is a place to talk about films without giving them a score. This is how it goes, from the end credits to the group chat. The frames work, so try them.'**
  String get guideLead;

  /// No description provided for @guideFeelTitle.
  ///
  /// In en, this message translates to:
  /// **'Say how it felt'**
  String get guideFeelTitle;

  /// No description provided for @guideFeel.
  ///
  /// In en, this message translates to:
  /// **'There are twelve feelings, from “Loved It” to “Boring”. Pick up to three. Every film’s page shows what it did to other people.'**
  String get guideFeel;

  /// No description provided for @guideTakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Write a take'**
  String get guideTakeTitle;

  /// No description provided for @guideTake.
  ///
  /// In en, this message translates to:
  /// **'A take is what you think of one film, in a line or a whole page. Mark your spoilers, and nobody reads them by accident.'**
  String get guideTake;

  /// No description provided for @guideTakeSample.
  ///
  /// In en, this message translates to:
  /// **'I knew how it ended and I still held my breath.'**
  String get guideTakeSample;

  /// No description provided for @guideTopicTitle.
  ///
  /// In en, this message translates to:
  /// **'Open a topic'**
  String get guideTopicTitle;

  /// No description provided for @guideTopic.
  ///
  /// In en, this message translates to:
  /// **'A topic starts a conversation: a question, a debate, a poll or a single scene. It can be about a film or about someone who makes them.'**
  String get guideTopic;

  /// No description provided for @guideTopicSample.
  ///
  /// In en, this message translates to:
  /// **'Which film did you only understand the second time?'**
  String get guideTopicSample;

  /// No description provided for @guideTopTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your top 5'**
  String get guideTopTitle;

  /// No description provided for @guideTop.
  ///
  /// In en, this message translates to:
  /// **'Everyone who opens your profile sees your five favourites first. You pick them in Collections, where Watched, your Watchlist and your lists are too.'**
  String get guideTop;

  /// No description provided for @guideRaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Race your friends'**
  String get guideRaceTitle;

  /// No description provided for @guideRace.
  ///
  /// In en, this message translates to:
  /// **'Make a challenge from 2 to 30 films and invite your friends. Everyone moves along the strip with each film they watch.'**
  String get guideRace;

  /// No description provided for @guideRaceNext.
  ///
  /// In en, this message translates to:
  /// **'Watch one more film'**
  String get guideRaceNext;

  /// No description provided for @guideRaceAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get guideRaceAgain;

  /// No description provided for @guideChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk it over'**
  String get guideChatTitle;

  /// No description provided for @guideChat.
  ///
  /// In en, this message translates to:
  /// **'Chat with a friend or a group, and send them a take, a list or a challenge.'**
  String get guideChat;

  /// No description provided for @guideChatOne.
  ///
  /// In en, this message translates to:
  /// **'Just finished it. I have questions.'**
  String get guideChatOne;

  /// No description provided for @guideChatTwo.
  ///
  /// In en, this message translates to:
  /// **'Finally! Start with the ending.'**
  String get guideChatTwo;

  /// No description provided for @guideChatThree.
  ///
  /// In en, this message translates to:
  /// **'Give me an hour to recover.'**
  String get guideChatThree;

  /// No description provided for @guideEndGuest.
  ///
  /// In en, this message translates to:
  /// **'Reading is open to everyone. To post, answer and chat, create a free account.'**
  String get guideEndGuest;

  /// No description provided for @guideEnd.
  ///
  /// In en, this message translates to:
  /// **'That’s all of it. The rest is films.'**
  String get guideEnd;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your privacy'**
  String get privacyTitle;

  /// No description provided for @privacyLead.
  ///
  /// In en, this message translates to:
  /// **'What you post is public. What you chat stays between you and the people in the chat. BFilm has no ads and no analytics, and we don’t sell your data.'**
  String get privacyLead;

  /// No description provided for @privacyWho.
  ///
  /// In en, this message translates to:
  /// **'Who can see what'**
  String get privacyWho;

  /// No description provided for @privacyEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get privacyEveryone;

  /// No description provided for @privacyEveryoneNote.
  ///
  /// In en, this message translates to:
  /// **'Even without an account'**
  String get privacyEveryoneNote;

  /// No description provided for @privacyEveryoneSees.
  ///
  /// In en, this message translates to:
  /// **'Your takes and topics\nYour comments\nYour lists\nYour name and photo beside them'**
  String get privacyEveryoneSees;

  /// No description provided for @privacyMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get privacyMembers;

  /// No description provided for @privacyMembersNote.
  ///
  /// In en, this message translates to:
  /// **'Anyone signed in to BFilm'**
  String get privacyMembersNote;

  /// No description provided for @privacyMembersSee.
  ///
  /// In en, this message translates to:
  /// **'Your cover, bio and top 5\nWhat you watched and your watchlist\nPublic challenges you’re in and how far you are\nHow many days in a row your popcorn bucket is filled, unless you hide it'**
  String get privacyMembersSee;

  /// No description provided for @privacyChosen.
  ///
  /// In en, this message translates to:
  /// **'People you choose'**
  String get privacyChosen;

  /// No description provided for @privacyChosenNote.
  ///
  /// In en, this message translates to:
  /// **'Friends and people you invite'**
  String get privacyChosenNote;

  /// No description provided for @privacyChosenSee.
  ///
  /// In en, this message translates to:
  /// **'Your chats, and what you send in them\nPrivate challenges, for the people in them'**
  String get privacyChosenSee;

  /// No description provided for @privacyOnlyYou.
  ///
  /// In en, this message translates to:
  /// **'Only you'**
  String get privacyOnlyYou;

  /// No description provided for @privacyOnlyYouNote.
  ///
  /// In en, this message translates to:
  /// **'Not shown to anyone else'**
  String get privacyOnlyYouNote;

  /// No description provided for @privacyOnlyYouSees.
  ///
  /// In en, this message translates to:
  /// **'Your email address\nThe posts and lists you saved'**
  String get privacyOnlyYouSees;

  /// No description provided for @privacyKeep.
  ///
  /// In en, this message translates to:
  /// **'What we keep'**
  String get privacyKeep;

  /// No description provided for @privacyKeepAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account: your email, your username and your password. The password is stored scrambled, so we can’t read it. If you sign in with Google, we receive your email, your first name and an ID that recognises you next time.'**
  String get privacyKeepAccount;

  /// No description provided for @privacyKeepAdded.
  ///
  /// In en, this message translates to:
  /// **'What you add: your photos and bio, your films, feelings, takes, topics, comments, lists and challenges, who your friends are, and what you save.'**
  String get privacyKeepAdded;

  /// No description provided for @privacyKeepChats.
  ///
  /// In en, this message translates to:
  /// **'Your chats are stored on our server, so that you find them on every device. They are not end-to-end encrypted. In a direct chat, the other person can see when you last read it.'**
  String get privacyKeepChats;

  /// No description provided for @privacyHelpers.
  ///
  /// In en, this message translates to:
  /// **'Who helps us run BFilm'**
  String get privacyHelpers;

  /// No description provided for @privacyHelpersLead.
  ///
  /// In en, this message translates to:
  /// **'These companies do one job each. When your device talks to one of them directly, it sees your IP address, as any website does.'**
  String get privacyHelpersLead;

  /// No description provided for @privacyRender.
  ///
  /// In en, this message translates to:
  /// **'Runs our server and our database.'**
  String get privacyRender;

  /// No description provided for @privacySupabase.
  ///
  /// In en, this message translates to:
  /// **'Stores the photos and videos people upload.'**
  String get privacySupabase;

  /// No description provided for @privacyGoogle.
  ///
  /// In en, this message translates to:
  /// **'Shows its button on the sign-in page, and signs you in if you choose it.'**
  String get privacyGoogle;

  /// No description provided for @privacyYoutube.
  ///
  /// In en, this message translates to:
  /// **'Plays the trailers.'**
  String get privacyYoutube;

  /// No description provided for @privacyPosters.
  ///
  /// In en, this message translates to:
  /// **'Send the film posters and the photos of actors and directors.'**
  String get privacyPosters;

  /// No description provided for @privacyTranslate.
  ///
  /// In en, this message translates to:
  /// **'Delivers the website to your browser. Passes the app’s requests to our server, and translates a post when you ask for it. The translator receives the text of the post, not your name. When you sign up or sign in, it checks that you are a person, using technical details of your browser and your internet address.'**
  String get privacyTranslate;

  /// No description provided for @privacyDevice.
  ///
  /// In en, this message translates to:
  /// **'What stays on your device'**
  String get privacyDevice;

  /// No description provided for @privacyDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'BFilm remembers there that you’re signed in, your theme and language, whether spoilers show, whether to remind you in the evening, your recent searches, and which friends’ stories you’ve seen. None of it is used to follow you on other websites.'**
  String get privacyDeviceBody;

  /// No description provided for @privacyDelete.
  ///
  /// In en, this message translates to:
  /// **'Changing and deleting'**
  String get privacyDelete;

  /// No description provided for @privacyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'You can edit or delete your takes, topics, comments, lists, challenges and messages, and change your profile, whenever you like. A message you delete is erased for everyone in the chat.'**
  String get privacyDeleteBody;

  /// No description provided for @privacyDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'There is no button yet to delete your whole account.'**
  String get privacyDeleteAccount;

  /// No description provided for @privacyContact.
  ///
  /// In en, this message translates to:
  /// **'Write to {email}'**
  String privacyContact(String email);

  /// No description provided for @privacyChanges.
  ///
  /// In en, this message translates to:
  /// **'If this changes'**
  String get privacyChanges;

  /// No description provided for @privacyChangesBody.
  ///
  /// In en, this message translates to:
  /// **'When BFilm starts to collect or share something new, we will say so on this page.'**
  String get privacyChangesBody;

  /// No description provided for @privacyChanged.
  ///
  /// In en, this message translates to:
  /// **'Last changed on {date}'**
  String privacyChanged(String date);

  /// No description provided for @coverChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a cover'**
  String get coverChoose;

  /// No description provided for @coverUpload.
  ///
  /// In en, this message translates to:
  /// **'Use your own photo'**
  String get coverUpload;

  /// No description provided for @coverGradients.
  ///
  /// In en, this message translates to:
  /// **'Gradients'**
  String get coverGradients;

  /// No description provided for @coverColors.
  ///
  /// In en, this message translates to:
  /// **'Plain colours'**
  String get coverColors;

  /// No description provided for @coverRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove cover'**
  String get coverRemove;

  /// No description provided for @coverColorName.
  ///
  /// In en, this message translates to:
  /// **'{color, select, sand{Sand} peach{Peach} honey{Honey} sage{Sage} sky{Sky blue} lilac{Lilac} brick{Brick red} forest{Forest green} navy{Navy blue} graphite{Graphite} other{{color}}}'**
  String coverColorName(String color);

  /// No description provided for @spoilerAlert.
  ///
  /// In en, this message translates to:
  /// **'Spoiler alert'**
  String get spoilerAlert;

  /// No description provided for @exploreFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get exploreFilter;

  /// No description provided for @exploreFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Film, actor or crew member'**
  String get exploreFilterHint;

  /// No description provided for @exploreFilterDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get exploreFilterDone;

  /// What someone in films is known as.
  ///
  /// In en, this message translates to:
  /// **'Cinematographer'**
  String get jobCinematographer;

  /// What someone in films is known as.
  ///
  /// In en, this message translates to:
  /// **'Composer'**
  String get jobComposer;

  /// What someone in films is known as: film editing.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get jobEditor;

  /// No description provided for @exploreFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Stop filtering by {name}'**
  String exploreFilterClear(String name);

  /// No description provided for @exploreFilterNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing about {name} yet.'**
  String exploreFilterNothing(String name);

  /// No description provided for @exploreFilterShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show everything'**
  String get exploreFilterShowAll;

  /// No description provided for @spoilersShow.
  ///
  /// In en, this message translates to:
  /// **'Show spoilers'**
  String get spoilersShow;

  /// No description provided for @spoilersShowNote.
  ///
  /// In en, this message translates to:
  /// **'Posts with spoilers open without a warning.'**
  String get spoilersShowNote;

  /// No description provided for @postSheetTakeBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a film and say how it felt'**
  String get postSheetTakeBody;

  /// No description provided for @postSheetTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get postSheetTopic;

  /// No description provided for @postSheetTopicBody.
  ///
  /// In en, this message translates to:
  /// **'Ask something, start a discussion or a poll'**
  String get postSheetTopicBody;

  /// No description provided for @postSheetList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get postSheetList;

  /// No description provided for @postSheetListBody.
  ///
  /// In en, this message translates to:
  /// **'Films that belong together'**
  String get postSheetListBody;

  /// No description provided for @postSheetChallenge.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get postSheetChallenge;

  /// No description provided for @postSheetChallengeBody.
  ///
  /// In en, this message translates to:
  /// **'Watch a set of films with friends'**
  String get postSheetChallengeBody;

  /// No description provided for @composerPageTitle.
  ///
  /// In en, this message translates to:
  /// **'New post'**
  String get composerPageTitle;

  /// No description provided for @shelfPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular Films'**
  String get shelfPopular;

  /// No description provided for @shelfFriends.
  ///
  /// In en, this message translates to:
  /// **'With Friends'**
  String get shelfFriends;

  /// No description provided for @shelfSoon.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get shelfSoon;

  /// How many friends watched or saved a film.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend} other{{count} friends}}'**
  String shelfFriendCount(int count);

  /// No description provided for @shelfFriendsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Films your friends watch and save show up here.'**
  String get shelfFriendsEmpty;

  /// No description provided for @shelfFindFriends.
  ///
  /// In en, this message translates to:
  /// **'Find friends'**
  String get shelfFindFriends;

  /// No description provided for @shelfNext.
  ///
  /// In en, this message translates to:
  /// **'More films'**
  String get shelfNext;

  /// No description provided for @shelfBack.
  ///
  /// In en, this message translates to:
  /// **'Previous films'**
  String get shelfBack;

  /// No description provided for @activityTab.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityTab;

  /// No description provided for @activityToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get activityToday;

  /// No description provided for @activityShared.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You both watched 1 film} other{You both watched {count} films}}'**
  String activityShared(int count);

  /// No description provided for @activitySeenToo.
  ///
  /// In en, this message translates to:
  /// **'You too'**
  String get activitySeenToo;

  /// No description provided for @activityWatched.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Watched} other{Watched {count} films}}'**
  String activityWatched(int count);

  /// No description provided for @activityWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Wants to watch'**
  String get activityWatchlist;

  /// No description provided for @activityTopFive.
  ///
  /// In en, this message translates to:
  /// **'Added to the five faves'**
  String get activityTopFive;

  /// No description provided for @activityPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get activityPosted;

  /// No description provided for @activityReplied.
  ///
  /// In en, this message translates to:
  /// **'Replied to {name}'**
  String activityReplied(String name);

  /// No description provided for @activityRepliedYours.
  ///
  /// In en, this message translates to:
  /// **'Replied to you'**
  String get activityRepliedYours;

  /// No description provided for @activityRepliedOwn.
  ///
  /// In en, this message translates to:
  /// **'Replied under own post'**
  String get activityRepliedOwn;

  /// No description provided for @activityLiked.
  ///
  /// In en, this message translates to:
  /// **'Liked a post by {name}'**
  String activityLiked(String name);

  /// No description provided for @activityLikedYours.
  ///
  /// In en, this message translates to:
  /// **'Liked your post'**
  String get activityLikedYours;

  /// No description provided for @activityListMade.
  ///
  /// In en, this message translates to:
  /// **'Made a list'**
  String get activityListMade;

  /// No description provided for @activityListReplied.
  ///
  /// In en, this message translates to:
  /// **'Commented on a list by {name}'**
  String activityListReplied(String name);

  /// No description provided for @activityListRepliedYours.
  ///
  /// In en, this message translates to:
  /// **'Commented on your list'**
  String get activityListRepliedYours;

  /// No description provided for @activityListRepliedOwn.
  ///
  /// In en, this message translates to:
  /// **'Commented on own list'**
  String get activityListRepliedOwn;

  /// No description provided for @activityListLiked.
  ///
  /// In en, this message translates to:
  /// **'Liked a list by {name}'**
  String activityListLiked(String name);

  /// No description provided for @activityListLikedYours.
  ///
  /// In en, this message translates to:
  /// **'Liked your list'**
  String get activityListLikedYours;

  /// No description provided for @activityOwnNote.
  ///
  /// In en, this message translates to:
  /// **'This is what your friends see on your profile. Nobody else does.'**
  String get activityOwnNote;

  /// No description provided for @activityEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. What {name} watches, writes and likes will show up here.'**
  String activityEmpty(String name);

  /// No description provided for @activityEmptyOwn.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. What you watch, write and like shows up here for your friends.'**
  String get activityEmptyOwn;

  /// No description provided for @activityOlder.
  ///
  /// In en, this message translates to:
  /// **'Show older'**
  String get activityOlder;

  /// No description provided for @translateAll.
  ///
  /// In en, this message translates to:
  /// **'Translate all'**
  String get translateAll;

  /// No description provided for @translateAllHint.
  ///
  /// In en, this message translates to:
  /// **'Translate the post and every reply'**
  String get translateAllHint;

  /// No description provided for @translateAllBusy.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get translateAllBusy;

  /// No description provided for @translateNothing.
  ///
  /// In en, this message translates to:
  /// **'All of this is already in your language.'**
  String get translateNothing;

  /// No description provided for @translatePartly.
  ///
  /// In en, this message translates to:
  /// **'Some of this couldn\'t be translated.'**
  String get translatePartly;

  /// No description provided for @tourPick.
  ///
  /// In en, this message translates to:
  /// **'Bzzz! I\'m the BFilm bee. Which language shall we chat in? Choose, and I\'ll pretend I was born speaking it.'**
  String get tourPick;

  /// No description provided for @tourWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, honoured first users!'**
  String get tourWelcome;

  /// No description provided for @tourAbout.
  ///
  /// In en, this message translates to:
  /// **'BFilm is a home for people who love films: say what you think, see what friends felt, keep your lists and find tonight\'s movie. We are so happy you\'re the very first to try it. I even polished my antennae.'**
  String get tourAbout;

  /// No description provided for @tourStart.
  ///
  /// In en, this message translates to:
  /// **'Start the tour'**
  String get tourStart;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tourBack;

  /// No description provided for @tourMore.
  ///
  /// In en, this message translates to:
  /// **'Tell me more'**
  String get tourMore;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip to the questions'**
  String get tourSkip;

  /// No description provided for @tourSkipAll.
  ///
  /// In en, this message translates to:
  /// **'Close the tour'**
  String get tourSkipAll;

  /// No description provided for @tourReplay.
  ///
  /// In en, this message translates to:
  /// **'Take the tour'**
  String get tourReplay;

  /// No description provided for @tourComposeSay.
  ///
  /// In en, this message translates to:
  /// **'This line is where stories begin. Tap it and tell the world what you thought of a film.'**
  String get tourComposeSay;

  /// No description provided for @tourComposeMore.
  ///
  /// In en, this message translates to:
  /// **'A take, a question, a poll, even a video. Spoilers stay blurred until someone dares to tap. I once spoiled an ending. They still don\'t talk to me.'**
  String get tourComposeMore;

  /// No description provided for @tourSearchSay.
  ///
  /// In en, this message translates to:
  /// **'Lost a film? Search here: films, crew and members, all in one place.'**
  String get tourSearchSay;

  /// No description provided for @tourSearchMore.
  ///
  /// In en, this message translates to:
  /// **'Press the / key and I\'ll jump straight to it. Faster than me chasing a picnic.'**
  String get tourSearchMore;

  /// No description provided for @tourFilmsSay.
  ///
  /// In en, this message translates to:
  /// **'These posters are a door each. Behind it: the story, the cast, where to watch and the trailer.'**
  String get tourFilmsSay;

  /// No description provided for @tourFilmsMore.
  ///
  /// In en, this message translates to:
  /// **'On a film\'s page you can pick up to 3 feelings. “Hungry” is not one. I asked.'**
  String get tourFilmsMore;

  /// No description provided for @tourInboxSay.
  ///
  /// In en, this message translates to:
  /// **'Your chats live here, one to one or in groups.'**
  String get tourInboxSay;

  /// No description provided for @tourInboxMore.
  ///
  /// In en, this message translates to:
  /// **'Send a film straight into a chat. “You HAVE to see this” finally has a button.'**
  String get tourInboxMore;

  /// No description provided for @tourListsSay.
  ///
  /// In en, this message translates to:
  /// **'Your profile: your favorite films, what you watched, what you\'ll watch and your own lists.'**
  String get tourListsSay;

  /// No description provided for @tourListsMore.
  ///
  /// In en, this message translates to:
  /// **'Can\'t decide tonight? Pick at random from your watchlist and blame me.'**
  String get tourListsMore;

  /// No description provided for @tourChallengesSay.
  ///
  /// In en, this message translates to:
  /// **'Challenges: finish a whole film saga, one film at a time.'**
  String get tourChallengesSay;

  /// No description provided for @tourChallengesMore.
  ///
  /// In en, this message translates to:
  /// **'Dare a friend. They get a card, then reminders. Popcorn not included. I ate it.'**
  String get tourChallengesMore;

  /// No description provided for @tourBellSay.
  ///
  /// In en, this message translates to:
  /// **'The bell tells you who answered, who mentioned you and who wants to be friends.'**
  String get tourBellSay;

  /// No description provided for @tourBellMore.
  ///
  /// In en, this message translates to:
  /// **'A red number means someone has thoughts about your thoughts.'**
  String get tourBellMore;

  /// No description provided for @tourPostSay.
  ///
  /// In en, this message translates to:
  /// **'In a hurry? This button opens the composer from any page.'**
  String get tourPostSay;

  /// No description provided for @tourPostMore.
  ///
  /// In en, this message translates to:
  /// **'Write it while it\'s hot. Unlike honey, opinions go stale.'**
  String get tourPostMore;

  /// No description provided for @tourThemeSay.
  ///
  /// In en, this message translates to:
  /// **'Night owl or early bee? This switches light and dark.'**
  String get tourThemeSay;

  /// No description provided for @tourThemeMore.
  ///
  /// In en, this message translates to:
  /// **'Dark for the cinema, light for pretending you\'re working.'**
  String get tourThemeMore;

  /// No description provided for @tourProfileSay.
  ///
  /// In en, this message translates to:
  /// **'And this is you: takes, stats and your cover.'**
  String get tourProfileSay;

  /// No description provided for @tourProfileMore.
  ///
  /// In en, this message translates to:
  /// **'Changed your mind about a film? Edit your take. I never have to. I\'m always right.'**
  String get tourProfileMore;

  /// No description provided for @tourAskTrip.
  ///
  /// In en, this message translates to:
  /// **'Before I buzz off: how was the journey?'**
  String get tourAskTrip;

  /// No description provided for @tourAskBetter.
  ///
  /// In en, this message translates to:
  /// **'What should we improve? Honesty only, I have a stinger.'**
  String get tourAskBetter;

  /// No description provided for @tourAskHint.
  ///
  /// In en, this message translates to:
  /// **'Confusing, missing, ugly, lovely…'**
  String get tourAskHint;

  /// No description provided for @tourAskFriend.
  ///
  /// In en, this message translates to:
  /// **'Last one: would you invite a friend?'**
  String get tourAskFriend;

  /// No description provided for @tourYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get tourYes;

  /// No description provided for @tourMaybe.
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get tourMaybe;

  /// No description provided for @tourNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get tourNotYet;

  /// No description provided for @tourSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get tourSend;

  /// No description provided for @tourBye.
  ///
  /// In en, this message translates to:
  /// **'Thank you! You were wonderful company. The app is yours now. If you miss me, tap the little bee. Bzz-bye!'**
  String get tourBye;

  /// No description provided for @tourCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy my answers'**
  String get tourCopy;

  /// No description provided for @tourCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied! Paste it in a message to whoever invited you.'**
  String get tourCopied;

  /// No description provided for @tourStay.
  ///
  /// In en, this message translates to:
  /// **'Stay in the app'**
  String get tourStay;

  /// No description provided for @tourExploreSay.
  ///
  /// In en, this message translates to:
  /// **'This is Explore, the town square. All, Takes, Topics and Lists: pick your flavour.'**
  String get tourExploreSay;

  /// No description provided for @tourExploreMore.
  ///
  /// In en, this message translates to:
  /// **'Takes are opinions on films, Topics are conversations, Lists are films someone stacked with love. The filter narrows it all down.'**
  String get tourExploreMore;

  /// No description provided for @tourWatchTask.
  ///
  /// In en, this message translates to:
  /// **'Your first quest! Find any film with the search bar, open it and press “To watch”. I\'ll wait. I have snacks.'**
  String get tourWatchTask;

  /// No description provided for @tourWatchHint.
  ///
  /// In en, this message translates to:
  /// **'Click the search bar, type a title such as Matrix, pick the film, then press the clock button.'**
  String get tourWatchHint;

  /// No description provided for @tourWatchDone.
  ///
  /// In en, this message translates to:
  /// **'Look at you! It\'s saved. It waits in Collections, under To watch, until movie night.'**
  String get tourWatchDone;

  /// No description provided for @tourOpenTask.
  ///
  /// In en, this message translates to:
  /// **'Quest two: open Collections, on the left. Heroes this way.'**
  String get tourOpenTask;

  /// No description provided for @tourOpenHint.
  ///
  /// In en, this message translates to:
  /// **'It\'s the little stack of cards. Hard to miss.'**
  String get tourOpenHint;

  /// No description provided for @tourOpenDone.
  ///
  /// In en, this message translates to:
  /// **'You found the arena. Sagas, sorted by kind.'**
  String get tourOpenDone;

  /// No description provided for @tourJoinTask.
  ///
  /// In en, this message translates to:
  /// **'Quest three: pick a saga you like and press Join.'**
  String get tourJoinTask;

  /// No description provided for @tourJoinHint.
  ///
  /// In en, this message translates to:
  /// **'Open a card, then press the Join button. Its films drop into your watchlist by themselves.'**
  String get tourJoinHint;

  /// No description provided for @tourJoinDone.
  ///
  /// In en, this message translates to:
  /// **'You\'re in! Every film of that saga is now on your To watch list.'**
  String get tourJoinDone;

  /// No description provided for @tourPretendTask.
  ///
  /// In en, this message translates to:
  /// **'Now let\'s pretend you watched one. Tick the little circle on a film.'**
  String get tourPretendTask;

  /// No description provided for @tourPretendHint.
  ///
  /// In en, this message translates to:
  /// **'It really marks the film on your account. Tick it again, or press Undo, to take it back.'**
  String get tourPretendHint;

  /// No description provided for @tourPretendDone.
  ///
  /// In en, this message translates to:
  /// **'Boom! It moved to Watched, and your face just walked forward on the film strip.'**
  String get tourPretendDone;

  /// No description provided for @tourTrackSay.
  ///
  /// In en, this message translates to:
  /// **'This strip is the race. Each face stands at the number of films watched, so you see who\'s ahead.'**
  String get tourTrackSay;

  /// No description provided for @tourTrackMore.
  ///
  /// In en, this message translates to:
  /// **'Finish every film and you\'ve won. Lose and… well, there is popcorn.'**
  String get tourTrackMore;

  /// No description provided for @tourFriendTask.
  ///
  /// In en, this message translates to:
  /// **'Last quest: follow someone. Search for {name}, open the profile and press Follow.'**
  String tourFriendTask(String name);

  /// No description provided for @tourFriendHint.
  ///
  /// In en, this message translates to:
  /// **'Type {name} in the search bar, pick the member, then press Follow.'**
  String tourFriendHint(String name);

  /// No description provided for @tourFriendDone.
  ///
  /// In en, this message translates to:
  /// **'Followed! {name} will be thrilled. Probably. I\'d be.'**
  String tourFriendDone(String name);

  /// No description provided for @tourSkipTask.
  ///
  /// In en, this message translates to:
  /// **'Skip this task'**
  String get tourSkipTask;

  /// No description provided for @tourHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get tourHide;

  /// No description provided for @tourGuest.
  ///
  /// In en, this message translates to:
  /// **'Some quests need an account. Create one and call me back to play them all.'**
  String get tourGuest;

  /// No description provided for @tourSendNote.
  ///
  /// In en, this message translates to:
  /// **'Your answers go to the BFilm team, with your username if you\'re signed in.'**
  String get tourSendNote;

  /// No description provided for @tourSent.
  ///
  /// In en, this message translates to:
  /// **'Your answers reached the team. ✓'**
  String get tourSent;

  /// No description provided for @tourSendFailed.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t send your answers. Try again, or copy them and send them to whoever invited you.'**
  String get tourSendFailed;

  /// No description provided for @tourRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tourRetry;

  /// No description provided for @privacyKeepReview.
  ///
  /// In en, this message translates to:
  /// **'A review of the guided tour, if you send one: your answers and language, with your account if you\'re signed in. Only the BFilm team reads it.'**
  String get privacyKeepReview;

  /// Pick at random: throws the ball that picks a film.
  ///
  /// In en, this message translates to:
  /// **'Pick a film for me'**
  String get randomPick;

  /// Pick at random: how to pick by hand on the film wall.
  ///
  /// In en, this message translates to:
  /// **'Hold, move, and let go to pick'**
  String get randomHint;

  /// Pick at random: closes the picked film and goes back to the wall.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get randomClose;

  /// No description provided for @exploreFilterPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get exploreFilterPopular;

  /// Beside the names of a row of films: what the row covers.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get shelfThisWeek;

  /// Beside Coming soon: the films out within a month.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get shelfThisMonth;

  /// Closes a part of the column beside the feed; Show opens it again.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get sideHide;

  /// No description provided for @sideShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get sideShow;

  /// No description provided for @favoritesFind.
  ///
  /// In en, this message translates to:
  /// **'Search a film to add'**
  String get favoritesFind;

  /// Over the kinds of collections to challenge a friend with: films, actors, directors, studios.
  ///
  /// In en, this message translates to:
  /// **'What will you watch together?'**
  String get challengePickTitle;

  /// The button under the collections; disabled with none.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Choose a collection} =1{Continue with 1 collection} other{Continue with {count} collections}}'**
  String challengePickNext(int count);

  /// No description provided for @filmLogRewatch.
  ///
  /// In en, this message translates to:
  /// **'Log a rewatch'**
  String get filmLogRewatch;

  /// No description provided for @filmWatchHistory.
  ///
  /// In en, this message translates to:
  /// **'Watch history'**
  String get filmWatchHistory;

  /// No description provided for @filmRemoveWatched.
  ///
  /// In en, this message translates to:
  /// **'Remove from watched'**
  String get filmRemoveWatched;

  /// No description provided for @filmRewatchLogged.
  ///
  /// In en, this message translates to:
  /// **'Rewatch logged'**
  String get filmRewatchLogged;

  /// No description provided for @filmLastWatched.
  ///
  /// In en, this message translates to:
  /// **'Last watched {date}'**
  String filmLastWatched(String date);

  /// No description provided for @filmFirstWatch.
  ///
  /// In en, this message translates to:
  /// **'First watch'**
  String get filmFirstWatch;

  /// No description provided for @filmRewatch.
  ///
  /// In en, this message translates to:
  /// **'Rewatch'**
  String get filmRewatch;

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authForgotTitle;

  /// No description provided for @authForgotBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your email. We’ll send you a code to choose a new one.'**
  String get authForgotBody;

  /// No description provided for @authForgotSend.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get authForgotSend;

  /// No description provided for @authCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get authCodeTitle;

  /// No description provided for @authCodeBody.
  ///
  /// In en, this message translates to:
  /// **'If {email} has a BFilm account, a 6-digit code is on its way. It works for 15 minutes. Look in spam too.'**
  String authCodeBody(String email);

  /// No description provided for @authCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get authCodeLabel;

  /// No description provided for @authCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'That code is wrong or has expired.'**
  String get authCodeWrong;

  /// No description provided for @authCodeAgain.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get authCodeAgain;

  /// No description provided for @authCodeAgainIn.
  ///
  /// In en, this message translates to:
  /// **'Send a new code in {seconds}s'**
  String authCodeAgainIn(int seconds);

  /// No description provided for @authNewPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get authNewPasswordTitle;

  /// No description provided for @authNewPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'You’ll be signed in here and signed out on your other devices.'**
  String get authNewPasswordBody;

  /// No description provided for @authNewPasswordSave.
  ///
  /// In en, this message translates to:
  /// **'Save and sign in'**
  String get authNewPasswordSave;

  /// No description provided for @authNewPasswordDone.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get authNewPasswordDone;

  /// No description provided for @authResetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Password reset isn’t available right now. Try again later.'**
  String get authResetUnavailable;

  /// No description provided for @authResetTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a while, then try again.'**
  String get authResetTooMany;

  /// Under the title of a collection that has no quote from one of its films.
  ///
  /// In en, this message translates to:
  /// **'Watch them all.'**
  String get collectionWatchAll;

  /// Over what the viewer wrote about a film.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your take} other{Your takes}}'**
  String filmYourTakes(int count);

  /// Over what everyone else wrote, when the viewer has written too.
  ///
  /// In en, this message translates to:
  /// **'Other takes'**
  String get filmOtherTakes;

  /// In the empty field for another take on the same film.
  ///
  /// In en, this message translates to:
  /// **'Something else to say?'**
  String get takeWriteAgain;

  /// By the Post button of a take, while no feeling is chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose a feeling first'**
  String get takeMissingFeeling;

  /// A take can be edited for 24 hours.
  ///
  /// In en, this message translates to:
  /// **'You can edit it for {count, plural, =1{1 more hour} other{{count} more hours}}'**
  String takeEditLeftHours(int count);

  /// The last hour of the 24.
  ///
  /// In en, this message translates to:
  /// **'You can edit it for {count, plural, =1{1 more minute} other{{count} more minutes}}'**
  String takeEditLeftMinutes(int count);

  /// No description provided for @takeEditClosed.
  ///
  /// In en, this message translates to:
  /// **'A take can be edited for 24 hours. You can still archive or delete it.'**
  String get takeEditClosed;

  /// No description provided for @takeActionArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get takeActionArchive;

  /// Shows an archived take to everyone again.
  ///
  /// In en, this message translates to:
  /// **'Bring back'**
  String get takeActionUnarchive;

  /// No description provided for @takeArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived. Only you see it now.'**
  String get takeArchived;

  /// No description provided for @takeBroughtBack.
  ///
  /// In en, this message translates to:
  /// **'Everyone can see it again.'**
  String get takeBroughtBack;

  /// No description provided for @takeArchiveFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn’t work. Try again.'**
  String get takeArchiveFailed;

  /// Opens the takes only their author sees.
  ///
  /// In en, this message translates to:
  /// **'{count} archived'**
  String takesArchived(int count);

  /// No description provided for @takesArchivedNote.
  ///
  /// In en, this message translates to:
  /// **'Only you see these.'**
  String get takesArchivedNote;

  /// On a film’s page, where its story would be.
  ///
  /// In en, this message translates to:
  /// **'No description yet.'**
  String get filmNoStory;

  /// No description provided for @streakTitle.
  ///
  /// In en, this message translates to:
  /// **'Popcorn Bucket'**
  String get streakTitle;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String streakDays(int count);

  /// No description provided for @streakInARow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day} other{days in a row}}'**
  String streakInARow(int count);

  /// No description provided for @streakRow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days in a row}}'**
  String streakRow(int count);

  /// No description provided for @streakDayNumber.
  ///
  /// In en, this message translates to:
  /// **'Day {count}'**
  String streakDayNumber(int count);

  /// No description provided for @streakSpilled.
  ///
  /// In en, this message translates to:
  /// **'Your popcorn spilled.'**
  String get streakSpilled;

  /// No description provided for @streakSpilledBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You kept it for 1 day.} other{You kept it for {count} days.}} Start filling again today.'**
  String streakSpilledBody(int count);

  /// No description provided for @streakEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your bucket is empty.'**
  String get streakEmpty;

  /// No description provided for @streakEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Do one small thing today and it starts to fill.'**
  String get streakEmptyBody;

  /// No description provided for @streakAtRisk.
  ///
  /// In en, this message translates to:
  /// **'Your popcorn is about to spill.'**
  String get streakAtRisk;

  /// No description provided for @streakAtRiskBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One small thing before midnight saves your first day.} other{One small thing before midnight saves your {count} days.}}'**
  String streakAtRiskBody(int count);

  /// No description provided for @streakNotYet.
  ///
  /// In en, this message translates to:
  /// **'Do one small thing today to keep it.'**
  String get streakNotYet;

  /// No description provided for @streakFull.
  ///
  /// In en, this message translates to:
  /// **'Your bucket is full!'**
  String get streakFull;

  /// No description provided for @streakMoreShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more day to a full bucket} other{{count} more days to a full bucket}}'**
  String streakMoreShort(int count);

  /// No description provided for @streakSafe.
  ///
  /// In en, this message translates to:
  /// **'Filled for today'**
  String get streakSafe;

  /// No description provided for @streakReact.
  ///
  /// In en, this message translates to:
  /// **'React'**
  String get streakReact;

  /// No description provided for @streakReactBody.
  ///
  /// In en, this message translates to:
  /// **'to a take or a film'**
  String get streakReactBody;

  /// No description provided for @streakComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get streakComment;

  /// No description provided for @streakCommentBody.
  ///
  /// In en, this message translates to:
  /// **'on a discussion'**
  String get streakCommentBody;

  /// No description provided for @streakLog.
  ///
  /// In en, this message translates to:
  /// **'Log a film'**
  String get streakLog;

  /// No description provided for @streakLogBody.
  ///
  /// In en, this message translates to:
  /// **'you watched'**
  String get streakLogBody;

  /// No description provided for @streakSavePicture.
  ///
  /// In en, this message translates to:
  /// **'Save picture'**
  String get streakSavePicture;

  /// No description provided for @streakShareText.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{I’ve kept my popcorn bucket filled for 1 day on BFilm.} other{I’ve kept my popcorn bucket filled for {count} days on BFilm.}}'**
  String streakShareText(int count);

  /// No description provided for @streakOnProfile.
  ///
  /// In en, this message translates to:
  /// **'Show it next to your name'**
  String get streakOnProfile;

  /// No description provided for @streakRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind me at 8 p.m.'**
  String get streakRemind;

  /// No description provided for @streakRemindWeb.
  ///
  /// In en, this message translates to:
  /// **'Works while BFilm is open in your browser'**
  String get streakRemindWeb;

  /// No description provided for @streakRemindOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for BFilm. Allow them in your settings first.'**
  String get streakRemindOff;

  /// No description provided for @guideStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Show up every day'**
  String get guideStreakTitle;

  /// No description provided for @guideStreak.
  ///
  /// In en, this message translates to:
  /// **'React, comment or log a film. One small thing a day keeps your popcorn bucket filled.'**
  String get guideStreak;

  /// No description provided for @guideStreakTry.
  ///
  /// In en, this message translates to:
  /// **'Tap it to add a day'**
  String get guideStreakTry;

  /// No description provided for @privacyKeepStreak.
  ///
  /// In en, this message translates to:
  /// **'Your popcorn bucket: the days on which you reacted, commented, posted or logged a film, and how far your clock is from world time, so that a day ends at your midnight.'**
  String get privacyKeepStreak;

  /// Notifications: who did something, inside a longer sentence. Languages with a polite ending add it here.
  ///
  /// In en, this message translates to:
  /// **'{name}'**
  String noticeOnePerson(String name);

  /// No description provided for @noticeTwoPeople.
  ///
  /// In en, this message translates to:
  /// **'{one} and {two}'**
  String noticeTwoPeople(String one, String two);

  /// No description provided for @noticeManyPeople.
  ///
  /// In en, this message translates to:
  /// **'{name} and {count, plural, =1{1 other} other{{count} others}}'**
  String noticeManyPeople(String name, int count);

  /// No description provided for @noticeBothSeen.
  ///
  /// In en, this message translates to:
  /// **'You\'ve both seen {film}.'**
  String noticeBothSeen(String film);

  /// No description provided for @noticeFriendsNow.
  ///
  /// In en, this message translates to:
  /// **'You\'re friends now. Break the ice with a film.'**
  String get noticeFriendsNow;

  /// No description provided for @noticePicked.
  ///
  /// In en, this message translates to:
  /// **'{name} picked {film} for you'**
  String noticePicked(String name, String film);

  /// No description provided for @noticeSentTake.
  ///
  /// In en, this message translates to:
  /// **'{name} sent you a take on {film}'**
  String noticeSentTake(String name, String film);

  /// No description provided for @noticeWatchedYours.
  ///
  /// In en, this message translates to:
  /// **'{name} watched {film} because of you'**
  String noticeWatchedYours(String name, String film);

  /// Notifications: how a friend felt about a film.
  ///
  /// In en, this message translates to:
  /// **'They felt: {feeling}'**
  String noticeTheyFelt(String feeling);

  /// No description provided for @noticeSaving.
  ///
  /// In en, this message translates to:
  /// **'{name} is saving your pick for later'**
  String noticeSaving(String name);

  /// No description provided for @noticeOnTheirList.
  ///
  /// In en, this message translates to:
  /// **'{film} is on their To Watch.'**
  String noticeOnTheirList(String film);

  /// No description provided for @noticeWroteAbout.
  ///
  /// In en, this message translates to:
  /// **'{name} wrote about {film}'**
  String noticeWroteAbout(String name, String film);

  /// No description provided for @noticeDoYouAgree.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen it too. Do you agree?'**
  String get noticeDoYouAgree;

  /// No description provided for @noticeMadeList.
  ///
  /// In en, this message translates to:
  /// **'{name} made a list: {list}'**
  String noticeMadeList(String name, String list);

  /// Notifications: the size of a friend's list ("7 films") and how many of them the reader has watched.
  ///
  /// In en, this message translates to:
  /// **'{films}. You\'ve seen {seen}.'**
  String noticeListSeen(String films, int seen);

  /// No description provided for @noticeOpinion.
  ///
  /// In en, this message translates to:
  /// **'{name} wants your opinion'**
  String noticeOpinion(String name);

  /// Notifications: {who} is one or several people ("Lina and 4 others"), {count} how many.
  ///
  /// In en, this message translates to:
  /// **'{who} answered your take on {film}'**
  String noticeAnsweredTake(int count, String who, String film);

  /// No description provided for @noticeAnsweredPost.
  ///
  /// In en, this message translates to:
  /// **'{who} answered your post'**
  String noticeAnsweredPost(int count, String who);

  /// No description provided for @noticeChangedMind.
  ///
  /// In en, this message translates to:
  /// **'You changed {name}\'s mind about {film}'**
  String noticeChangedMind(String name, String film);

  /// No description provided for @noticeFairPoint.
  ///
  /// In en, this message translates to:
  /// **'{name} disagrees, but calls it fair'**
  String noticeFairPoint(String name);

  /// No description provided for @noticeReplied.
  ///
  /// In en, this message translates to:
  /// **'{name} replied to you'**
  String noticeReplied(String name);

  /// No description provided for @noticeMentioned.
  ///
  /// In en, this message translates to:
  /// **'{name} mentioned you'**
  String noticeMentioned(String name);

  /// No description provided for @noticeMentionedIn.
  ///
  /// In en, this message translates to:
  /// **'{name} mentioned you in {list}'**
  String noticeMentionedIn(String name, String list);

  /// No description provided for @noticeLikedTake.
  ///
  /// In en, this message translates to:
  /// **'{who} liked your take on {film}'**
  String noticeLikedTake(int count, String who, String film);

  /// No description provided for @noticeLikedPost.
  ///
  /// In en, this message translates to:
  /// **'{who} liked your post'**
  String noticeLikedPost(int count, String who);

  /// No description provided for @noticeLikedComment.
  ///
  /// In en, this message translates to:
  /// **'{who} liked your comment'**
  String noticeLikedComment(int count, String who);

  /// No description provided for @noticeLikedList.
  ///
  /// In en, this message translates to:
  /// **'{who} liked {list}'**
  String noticeLikedList(int count, String who, String list);

  /// No description provided for @noticeListComment.
  ///
  /// In en, this message translates to:
  /// **'{who} commented on {list}'**
  String noticeListComment(int count, String who, String list);

  /// No description provided for @noticeFirstAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your question got its first answer'**
  String get noticeFirstAnswer;

  /// No description provided for @noticeTopicBusy.
  ///
  /// In en, this message translates to:
  /// **'Your topic has people talking'**
  String get noticeTopicBusy;

  /// No description provided for @noticeAnswersToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 answer today} other{{count} answers today}}'**
  String noticeAnswersToday(int count);

  /// No description provided for @noticePollVotes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person voted in your poll} other{{count} people voted in your poll}}'**
  String noticePollVotes(int count);

  /// No description provided for @noticeLeads.
  ///
  /// In en, this message translates to:
  /// **'{option} leads with {percent}%'**
  String noticeLeads(String option, int percent);

  /// No description provided for @noticeTakeSaves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person saved your post} other{{count} people saved your post}}'**
  String noticeTakeSaves(int count);

  /// No description provided for @noticeListSaves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person saved {list}} other{{count} people saved {list}}}'**
  String noticeListSaves(int count, String list);

  /// No description provided for @noticeComeBack.
  ///
  /// In en, this message translates to:
  /// **'They want to come back to it.'**
  String get noticeComeBack;

  /// No description provided for @noticeNextFromYou.
  ///
  /// In en, this message translates to:
  /// **'Their next film may come from you.'**
  String get noticeNextFromYou;

  /// No description provided for @noticeTakeTop.
  ///
  /// In en, this message translates to:
  /// **'Your take is number one on {film}'**
  String noticeTakeTop(String film);

  /// No description provided for @noticeMostLiked.
  ///
  /// In en, this message translates to:
  /// **'Readers like it most.'**
  String get noticeMostLiked;

  /// No description provided for @noticeFeltSame.
  ///
  /// In en, this message translates to:
  /// **'{name} felt the same about {film}'**
  String noticeFeltSame(String name, String film);

  /// No description provided for @noticeBothSaid.
  ///
  /// In en, this message translates to:
  /// **'You both said {feeling}.'**
  String noticeBothSaid(String feeling);

  /// No description provided for @noticeYouLoved.
  ///
  /// In en, this message translates to:
  /// **'You loved {film}. {name} didn\'t.'**
  String noticeYouLoved(String film, String name);

  /// No description provided for @noticeTheyLoved.
  ///
  /// In en, this message translates to:
  /// **'{name} loved {film}. You didn\'t.'**
  String noticeTheyLoved(String name, String film);

  /// No description provided for @noticeExplain.
  ///
  /// In en, this message translates to:
  /// **'One of you has to explain.'**
  String get noticeExplain;

  /// No description provided for @noticeJustWatched.
  ///
  /// In en, this message translates to:
  /// **'{name} just watched {film}'**
  String noticeJustWatched(String name, String film);

  /// No description provided for @noticeAskThem.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen it. Ask what they thought.'**
  String get noticeAskThem;

  /// No description provided for @noticeFriendsWatched.
  ///
  /// In en, this message translates to:
  /// **'{count} friends watched {film} this week'**
  String noticeFriendsWatched(int count, String film);

  /// No description provided for @noticeNotYou.
  ///
  /// In en, this message translates to:
  /// **'You\'re the one who hasn\'t.'**
  String get noticeNotYou;

  /// No description provided for @noticeWatchedFromList.
  ///
  /// In en, this message translates to:
  /// **'{name} watched {film}, from your To Watch'**
  String noticeWatchedFromList(String name, String film);

  /// No description provided for @noticeFilmMatch.
  ///
  /// In en, this message translates to:
  /// **'You and {who} both want to see {film}'**
  String noticeFilmMatch(String who, String film);

  /// No description provided for @noticeMovieNight.
  ///
  /// In en, this message translates to:
  /// **'Movie night?'**
  String get noticeMovieNight;

  /// No description provided for @noticeFilmBusy.
  ///
  /// In en, this message translates to:
  /// **'People are talking about {film}'**
  String noticeFilmBusy(String film);

  /// No description provided for @noticeLastHour.
  ///
  /// In en, this message translates to:
  /// **'{count} answers in the last hour'**
  String noticeLastHour(int count);

  /// No description provided for @noticeChallenge.
  ///
  /// In en, this message translates to:
  /// **'{name} challenges you: {title}'**
  String noticeChallenge(String name, String title);

  /// No description provided for @noticeWaiting.
  ///
  /// In en, this message translates to:
  /// **'{name} is waiting for you'**
  String noticeWaiting(String name);

  /// No description provided for @noticeTookChallenge.
  ///
  /// In en, this message translates to:
  /// **'{name} took your challenge'**
  String noticeTookChallenge(String name);

  /// No description provided for @noticePassed.
  ///
  /// In en, this message translates to:
  /// **'{name} just passed you'**
  String noticePassed(String name);

  /// No description provided for @noticeOneLeft.
  ///
  /// In en, this message translates to:
  /// **'One film left'**
  String get noticeOneLeft;

  /// No description provided for @noticeFinishWith.
  ///
  /// In en, this message translates to:
  /// **'Finish {title} with {film}.'**
  String noticeFinishWith(String title, String film);

  /// No description provided for @noticeFinished.
  ///
  /// In en, this message translates to:
  /// **'{name} finished {title}'**
  String noticeFinished(String name, String title);

  /// No description provided for @noticeToGo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have 1 film to go.} other{You have {count} films to go.}}'**
  String noticeToGo(int count);

  /// No description provided for @noticeLastOne.
  ///
  /// In en, this message translates to:
  /// **'Everyone has finished but you'**
  String get noticeLastOne;

  /// No description provided for @noticeKeepSeat.
  ///
  /// In en, this message translates to:
  /// **'{title}. They\'re keeping your seat.'**
  String noticeKeepSeat(String title);

  /// No description provided for @noticeYouFinished.
  ///
  /// In en, this message translates to:
  /// **'You finished {title}'**
  String noticeYouFinished(String title);

  /// No description provided for @noticeBucketFull.
  ///
  /// In en, this message translates to:
  /// **'Your bucket is full!'**
  String get noticeBucketFull;

  /// No description provided for @noticeShowOff.
  ///
  /// In en, this message translates to:
  /// **'{count} days in a row. Show it off.'**
  String noticeShowOff(int count);

  /// No description provided for @noticeWhy.
  ///
  /// In en, this message translates to:
  /// **'You said {feeling}. Why?'**
  String noticeWhy(String feeling);

  /// No description provided for @noticeStillFresh.
  ///
  /// In en, this message translates to:
  /// **'{film} is still fresh.'**
  String noticeStillFresh(String film);

  /// No description provided for @noticeWaits.
  ///
  /// In en, this message translates to:
  /// **'{film} is still waiting for you'**
  String noticeWaits(String film);

  /// No description provided for @noticeWeeks.
  ///
  /// In en, this message translates to:
  /// **'On your To Watch for {count, plural, =1{a week} other{{count} weeks}}.'**
  String noticeWeeks(int count);

  /// No description provided for @noticeOnService.
  ///
  /// In en, this message translates to:
  /// **'{film} is on {service} now'**
  String noticeOnService(String film, String service);

  /// No description provided for @noticeItsOnYours.
  ///
  /// In en, this message translates to:
  /// **'It\'s on your To Watch.'**
  String get noticeItsOnYours;

  /// No description provided for @noticeOut.
  ///
  /// In en, this message translates to:
  /// **'{film} is out'**
  String noticeOut(String film);

  /// No description provided for @noticeWaitedFor.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been waiting for it.'**
  String get noticeWaitedFor;

  /// No description provided for @noticeYearAgo.
  ///
  /// In en, this message translates to:
  /// **'A year ago you watched {film}'**
  String noticeYearAgo(String film);

  /// No description provided for @noticeStillTrue.
  ///
  /// In en, this message translates to:
  /// **'You said {feeling}. Still true?'**
  String noticeStillTrue(String feeling);

  /// No description provided for @noticeSeeAgain.
  ///
  /// In en, this message translates to:
  /// **'Time to see it again?'**
  String get noticeSeeAgain;

  /// No description provided for @noticeFilmCount.
  ///
  /// In en, this message translates to:
  /// **'That\'s {count} films'**
  String noticeFilmCount(int count);

  /// No description provided for @noticeNumberWas.
  ///
  /// In en, this message translates to:
  /// **'Number {count} was {film}.'**
  String noticeNumberWas(int count, String film);

  /// No description provided for @noticeTopThree.
  ///
  /// In en, this message translates to:
  /// **'You were number {rank} last week'**
  String noticeTopThree(int rank);

  /// No description provided for @noticeAmongLiked.
  ///
  /// In en, this message translates to:
  /// **'Your takes were among the most liked.'**
  String get noticeAmongLiked;

  /// No description provided for @noticeWeek.
  ///
  /// In en, this message translates to:
  /// **'Your week in films'**
  String get noticeWeek;

  /// Notifications, the weekly recap: how many films ("4 films") and the feeling said most.
  ///
  /// In en, this message translates to:
  /// **'{films}, mostly {feeling}.'**
  String noticeWeekMostly(String films, String feeling);

  /// No description provided for @noticeClosest.
  ///
  /// In en, this message translates to:
  /// **'Closest to you: {name}.'**
  String noticeClosest(String name);

  /// No description provided for @noticeFriendsAway.
  ///
  /// In en, this message translates to:
  /// **'Your friends watched {count} films'**
  String noticeFriendsAway(int count);

  /// No description provided for @noticeWhileAway.
  ///
  /// In en, this message translates to:
  /// **'While you were away.'**
  String get noticeWhileAway;

  /// No description provided for @noticeCameUp.
  ///
  /// In en, this message translates to:
  /// **'{film} came up {count, plural, =2{twice} other{{count} times}}.'**
  String noticeCameUp(String film, int count);

  /// No description provided for @noticeBetterTogether.
  ///
  /// In en, this message translates to:
  /// **'Films are better with friends'**
  String get noticeBetterTogether;

  /// No description provided for @noticeTrust.
  ///
  /// In en, this message translates to:
  /// **'Find someone whose taste you trust.'**
  String get noticeTrust;

  /// No description provided for @noticeEditClosing.
  ///
  /// In en, this message translates to:
  /// **'Last hour to edit your take'**
  String get noticeEditClosing;

  /// No description provided for @noticeStaysAsIs.
  ///
  /// In en, this message translates to:
  /// **'On {film}. After that it stays as it is.'**
  String noticeStaysAsIs(String film);

  /// Notifications: time left, beside a clock that empties.
  ///
  /// In en, this message translates to:
  /// **'{count} min left'**
  String noticeMinutesLeft(int count);

  /// No description provided for @noticePassword.
  ///
  /// In en, this message translates to:
  /// **'Your password was changed'**
  String get noticePassword;

  /// No description provided for @noticeSecure.
  ///
  /// In en, this message translates to:
  /// **'Wasn\'t you? Secure your account.'**
  String get noticeSecure;

  /// No description provided for @noticeEmail.
  ///
  /// In en, this message translates to:
  /// **'Your email was changed'**
  String get noticeEmail;

  /// No description provided for @noticeEmailNow.
  ///
  /// In en, this message translates to:
  /// **'It is now {email}. Wasn\'t you?'**
  String noticeEmailNow(String email);

  /// No description provided for @noticeAddToWatch.
  ///
  /// In en, this message translates to:
  /// **'Add to To Watch'**
  String get noticeAddToWatch;

  /// No description provided for @noticeOnToWatch.
  ///
  /// In en, this message translates to:
  /// **'On your To Watch'**
  String get noticeOnToWatch;

  /// Notifications: after adding a film a friend recommended; the friend is told.
  ///
  /// In en, this message translates to:
  /// **'On your To Watch. {name} knows.'**
  String noticeKeptTold(String name);

  /// No description provided for @noticeRead.
  ///
  /// In en, this message translates to:
  /// **'Read it'**
  String get noticeRead;

  /// No description provided for @noticeAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask about it'**
  String get noticeAsk;

  /// No description provided for @noticeTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk about it'**
  String get noticeTalk;

  /// No description provided for @noticeSeeList.
  ///
  /// In en, this message translates to:
  /// **'See the list'**
  String get noticeSeeList;

  /// No description provided for @noticeAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get noticeAnswer;

  /// No description provided for @noticeJoinIn.
  ///
  /// In en, this message translates to:
  /// **'Join in'**
  String get noticeJoinIn;

  /// No description provided for @noticeSeeResult.
  ///
  /// In en, this message translates to:
  /// **'See the result'**
  String get noticeSeeResult;

  /// No description provided for @noticePlan.
  ///
  /// In en, this message translates to:
  /// **'Pick an evening'**
  String get noticePlan;

  /// No description provided for @noticeWatchNext.
  ///
  /// In en, this message translates to:
  /// **'Watch the next one'**
  String get noticeWatchNext;

  /// No description provided for @noticeSeeRace.
  ///
  /// In en, this message translates to:
  /// **'See the race'**
  String get noticeSeeRace;

  /// No description provided for @noticeCatchUp.
  ///
  /// In en, this message translates to:
  /// **'Catch up'**
  String get noticeCatchUp;

  /// No description provided for @noticeCongratulate.
  ///
  /// In en, this message translates to:
  /// **'Say well done'**
  String get noticeCongratulate;

  /// No description provided for @noticeSeeIt.
  ///
  /// In en, this message translates to:
  /// **'See it'**
  String get noticeSeeIt;

  /// No description provided for @noticeStartAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get noticeStartAgain;

  /// Notifications: saves the popcorn bucket before midnight. Not "save to a list".
  ///
  /// In en, this message translates to:
  /// **'Save it'**
  String get noticeSaveBucket;

  /// No description provided for @noticeSeeFilm.
  ///
  /// In en, this message translates to:
  /// **'See the film'**
  String get noticeSeeFilm;

  /// No description provided for @noticeSeeStats.
  ///
  /// In en, this message translates to:
  /// **'See your stats'**
  String get noticeSeeStats;

  /// No description provided for @noticeSeeBoard.
  ///
  /// In en, this message translates to:
  /// **'See the board'**
  String get noticeSeeBoard;

  /// No description provided for @noticeNotMe.
  ///
  /// In en, this message translates to:
  /// **'It wasn\'t me'**
  String get noticeNotMe;

  /// No description provided for @noticeYouReplied.
  ///
  /// In en, this message translates to:
  /// **'You replied'**
  String get noticeYouReplied;

  /// No description provided for @noticeYouAreIn.
  ///
  /// In en, this message translates to:
  /// **'You\'re in'**
  String get noticeYouAreIn;

  /// Notifications: words put into the chat field for the person to send or change.
  ///
  /// In en, this message translates to:
  /// **'What did you think of {film}?'**
  String noticeDraftAsk(String film);

  /// No description provided for @noticeDraftNight.
  ///
  /// In en, this message translates to:
  /// **'Movie night for {film}? Which evening suits you?'**
  String noticeDraftNight(String film);

  /// No description provided for @noticeDraftWellDone.
  ///
  /// In en, this message translates to:
  /// **'Well done with {title}!'**
  String noticeDraftWellDone(String title);

  /// No description provided for @noticeTabAnswers.
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get noticeTabAnswers;

  /// No description provided for @noticeTabYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get noticeTabYou;

  /// No description provided for @noticeFewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer like this'**
  String get noticeFewer;

  /// No description provided for @noticeQuietNow.
  ///
  /// In en, this message translates to:
  /// **'{part}: quiet from now on'**
  String noticeQuietNow(String part);

  /// No description provided for @noticeSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'What is off still waits in the list, without a number or a banner.'**
  String get noticeSettingsHint;

  /// No description provided for @noticeSetFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends and suggestions'**
  String get noticeSetFriends;

  /// No description provided for @noticeSetAnswers.
  ///
  /// In en, this message translates to:
  /// **'Answers and likes'**
  String get noticeSetAnswers;

  /// No description provided for @noticeSetCommon.
  ///
  /// In en, this message translates to:
  /// **'Films in common'**
  String get noticeSetCommon;

  /// No description provided for @noticeSetChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get noticeSetChats;

  /// No description provided for @noticeSetMe.
  ///
  /// In en, this message translates to:
  /// **'Popcorn, reminders and recaps'**
  String get noticeSetMe;

  /// No description provided for @noticeSetMatch.
  ///
  /// In en, this message translates to:
  /// **'When you both want to see it'**
  String get noticeSetMatch;

  /// No description provided for @noticeSetMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Tells you and a friend when the same film is on both your To Watch. Only with friends who turn this on too.'**
  String get noticeSetMatchBody;

  /// No description provided for @noticeSafetyNote.
  ///
  /// In en, this message translates to:
  /// **'Account safety is always on.'**
  String get noticeSafetyNote;

  /// No description provided for @noticeNewMessages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new message} other{{count} new messages}}'**
  String noticeNewMessages(int count);

  /// No description provided for @noticeAddedYou.
  ///
  /// In en, this message translates to:
  /// **'{name} added you to {group}'**
  String noticeAddedYou(String name, String group);

  /// No description provided for @noticeSayHello.
  ///
  /// In en, this message translates to:
  /// **'Say hello'**
  String get noticeSayHello;

  /// No description provided for @noticeChoosing.
  ///
  /// In en, this message translates to:
  /// **'{group} is choosing'**
  String noticeChoosing(String group);

  /// No description provided for @noticeVote.
  ///
  /// In en, this message translates to:
  /// **'Vote'**
  String get noticeVote;

  /// No description provided for @noticeReacted.
  ///
  /// In en, this message translates to:
  /// **'{name} reacted to your message'**
  String noticeReacted(String name);

  /// No description provided for @noticeShouldStay.
  ///
  /// In en, this message translates to:
  /// **'Should {group} stay?'**
  String noticeShouldStay(String group);

  /// No description provided for @noticeOwnerLeaves.
  ///
  /// In en, this message translates to:
  /// **'The owner wants to leave. You have 24 hours.'**
  String get noticeOwnerLeaves;

  /// No description provided for @noticeWhoOwns.
  ///
  /// In en, this message translates to:
  /// **'Who should own {group}?'**
  String noticeWhoOwns(String group);

  /// No description provided for @noticeGroupStays.
  ///
  /// In en, this message translates to:
  /// **'The group stays. Choose someone.'**
  String get noticeGroupStays;

  /// No description provided for @noticeGroupYours.
  ///
  /// In en, this message translates to:
  /// **'{group} is yours now'**
  String noticeGroupYours(String group);

  /// No description provided for @noticeHourToVote.
  ///
  /// In en, this message translates to:
  /// **'1 hour left to vote'**
  String get noticeHourToVote;

  /// No description provided for @topicEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit your topic'**
  String get topicEditTitle;

  /// No description provided for @commentEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit your comment'**
  String get commentEditTitle;

  /// No description provided for @editSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get editSaved;

  /// No description provided for @commentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this comment?'**
  String get commentDeleteTitle;

  /// No description provided for @commentDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed for everyone, along with its replies.'**
  String get commentDeleteBody;

  /// No description provided for @commentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Comment deleted.'**
  String get commentDeleted;

  /// No description provided for @composerCover.
  ///
  /// In en, this message translates to:
  /// **'Film or person'**
  String get composerCover;

  /// No description provided for @composerOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get composerOptional;

  /// No description provided for @composerRemoveCover.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get composerRemoveCover;

  /// No description provided for @composerRemoveChoice.
  ///
  /// In en, this message translates to:
  /// **'Remove choice {number}'**
  String composerRemoveChoice(int number);

  /// No description provided for @commentDeleteAlone.
  ///
  /// In en, this message translates to:
  /// **'It will be removed for everyone.'**
  String get commentDeleteAlone;

  /// No description provided for @editDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'It stays as it was.'**
  String get editDiscardBody;

  /// No description provided for @editDropped.
  ///
  /// In en, this message translates to:
  /// **'Changes discarded.'**
  String get editDropped;

  /// No description provided for @takeDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this take?'**
  String get takeDiscardTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'de',
        'en',
        'es',
        'fr',
        'ja',
        'ko',
        'pt',
        'ru'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
