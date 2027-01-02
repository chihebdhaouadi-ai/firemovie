// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get listStepFilms => 'الأفلام';

  @override
  String get listStepName => 'الاسم';

  @override
  String get listFilmsLead => 'ماذا تضع في قائمتك؟';

  @override
  String get listFilmsSub =>
      'ابحث عن الأفلام وأضفها. الترتيب الذي تراه هو ترتيب القائمة.';

  @override
  String get listSearchPrompt => 'ابحث عن فيلم لإضافته';

  @override
  String get listSearchMore => 'ابحث عن أفلام أخرى، أو انتقل لتسمية قائمتك';

  @override
  String get listDragToReorder => 'اسحب لتغيير الترتيب';

  @override
  String get listNameLead => 'سمِّ قائمتك';

  @override
  String get listNameSub => 'اسم قصير يسهل التعرف عليه.';

  @override
  String get listEditFilms => 'تعديل الأفلام';

  @override
  String get listMissingFilms => 'أضف فيلمًا واحدًا على الأقل';

  @override
  String get listMissingName => 'سمِّ قائمتك لنشرها';

  @override
  String get listPreviewUntitled => 'قائمة بلا عنوان';

  @override
  String get listDiscardTitle => 'تجاهل هذه القائمة؟';

  @override
  String get listDiscardEditTitle => 'تجاهل تعديلاتك؟';

  @override
  String get navCreate => 'إنشاء';

  @override
  String get navCreateTake => 'رأي';

  @override
  String get navCreateTakeHint => 'رأي أو سؤال أو استطلاع أو مشهد';

  @override
  String get navCreateList => 'قائمة';

  @override
  String get navCreateListHint => 'أفلام تختارها في مجموعة واحدة';

  @override
  String get createStepFilm => 'فيلم';

  @override
  String get createStepWrite => 'اكتب';

  @override
  String get createStepStyle => 'مراجعة';

  @override
  String get createFilmLead => 'عن أي فيلم تتحدث؟';

  @override
  String get createFilmSub =>
      'كل منشور يتحدث عن فيلم أو صورة. الاستطلاعات مستقلة بذاتها.';

  @override
  String get createStartPoll => 'أنشئ استطلاعًا بدلًا من ذلك';

  @override
  String get createWriteSub => 'اختر نوع المنشور، ثم اكتبه.';

  @override
  String get createWritePollSub =>
      'اطرح سؤالًا واحدًا وأعطِ من 2 إلى 4 خيارات.';

  @override
  String get createStyleLead => 'اللمسات الأخيرة';

  @override
  String get createStyleSub => 'أخفِ الحرق وراجع منشورك.';

  @override
  String get createSpoilerOnHint => 'يراه القراء مموّهًا حتى ينقروا لإظهاره.';

  @override
  String get createSpoilerOffHint => 'يراه الجميع مباشرة.';

  @override
  String get createLivePreview => 'معاينة مباشرة';

  @override
  String get createSummaryNoFilm => 'بدون فيلم: استطلاع';

  @override
  String get createSummarySpoiler => 'مخفي خلف تحذير الحرق';

  @override
  String get createSummaryVisible => 'مرئي للجميع مباشرة';

  @override
  String get createMissingFilm => 'اختر فيلمًا للمتابعة';

  @override
  String get createMissingPhoto => 'اختر صورة للمتابعة';

  @override
  String get createMissingText => 'اكتب شيئًا للمتابعة';

  @override
  String get createMissingScene => 'سمِّ المشهد للمتابعة';

  @override
  String get createMissingFeeling => 'اختر ما شعرت به';

  @override
  String get createMissingOptions => 'أضف خيارين على الأقل';

  @override
  String get createBack => 'رجوع';

  @override
  String get createDiscardTitle => 'تجاهل هذا المنشور؟';

  @override
  String get createDiscardBody => 'لن يُحفظ ما كتبته.';

  @override
  String get createDiscard => 'تجاهل';

  @override
  String get createKeepEditing => 'متابعة التعديل';

  @override
  String get createPosted => 'تم النشر';

  @override
  String createStepOf(int number, int total, String name) {
    return 'الخطوة $number من $total: $name';
  }

  @override
  String homePointsLabel(int points) {
    return '$points نقطة';
  }

  @override
  String get homeTop5Title => 'الأفلام المفضلة';

  @override
  String get homeTop5AddLabel => 'أضف فيلماً إلى أفضل 5 خاصتك';

  @override
  String get homeCollectionsTitle => 'المجموعات';

  @override
  String get homeTabYou => 'أنت';

  @override
  String get homeTabFriends => 'الأصدقاء';

  @override
  String get homeTabExplore => 'استكشف';

  @override
  String get homeTabFilms => 'الأفلام';

  @override
  String get homePopularTakesTitle => 'الآراء الأكثر تفاعلاً';

  @override
  String get homeTrendingTopicsTitle => 'المواضيع الرائجة';

  @override
  String get homeTrendingEmpty => 'No questions or discussions this week yet.';

  @override
  String get homeLatestArticlesTitle => 'أحدث المقالات';

  @override
  String get homeUpcomingThisMonthTitle => 'أفلام قادمة';

  @override
  String upcomingNotOutYet(String title, String date) {
    return '$title لم يُعرض بعد. موعد العرض $date.';
  }

  @override
  String get homePopularThisWeekTitle => 'أفلام شائعة';

  @override
  String get homeFriendsFilmsTitle => 'الأكثر شعبية بين الأصدقاء';

  @override
  String get homeFriendsReviewsTitle => 'أحدث آراء الأصدقاء';

  @override
  String get homeMyTakesTitle => 'آرائي';

  @override
  String get homeComingSoon => 'قريباً';

  @override
  String get homeInboxTitle => 'الرسائل';

  @override
  String get homeInboxSoonTitle => 'قيد الإنشاء';

  @override
  String get homeInboxSoonBody => 'ستصل رسائلك مع أصدقائك إلى هنا قريبًا.';

  @override
  String get homeFriendsReviewsEmpty => 'لم يشارك أصدقاؤك أي آراء بعد.';

  @override
  String get homeMyTakesEmpty => 'لم تشارك أي آراء بعد.';

  @override
  String get homeUnderConstruction => 'هذا القسم قيد الإنشاء.';

  @override
  String get exploreSkipStamp => 'تخطي';

  @override
  String get exploreOpenStamp => 'فتح';

  @override
  String get exploreCaughtUp => 'لقد شاهدت كل شيء';

  @override
  String get exploreReviewButton => 'رأي';

  @override
  String get exploreSubtitle => 'اكتشف آراء ونقاشات وأسئلة حول الأفلام.';

  @override
  String get createSceneMovieHint => 'يظهر مشهدك في نقاش هذا الفيلم.';

  @override
  String get createPollQuestionHint => 'ما السؤال الذي تريد طرحه؟';

  @override
  String get exploreFilterAll => 'الكل';

  @override
  String get exploreFilterConversations => 'محادثات';

  @override
  String get exploreFilterPolls => 'استطلاعات';

  @override
  String get exploreFilterScenes => 'مشاهد';

  @override
  String get exploreFilterQuestions => 'أسئلة';

  @override
  String get exploreFilterReviews => 'آراء';

  @override
  String get exploreSpoilerReveal => 'اضغط للكشف';

  @override
  String get topicTagPoll => 'استطلاع';

  @override
  String get topicTagScene => 'مشهد';

  @override
  String get topicSpoilerLabel => 'يحتوي على حرق للأحداث';

  @override
  String get pollVoteHint => 'اضغط على خيار للتصويت';

  @override
  String get pollChangeVoteHint => 'اضغط على خيار آخر لتغيير تصويتك';

  @override
  String pollVoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صوت',
      few: '$count أصوات',
      two: 'صوتان',
      one: 'صوت واحد',
    );
    return '$_temp0';
  }

  @override
  String get createTypePollSubtitle => 'دع الناس يصوّتون بين خيارين و4 خيارات.';

  @override
  String get createTypeSceneSubtitle =>
      'اختر لحظة واحدة من فيلم واشرح لماذا تنجح.';

  @override
  String get createWritePollTitle => 'اكتب سؤال الاستطلاع';

  @override
  String get createPollOptionsTitle => 'أضف الخيارات';

  @override
  String get createPollOptionsHint =>
      'قدّم من خيارين إلى 4 خيارات. يختار الناس واحدًا.';

  @override
  String createPollOptionLabel(int number) {
    return 'الخيار $number';
  }

  @override
  String get createPollAddOption => 'إضافة خيار';

  @override
  String get createPollRemoveOption => 'إزالة الخيار';

  @override
  String get createSceneTitle => 'صف المشهد';

  @override
  String get createSceneNameLabel => 'المشهد';

  @override
  String get createSceneNameHint => 'غرفة الاستجواب';

  @override
  String get createSceneTimecodeLabel => 'التوقيت (اختياري)';

  @override
  String get createSceneTimecodeHint => '1 س 12 د';

  @override
  String get createSceneExplainLabel => 'لماذا تنجح';

  @override
  String get createSceneExplainHint => 'قل ما الذي يجعل هذه اللحظة مميزة';

  @override
  String exploreRepliesButton(int count) {
    return 'عرض الردود وعددها $count';
  }

  @override
  String exploreViewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض الردود وعددها $count',
      one: 'عرض الرد',
    );
    return '$_temp0';
  }

  @override
  String get exploreStripConversation => 'محادثة';

  @override
  String exploreRepliesShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ردود',
      one: 'رد واحد',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoRepliesYet => 'لا توجد ردود بعد';

  @override
  String get exploreBeFirstRespond => 'كن أول من يرد';

  @override
  String exploreReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رد',
      many: '$count ردًا',
      few: '$count ردود',
      two: 'ردان',
      one: 'رد واحد',
      zero: 'الردود',
    );
    return '$_temp0';
  }

  @override
  String get exploreSortTop => 'الأعلى';

  @override
  String get exploreSortNewest => 'الأحدث';

  @override
  String get exploreWriteReply => 'اكتب ردًا…';

  @override
  String explorePeopleTalking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أشخاص يتحدثون',
      one: 'شخص واحد يتحدث',
    );
    return '$_temp0';
  }

  @override
  String exploreLastReply(String time) {
    return 'آخر رد $time';
  }

  @override
  String explorePickedBy(String name) {
    return 'اختاره $name';
  }

  @override
  String get exploreThanksVoting => 'شكراً لتصويتك';

  @override
  String get exploreJoinConversation => 'انضم إلى المحادثة';

  @override
  String get homeCollectionsResizeLabel => 'تغيير حجم المجموعات';

  @override
  String get homeFeedTitle => 'الآراء من مجموعاتك';

  @override
  String get homeFeedEmpty => 'لا توجد آراء حول الأفلام في مجموعاتك بعد.';

  @override
  String get homeFeedShowAsRow => 'عرض أفقي';

  @override
  String get homeFeedShowAsColumn => 'عرض عمودي';

  @override
  String get homeQuickActionsLabel => 'إجراءات سريعة';

  @override
  String get homeQuickActionSearch => 'بحث';

  @override
  String get homeQuickActionAddFilm => 'إضافة فيلم';

  @override
  String get homeWatchedTitle => 'شاهدتها';

  @override
  String get homeWatchlistTitle => 'للمشاهدة';

  @override
  String get homePopularTitle => 'شائع بين أصدقائك';

  @override
  String homeFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فيلماً',
      one: 'فيلم واحد',
    );
    return '$_temp0';
  }

  @override
  String homeAddTileLabel(String section) {
    return 'إضافة إلى $section';
  }

  @override
  String homeFilmTileSemantics(String title, String section) {
    return '$title، $section';
  }

  @override
  String homeRemoveFilm(String title) {
    return 'إزالة $title';
  }

  @override
  String get homeSectionEmptyTitle => 'لا شيء هنا بعد';

  @override
  String get homeSectionEmptyAction => 'إضافة فيلم';

  @override
  String get homeSectionErrorTitle => 'تعذّر تحميل هذه القائمة';

  @override
  String get homeSectionErrorRetry => 'أعد المحاولة';

  @override
  String homeRemovedSnackbar(String title) {
    return 'تمت إزالة $title';
  }

  @override
  String get homeUndo => 'تراجع';

  @override
  String get homeTop5FullSnackbar => 'أفضل 5 خاصتك ممتلئة. أزل فيلماً أولاً.';

  @override
  String get homeGenericErrorSnackbar => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get findTitleTop5 => 'أضف إلى أفضل 5';

  @override
  String get findTitleWatched => 'أضف إلى المشاهَدة';

  @override
  String get findTitleWatchlist => 'أضف إلى قائمة المشاهدة';

  @override
  String get findTitleSearch => 'ابحث عن فيلم';

  @override
  String get findBodySearch => 'كل الأفلام';

  @override
  String get findSearchHint => 'اسم الفيلم…';

  @override
  String get findSearchClear => 'مسح البحث';

  @override
  String get findSearchSubmit => 'بحث';

  @override
  String get findMinCharsTitle => 'استمر في الكتابة';

  @override
  String get findMinCharsBody => 'اكتب حرفين على الأقل للبحث.';

  @override
  String get findLoadingTitle => 'جارٍ البحث عن الأفلام…';

  @override
  String findEmptyTitle(String query) {
    return 'لا توجد نتائج لـ «$query»';
  }

  @override
  String get findEmptyTip1 => 'تحقق من الإملاء أو جرّب عنواناً آخر.';

  @override
  String get findEmptyTip2 => 'جرّب كلمة مفتاحية أقصر أو اسم المخرج.';

  @override
  String get findErrorTitle => 'تعذّر البحث الآن';

  @override
  String get findErrorRetry => 'أعد المحاولة';

  @override
  String get findOfflineTitle => 'أنت غير متصل';

  @override
  String get findOfflineBody => 'البحث والإضافة معطّلان أثناء عدم الاتصال.';

  @override
  String get findNoMoreResults => 'انتهت النتائج';

  @override
  String get findLoadMore => 'تحميل المزيد';

  @override
  String get findRecentTitle => 'عمليات البحث الأخيرة';

  @override
  String get findRecentClear => 'مسح';

  @override
  String get findRecentSwipeDelete => 'إزالة عملية البحث الأخيرة';

  @override
  String get findRecentEmpty => 'لا توجد عمليات بحث أخيرة بعد.';

  @override
  String get findDirectedBy => 'إخراج';

  @override
  String get findGenreChip => 'النوع';

  @override
  String get findAddToTop5 => 'أضف إلى أفضل 5';

  @override
  String get findAddToWatched => 'أضف إلى المشاهَدة';

  @override
  String get findAddToWatchlist => 'أضف إلى قائمة المشاهدة';

  @override
  String findResultSemantics(
      String title, String year, String director, String action) {
    return '$title، $year، من إخراج $director. $action';
  }

  @override
  String findAddedSemantics(String title, String target) {
    return '$title موجود بالفعل في $target';
  }

  @override
  String findResultDetailsAction(String title) {
    return 'فتح تفاصيل $title';
  }

  @override
  String get findViewDetails => 'التفاصيل';

  @override
  String get findSendToFriend => 'أرسل إلى صديق';

  @override
  String findAddedSnackbar(String target) {
    return 'تمت الإضافة إلى $target';
  }

  @override
  String get findUndo => 'تراجع';

  @override
  String findRemovedSnackbar(String target) {
    return 'تمت الإزالة من $target';
  }

  @override
  String get collectionToastRemovedLabel => 'تمت الإزالة';

  @override
  String get findMovedToWatched => 'تم النقل إلى المشاهَدة';

  @override
  String findReplaceSlotTitle(String current) {
    return 'استبدال $current؟';
  }

  @override
  String findReplaceSlotBody(String current, String replacement) {
    return 'هذه الخانة مشغولة بالفعل بـ $current. هل تريد استبدالها بـ $replacement؟';
  }

  @override
  String get findReplace => 'استبدال';

  @override
  String get findCancel => 'إلغاء';

  @override
  String get findTop5FullTitle => 'أفضل 5 ممتلئة';

  @override
  String get findTop5FullBody => 'أزل فيلماً قبل إضافة فيلم إلى أفضل 5 خاصتك.';

  @override
  String get findAlreadyWatchedTitle => 'تمت مشاهدته بالفعل';

  @override
  String get findAlreadyWatchedBody =>
      'لا يمكنك إضافة فيلم شاهدته بالفعل إلى قائمة المشاهدة.';

  @override
  String get findAlreadyInListTitle => 'مضاف بالفعل';

  @override
  String findAlreadyInListBody(String title, String target) {
    return '$title موجود بالفعل في $target.';
  }

  @override
  String get findGenericErrorTitle => 'حدث خطأ ما';

  @override
  String get findGenericErrorBody => 'حاول مرة أخرى.';

  @override
  String get findDetailsErrorTitle => 'تعذّر تحميل الفيلم';

  @override
  String get findDetailsRetry => 'أعد المحاولة';

  @override
  String get findDetailsCast => 'طاقم التمثيل';

  @override
  String get findDetailsOverview => 'الملخص';

  @override
  String findDetailsRuntime(int minutes) {
    return '$minutes د';
  }

  @override
  String findDetailsVote(String value) {
    return '$value نجوم';
  }

  @override
  String get findWatchNow => 'شاهد الآن';

  @override
  String get findAttribution =>
      'بيانات الأفلام وصورها من TMDB. توفّر المنصات من JustWatch.';

  @override
  String get overviewBack => 'رجوع';

  @override
  String overviewRating(String value) {
    return '$value / 10';
  }

  @override
  String get overviewNoRating => 'لا يوجد تقييم بعد';

  @override
  String get overviewWhereToWatch => 'أين تشاهده؟';

  @override
  String get overviewNoStreaming => 'لم يتم العثور على منصات بث';

  @override
  String overviewRatingsCount(int count) {
    return 'التقييمات: $count من BFilm';
  }

  @override
  String overviewStarsValue(String value) {
    return '$value من 5 نجوم';
  }

  @override
  String get overviewTrailer => 'المقدمة الدعائية';

  @override
  String get overviewNoGenres => 'لا توجد أنواع مدرجة';

  @override
  String get overviewTabGenres => 'الأنواع';

  @override
  String get overviewTabProd => 'الإنتاج';

  @override
  String get overviewActivityTitle => 'نشاط أصدقائك';

  @override
  String get overviewWantsToWatch => 'يريد المشاهدة';

  @override
  String get overviewNoFriendActivity => 'لا يوجد نشاط من أصدقائك بعد.';

  @override
  String get overviewShowMore => 'المزيد';

  @override
  String get overviewShowLess => 'أقل';

  @override
  String get overviewReviewsTitle => 'الآراء';

  @override
  String get overviewAddReviewHint => 'أضف رأيًا…';

  @override
  String get overviewYourReview => 'رأيك';

  @override
  String get overviewFriendsReviews => 'آراء أصدقائك';

  @override
  String get overviewPopularReviews => 'الآراء الشائعة';

  @override
  String get overviewSeeAll => 'عرض الكل';

  @override
  String get reviewTrustedLabel => 'من مشاهدين موثوقين';

  @override
  String reviewEveryoneTogether(String value) {
    return 'الجميع معاً: $value';
  }

  @override
  String get reviewMostFelt => 'الشعور الأبرز:';

  @override
  String get reviewWhatIsTrusted => 'ما معنى «موثوق»؟';

  @override
  String get reviewTrustedNote =>
      'يكتسب المشاهدون الثقة عندما يجد الآخرون آراءهم مدعومة بالحجج. أصواتهم تُحتسب بوزن أكبر قليلاً، ليبقى التقييم عادلاً ومدروساً.';

  @override
  String get reviewReactionTitle => 'كيف جعلك تشعر؟';

  @override
  String get reviewReactionHint => 'اضغط على الأنسب لك.';

  @override
  String get reviewReactionLoved => 'أحببته';

  @override
  String get reviewReactionFeelGood => 'مبهج';

  @override
  String get reviewReactionThrilling => 'مشوّق';

  @override
  String get reviewReactionScary => 'مخيف';

  @override
  String get reviewReactionDisturbing => 'مقلق';

  @override
  String get reviewReactionBlewMind => 'مذهل';

  @override
  String get reviewReactionMadeCry => 'مؤثر';

  @override
  String get reviewReactionMadeLaugh => 'مضحك';

  @override
  String get reviewReactionBored => 'ممل';

  @override
  String get reviewReactionDisappointed => 'مخيّب للآمال';

  @override
  String get reviewReactionMadeThink => 'يدعو للتفكير';

  @override
  String get reviewReactionMasterpiece => 'تحفة';

  @override
  String get reviewReactionTapToReact => 'اضغط للتفاعل';

  @override
  String get reviewReactionChange => 'تغيير';

  @override
  String get reviewReactionPickOne => 'اختر واحداً';

  @override
  String get reviewReactionClose => 'إغلاق';

  @override
  String get reviewWhyPrompt => 'هل تريد إضافة سطر عن السبب؟ هذا اختياري.';

  @override
  String get reviewWhyHint => 'ما الذي بقي في ذهنك؟';

  @override
  String get reviewShare => 'مشاركة';

  @override
  String get reviewNoThanks => 'لا، شكراً';

  @override
  String get reviewSharedThanks => 'شكراً على مشاركة رأيك!';

  @override
  String get reviewCountedThanks => 'شكراً! تم احتساب تفاعلك.';

  @override
  String get reviewReactionFailed => 'تعذّر حفظ تفاعلك. حاول مرة أخرى.';

  @override
  String get reviewSummaryFailed => 'تعذّر تحميل التفاعلات.';

  @override
  String get reviewDetailTitle => 'رأي';

  @override
  String get reviewTakesTitle => 'ماذا قال الناس';

  @override
  String get reviewTakesHint => 'آراء قصيرة من مشاهدين آخرين.';

  @override
  String get reviewMostHelpful => 'أكثر رأي مفيد';

  @override
  String get sageNavUnread => 'توجد رسائل غير مقروءة';

  @override
  String get sageNavCloseMenu => 'إغلاق القائمة';

  @override
  String get reviewWriterBadge => 'كاتب';

  @override
  String reviewCommentsButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'التعليقات $count',
      zero: 'تعليق',
    );
    return '$_temp0';
  }

  @override
  String get reviewCommentHint => 'أضف تعليقاً';

  @override
  String get reviewSend => 'إرسال';

  @override
  String get reviewCommentsFailed => 'تعذّر تحميل التعليقات.';

  @override
  String get reviewCommentFailed => 'تعذّر نشر هذا التعليق. حاول مرة أخرى.';

  @override
  String get reviewReply => 'رد';

  @override
  String reviewReplyingTo(String name) {
    return 'رداً على $name';
  }

  @override
  String get reviewCancelReply => 'إلغاء الرد';

  @override
  String reviewShowReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض $count ردود',
      one: 'عرض رد واحد',
    );
    return '$_temp0';
  }

  @override
  String get reviewViewAllReplies => 'عرض كل الردود';

  @override
  String get reviewHideReplies => 'إخفاء الردود';

  @override
  String get reviewTimeJustNow => 'الآن';

  @override
  String reviewTimeMinutes(int count) {
    return 'منذ $count د';
  }

  @override
  String reviewTimeHours(int count) {
    return 'منذ $count س';
  }

  @override
  String reviewTimeDays(int count) {
    return 'منذ $count ي';
  }

  @override
  String get reviewVoteChangedMyMind => 'غيّرت رأيي';

  @override
  String get reviewVoteWellArgued => 'حجج جيدة';

  @override
  String get reviewVoteDisagreeFair => 'لا أوافق لكنه منصف';

  @override
  String get reviewVoteFailed => 'تعذّر تحديث هذا التصويت. حاول مرة أخرى.';

  @override
  String get reviewTakeFailed => 'تعذّر النشر. حاول مرة أخرى.';

  @override
  String get reviewTakesEmpty => 'لا توجد آراء هنا بعد.';

  @override
  String get reviewTakesFailed => 'تعذّر تحميل الآراء.';

  @override
  String get reviewRetry => 'أعد المحاولة';

  @override
  String overviewReviewBy(String name, String date) {
    return 'رأي $name بتاريخ $date';
  }

  @override
  String get homeOpenProfile => 'فتح الملف الشخصي';

  @override
  String get profileBack => 'رجوع';

  @override
  String get profileSearchTooltip => 'بحث';

  @override
  String get profileMoreTooltip => 'خيارات إضافية';

  @override
  String get profileLogout => 'تسجيل الخروج';

  @override
  String get profileFollowers => 'المتابِعون';

  @override
  String get profileFollowing => 'المتابَعون';

  @override
  String get profileBioHint => 'عدّل نبذتك…';

  @override
  String get profileChat => 'محادثة';

  @override
  String get profileFollow => 'متابعة';

  @override
  String get profileSend => 'إرسال';

  @override
  String get profileClaim => 'استلام';

  @override
  String get profileStatisticsTitle => 'الإحصائيات';

  @override
  String get profileStatWatched => 'شاهدتها';

  @override
  String get profileStatWatchlist => 'للمشاهدة';

  @override
  String get profileStatReviews => 'الآراء';

  @override
  String profileTakesWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آراء',
      one: 'رأي',
    );
    return '$_temp0';
  }

  @override
  String get profileBlockTitle => 'هل تريد حظر هذا المستخدم؟';

  @override
  String get profileBlockReasonHint => 'لماذا؟…';

  @override
  String get profileBlockYes => 'نعم';

  @override
  String get profileBlockNo => 'لا';

  @override
  String get profileErrorTitle => 'تعذّر تحميل ملفك الشخصي.';

  @override
  String get profileRetry => 'أعد المحاولة';

  @override
  String get profileLanguageButton => 'إدارة اللغات';

  @override
  String get profileLanguageDialogTitle => 'لغة التطبيق';

  @override
  String get profileLanguageSystem => 'لغة النظام';

  @override
  String get profileThemeButton => 'المظهر';

  @override
  String get profileThemeDialogTitle => 'المظهر';

  @override
  String get profileThemeSystem => 'حسب النظام';

  @override
  String get profileThemeLight => 'فاتح';

  @override
  String get profileThemeDark => 'داكن';

  @override
  String onboardingStepCounter(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingSkip => 'تخطَّ الآن';

  @override
  String get onboardingSaveFailed =>
      'تعذّر الحفظ. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get onboardingTop5Title => 'اختر أفضل 5 أفلام';

  @override
  String get onboardingTop5Body => 'أفلامك المفضلة، تظهر أولاً في ملفك الشخصي.';

  @override
  String onboardingTop5Progress(int count) {
    return 'تم اختيار $count من 5';
  }

  @override
  String get profileNotificationsTooltip => 'الإشعارات';

  @override
  String get profileEditPhoto => 'تعديل الصورة';

  @override
  String get profileEditCover => 'تعديل الغلاف';

  @override
  String get profileEditBio => 'تعديل النبذة';

  @override
  String get profileEditBioTitle => 'عدّل نبذتك';

  @override
  String get profileSave => 'حفظ';

  @override
  String get profileCancel => 'إلغاء';

  @override
  String get profileSaveFailed => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get profileNoConnections => 'لا يوجد أحد هنا بعد.';

  @override
  String get friendAdd => 'متابعة';

  @override
  String get friendCancelRequest => 'إلغاء المتابعة';

  @override
  String get friendAccept => 'رد المتابعة';

  @override
  String get friendDecline => 'إزالة';

  @override
  String get friendFriends => 'أصدقاء';

  @override
  String get friendRequestSent => 'تم إرسال طلب الصداقة.';

  @override
  String get friendActionFailed => 'تعذّر التغيير. حاول مرة أخرى.';

  @override
  String get friendRequestGone => 'لم يعد هذا الطلب متاحاً.';

  @override
  String get friendAlreadyConnected => 'أنتما صديقان بالفعل أو يوجد طلب معلّق.';

  @override
  String get searchPeopleTitle => 'ابحث عن أشخاص';

  @override
  String get searchPeopleResults => 'النتائج';

  @override
  String get searchPeopleHint => 'ابحث باسم المستخدم';

  @override
  String get searchPeopleMinChars => 'اكتب حرفين على الأقل.';

  @override
  String get searchPeopleEmpty => 'لم يتم العثور على مستخدمين.';

  @override
  String get searchPeopleFailed => 'تعذّر البحث الآن. حاول مرة أخرى.';

  @override
  String get suggestMovieAction => 'اقترح فيلماً';

  @override
  String get suggestionTitle => 'اقترح فيلماً';

  @override
  String get suggestionSearchHint => 'ابحث عن عنوان فيلم';

  @override
  String get suggestionSearchMinChars => 'اكتب حرفين على الأقل.';

  @override
  String get suggestionSearchEmpty => 'لم يتم العثور على أفلام.';

  @override
  String get suggestionSearchFailed => 'تعذّر البحث الآن. حاول مرة أخرى.';

  @override
  String get suggestionMovieSection => 'الفيلم';

  @override
  String get suggestionPickMovie => 'اختر فيلماً لاقتراحه.';

  @override
  String get suggestionChangeMovie => 'تغيير الفيلم';

  @override
  String get suggestionRecipientsSection => 'إرسال إلى';

  @override
  String get suggestionSelectAll => 'تحديد الكل';

  @override
  String get suggestionNoFriends => 'أضف أصدقاء أولاً لترسل لهم اقتراحات.';

  @override
  String get suggestionFriendsFailed => 'تعذّر تحميل أصدقائك.';

  @override
  String get suggestionCommentHint => 'أضف تعليقاً (اختياري)';

  @override
  String get suggestionSend => 'إرسال الاقتراح';

  @override
  String get suggestionSent => 'تم إرسال الاقتراح.';

  @override
  String get suggestionFailed => 'تعذّر إرسال الاقتراح. حاول مرة أخرى.';

  @override
  String get suggestionNotFriends =>
      'يمكنك اقتراح الأفلام على أصدقائك فقط. عدّل اختيارك وحاول مرة أخرى.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsFailed => 'تعذّر تحميل الإشعارات.';

  @override
  String notificationFriendRequest(String name) {
    return 'بدأ $name بمتابعتك';
  }

  @override
  String notificationFriendAccepted(String name) {
    return 'ردّ $name متابعتك';
  }

  @override
  String get angelBirdQuestion =>
      'هل تريد الانضمام إلى نقاش حول أحد أفلامك الخمسة المفضلة؟ يسعد مجتمع BFilm بسماع رأيك.';

  @override
  String get angelBirdYes => 'نعم، لنناقش';

  @override
  String get angelBirdNotNow => 'ليس الآن';

  @override
  String get angelBirdPickFilm => 'اختر فيلماً للنقاش';

  @override
  String get angelBirdEmptyTop5 =>
      'قائمة أفضل 5 فارغة. أضف خمسة أفلام لبدء نقاش.';

  @override
  String get angelBirdLoadFailed => 'تعذّر تحميل قائمة أفضل 5 الخاصة بك.';

  @override
  String get angelBirdRetry => 'أعد المحاولة';

  @override
  String get angelBirdReviewQuestion =>
      'هل تريد فتح نقاش حول هذا الرأي؟ اختر شخصاً من المحادثة لتتحدث معه.';

  @override
  String get angelBirdPickPerson => 'مع من تريد أن تناقش؟';

  @override
  String get angelBirdNoPeople =>
      'لا يوجد أحد للنقاش بعد. انتظر تعليقاً على هذا الرأي.';

  @override
  String get angelBirdPeopleFailed => 'تعذّر تحميل الأشخاص في هذا الرأي.';

  @override
  String debateWaitingTitle(String name) {
    return 'في انتظار $name';
  }

  @override
  String debateWaitingBody(String name) {
    return 'تم إرسال دعوتك. يبدأ النقاش بمجرد أن يقبل $name.';
  }

  @override
  String debateDeclined(String name) {
    return 'لا يستطيع $name النقاش الآن. جرّب شخصاً آخر من المحادثة.';
  }

  @override
  String get debateInviteFailed => 'تعذّر إرسال دعوتك. أعد المحاولة.';

  @override
  String get debateLoadFailed => 'تعذّر تحميل الأسئلة. أعد المحاولة.';

  @override
  String get debateSubmitFailed => 'تعذّر إرسال إجاباتك. أعد المحاولة.';

  @override
  String get debateRetry => 'أعد المحاولة';

  @override
  String get debateCancel => 'إلغاء';

  @override
  String get debateDone => 'تم';

  @override
  String debateVsTitle(String name) {
    return 'أنت ضد $name';
  }

  @override
  String debateQuestionCounter(int current, int total) {
    return 'السؤال $current من $total';
  }

  @override
  String get debateResultWon => 'فزت بالنقاش!';

  @override
  String debateResultLost(String name) {
    return 'فاز $name بهذه الجولة.';
  }

  @override
  String get debateResultTied => 'تعادل.';

  @override
  String debateScoreLine(int mine, String name, int theirs) {
    return 'أنت $mine · $name $theirs';
  }

  @override
  String debateSagePointsWon(int points) {
    return '+$points نقطة BFilm';
  }

  @override
  String debateSagePointsLost(int points, String name) {
    return '$points نقطة BFilm تذهب إلى $name.';
  }

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get authNoAccountPrompt => 'ليس لديك حساب؟';

  @override
  String get authSignUp => 'إنشاء حساب';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authUsername => 'اسم المستخدم';

  @override
  String get authHaveAccountPrompt => 'لديك حساب بالفعل؟';

  @override
  String get authEmailRequired => 'أدخل بريدك الإلكتروني';

  @override
  String get authEmailInvalid => 'أدخل بريدًا إلكترونيًا صالحًا';

  @override
  String get authPasswordRequired => 'أدخل كلمة المرور';

  @override
  String get authPasswordTooShort =>
      'يجب أن تحتوي كلمة المرور على 6 أحرف على الأقل';

  @override
  String get authUsernameRequired => 'أدخل اسم المستخدم';

  @override
  String get authUsernameTooShort =>
      'يجب أن يحتوي اسم المستخدم على 6 أحرف على الأقل';

  @override
  String get authHidePassword => 'إخفاء كلمة المرور';

  @override
  String get authShowPassword => 'إظهار كلمة المرور';

  @override
  String get authOr => 'أو';

  @override
  String get authContinueWithApple => 'المتابعة مع Apple';

  @override
  String get authContinueWithGoogle => 'المتابعة مع Google';

  @override
  String get authContinueWithReddit => 'المتابعة مع Reddit';

  @override
  String get authWelcomeBack => 'مرحباً بعودتك';

  @override
  String get authSignInSubtitle => 'سجّل الدخول لمتابعة ما توقفت عنده.';

  @override
  String get authCreateAccountSubtitle =>
      'انضم إلى المجتمع وشارك آراءك السينمائية.';

  @override
  String get authMinLengthHint => '6 أحرف على الأقل';

  @override
  String get authErrorInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة. حاول مرة أخرى.';

  @override
  String get authErrorRegisterFailed => 'تعذّر إنشاء حسابك. حاول مرة أخرى.';

  @override
  String get authErrorNetwork =>
      'تعذّر الوصول إلى الخادم. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get authCaptchaPrompt => 'أكّد أنك إنسان للمتابعة.';

  @override
  String get authErrorCaptcha =>
      'لم ينجح التحقق الأمني. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get authErrorGoogle =>
      'تعذّر تسجيل الدخول باستخدام Google. حاول مرة أخرى.';

  @override
  String get authErrorWrongPassword => 'كلمة المرور غير صحيحة. حاول مرة أخرى.';

  @override
  String get authConnectGoogleTitle => 'ربط Google';

  @override
  String get authConnectGoogleBody =>
      'لديك حساب BFilm بهذا البريد الإلكتروني. أدخل كلمة مروره مرة واحدة لتسجيل الدخول باستخدام Google من الآن فصاعدًا.';

  @override
  String get authConnectGoogleAction => 'ربط';

  @override
  String get appWindowTitle => 'BFilm';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get navChallenges => 'التحديات';

  @override
  String youHeroFriendsWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'شاهده $count أصدقاء',
      one: 'شاهده صديق واحد',
    );
    return '$_temp0';
  }

  @override
  String get youHeroSeeTakes => 'شاهد آراءهم';

  @override
  String get youTabForYou => 'لك';

  @override
  String get youTabTrending => 'الرائج';

  @override
  String exploreOpenProfile(String name) {
    return 'فتح ملف $name';
  }

  @override
  String get authPromoLabel => 'ماذا يمكنك أن تفعل على BFilm';

  @override
  String get authPromoPause => 'إيقاف الحركة مؤقتًا';

  @override
  String get authPromoPlay => 'تشغيل الحركة';

  @override
  String get authPromoTop5 => 'اصنع أفضل 5 أفلام لديك';

  @override
  String get authPromoTop5Body =>
      'اختر أفلامك الخمسة المفضلة. ستظهر أولًا في ملفك الشخصي.';

  @override
  String get authPromoCollections => 'كل فيلم في مكانه';

  @override
  String get authPromoCollectionsBody =>
      'احفظ ما تريد مشاهدته. وبعد أن تشاهده ينتقل إلى الأفلام التي شاهدتها.';

  @override
  String get authPromoChallenge => 'سابق أصدقاءك في تحدٍّ';

  @override
  String get authPromoChallengeBody =>
      'اختر مجموعة أفلام وادعُ أصدقاءك، أو افتح التحدي للجميع.';

  @override
  String get authPromoTake => 'شاهدته للتو؟ شارك رأيك';

  @override
  String get authPromoTakeBody => 'قل ما بقي في ذهنك وكيف جعلك الفيلم تشعر.';

  @override
  String get authPromoChat => 'تحدثوا عنه معًا';

  @override
  String get authPromoChatBody =>
      'راسل أصدقاءك أو مجموعاتك، وشارك الآراء والمواضيع في الدردشة.';

  @override
  String get authSlideshowPause => 'إيقاف الصور مؤقتًا';

  @override
  String get authSlideshowPlay => 'تشغيل الصور';

  @override
  String get findActionAdd => 'إضافة';

  @override
  String get findActionAdded => 'تمت الإضافة';

  @override
  String get reviewTranslate => 'ترجمة';

  @override
  String get reviewShowOriginal => 'عرض الأصل';

  @override
  String get reviewTranslateFailed => 'تعذّرت الترجمة الآن.';

  @override
  String reviewQuote(String body) {
    return '“$body”';
  }

  @override
  String get exploreCreateButton => 'إنشاء';

  @override
  String get topicCreateTitle => 'إنشاء موضوع';

  @override
  String get createPostTitle => 'إنشاء منشور';

  @override
  String get createYou => 'أنت';

  @override
  String get createAudience => 'عام · استكشاف';

  @override
  String get createPreviewTitle => 'معاينة';

  @override
  String exploreComposerHint(String name) {
    return 'بماذا تفكر عن فيلم يا $name؟';
  }

  @override
  String get exploreComposerHintGuest => 'بماذا تفكر عن فيلم؟';

  @override
  String get topicFindMovie => 'ابحث عن فيلم';

  @override
  String get topicSearchHint => 'ابحث عن أفلام';

  @override
  String get topicNoResults => 'لم يتم العثور على أفلام';

  @override
  String get topicChangeMovie => 'تغيير';

  @override
  String get topicTypeLabel => 'النوع';

  @override
  String get topicTagReview => 'رأي';

  @override
  String get topicTagQuestion => 'سؤال';

  @override
  String get topicTagDiscussion => 'نقاش';

  @override
  String get topicReviewHint => 'يتطلب الرأي تفاعلك مع الفيلم.';

  @override
  String get topicBodyHint => 'اكتب رأيك أو سؤالك أو نقطة النقاش';

  @override
  String get topicPostButton => 'نشر';

  @override
  String get topicPostFailed => 'تعذّر النشر. حاول مرة أخرى.';

  @override
  String get topicSearchFailed => 'فشل البحث. حاول مرة أخرى.';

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
  String get leaderboardTabLabel => 'المتصدرون';

  @override
  String get leaderboardTitle => 'أفضل النقاد';

  @override
  String get leaderboardSubtitle => 'مرتبون حسب التفاعلات على آرائهم';

  @override
  String get leaderboardHowItWorks => 'كيف يعمل';

  @override
  String get leaderboardPeriodWeek => 'هذا الأسبوع';

  @override
  String get leaderboardPeriodMonth => 'هذا الشهر';

  @override
  String get leaderboardPeriodAll => 'كل الوقت';

  @override
  String get leaderboardReactionsLabel => 'تفاعلات';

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
      other: '$count آراء',
      one: 'رأي واحد',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardYouSuffix => '(أنت)';

  @override
  String get leaderboardEmpty => 'لا توجد تفاعلات في هذه الفترة بعد.';

  @override
  String get leaderboardLoadFailed => 'تعذر تحميل المتصدرين.';

  @override
  String get leaderboardRetry => 'حاول مرة أخرى';

  @override
  String get howRankingTitle => 'كيف يعمل الترتيب';

  @override
  String get howStep1Title => 'اكتب رأيًا';

  @override
  String get howStep1Body =>
      'شارك رأيك في أي فيلم. سيظهر في الاستكشاف والأصدقاء.';

  @override
  String get howStep2Title => 'اجمع التفاعلات';

  @override
  String get howStep2Body =>
      'يتفاعل القراء مع رأيك. كل تفاعل يساوي نقطة واحدة.';

  @override
  String get howStep3Title => 'تسلّق القائمة';

  @override
  String get howStep3Body => 'يصعد النقاد الأكثر تفاعلاً في الفترة إلى المنصة.';

  @override
  String get howNoteReset =>
      'يُعاد ضبط هذا الأسبوع كل يوم اثنين في الساعة 00:00. يستمر هذا الشهر وكل الوقت في الحساب.';

  @override
  String get howNoteOncePerReview =>
      'يمكن لكل شخص التفاعل مرة واحدة لكل رأي. التفاعل مع رأيك لا يُحتسب.';

  @override
  String get howNoteTie => 'إذا تعادل ناقدان، يتقدم من وصل إلى المجموع أولاً.';

  @override
  String get badgeWellArguedTitle => 'حجة قوية';

  @override
  String get badgeChangedMindTitle => 'غيّرت رأيي';

  @override
  String get badgeDisagreeTitle => 'أختلف لكن بإنصاف';

  @override
  String get profileStatComments => 'التعليقات';

  @override
  String get profileStatReactions => 'التفاعلات';

  @override
  String get topicDetailTitle => 'الموضوع';

  @override
  String topicCommentsHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'التعليقات $count',
      zero: 'لا توجد تعليقات بعد',
    );
    return '$_temp0';
  }

  @override
  String get topicAboutFilm => 'عن هذا الفيلم';

  @override
  String get topicBeFirst => 'كن أول من يجيب.';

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
  String get browseSectionDiscover => 'اكتشف';

  @override
  String get browseTopTakes => 'أفضل 100 رأي';

  @override
  String get browsePopularFilms => 'الأفلام الأكثر شعبية';

  @override
  String get browseByYear => 'تصفح حسب السنة';

  @override
  String get browseByStreaming => 'تصفح حسب منصة البث';

  @override
  String get browseSectionTopics => 'المواضيع الأكثر شعبية';

  @override
  String get browsePolls => 'استطلاعات';

  @override
  String get browseConversations => 'محادثات';

  @override
  String get browseScenes => 'مشاهد';

  @override
  String get browseQuestions => 'أسئلة';

  @override
  String get browseSectionFilmSage => 'BFilm';

  @override
  String get browseNewHere => 'جديد هنا؟';

  @override
  String get browseSocialMedia => 'وسائل التواصل الاجتماعي';

  @override
  String get browseFollowUs => 'تابعنا';

  @override
  String get browseGifts => 'هدايا';

  @override
  String get browseContact => 'اتصل بنا';

  @override
  String get browseTerms => 'شروط الاستخدام / سياسة المجتمع';

  @override
  String get browseYearsTitle => 'اختر سنة';

  @override
  String browseDecade(String decade) {
    return 'عقد $decade';
  }

  @override
  String get browseServicesTitle => 'اختر منصة بث';

  @override
  String get browseServicesEmpty => 'لا توجد منصات بث متاحة.';

  @override
  String get browseFilmsEmpty => 'لا توجد أفلام هنا بعد.';

  @override
  String get browseTakesEmpty => 'لم يُنشر شيء هنا بعد.';

  @override
  String get browseComingSoonTitle => 'قريبًا';

  @override
  String get browseComingSoonBody => 'ما زلنا نعمل على هذه الصفحة. عد قريبًا.';

  @override
  String get browseByGenre => 'تصفح حسب النوع';

  @override
  String get browseByCountry => 'تصفح حسب البلد';

  @override
  String get browseByLanguage => 'تصفح حسب اللغة';

  @override
  String get browseGenresTitle => 'اختر نوعًا';

  @override
  String get browseCountriesTitle => 'اختر بلدًا';

  @override
  String get browseCountriesHint => 'الأفلام الشائعة المتاحة للبث في كل بلد.';

  @override
  String browseStreamingIn(String country) {
    return 'متاح للبث في $country';
  }

  @override
  String get browseLanguagesTitle => 'اختر لغة';

  @override
  String get browsePickEmpty => 'لا توجد خيارات حاليًا.';

  @override
  String get browseLanguageEn => 'الإنجليزية';

  @override
  String get browseLanguageFr => 'الفرنسية';

  @override
  String get browseLanguageEs => 'الإسبانية';

  @override
  String get browseLanguageIt => 'الإيطالية';

  @override
  String get browseLanguageDe => 'الألمانية';

  @override
  String get browseLanguagePt => 'البرتغالية';

  @override
  String get browseLanguageRu => 'الروسية';

  @override
  String get browseLanguageAr => 'العربية';

  @override
  String get browseLanguageTr => 'التركية';

  @override
  String get browseLanguageHi => 'الهندية';

  @override
  String get browseLanguageKo => 'الكورية';

  @override
  String get browseLanguageJa => 'اليابانية';

  @override
  String get browseLanguageZh => 'الصينية';

  @override
  String get browseLanguageSv => 'السويدية';

  @override
  String get overviewPlayTrailer => 'الإعلان';

  @override
  String get overviewTrailerUnavailable => 'تعذّر فتح الإعلان.';

  @override
  String get overviewLoading => 'جارٍ التحميل…';

  @override
  String get overviewNoCastCrew => 'لا توجد معلومات عن طاقم العمل بعد.';

  @override
  String get overviewOfferStream => 'بث';

  @override
  String get overviewOfferFree => 'مجانًا';

  @override
  String get overviewOfferTvProvider => 'مع مزوّد تلفزيون';

  @override
  String get overviewOfferRent => 'استئجار';

  @override
  String get overviewOfferBuy => 'شراء';

  @override
  String get overviewCloseTrailer => 'إغلاق الإعلان';

  @override
  String get filmToWatch => 'للمشاهدة';

  @override
  String get filmSimilar => 'أفلام مشابهة';

  @override
  String get filmRelated => 'أفلام ذات صلة';

  @override
  String get filmSuggest => 'رشّح لصديق';

  @override
  String get filmListFailed => 'تعذّر تحديث قائمتك. حاول مجددًا.';

  @override
  String get filmExperience => 'تجربتك';

  @override
  String get filmFeelingsHint => 'اختر حتى 3';

  @override
  String filmFeelingsCount(String count) {
    return 'تم اختيار $count من 3';
  }

  @override
  String get filmFeelingsSave => 'حفظ';

  @override
  String get filmFeelingsClear => 'مسح';

  @override
  String feelingOthers(String feeling, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخص آخر أيضًا',
      many: '$count شخصًا آخر أيضًا',
      few: '$count أشخاص آخرين أيضًا',
      two: 'شخصان آخران أيضًا',
      one: 'شخص آخر أيضًا',
      zero: 'أنت الأول',
    );
    return '$feeling: $_temp0';
  }

  @override
  String get feelingNoRoom => 'ثلاثة كحد أقصى. اضغط على أحد اختياراتك لإزالته.';

  @override
  String get feelingSayWhy => 'قل لماذا';

  @override
  String get filmAudiencePositive => 'استمتعوا به';

  @override
  String get filmYourTakeTitle => 'رأيك';

  @override
  String filmTakeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آراء',
      one: 'رأي واحد',
    );
    return '$_temp0';
  }

  @override
  String get filmTopTake => 'رأي ساخن';

  @override
  String filmShowMoreTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض $count آراء أخرى',
      one: 'عرض رأي آخر',
    );
    return '$_temp0';
  }

  @override
  String get filmShowLessTakes => 'عرض أقل';

  @override
  String get filmShareYourTake => 'شارك رأيك';

  @override
  String get filmAddTake => 'أضف رأيًا';

  @override
  String overviewFriendStoryNew(String name, String feeling) {
    return '$name، جديد: $feeling';
  }

  @override
  String overviewFriendStorySeen(String name, String feeling) {
    return '$name: $feeling';
  }

  @override
  String filmPersonFeelings(String feelings) {
    return 'الشعور: $feelings';
  }

  @override
  String filmTakeComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تعليقات',
      one: 'تعليق واحد',
      zero: 'لا تعليقات',
    );
    return '$_temp0';
  }

  @override
  String get personBiography => 'السيرة الذاتية';

  @override
  String get personFilmography => 'الأفلام';

  @override
  String get personHeight => 'الطول';

  @override
  String get personBorn => 'تاريخ الميلاد';

  @override
  String get personDied => 'تاريخ الوفاة';

  @override
  String get personNoFilms => 'لا توجد أفلام لهذا الشخص بعد.';

  @override
  String get personLoadFailed => 'تعذّر تحميل صفحة هذا الشخص.';

  @override
  String personAsCharacter(String character) {
    return 'بدور $character';
  }

  @override
  String get createScrollDown => 'مرر للأسفل';

  @override
  String get reviewAlreadyShared => 'سبق أن شاركت هذا الرأي.';

  @override
  String get reviewNeedsFeeling =>
      'اختر أولاً شعورك تجاه الفيلم، ثم شارك رأيك.';

  @override
  String get reviewYourTake => 'رأيك — يتفاعل معه الآخرون';

  @override
  String get reviewBeFirstComment => 'كن أول من يعلّق على هذا الرأي.';

  @override
  String get takeMenuTooltip => 'خيارات أخرى';

  @override
  String get takeActionShare => 'إرسال إلى الأصدقاء';

  @override
  String get takeActionEdit => 'تعديل';

  @override
  String get takeActionDelete => 'حذف';

  @override
  String get takeActionReport => 'إبلاغ';

  @override
  String get takeEdited => 'مُعدَّل';

  @override
  String get takeCancel => 'إلغاء';

  @override
  String get takeEditTitle => 'تعديل رأيك';

  @override
  String get takeEditSave => 'حفظ';

  @override
  String get takeEditSaved => 'تم تحديث رأيك.';

  @override
  String get takeEditFailed => 'تعذّر حفظ التعديلات. حاول مرة أخرى.';

  @override
  String get takeDeleteTitle => 'حذف هذا الرأي؟';

  @override
  String get takeDeleteBody => 'سيُحذف للجميع مع تعليقاته.';

  @override
  String get takeDeleted => 'تم حذف الرأي.';

  @override
  String get takeDeleteFailed => 'تعذّر الحذف. حاول مرة أخرى.';

  @override
  String get takeReportTitle => 'الإبلاغ عن هذا الرأي';

  @override
  String get takeReportHint => 'لماذا تبلّغ عنه؟ المشرفون فقط يرون البلاغات.';

  @override
  String get takeReportSpam => 'رسائل مزعجة';

  @override
  String get takeReportHarassment => 'تحرّش أو تنمّر';

  @override
  String get takeReportHate => 'خطاب كراهية';

  @override
  String get takeReportSpoiler => 'حرق أحداث دون تنبيه';

  @override
  String get takeReportOther => 'سبب آخر';

  @override
  String get takeReportDetailsHint => 'أضف تفاصيل (اختياري)';

  @override
  String get takeReportSend => 'إرسال البلاغ';

  @override
  String get takeReportThanks => 'شكرًا. سيراجعه فريقنا.';

  @override
  String get takeReportFailed => 'تعذّر إرسال البلاغ. حاول مرة أخرى.';

  @override
  String get takeShareTitle => 'إرسال إلى الأصدقاء';

  @override
  String get takeShareMessageHint => 'أضف رسالة (اختياري)';

  @override
  String get takeShareNoFriends => 'أضف أصدقاء لترسل لهم الآراء.';

  @override
  String get takeShareFriendsFailed => 'تعذّر تحميل أصدقائك.';

  @override
  String get takeShareFailed => 'تعذّر الإرسال. حاول مرة أخرى.';

  @override
  String get notificationTakeGone => 'هذا الرأي لم يعد متاحًا.';

  @override
  String get mentionSuggestionsLabel => 'أشر إلى صديق';

  @override
  String takeShareSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إرسال إلى $count أصدقاء',
      one: 'إرسال إلى صديق واحد',
      zero: 'إرسال',
    );
    return '$_temp0';
  }

  @override
  String takeShareSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُرسل إلى $count أصدقاء',
      one: 'أُرسل إلى صديق واحد',
    );
    return '$_temp0';
  }

  @override
  String notificationTakeShared(String name) {
    return 'أرسل لك $name رأيًا';
  }

  @override
  String get reviewVoteUp => 'مع';

  @override
  String get reviewVoteDraw => 'تعادل';

  @override
  String get reviewVoteDown => 'ضد';

  @override
  String storyTake(String film) {
    return 'شارك رأيًا عن $film';
  }

  @override
  String storyQuestion(String film) {
    return 'سأل عن $film';
  }

  @override
  String storyDiscussion(String film) {
    return 'بدأ نقاشًا حول $film';
  }

  @override
  String storyPoll(String film) {
    return 'أنشأ استطلاعًا عن $film';
  }

  @override
  String storyScene(String film) {
    return 'شارك مشهدًا من $film';
  }

  @override
  String storyComment(String film) {
    return 'علّق على منشور عن $film';
  }

  @override
  String get storyUnknownFilm => 'فيلم';

  @override
  String get storyOpen => 'فتح';

  @override
  String get storyClose => 'إغلاق';

  @override
  String storyRingLabel(String name) {
    return 'قصة $name';
  }

  @override
  String get storiesTitle => 'قصص الأصدقاء';

  @override
  String get inboxUnreadFilter => 'غير مقروءة';

  @override
  String get chatDraft => 'مسودة';

  @override
  String get chatNewMessages => 'رسائل جديدة';

  @override
  String get chatSearchHere => 'ابحث في هذه الدردشة';

  @override
  String get chatSearchPrevious => 'النتيجة السابقة';

  @override
  String get chatSearchNext => 'النتيجة التالية';

  @override
  String get chatToNewest => 'انتقل إلى أحدث رسالة';

  @override
  String get inboxSearch => 'بحث';

  @override
  String get inboxSearchHint => 'ابحث في المحادثات';

  @override
  String get inboxCloseSearch => 'إغلاق البحث';

  @override
  String get inboxUnreadOnly => 'غير المقروءة فقط';

  @override
  String get inboxAddFriend => 'إضافة صديق';

  @override
  String get inboxCreate => 'محادثة جديدة';

  @override
  String get inboxNewMessage => 'رسالة جديدة';

  @override
  String get inboxCreateGroup => 'إنشاء مجموعة';

  @override
  String get inboxAllChats => 'كل المحادثات';

  @override
  String get inboxAllFilter => 'الكل';

  @override
  String get inboxGroupsFilter => 'المجموعات';

  @override
  String get inboxEmptyTitle => 'لا محادثات بعد';

  @override
  String get inboxEmptyBody => 'راسل صديقًا لتبدأ الدردشة.';

  @override
  String get inboxNoResults => 'لا توجد محادثات';

  @override
  String get inboxLoadFailed => 'تعذّر تحميل رسائلك.';

  @override
  String inboxYouSaid(String text) {
    return 'أنت: $text';
  }

  @override
  String get inboxNoMessagesYet => 'لا رسائل بعد';

  @override
  String get inboxGroupName => 'اسم المجموعة';

  @override
  String get inboxPickFriends => 'اختر أصدقاء';

  @override
  String get inboxPickFriend => 'راسل صديقًا';

  @override
  String get inboxNoFriends => 'أضف أصدقاء أولًا للدردشة معهم.';

  @override
  String get inboxCreateAction => 'إنشاء';

  @override
  String get inboxCancel => 'إلغاء';

  @override
  String get inboxCreateFailed => 'تعذّر الإنشاء. حاول مجددًا.';

  @override
  String inboxMembers(int count) {
    return '$count أعضاء';
  }

  @override
  String get inboxGroupPhoto => 'أضف صورة للمجموعة';

  @override
  String get inboxGroupDescription => 'الوصف (اختياري)';

  @override
  String get inboxPhotoFailed => 'تم الإنشاء، لكن الصورة لم تُرفع.';

  @override
  String get chatOpenInfo => 'معلومات المجموعة';

  @override
  String get groupInfoTitle => 'معلومات المجموعة';

  @override
  String get groupInfoDescription => 'الوصف';

  @override
  String get groupInfoNoDescription => 'لا يوجد وصف بعد.';

  @override
  String groupInfoMembers(int count) {
    return 'الأعضاء · $count';
  }

  @override
  String get groupInfoYou => 'أنت';

  @override
  String get groupInfoCreator => 'المنشئ';

  @override
  String inboxUnreadLabel(int count) {
    return '$count غير مقروءة';
  }

  @override
  String get chatHint => 'اكتب رسالة';

  @override
  String get chatSend => 'إرسال';

  @override
  String get chatStart => 'ابدأ المحادثة';

  @override
  String get chatSendFailed => 'لم تُرسل الرسالة. حاول مجددًا.';

  @override
  String get inboxSelectChat => 'اختر محادثة لتبدأ الدردشة';

  @override
  String get chatMenu => 'قائمة المجموعة';

  @override
  String get chatReport => 'إبلاغ';

  @override
  String get chatLeaveGroup => 'مغادرة المجموعة';

  @override
  String get chatShareBody => 'أرسل المجموعة إلى محادثة.';

  @override
  String get chatReportTitle => 'الإبلاغ عن هذه المجموعة';

  @override
  String get chatReportBody => 'أخبرنا بما هو خطأ. لن يتم إعلام الأعضاء.';

  @override
  String get chatReportSpam => 'رسائل مزعجة أو احتيال';

  @override
  String get chatReportHarassment => 'تحرش';

  @override
  String get chatReportOther => 'شيء آخر';

  @override
  String get chatReportSent => 'تم إرسال البلاغ';

  @override
  String get chatCancel => 'إلغاء';

  @override
  String get chatClose => 'إغلاق';

  @override
  String get chatBack => 'رجوع';

  @override
  String get chatActionFailed => 'لم ينجح ذلك. حاول مرة أخرى.';

  @override
  String get chatPinned => 'مثبّتة';

  @override
  String chatPinnedCount(int count) {
    return 'مثبّتة ($count)';
  }

  @override
  String get chatReply => 'رد';

  @override
  String chatReplyingTo(String name) {
    return 'رد على $name';
  }

  @override
  String get chatCancelReply => 'إلغاء الرد';

  @override
  String get chatPin => 'تثبيت الرسالة';

  @override
  String get chatUnpin => 'إلغاء تثبيت الرسالة';

  @override
  String get chatMessagePinned => 'تم تثبيت الرسالة';

  @override
  String get chatMessageUnpinned => 'تم إلغاء تثبيت الرسالة';

  @override
  String chatMention(String name) {
    return 'الإشارة إلى $name';
  }

  @override
  String get chatViewProfile => 'عرض الملف الشخصي';

  @override
  String get chatMoreReactions => 'تفاعلات أكثر';

  @override
  String chatNotified(String names) {
    return 'تم إعلام $names';
  }

  @override
  String get chatNoMatch => 'لا يوجد تطابق';

  @override
  String get chatAdd => 'إضافة صورة أو فيديو أو فيلم أو استطلاع';

  @override
  String get chatEmojiButton => 'إيموجي وصور متحركة وملصقات';

  @override
  String get chatAddTitle => 'إضافة إلى المحادثة';

  @override
  String get chatPhoto => 'صورة';

  @override
  String get chatPhotoBody => 'اختر صورة من جهازك.';

  @override
  String get chatVideo => 'فيديو';

  @override
  String get chatVideoBody => 'اختر فيديو من جهازك.';

  @override
  String get chatMovie => 'فيلم';

  @override
  String get chatMovieBody => 'ابحث عن فيلم وشاركه كبطاقة.';

  @override
  String get chatPoll => 'استطلاع';

  @override
  String get chatPollBody => 'اطرح سؤالًا على المجموعة.';

  @override
  String get chatSendPhoto => 'إرسال الصورة';

  @override
  String get chatSendVideo => 'إرسال الفيديو';

  @override
  String get chatShareMovie => 'مشاركة الفيلم';

  @override
  String get chatNewPoll => 'استطلاع جديد';

  @override
  String get chatCaption => 'أضف تعليقًا';

  @override
  String get chatPollQuestion => 'اطرح سؤالًا';

  @override
  String chatPollOption(int number) {
    return 'الخيار $number';
  }

  @override
  String get chatAddOption => 'إضافة خيار';

  @override
  String get chatAllowedReactions => 'التفاعلات المسموح بها على هذا المنشور';

  @override
  String get chatAllowedReactionsBody =>
      'يمكن للأعضاء التفاعل بالإيموجي التي تختارها. يضغطون مطولًا على الرسالة لرؤيتها.';

  @override
  String get chatPollInvalid => 'أضف سؤالًا وخيارين على الأقل';

  @override
  String get chatFileTooBig => 'هذا الملف كبير جدًا (12 ميغابايت كحد أقصى)';

  @override
  String get chatSearchMovie => 'البحث عن فيلم';

  @override
  String get chatSearchMovieHint => 'عنوان الفيلم';

  @override
  String get chatNoMovie => 'لم يتم العثور على فيلم.';

  @override
  String chatVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أصوات',
      one: 'صوت واحد',
    );
    return '$_temp0';
  }

  @override
  String get chatPlayVideo => 'تشغيل الفيديو';

  @override
  String get chatGif => 'صورة متحركة';

  @override
  String get chatSticker => 'ملصق';

  @override
  String get chatTabEmoji => 'إيموجي';

  @override
  String get chatTabGif => 'GIF';

  @override
  String get chatTabStickers => 'ملصقات';

  @override
  String get chatSearchEmoji => 'ابحث عن الإيموجي المناسب';

  @override
  String get chatSearchGif => 'البحث عن صور متحركة';

  @override
  String get chatSearchStickers => 'البحث عن ملصقات';

  @override
  String chatNothingFound(String query) {
    return 'لا نتائج لـ «$query».';
  }

  @override
  String get chatCatFrequent => 'الأكثر استخدامًا';

  @override
  String get chatCatFaces => 'وجوه';

  @override
  String get chatCatHands => 'أيادٍ';

  @override
  String get chatCatObjects => 'أشياء';

  @override
  String get chatCatSymbols => 'رموز';

  @override
  String get chatClosePicker => 'إغلاق اللوحة';

  @override
  String sysPinned(String name) {
    return 'ثبّت $name رسالة';
  }

  @override
  String sysRemoved(String name, String target) {
    return 'أزال $name $target من المجموعة';
  }

  @override
  String sysLeft(String name) {
    return 'غادر $name المجموعة';
  }

  @override
  String sysHeritage(String name, String target) {
    return 'جعل $name $target المنشئ الوريث';
  }

  @override
  String sysPassed(String name, String target) {
    return 'نقل $name دور المنشئ إلى $target وغادر';
  }

  @override
  String sysVoteStarted(String name) {
    return 'بدأ $name تصويتًا على إبقاء هذه المجموعة';
  }

  @override
  String sysVoteCancelled(String name) {
    return 'ألغى $name التصويت';
  }

  @override
  String get sysVoteKeep =>
      'صوّت معظم الأعضاء لإبقاء المجموعة. اختاروا الآن مالكًا جديدًا.';

  @override
  String sysVoteOwnerWon(String target) {
    return 'فاز $target بالتصويت وأصبح المنشئ الوريث';
  }

  @override
  String get voteKeepTitle => 'إبقاء هذه المجموعة؟';

  @override
  String voteKeepBody(String name, String time) {
    return 'طلب $name المغادرة. أمام الأعضاء $time للتصويت. الأغلبية تقرر، والتعادل يبقي المجموعة.';
  }

  @override
  String get voteStay => 'إبقاء';

  @override
  String get voteDelete => 'حذف';

  @override
  String voteKeepTally(int stay, int delete) {
    return 'إبقاء $stay · حذف $delete';
  }

  @override
  String get voteOwnPoll => 'لا يمكنك التصويت في استطلاعك.';

  @override
  String get voteCancel => 'إلغاء التصويت والبقاء منشئًا';

  @override
  String get voteOwnerTitle => 'من يجب أن يملك هذه المجموعة؟';

  @override
  String voteOwnerBody(String time) {
    return 'المجموعة باقية. اختر عضوًا غيرك. المتبقي $time.';
  }

  @override
  String get voteOwnerHint => 'اضغط على عضو للتصويت.';

  @override
  String get voteOwnerChange => 'يمكنك تغيير صوتك حتى نهاية التصويت.';

  @override
  String voteTimeLeft(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String get voteRunning => 'هناك تصويت جارٍ بالفعل';

  @override
  String get leaveCreatorTitle => 'أنت أنشأت هذه المجموعة';

  @override
  String get leaveCreatorBody => 'قبل أن تغادر، اختر ماذا يحدث للمجموعة.';

  @override
  String get leavePass => 'نقل دور المنشئ';

  @override
  String get leavePassBody => 'اختر عضوًا. سيتولى المجموعة فورًا.';

  @override
  String get leaveVote => 'دع المجموعة تقرر';

  @override
  String get leaveVoteBody =>
      'يصوّت الأعضاء على إبقاء المجموعة أو حذفها، ثم على مالكها. كل تصويت يستغرق 24 ساعة.';

  @override
  String get leavePickTitle => 'من سيتولى المجموعة؟';

  @override
  String get leavePickBody =>
      'يحصل على دور المنشئ الوريث ويحتفظ بالإبلاغ والمشاركة والترويج.';

  @override
  String get leaveContinue => 'متابعة';

  @override
  String leavePassConfirmTitle(String name) {
    return 'نقل الدور إلى $name والمغادرة؟';
  }

  @override
  String leavePassConfirmBody(String name) {
    return 'يصبح $name المنشئ الوريث فورًا. ستغادر المجموعة.';
  }

  @override
  String get leavePassConfirm => 'نقل الدور والمغادرة';

  @override
  String get leaveVoteConfirmTitle => 'بدء تصويت المجموعة؟';

  @override
  String get leaveVoteConfirmBody =>
      'الخطوة 1: يصوّت الأعضاء على إبقاء المجموعة أو حذفها لمدة 24 ساعة. إذا اختارت الأغلبية الإبقاء، يختارون في الخطوة 2 المالك الجديد لمدة 24 ساعة أخرى. تبقى المنشئ حتى النهاية.';

  @override
  String get leaveVoteConfirm => 'بدء التصويت';

  @override
  String leaveSimpleTitle(String group) {
    return 'مغادرة $group؟';
  }

  @override
  String get leaveSimpleBody => 'لن ترى رسائل هذه المجموعة بعد الآن.';

  @override
  String confirmType(String name) {
    return 'للتأكيد، اكتب $name';
  }

  @override
  String get groupInfoSearch => 'البحث عن أعضاء';

  @override
  String groupInfoNoMatch(String query) {
    return 'لا يوجد أعضاء يطابقون «$query».';
  }

  @override
  String get groupInfoHeritage => 'المنشئ الوريث';

  @override
  String memberViewProfileBody(String name) {
    return 'شاهد أفلام $name ومجموعاته.';
  }

  @override
  String get memberMakeHeritage => 'تعيين منشئ وريث';

  @override
  String memberMakeHeritageBody(String name) {
    return 'يتولى $name المجموعة. تصبح عضوًا عاديًا.';
  }

  @override
  String get memberRemove => 'إزالة من المجموعة';

  @override
  String memberRemoveBody(String name) {
    return 'يفقد $name الوصول إلى المجموعة ورسائلها.';
  }

  @override
  String memberMakeHeritageTitle(String name) {
    return 'تعيين $name منشئًا وريثًا؟';
  }

  @override
  String memberMakeHeritageConfirmBody(String name) {
    return 'يحصل $name على دور المنشئ الوريث ويمكنه الإبلاغ عن المجموعة ومشاركتها وترويجها. تبقى في المجموعة كعضو عادي.';
  }

  @override
  String memberRemoveTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String memberRemoveConfirmBody(String name, String group) {
    return 'سيفقد $name الوصول إلى $group ولن يرى الرسائل الجديدة.';
  }

  @override
  String memberRemoveConfirm(String name) {
    return 'إزالة $name';
  }

  @override
  String get chatVideoFailed => 'تعذّر تشغيل هذا الفيديو.';

  @override
  String get chatPauseVideo => 'إيقاف الفيديو مؤقتًا';

  @override
  String get chatFullScreen => 'ملء الشاشة';

  @override
  String get chatMute => 'كتم';

  @override
  String get chatUnmute => 'إلغاء الكتم';

  @override
  String get chatMutedToast => 'تم كتم المحادثة';

  @override
  String get chatUnmutedToast => 'تم إلغاء كتم المحادثة';

  @override
  String get chatPinChat => 'تثبيت في الأعلى';

  @override
  String get chatUnpinChat => 'إلغاء التثبيت';

  @override
  String get chatMarkUnread => 'تعليم كغير مقروء';

  @override
  String get chatMarkRead => 'تعليم كمقروء';

  @override
  String get chatClearHistory => 'مسح السجل';

  @override
  String get chatClearTitle => 'مسح السجل؟';

  @override
  String get chatClearBody =>
      'تختفي كل الرسائل حتى الآن بالنسبة لك. يظل الآخرون يرونها.';

  @override
  String get chatCleared => 'تم مسح السجل';

  @override
  String get chatDeleteChat => 'حذف المحادثة';

  @override
  String get chatDeleteChatTitle => 'حذف هذه المحادثة؟';

  @override
  String chatDeleteChatBody(String name) {
    return 'ستختفي من صندوقك ويُمسح سجلها لديك. ستعود إذا كتب $name مرة أخرى.';
  }

  @override
  String get chatChatDeleted => 'تم حذف المحادثة';

  @override
  String chatBlock(String name) {
    return 'حظر $name';
  }

  @override
  String chatUnblock(String name) {
    return 'إلغاء حظر $name';
  }

  @override
  String chatBlockTitle(String name) {
    return 'حظر $name؟';
  }

  @override
  String get chatBlockBody =>
      'لن يتمكن أي منكما من مراسلة الآخر حتى تلغي الحظر. لن يتم إخباره.';

  @override
  String chatBlockedToast(String name) {
    return 'تم حظر $name';
  }

  @override
  String chatUnblockedToast(String name) {
    return 'تم إلغاء حظر $name';
  }

  @override
  String chatYouBlocked(String name) {
    return 'لقد حظرت $name.';
  }

  @override
  String get chatBlockedYou => 'لا يمكنك الرد على هذه المحادثة.';

  @override
  String get chatBlockedPeople => 'الأشخاص المحظورون';

  @override
  String get chatNoBlocked => 'لم تحظر أحدًا.';

  @override
  String get chatUnblockShort => 'إلغاء الحظر';

  @override
  String get chatCopy => 'نسخ النص';

  @override
  String get chatCopied => 'تم النسخ';

  @override
  String get chatEdit => 'تعديل';

  @override
  String get chatEditing => 'تعديل الرسالة';

  @override
  String get chatCancelEdit => 'إلغاء التعديل';

  @override
  String get chatDeleteMessage => 'حذف';

  @override
  String get chatDeleteMessageTitle => 'حذف هذه الرسالة؟';

  @override
  String get chatDeleteMessageBody => 'ستُحذف لدى الجميع في المحادثة.';

  @override
  String get chatMessageDeleted => 'تم حذف هذه الرسالة';

  @override
  String get chatEdited => 'معدّلة';

  @override
  String get chatReportMessage => 'الإبلاغ عن الرسالة';

  @override
  String get chatReportHate => 'خطاب كراهية';

  @override
  String get chatReportNsfw => 'محتوى جنسي';

  @override
  String get chatSeen => 'شوهدت';

  @override
  String get chatAddMembers => 'إضافة أعضاء';

  @override
  String chatAddMembersTitle(String name) {
    return 'إضافة إلى $name';
  }

  @override
  String get chatAddMembersNone => 'كل أصدقائك هنا بالفعل.';

  @override
  String get chatAddSelected => 'إضافة';

  @override
  String get chatMembersAdded => 'تمت إضافة الأعضاء';

  @override
  String get chatConfirm => 'تأكيد';

  @override
  String get chatViewProfileMenu => 'عرض الملف';

  @override
  String inboxChatOptions(String name) {
    return 'خيارات $name';
  }

  @override
  String get inboxPinnedLabel => 'مثبتة';

  @override
  String get inboxMutedLabel => 'مكتومة';

  @override
  String sysAdded(String name, String target) {
    return 'أضاف $name $target';
  }

  @override
  String get homeTopicFirstReply => 'كن أول من يرد';

  @override
  String get homeFriendsActivityTitle => 'نشاط الأصدقاء';

  @override
  String get homeFriendsActivityResize => 'تغيير حجم نشاط الأصدقاء';

  @override
  String get topicTitleHint => 'العنوان (اختياري)';

  @override
  String get topicSeeMore => 'عرض المزيد';

  @override
  String get topicCommentsExpand => 'توسيع التعليقات';

  @override
  String get topicCommentsShrink => 'تصغير التعليقات';

  @override
  String get chatTakeShared => 'شارك رأيًا';

  @override
  String get chatTopicShared => 'شارك موضوعًا';

  @override
  String get chatTaggedYou => 'أشار إليك في تعليق';

  @override
  String get chatYouTagged => 'أشرت إليه في تعليق';

  @override
  String get chatTaggedThem => 'أشار إليه في تعليق';

  @override
  String get chatYouSharedTopic => 'شاركت موضوعًا';

  @override
  String get chatYouSharedTake => 'شاركت رأيًا';

  @override
  String get commentAddPhoto => 'إضافة صورة';

  @override
  String get commentRemovePhoto => 'إزالة الصورة';

  @override
  String get takeFeltLabel => 'شعر بـ';

  @override
  String homeEditList(String list) {
    return 'تعديل $list';
  }

  @override
  String get homeEditListAdd => 'إضافة فيلم';

  @override
  String homeEditListRemove(String title) {
    return 'إزالة $title';
  }

  @override
  String get homeEditListEmpty => 'لا توجد أفلام هنا بعد.';

  @override
  String get homeEditListFull => 'قائمة أفضل 5 ممتلئة. أزل فيلمًا لإضافة آخر.';

  @override
  String get homeLensHint => 'مرّر إصبعك فوق الملصقات';

  @override
  String homeLensOpen(String title) {
    return 'فتح $title';
  }

  @override
  String get homeListMore => 'خيارات أخرى';

  @override
  String get homeListShare => 'شارك قائمتك';

  @override
  String get homeListRandom => 'اختيار عشوائي';

  @override
  String get homeListShuffle => 'اختر فيلمًا آخر';

  @override
  String homeListShareText(String list) {
    return 'قائمتي $list على BFilm:';
  }

  @override
  String get takeHeartLike => 'إعجاب';

  @override
  String takeHeartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إعجاب',
      many: '$count إعجابًا',
      few: '$count إعجابات',
      two: 'إعجابان',
      one: 'إعجاب واحد',
      zero: 'لا إعجابات',
    );
    return '$_temp0';
  }

  @override
  String get myListsTitle => 'قوائمي';

  @override
  String get myListsHint => 'القوائم التي أنشأتها ونشرتها';

  @override
  String get friendsListsTitle => 'قوائم أصدقائك';

  @override
  String get friendsListsHint => 'ما جمعه أصدقاؤك';

  @override
  String get listNew => 'إنشاء قائمة';

  @override
  String get listsEmptyMine => 'ذوقك، قائمتك. سمِّها وأضف أفلامًا.';

  @override
  String get listCreateTitle => 'إنشاء قائمة';

  @override
  String get listNameLabel => 'اسم القائمة';

  @override
  String get listNameHint => 'أفضل أفلام السرقة';

  @override
  String get listSearchHint => 'ابحث عن أفلام لإضافتها';

  @override
  String listAddFilm(String title) {
    return 'إضافة $title';
  }

  @override
  String listRemoveFilm(String title) {
    return 'إزالة $title';
  }

  @override
  String get listPost => 'نشر القائمة';

  @override
  String listFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فيلم',
      many: '$count فيلمًا',
      few: '$count أفلام',
      two: 'فيلمان',
      one: 'فيلم واحد',
    );
    return '$_temp0';
  }

  @override
  String listBy(String name) {
    return 'بواسطة $name';
  }

  @override
  String get exploreCollectionTag => 'قائمة';

  @override
  String get exploreCollectionOpen => 'فتح القائمة';

  @override
  String get listCommentsTitle => 'التعليقات';

  @override
  String get listCommentHint => 'أضف تعليقًا';

  @override
  String get listCommentsEmpty =>
      'لا توجد تعليقات بعد. قل رأيك في هذه القائمة.';

  @override
  String listCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تعليق',
      many: '$count تعليقًا',
      few: '$count تعليقات',
      two: 'تعليقان',
      one: 'تعليق واحد',
      zero: 'لا تعليقات',
    );
    return '$_temp0';
  }

  @override
  String get listFollowAction => 'متابعة';

  @override
  String get listFollowStatusFailed => 'تعذّر تحميل حالة المتابعة.';

  @override
  String get listDelete => 'حذف القائمة';

  @override
  String get listDeleteConfirm => 'حذف هذه القائمة؟ لا يمكن التراجع.';

  @override
  String get listCancel => 'إلغاء';

  @override
  String get listPostFailed => 'تعذّر نشر القائمة. حاول مجددًا.';

  @override
  String get listLoadFailed => 'تعذّر تحميل القوائم.';

  @override
  String listPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم اختيار $count فيلم',
      many: 'تم اختيار $count فيلمًا',
      few: 'تم اختيار $count أفلام',
      two: 'تم اختيار فيلمين',
      one: 'تم اختيار فيلم واحد',
      zero: 'لا أفلام بعد',
    );
    return '$_temp0';
  }

  @override
  String get listSearchEmpty => 'لم يتم العثور على أفلام.';

  @override
  String get listSendFailed => 'تعذّر الإرسال. حاول مجددًا.';

  @override
  String get takeActionSave => 'حفظ';

  @override
  String get takeActionUnsave => 'إزالة من المحفوظات';

  @override
  String get takeSavedToast => 'تم الحفظ في ملفك الشخصي';

  @override
  String get takeUnsavedToast => 'تمت الإزالة من مواضيعك المحفوظة';

  @override
  String get takeSaveFailed => 'تعذّر الحفظ. حاول مجددًا.';

  @override
  String get profileSavedTitle => 'المحفوظات';

  @override
  String get profileSavedEmpty => 'المواضيع التي تحفظها تظهر هنا.';

  @override
  String get listShare => 'مشاركة';

  @override
  String listFilmSeeAllTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض كل الآراء ($count)',
      one: 'عرض الرأي',
    );
    return '$_temp0';
  }

  @override
  String get listFilmFirstTake => 'لا آراء بعد. كن أول من يشارك رأيه.';

  @override
  String get listFilmWriteTake => 'اكتب رأيك';

  @override
  String listShareText(String name, String owner) {
    return '$name — قائمة من $owner على Film Wise';
  }

  @override
  String get listSave => 'حفظ';

  @override
  String get listSavedNow => 'محفوظة';

  @override
  String get listUnsave => 'إزالة من المحفوظات';

  @override
  String listSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حفظها $count أشخاص',
      one: 'حفظها شخص واحد',
      zero: 'لم يحفظها أحد بعد',
    );
    return '$_temp0';
  }

  @override
  String get listSavedToast => 'تم حفظ القائمة في ملفك الشخصي';

  @override
  String get listUnsavedToast => 'تمت إزالة القائمة من قوائمك المحفوظة';

  @override
  String get listSaveFailed => 'تعذّر حفظ القائمة. حاول مجددًا.';

  @override
  String get listEdit => 'تعديل القائمة';

  @override
  String get listEditTitle => 'تعديل القائمة';

  @override
  String get listSaveChanges => 'حفظ التغييرات';

  @override
  String get savedListsTitle => 'القوائم المحفوظة';

  @override
  String get savedListsHint => 'قوائم الآخرين التي احتفظت بها';

  @override
  String get listMenuTooltip => 'المزيد';

  @override
  String get listShareNoFriends => 'أضف أصدقاء لترسل لهم القوائم.';

  @override
  String get chatListShared => 'شارك قائمة';

  @override
  String get chatYouSharedList => 'شاركت قائمة';

  @override
  String get notificationsMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get notificationsTabAll => 'الكل';

  @override
  String get notificationsTabTakes => 'الآراء';

  @override
  String get notificationsGroupNew => 'جديد';

  @override
  String get notificationsGroupEarlier => 'سابقًا';

  @override
  String get notificationsNowFriends => 'أصبحتما صديقين الآن';

  @override
  String notificationsRequestDeclined(String name) {
    return 'تم رفض طلب $name';
  }

  @override
  String get notificationsUndo => 'تراجع';

  @override
  String get notificationsTimeNow => 'الآن';

  @override
  String notificationsTimeMinutes(int count) {
    return '$count د';
  }

  @override
  String notificationsTimeHours(int count) {
    return '$count س';
  }

  @override
  String get notificationsTimeYesterday => 'أمس';

  @override
  String notificationsTimeDays(int count) {
    return '$count ي';
  }

  @override
  String notificationsUnreadCount(int count) {
    return '$count غير مقروء';
  }

  @override
  String get profileFilterAll => 'الكل';

  @override
  String get profileFilterTakes => 'الآراء';

  @override
  String get profileFilterLists => 'القوائم';

  @override
  String get profileAddBio => 'أضف نبذة';

  @override
  String get profileSettingsTooltip => 'الإعدادات';

  @override
  String get profileFollowersLower => 'متابِعون';

  @override
  String get profileFollowingLower => 'يتابع';

  @override
  String get challengesTitle => 'تحديات المشاهدة';

  @override
  String get challengesSearchHint => 'ابحث عن تحدٍّ أو فيلم';

  @override
  String get challengesClearSearch => 'مسح البحث';

  @override
  String get challengesLoadFailed => 'تعذّر تحميل التحديات.';

  @override
  String get challengesEmpty => 'لا توجد تحديات مطابقة.';

  @override
  String get challengesFilterAll => 'الكل';

  @override
  String get challengesFilterInProgress => 'قيد التقدّم';

  @override
  String get challengesFilterCompleted => 'مكتملة';

  @override
  String get challengesFilterNotStarted => 'لم تبدأ';

  @override
  String get challengesFilterTrending => 'رائجة';

  @override
  String challengesJoinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'انضم $count أشخاص',
      one: 'انضم شخص واحد',
    );
    return '$_temp0';
  }

  @override
  String challengesJoinedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'انضم $count هذا الأسبوع',
      one: 'انضم واحد هذا الأسبوع',
    );
    return '$_temp0';
  }

  @override
  String get challengeBatmanTitle => 'سلسلة باتمان';

  @override
  String get challengeBatmanBlurb => 'شاهد كل أفلام باتمان.';

  @override
  String challengeProgress(int watched, int total) {
    return '$watched من $total تمت مشاهدتها';
  }

  @override
  String get challengeStart => 'ابدأ التحدي';

  @override
  String challengeJoined(int count) {
    return 'أُضيف $count فيلمًا إلى قائمة المشاهدة';
  }

  @override
  String get challengeKeepGoing => 'تابع المشاهدة';

  @override
  String get challengeCompleted => 'اكتمل التحدي!';

  @override
  String get challengeWatched => 'تمت المشاهدة';

  @override
  String get challengeQueued => 'في قائمة المشاهدة';

  @override
  String get challengeTodo => 'لم تتم المشاهدة بعد';

  @override
  String get challengeLoadFailed => 'تعذّر تحميل التحدي.';

  @override
  String get challengeJoinFailed => 'تعذّر بدء التحدي. حاول مرة أخرى.';

  @override
  String get challengeWizardingTitle => 'عالم السحرة';

  @override
  String get challengeWizardingBlurb => 'شاهد أفلام هاري بوتر الثمانية.';

  @override
  String get challengeHungerGamesTitle => 'مباريات الجوع';

  @override
  String get challengeHungerGamesBlurb => 'انجُ من أفلام مباريات الجوع الخمسة.';

  @override
  String get profileConnectionsSearch => 'ابحث باسم المستخدم';

  @override
  String get profileConnectionsNoMatch => 'لا يوجد اسم مطابق.';

  @override
  String get takeActionCopyLink => 'نسخ الرابط';

  @override
  String get takeLinkCopied => 'تم نسخ الرابط';

  @override
  String get profileEditAction => 'تعديل الملف الشخصي';

  @override
  String get profileJoined => 'انضم في';

  @override
  String get profileTopThree => 'أفضل 3';

  @override
  String get profileNothingSaved => 'لا توجد محفوظات بعد';

  @override
  String get profileSavedHint =>
      'تظهر هنا الآراء والمواضيع والقوائم التي تحفظها.';

  @override
  String get profileTopFive => 'الأفلام المفضلة';

  @override
  String get challengesGroupContinue => 'تابع';

  @override
  String get challengesGroupNew => 'ابدأ شيئًا جديدًا';

  @override
  String challengesContinueWith(String title) {
    return 'تابع مع $title';
  }

  @override
  String challengesToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تبقّى $count',
      one: 'تبقّى فيلم واحد',
    );
    return '$_temp0';
  }

  @override
  String challengesMarkedWatched(String title) {
    return 'تم تعليم $title كمُشاهَد';
  }

  @override
  String challengesUnmarkedWatched(String title) {
    return 'تمت إزالة $title من المُشاهَدة';
  }

  @override
  String get challengesMarkFailed =>
      'تعذّر تحديث أفلامك المُشاهَدة. حاول مرة أخرى.';

  @override
  String get challengesUndo => 'تراجع';

  @override
  String challengesPosterLabel(String title, String status) {
    return '$title، $status';
  }

  @override
  String get challengesNoMatchHint =>
      'لا توجد تحديات مطابقة. امسح البحث أو اختر فلترًا آخر.';

  @override
  String get proLabel => 'BFilm Pro';

  @override
  String get proBadge => 'PRO';

  @override
  String get proTitle => 'احصل على BFilm Pro.';

  @override
  String get proBody => '‏BFilm بلا إعلانات.';

  @override
  String get proPerkNoAds => 'بلا إعلانات أبدًا';

  @override
  String get proUpgrade => 'الترقية إلى Pro';

  @override
  String get proComingSoon => 'BFilm Pro قادم قريبًا.';

  @override
  String get pricingTagPro => 'للمشاهدة بلا إعلانات';

  @override
  String get pricingLeadPro => 'كل ما في المجاني، بلا إعلانات.';

  @override
  String get proOwned => 'لديك BFilm Pro';

  @override
  String get proSignInReason => 'سجّل الدخول للحصول على BFilm Pro';

  @override
  String get proPaymentPending => 'وصل الدفع. جارٍ تفعيل Pro…';

  @override
  String get proWelcome => 'أهلًا بك في BFilm Pro.';

  @override
  String get proCheckoutFailed => 'تعذّر فتح صفحة الدفع. حاول مرة أخرى.';

  @override
  String get pricingTitleLead => 'توقّف عن التقييم.';

  @override
  String get pricingTitleAccent => 'ابدأ بالكلام.';

  @override
  String get pricingSubtitle => 'لا نجوم ولا درجات من عشرة، في المجاني أو Pro.';

  @override
  String get pricingYearlySaves => 'سنويًا: وفّر 30٪';

  @override
  String get pricingBillingLabel => 'فترة الفوترة';

  @override
  String get pricingMonthly => 'شهري';

  @override
  String get pricingYearly => 'سنوي';

  @override
  String get pricingPlanLabel => 'الخطة';

  @override
  String get pricingPlanFree => 'مجاني';

  @override
  String get pricingTagFree => 'لتجد صوتك';

  @override
  String get pricingLeadFree => 'كل ما تحتاجه لتبدأ الحديث عن الأفلام.';

  @override
  String get pricingPerMonth => '/شهر';

  @override
  String get pricingPerYear => '/سنة';

  @override
  String get pricingBilledMonthly => 'يُدفع كل شهر';

  @override
  String get pricingBilledYearly => 'يُدفع كل سنة';

  @override
  String get pricingNoPayment => 'لا حاجة للدفع';

  @override
  String get pricingPanelFreeTitle => 'BFilm المجاني';

  @override
  String get pricingFeatNoStars => 'لا تقييم بالنجوم. أنت تتكلم.';

  @override
  String get pricingFeatTaggedAds => 'إعلانات، كل منها موسوم بـ «إعلان»';

  @override
  String get pricingFeatJoinChallenges => 'شارك في كل التحديات';

  @override
  String get pricingCtaFree => 'تابع مجانًا';

  @override
  String get pricingFinePrint =>
      'الأسعار بالدولار الأمريكي قبل أي ضريبة مبيعات. تتجدد الخطط بالسعر المعروض. ألغِ في أي وقت قبل موعد الفوترة التالي.';

  @override
  String get profileTabStats => 'الإحصاءات';

  @override
  String profileStatsWeekTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نشرت $count آراء هذا الأسبوع.',
      one: 'نشرت رأيًا واحدًا هذا الأسبوع.',
      zero: 'لا آراء هذا الأسبوع.',
    );
    return '$_temp0';
  }

  @override
  String profileStatsWeekReactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تفاعلات حتى الآن.',
      one: 'تفاعل واحد حتى الآن.',
      zero: 'لا تفاعلات بعد.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsWeekEmpty => 'انشر رأيًا وشاهد كيف يتفاعل الناس.';

  @override
  String profileStatsLastWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count في الأسبوع السابق.',
      one: '1 في الأسبوع السابق.',
      zero: 'لا شيء في الأسبوع السابق.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsTakesTitle => 'آراؤك';

  @override
  String get profileStatsReactions => 'التفاعلات';

  @override
  String get profileStatsComments => 'التعليقات';

  @override
  String get profileStatsMostReacted => 'رأيك الأكثر تفاعلًا';

  @override
  String profileStatsReactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تفاعلات',
      one: 'تفاعل واحد',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsNoTakes => 'ستظهر هنا آراؤك وتفاعل الناس معها.';

  @override
  String get profileStatsCollectionsTitle => 'مجموعاتك';

  @override
  String get profileStatsCollections => 'المجموعات';

  @override
  String get profileStatsFilms => 'الأفلام';

  @override
  String get profileStatsLikesAndSaves => 'الإعجابات والحفظ';

  @override
  String get profileStatsTrendingTop => 'الأكثر شعبية الآن في مجموعاتك';

  @override
  String profileStatsAddsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُضيف $count مرات هذا الأسبوع',
      one: 'أُضيف مرة واحدة هذا الأسبوع',
    );
    return '$_temp0';
  }

  @override
  String profileStatsInCollection(String name) {
    return 'في $name';
  }

  @override
  String get profileStatsTrendingMore => 'رائج أيضًا في مجموعاتك';

  @override
  String get profileStatsTrendingNone =>
      'لا يوجد فيلم من مجموعاتك رائج هذا الأسبوع.';

  @override
  String get profileStatsMostCollected => 'في أكثر مجموعاتك';

  @override
  String profileStatsInCollections(int count) {
    return 'في $count من مجموعاتك';
  }

  @override
  String get profileStatsTopCollection => 'مجموعتك الأكثر إعجابًا';

  @override
  String profileStatsLikesSaves(int likes, int saves) {
    return '$likes إعجابات، $saves حفظ';
  }

  @override
  String get profileStatsNoCollections => 'أنشئ مجموعة لترى أي أفلامها رائجة.';

  @override
  String get profileStatsInboxTitle => 'الرسائل';

  @override
  String get profileStatsInboxBody =>
      'من تتحدث معه أكثر، وسرعة ردك، وأي الاقتراحات نالت الإعجاب.';

  @override
  String get profileStatsInboxSoon => 'غير متاح بعد.';

  @override
  String get profileStatsInboxRequest => 'اطلب وصولًا مبكرًا';

  @override
  String get profileStatsInboxRequested =>
      'أنت على القائمة. سنخبرك عند الإطلاق.';

  @override
  String get profileStatsLoadFailed => 'تعذّر تحميل إحصاءاتك.';

  @override
  String get profileStatsWatchingTitle => 'المشاهدة';

  @override
  String get profileStatsWatched => 'شوهد';

  @override
  String get profileStatsThisWeek => 'هذا الأسبوع';

  @override
  String get profileStatsLast30Days => 'آخر 30 يومًا';

  @override
  String profileStatsWatchlistBalance(int watched, int waiting) {
    return '$watched شوهد، $waiting في انتظار قائمة المشاهدة';
  }

  @override
  String profileStatsWatchlistAddedThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُضيف $count أفلام إلى قائمة المشاهدة هذا الأسبوع.',
      one: 'أُضيف فيلم واحد إلى قائمة المشاهدة هذا الأسبوع.',
      zero: 'لم تُضف شيئًا إلى قائمة المشاهدة هذا الأسبوع.',
    );
    return '$_temp0';
  }

  @override
  String get profileStatsLastWatched => 'آخر ما شاهدته';

  @override
  String profileStatsWatchedOn(String date) {
    return 'شوهد في $date';
  }

  @override
  String get profileStatsWaitingLongest => 'الأطول انتظارًا في قائمة المشاهدة';

  @override
  String profileStatsAddedOn(String date) {
    return 'أُضيف في $date';
  }

  @override
  String get profileStatsNoWatching =>
      'علّم الأفلام كمشاهَدة أو أضفها إلى قائمة المشاهدة لترى هذا.';

  @override
  String get profileStatsBiggestCollection => 'أكبر مجموعاتك';

  @override
  String profileStatsFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أفلام',
      one: 'فيلم واحد',
    );
    return '$_temp0';
  }

  @override
  String get homeWhatsNew => 'ما الفيلم الذي يشغل بالك؟';

  @override
  String get challengeFriend => 'تحدَّ صديقك';

  @override
  String get challengeRemindNote =>
      'يصل لصديقك تذكير كل بضعة أيام حتى يُنهي التحدي أو يرفضه.';

  @override
  String challengeFrom(String name) {
    return '$name يتحداك أن تشاهد هذا.';
  }

  @override
  String get challengeNoReminders => 'لا، شكرًا';

  @override
  String get viewAsList => 'عرض كقائمة';

  @override
  String get viewAsCalendar => 'عرض كتقويم';

  @override
  String get calendarNothing => 'لا شيء في هذا اليوم.';

  @override
  String ageRatingNote(String code) {
    return 'التصنيف $code في الولايات المتحدة';
  }

  @override
  String get composerHelp => 'ما هذه؟';

  @override
  String get composerHelpDiscussion => 'ابدأ حديثًا عن فيلم أو شخص.';

  @override
  String get composerHelpQuestion => 'اسأل سؤالًا تريد إجابته.';

  @override
  String get composerHelpPoll => 'ضع من 2 إلى 4 خيارات ودع الناس يصوّتون.';

  @override
  String get composerHelpScene => 'تحدث عن مشهد واحد مع ذكر اسمه.';

  @override
  String get sagaGroupHeroes => 'الأبطال الخارقون';

  @override
  String get sagaGroupScifi => 'الخيال العلمي والفانتازيا';

  @override
  String get sagaGroupAction => 'الأكشن والمغامرة';

  @override
  String get sagaGroupDrama => 'الجريمة والدراما';

  @override
  String get challengeNoFriends => 'لم ينضم أي من أصدقائك بعد.';

  @override
  String get challengeFriends => 'الأصدقاء';

  @override
  String get composerThink => 'ما رأيك؟';

  @override
  String get composerSpoilers => 'حرق للأحداث';

  @override
  String get listNewTitle => 'قائمة جديدة';

  @override
  String listStepOf(int step, int count) {
    return '$step من $count';
  }

  @override
  String get listAdd => 'إضافة';

  @override
  String get listAdded => 'أُضيف';

  @override
  String get listStart => 'أضف فيلمًا واحدًا على الأقل. جرّب «Batman».';

  @override
  String get listYourName => 'سمِّ قائمتك';

  @override
  String get listDescription => 'الوصف (اختياري)';

  @override
  String get listCreateNow => 'إنشاء';

  @override
  String unfollowConfirm(String name) {
    return 'إلغاء متابعة $name؟ لن تعودا صديقين.';
  }

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get settingsPhoto => 'الصورة';

  @override
  String get settingsName => 'الاسم';

  @override
  String get settingsCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get settingsNewPassword => 'كلمة المرور الجديدة';

  @override
  String get settingsSetPassword => 'غير محددة';

  @override
  String get settingsWrongPassword => 'هذه ليست كلمة مرورك الحالية.';

  @override
  String get settingsNameTaken => 'هذا الاسم مستخدم.';

  @override
  String get settingsNameRules => 'أحرف وأرقام و . _ - دون مسافات.';

  @override
  String get settingsEmailTaken => 'حساب آخر يستخدم هذا البريد.';

  @override
  String get settingsPasswordFirst =>
      'عيّن كلمة مرور أولًا، ثم يمكنك تغيير البريد.';

  @override
  String get settingsPasswordNote => 'سيتم تسجيل الخروج من أجهزتك الأخرى.';

  @override
  String get settingsTooMany => 'محاولات كثيرة. انتظر ساعة.';

  @override
  String get settingsSaved => 'تم الحفظ';

  @override
  String get randomOpen => 'عرض الفيلم';

  @override
  String statsSeen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'شاهدت $count فيلم.',
      many: 'شاهدت $count فيلمًا.',
      few: 'شاهدت $count أفلام.',
      two: 'شاهدت فيلمين.',
      one: 'شاهدت فيلمًا واحدًا.',
    );
    return '$_temp0';
  }

  @override
  String statsHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أي $count ساعة من السينما.',
      many: 'أي $count ساعة من السينما.',
      few: 'أي $count ساعات من السينما.',
      two: 'أي ساعتين من السينما.',
      one: 'أي ساعة واحدة من السينما.',
    );
    return '$_temp0';
  }

  @override
  String statsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'و$count فيلم آخر ينتظر في «للمشاهدة».',
      many: 'و$count فيلمًا آخر ينتظر في «للمشاهدة».',
      few: 'و$count أفلام أخرى تنتظر في «للمشاهدة».',
      two: 'وفيلمان آخران ينتظران في «للمشاهدة».',
      one: 'وفيلم آخر ينتظر في «للمشاهدة».',
    );
    return '$_temp0';
  }

  @override
  String statsKnown(int known, int total) {
    return 'محسوب من $known من أصل $total من أفلامك. تُحتسب البقية عندما تفتح صفحاتها.';
  }

  @override
  String get statsGenres => 'الأنواع';

  @override
  String get statsDirectors => 'المخرجون';

  @override
  String get statsDecades => 'العقود';

  @override
  String statsDecade(int decade) {
    return '$decade';
  }

  @override
  String get statsRecords => 'أرقام قياسية';

  @override
  String get statsLongest => 'الأطول';

  @override
  String get statsShortest => 'الأقصر';

  @override
  String get statsOldest => 'الأقدم';

  @override
  String get statsNewest => 'الأحدث';

  @override
  String get statsPosts => 'الآراء والقوائم';

  @override
  String get listReportTitle => 'الإبلاغ عن هذه القائمة';

  @override
  String get whoToFollow => 'من تتابع';

  @override
  String get followOn => 'متابَع';

  @override
  String get navLightMode => 'الوضع الفاتح';

  @override
  String get navDarkMode => 'الوضع الداكن';

  @override
  String get collectionsActors => 'الممثلون';

  @override
  String get collectionsStudios => 'استوديوهات';

  @override
  String suggestionTitleFor(String title) {
    return 'أوصِ بفيلم $title';
  }

  @override
  String get suggestionChange => 'تغيير';

  @override
  String get suggestionFindFriend => 'ابحث عن صديق';

  @override
  String get suggestionNoFriendFound => 'لا يوجد صديق بهذا الاسم.';

  @override
  String filmTakeInvite(String title) {
    return 'ما رأيك في $title؟';
  }

  @override
  String get filmYourTake => 'رأيك';

  @override
  String get takeEditedMark => 'معدّل';

  @override
  String get takeHistory => 'سجل التعديلات';

  @override
  String get takeHistoryNow => 'الآن';

  @override
  String get takeHistoryNone => 'لم تُحفظ النسخ السابقة من هذا الرأي.';

  @override
  String get takeHistoryFailed => 'تعذر تحميل السجل. حاول مرة أخرى.';

  @override
  String get gamesSoon => 'الألعاب قادمة إلى هنا';

  @override
  String get gamesSoonBody =>
      'ألعاب سينمائية تلعبها مع أصدقائك. لا يوجد ما تلعبه بعد.';

  @override
  String get statsCountries => 'البلدان';

  @override
  String get statsMostDirectors => 'أكثر المخرجين مشاهدة';

  @override
  String get statsActors => 'أكثر الممثلين مشاهدة';

  @override
  String get statsSubgenres => 'الأنواع الفرعية';

  @override
  String get statsFeelings => 'تجربتك المعتادة';

  @override
  String get statsHabits => 'عادات المشاهدة';

  @override
  String get statsHabitsNote =>
      'يُحسب الفيلم في اليوم الذي تضع عليه علامة المشاهدة.';

  @override
  String get statsMonths => 'أشهر';

  @override
  String get statsYears => 'سنوات';

  @override
  String get statsStreak => 'أطول سلسلة';

  @override
  String get statsRewatch => 'نسبة إعادة المشاهدة';

  @override
  String get statsFavourite => 'الأكثر مشاهدة';

  @override
  String get statsReading => 'ما زالت تفاصيل أفلامك تُقرأ. عد بعد دقيقة.';

  @override
  String statsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String statsStreakNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا الآن',
      few: '$count أيام الآن',
      two: 'يومان الآن',
      one: 'يوم واحد الآن',
    );
    return '$_temp0';
  }

  @override
  String statsFelt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'من $count فيلمًا قيّمته',
      few: 'من $count أفلام قيّمتها',
      two: 'من فيلمين قيّمتهما',
      one: 'من فيلم واحد قيّمته',
    );
    return '$_temp0';
  }

  @override
  String statsRewatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فيلمًا أعدت مشاهدته',
      few: '$count أفلام أعدت مشاهدتها',
      two: 'فيلمان أعدت مشاهدتهما',
      one: 'فيلم واحد أعدت مشاهدته',
      zero: 'لم تُعد مشاهدة أي فيلم بعد',
    );
    return '$_temp0';
  }

  @override
  String get homePost => 'نشر';

  @override
  String get homeSearchHint => 'ابحث عن أفلام';

  @override
  String get homeThemeSwitch => 'التبديل بين الفاتح والداكن';

  @override
  String homeReadReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اقرأ $count ردًا',
      few: 'اقرأ $count ردود',
      two: 'اقرأ الردّين',
      one: 'اقرأ الرد',
    );
    return '$_temp0';
  }

  @override
  String homeReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ردًا',
      few: '$count ردود',
      two: 'ردّان',
      one: 'رد واحد',
      zero: 'رد',
    );
    return '$_temp0';
  }

  @override
  String get homeAddWatchlist => 'أضف للمشاهدة';

  @override
  String get homeOnWatchlist => 'في قائمة المشاهدة';

  @override
  String get homePeopleTalking => 'حديث الناس';

  @override
  String get homeSpoilerShow => 'إظهار';

  @override
  String homeKindOnFilm(String kind, String film) {
    return '$kind عن $film';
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
      other: 'قائمة من $count فيلمًا',
      few: 'قائمة من $count أفلام',
      two: 'قائمة من فيلمين',
      one: 'قائمة من فيلم واحد',
    );
    return '$_temp0';
  }

  @override
  String get homeEmptySeePopular => 'اطّلع على ما يتحدث عنه الناس';

  @override
  String get homeFeedQuiet => 'لا منشورات بعد. اكتب أول منشور.';

  @override
  String get homeComposerPollHint => 'اطرح سؤالًا';

  @override
  String homeComposerChoice(int number) {
    return 'الخيار $number';
  }

  @override
  String get homeComposerAddChoice => 'أضف خيارًا';

  @override
  String get homeComposerSpoilers => 'يحتوي على حرق';

  @override
  String get homeComposerNewList => 'أنشئ قائمة';

  @override
  String get homeComposerCancel => 'إلغاء';

  @override
  String get homeComposerPosting => 'جارٍ النشر';

  @override
  String get linkGone => 'هذه الصفحة لم تعد موجودة، أو الرابط غير صحيح.';

  @override
  String get discussionWrite => 'اكتب ردًا';

  @override
  String get discussionKeys =>
      'المفاتيح: J وK للتنقل بين الردود، وR للرد، وEsc للخروج من مربع الرد.';

  @override
  String get discussionLike => 'إعجاب';

  @override
  String get discussionDislike => 'عدم إعجاب';

  @override
  String get discussionPhoto => 'فتح الصورة';

  @override
  String get exploreFilterLists => 'قوائم';

  @override
  String get exploreFilterEmpty => 'لا يوجد شيء هنا بعد.';

  @override
  String get exploreMoreFailed => 'تعذّر تحميل المنشورات الأقدم.';

  @override
  String get searchAllHint => 'ابحث عن أفلام وممثلين وطواقم وعشاق السينما';

  @override
  String get searchTabFilms => 'أفلام';

  @override
  String get searchTabPeople => 'أشخاص';

  @override
  String get searchSeeAllPeople => 'عرض كل الأشخاص';

  @override
  String searchNoFilms(String query) {
    return 'لم يتم العثور على أفلام لـ «$query»';
  }

  @override
  String get authReasonReact => 'سجّل الدخول للإعجاب والتصويت';

  @override
  String get authReasonReply => 'سجّل الدخول للرد';

  @override
  String get authReasonSave => 'سجّل الدخول لحفظ هذا';

  @override
  String get authReasonShare => 'سجّل الدخول لإرسال هذا إلى صديق';

  @override
  String get authReasonReport => 'سجّل الدخول للإبلاغ عن هذا';

  @override
  String get authReasonPost => 'سجّل الدخول لمشاركة رأيك';

  @override
  String get authReasonPeople => 'سجّل الدخول لرؤية الملفات الشخصية';

  @override
  String get authProfilesTitle => 'الملفات الشخصية للأعضاء فقط';

  @override
  String get authProfilesBody =>
      'سجّل الدخول لترى ما يشاهده الناس وقوائمهم وآراءهم.';

  @override
  String get authUsernameNotEmail =>
      'اسم المستخدم يراه الجميع، فلا تستخدم بريدك الإلكتروني';

  @override
  String get guestIntroTitle => 'اقرأ ما يقوله الناس عن الأفلام';

  @override
  String get guestIntroBody =>
      'القراءة مجانية ومفتوحة للجميع. انضم لترد وتحتفظ بقائمة مشاهدة وتشارك آراءك.';

  @override
  String get homeSeeDiscussions => 'شاهد ما يناقشه الناس';

  @override
  String get notificationsEmptyHint =>
      'لا شيء بعد. ستظهر هنا الردود والإشارات إليك والأفلام المرسلة إليك.';

  @override
  String get profileFindFilm => 'ابحث عن فيلم تتحدث عنه';

  @override
  String get challengesShowAll => 'عرض كل التحديات';

  @override
  String get exploreFilterTopics => 'مواضيع';

  @override
  String get exploreFilterDiscussions => 'نقاشات';

  @override
  String get exploreTopicsAll => 'كل المواضيع';

  @override
  String get postKindTopic => 'موضوع';

  @override
  String get composerTitle => 'العنوان';

  @override
  String get composerSubject => 'ابحث عن فيلم أو أحد صنّاعه';

  @override
  String get composerSubjectOptional => 'فيلم أو شخص (اختياري)';

  @override
  String get composerSceneFilm => 'من أي فيلم هذا المشهد؟';

  @override
  String get composerSceneName => 'اسم المشهد';

  @override
  String composerNothingFound(String query) {
    return 'لا نتائج عن «$query»';
  }

  @override
  String get composerMissingTitle => 'أضف عنوانًا';

  @override
  String get composerRemoveSubject => 'اختر شيئًا آخر';

  @override
  String get composerRemovePhoto => 'إزالة الصورة';

  @override
  String get createSubjectPhotoShort => 'صورة';

  @override
  String get jobDirector => 'إخراج';

  @override
  String get jobActor => 'تمثيل';

  @override
  String get jobWriter => 'كتابة';

  @override
  String get jobProducer => 'إنتاج';

  @override
  String get jobCrew => 'طاقم الفيلم';

  @override
  String get topicAboutPerson => 'عن هذا الشخص';

  @override
  String get composerDetails => 'التفاصيل';

  @override
  String get composerMissingDetails => 'أضف تفاصيل';

  @override
  String get composerMissingSubject => 'اختر فيلمًا أو شخصًا، أو أضف فيديو';

  @override
  String get composerVideoChecking => 'جارٍ فحص الفيديو';

  @override
  String get composerVideoKind => 'استخدم فيديو MP4 أو MOV أو WebM.';

  @override
  String get composerVideoTooLarge => 'الحد الأقصى للفيديو 50 ميغابايت.';

  @override
  String get composerVideoOpenFailed =>
      'تعذّر فتح مقاطع الفيديو. حاول مرة أخرى.';

  @override
  String get composerVideoUnplayable =>
      'لا يمكن تشغيل هذا الفيديو هنا، وقد لا يراه الآخرون. جرّب MP4.';

  @override
  String get composerRemoveVideo => 'إزالة الفيديو';

  @override
  String get composerVideoUploading =>
      'جارٍ رفع الفيديو. أبقِ هذه الصفحة مفتوحة.';

  @override
  String get topicVideoFailed => 'تعذّر تحميل هذا الفيديو.';

  @override
  String get topicVideoMute => 'كتم الصوت';

  @override
  String get topicVideoUnmute => 'تشغيل الصوت';

  @override
  String get topicVideoExitFull => 'الخروج من ملء الشاشة';

  @override
  String get searchTabCrew => 'الممثلون والطاقم';

  @override
  String get searchTabMembers => 'الأعضاء';

  @override
  String get searchRecent => 'الأحدث';

  @override
  String get searchClearRecent => 'مسح';

  @override
  String get searchBrowseFilms => 'تصفّح الأفلام';

  @override
  String get searchPopular => 'الأكثر شعبية';

  @override
  String get searchByYear => 'حسب السنة';

  @override
  String get searchByGenre => 'حسب النوع';

  @override
  String get searchByStreaming => 'حسب خدمة البث';

  @override
  String get searchByCountry => 'حسب البلد';

  @override
  String get searchByLanguage => 'حسب اللغة';

  @override
  String searchSeeAll(String query) {
    return 'عرض كل النتائج عن «$query»';
  }

  @override
  String get authYourAccount => 'حسابك';

  @override
  String get authChooseUsername => 'اختر اسم المستخدم';

  @override
  String get authChooseUsernameBody => 'يرى الناس هذا الاسم بجانب آرائك.';

  @override
  String get authEmailHint => 'أدخل بريدك الإلكتروني';

  @override
  String get authPasswordHint => 'أدخل كلمة المرور';

  @override
  String get authNewPasswordHint => 'اختر كلمة مرور';

  @override
  String get authUsernameHint => 'مثلًا noir_fan';

  @override
  String get authEmailTaken =>
      'هذا البريد مرتبط بحساب بالفعل. سجّل الدخول أو استخدم بريدًا آخر.';

  @override
  String get authUsernameTaken => 'هذا الاسم مستخدم بالفعل. جرّب اسمًا آخر.';

  @override
  String get authNext => 'التالي';

  @override
  String get onboardingFaceTitle => 'امنح ملفك وجهًا';

  @override
  String get onboardingFaceBody => 'زيّن نحلتك الخاصة أو ارفع صورة.';

  @override
  String get onboardingUploadPhoto => 'ارفع صورة';

  @override
  String get onboardingUseBee => 'اصنع نحلة بدلًا من ذلك';

  @override
  String get onboardingBeeMood => 'التعبير';

  @override
  String get onboardingBeeSkin => 'النحلة';

  @override
  String get onboardingBeeSurprise => 'فاجئني';

  @override
  String beeMoodName(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'open': 'هادئة',
        'happy': 'سعيدة',
        'wink': 'غمزة',
        'sleepy': 'نعسانة',
        'wide': 'متفاجئة',
        'love': 'مغرمة',
        'starry': 'منبهرة',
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
        'ivory': 'عاجي',
        'honey': 'عسلي',
        'rose': 'وردي',
        'coral': 'مرجاني',
        'mint': 'نعناعي',
        'sky': 'أزرق',
        'lilac': 'ليلكي',
        'gold': 'ذهبي',
        'other': '$skin',
      },
    );
    return '$_temp0';
  }

  @override
  String get onboardingBeeColor => 'الخلفية';

  @override
  String get onboardingBeeProp => 'الزي';

  @override
  String get onboardingGenresTitle => 'ماذا تحب أن تشاهد؟';

  @override
  String get onboardingGenresBody =>
      'اختر واحدًا على الأقل. سنعرض لك أفلامًا لقائمة أفضل 5.';

  @override
  String get onboardingFindFilm => 'ابحث عن أي فيلم';

  @override
  String get onboardingNoFilms => 'لم يُعثر على فيلم. تحقق من الكتابة.';

  @override
  String get onboardingPeopleTitle => 'اعثر على أشخاص لمتابعتهم';

  @override
  String get onboardingPeopleBody =>
      'آراؤهم تحصل على أكثر القلوب. ستتابع من تختارهم.';

  @override
  String get onboardingRequested => 'تم الإرسال';

  @override
  String get onboardingPeopleEmpty =>
      'أنت من الأوائل هنا. أضف الأشخاص لاحقًا من ملفاتهم.';

  @override
  String get onboardingLoadFailed => 'تعذّر التحميل. تحقق من اتصالك.';

  @override
  String get onboardingDoneTitle => 'أهلًا بك';

  @override
  String get onboardingDoneBody => 'هناك طريقتان للحديث عن الأفلام هنا.';

  @override
  String get onboardingTakeName => 'رأي';

  @override
  String get onboardingTakeBody => 'ما شعرت به بعد فيلم واحد.';

  @override
  String get onboardingTakeSample => 'ما زلت أفكر في تلك اللقطة الأخيرة.';

  @override
  String get onboardingTopicName => 'موضوع';

  @override
  String get onboardingTopicBody => 'سؤال أو نقاش يجيب عنه الآخرون.';

  @override
  String get onboardingTopicSample => 'أي فيلم تود أن تشاهده من جديد لأول مرة؟';

  @override
  String get onboardingStart => 'ابدأ الاستكشاف';

  @override
  String onboardingTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رأي',
      many: '$count رأيًا',
      few: '$count آراء',
      two: 'رأيان',
      one: 'رأي واحد',
      zero: 'لا آراء',
    );
    return '$_temp0';
  }

  @override
  String beePropName(String prop) {
    String _temp0 = intl.Intl.selectLogic(
      prop,
      {
        'none': 'لا شيء',
        'glasses3d': 'نظارات ثلاثية الأبعاد',
        'shades': 'نظارات شمسية',
        'heartGlasses': 'نظارات قلوب',
        'patch': 'رقعة عين',
        'beret': 'قبعة بيريه',
        'crown': 'تاج',
        'wizardHat': 'قبعة ساحر',
        'cowboyHat': 'قبعة راعي بقر',
        'topHat': 'قبعة عالية',
        'partyHat': 'قبعة حفلة',
        'headphones': 'سماعات رأس',
        'bowTie': 'ربطة عنق فراشة',
        'scarf': 'وشاح',
        'popcorn': 'فشار',
        'clapper': 'لوح تصوير',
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
        'sunset': 'غروب',
        'aurora': 'الشفق القطبي',
        'ocean': 'محيط',
        'candy': 'حلوى',
        'neon': 'نيون',
        'lagoon': 'بحيرة',
        'sage': 'أخضر رمادي',
        'night': 'أزرق ليلي',
        'velvet': 'أحمر مخملي',
        'amber': 'كهرماني',
        'plum': 'برقوقي',
        'ink': 'أسود',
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
        'g1': 'أكشن',
        'g2': 'مغامرة',
        'g3': 'رسوم متحركة',
        'g33': 'أنمي',
        'g31': 'سيرة ذاتية',
        'g4': 'كوميديا',
        'g5': 'جريمة',
        'g6': 'وثائقي',
        'g7': 'دراما',
        'g8': 'عائلي',
        'g9': 'فانتازيا',
        'g10': 'تاريخي',
        'g11': 'رعب',
        'g12': 'موسيقى',
        'g32': 'غنائي',
        'g13': 'غموض',
        'g14': 'رومانسي',
        'g15': 'خيال علمي',
        'g29': 'رياضة',
        'g17': 'إثارة',
        'g18': 'حرب',
        'g19': 'غرب أمريكي',
        'other': '$fallback',
      },
    );
    return '$_temp0';
  }

  @override
  String get filmCast => 'طاقم التمثيل';

  @override
  String get filmCrew => 'طاقم العمل';

  @override
  String get filmWatchCountry => 'الخدمات والأسعار في الولايات المتحدة.';

  @override
  String filmShowAll(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String filmFeltBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخص',
      many: '$count شخصًا',
      few: '$count أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
    );
    return '$_temp0';
  }

  @override
  String get collectionsEdit => 'تعديل';

  @override
  String collectionsFind(int count) {
    return 'ابحث بين $count فيلمًا';
  }

  @override
  String get collectionsWatchedEmpty => 'الأفلام التي شاهدتها تُحفظ هنا.';

  @override
  String get collectionsWatchlistEmpty =>
      'احفظ هنا أفلامًا للأمسيات التي لا تعرف فيها ماذا تشاهد.';

  @override
  String get challengesLead =>
      'سلاسل وممثلون ومخرجون واستوديوهات لتشاهدها مع أصدقائك.';

  @override
  String get challengeNew => 'تحدٍّ جديد';

  @override
  String get challengesFind => 'ابحث بالفيلم أو الممثل أو المخرج أو الاستوديو';

  @override
  String get challengesFilterJoined => 'انضممت إليها';

  @override
  String get challengesFilterMine => 'من صنعك';

  @override
  String get challengesGroupInvites => 'أنت مدعوّ';

  @override
  String get challengesGroupPeople => 'من الأعضاء';

  @override
  String get challengesPeopleEmpty =>
      'لا توجد تحديات عامة للانضمام إليها بعد. اصنع أول واحد.';

  @override
  String get challengesNothingJoined => 'ستظهر هنا المجموعات التي تنضم إليها.';

  @override
  String get challengesNothingMine =>
      'اختر بعض الأفلام، وسمِّ التحدي، وادعُ أصدقاءك.';

  @override
  String get challengesNothingDone => 'ستظهر هنا المجموعات التي تنهيها.';

  @override
  String challengesNothingFound(String query) {
    return 'لا نتائج لـ «$query».';
  }

  @override
  String challengeNext(String title) {
    return 'التالي: $title';
  }

  @override
  String challengeIncludes(String title) {
    return 'يضم $title';
  }

  @override
  String get challengeJoin => 'انضم';

  @override
  String get challengeDecline => 'لا شكرًا';

  @override
  String get challengeLeave => 'مغادرة التحدي';

  @override
  String get challengeLeaveConfirm =>
      'هل تغادر هذا التحدي؟ ستبقى أفلامه في قوائمك.';

  @override
  String get challengeInvite => 'ادعُ أصدقاء';

  @override
  String get challengeShare => 'مشاركة';

  @override
  String get challengeMenu => 'المزيد';

  @override
  String get challengeEdit => 'تعديل التحدي';

  @override
  String get challengeDelete => 'حذف التحدي';

  @override
  String get challengeDeleteConfirm => 'هل تحذف هذا التحدي لكل المشاركين فيه؟';

  @override
  String get challengePrivate => 'خاص';

  @override
  String get challengePublic => 'عام';

  @override
  String get challengeJoinNote => 'سيرى المشاركون أيّ أفلامه تشاهد.';

  @override
  String get challengeFilms => 'الأفلام';

  @override
  String get challengePeople => 'المشاركون';

  @override
  String get challengeActivity => 'النشاط';

  @override
  String get challengesActivityTitle => 'في مجموعاتك';

  @override
  String get challengeActivityEmpty =>
      'عندما ينضم أحد أو يشاهد فيلمًا، ستراه هنا.';

  @override
  String get challengeYou => 'أنت';

  @override
  String challengeEventJoined(String name) {
    return 'انضم $name';
  }

  @override
  String challengeEventWatched(String name, String film) {
    return 'شاهد $name فيلم $film';
  }

  @override
  String challengeEventFinished(String name) {
    return 'شاهد $name كل الأفلام';
  }

  @override
  String get challengeYouJoined => 'انضممت';

  @override
  String challengeYouWatched(String film) {
    return 'شاهدت فيلم $film';
  }

  @override
  String get challengeYouFinished => 'شاهدت كل الأفلام';

  @override
  String challengeMark(String title) {
    return 'علّم $title كمُشاهَد';
  }

  @override
  String challengeUnmark(String title) {
    return 'علّم $title كغير مُشاهَد';
  }

  @override
  String get challengeFailed => 'لم ينجح ذلك. حاول مرة أخرى.';

  @override
  String get challengeFormName => 'الاسم';

  @override
  String get challengeFormNameHint => 'سكورسيزي في شهر';

  @override
  String get challengeFormAbout => 'عن ماذا؟ (اختياري)';

  @override
  String get challengeFormAboutHint => 'فيلمان في الأسبوع ثم نتناقش';

  @override
  String get challengeFormWho => 'من يمكنه الانضمام';

  @override
  String get challengeFormPublic => 'يمكن لأي شخص أن يجده وينضم.';

  @override
  String get challengeFormPrivate => 'يراه فقط الأصدقاء الذين تدعوهم.';

  @override
  String get challengeFormSearch => 'ابحث عن فيلم لإضافته';

  @override
  String get challengeFormNeedsName => 'سمِّ التحدي';

  @override
  String get challengeFormNeedsFilms => 'أضف فيلمين على الأقل';

  @override
  String get challengeFormFull => 'الحد الأقصى 30 فيلمًا';

  @override
  String challengeFormRemove(String title) {
    return 'إزالة $title';
  }

  @override
  String get challengeFormCreate => 'إنشاء التحدي';

  @override
  String get challengeFormDiscard => 'هل تغادر دون حفظ؟';

  @override
  String get chatChallengeShared => 'شارك تحديًا';

  @override
  String get chatYouSharedChallenge => 'شاركت تحديًا';

  @override
  String get challengeSuggestPopular => 'تحديات رائجة';

  @override
  String challengeSuggestIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'في $count تحديًا',
      few: 'في $count تحديات',
      two: 'في تحديين',
      one: 'في تحدٍّ واحد',
    );
    return '$_temp0';
  }

  @override
  String challengeSuggestMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'صنع $count تحديًا',
      few: 'صنع $count تحديات',
      two: 'صنع تحديين',
      one: 'صنع تحديًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String get profileChangePhoto => 'تغيير الصورة';

  @override
  String get profileCoverLabel => 'الغلاف';

  @override
  String get profileAddCover => 'إضافة غلاف';

  @override
  String get profileChangeCover => 'تغيير الغلاف';

  @override
  String get profileBioLabel => 'نبذة';

  @override
  String get profileBioPrompt => 'ماذا تحب أن تشاهد؟';

  @override
  String get profileTheirNoTakes => 'لا آراء بعد.';

  @override
  String get profileTheirNoFilms => 'لا أفلام ولا قوائم هنا بعد.';

  @override
  String get aboutNewHere => 'جديد هنا؟';

  @override
  String get aboutStory => 'قصتنا';

  @override
  String get aboutPrivacy => 'الخصوصية';

  @override
  String get ourStoryTitle => 'سبعة من عشرة، ماذا يعني ذلك؟';

  @override
  String get ourStoryTenFeelings => 'اثنا عشر شعورًا بدل عشر نقاط.';

  @override
  String get ourStoryTalk =>
      'نحن شابان نحب السينما ونتحدث عن الأفلام أكثر من اللازم. تنزل الشارة، تضاء الأنوار، ونكون قد بدأنا الجدال حول المشهد الأخير. نتجادل عند الخروج، وفي طريق العودة، وفي الرسائل في اليوم التالي.';

  @override
  String get ourStoryNumber =>
      'ثم يفتح أحدنا تطبيقًا ليقول رأيه، فيطلب منه التطبيق رقمًا. سبعة؟ ثمانية؟ قد يحرمنا فيلم من النوم طوال الليل، ثم ينال الدرجة نفسها التي نالها فيلم نسيناه بعد يومين.';

  @override
  String get ourStoryScore => 'الدرجة تخبرك كم. ولا تخبرك أبدًا ماذا.';

  @override
  String get ourStoryQuestion =>
      'فبدأنا نسأل بعضنا سؤالًا آخر. ليس «هل كان جيدًا؟» بل «ماذا فعل بك؟». كسر قلبي. أذهلني. ضحكت ثم خجلت من ضحكي. كانت تلك إجابات يمكننا الحديث عنها لساعات.';

  @override
  String get ourStoryPlace =>
      'أردنا مكانًا لهذا الحديث. مكانًا يشارك فيه عشاق السينما ما شعروا به، ويدافعون عن آرائهم، ويكتشفون الأفلام من خلال الناس، ويتحدّون بعضهم، ويجتمعون حول ما نحبه جميعًا: السينما.';

  @override
  String get ourStoryBuilt =>
      'لم نجده، فبنيناه. ليس لنغيّر طريقة مشاهدة الأفلام، بل لنغيّر طريقة مشاركة التجربة.';

  @override
  String get ourStoryBeeTitle => 'لماذا نحلة؟';

  @override
  String get ourStoryBee =>
      'تخرج النحلة، تجد شيئًا طيبًا، ثم تعود لتخبر الأخريات بمكانه. ونحن نفعل الشيء نفسه مع الأفلام.';

  @override
  String get ourStoryEnd => 'تقييم أقل.\nمشاعر أكثر.\nسينما أكثر.';

  @override
  String get ourStorySigned => 'نحن الاثنان، BFilm';

  @override
  String get guideTitle => 'شاهدت فيلمًا للتو. ماذا الآن؟';

  @override
  String get guideLead =>
      'BFilm مكان للحديث عن الأفلام من دون إعطائها درجة. هكذا يسير الأمر، من شارة النهاية إلى الدردشة الجماعية. الإطارات تعمل، فجرّبها.';

  @override
  String get guideFeelTitle => 'قل ما شعرت به';

  @override
  String get guideFeel =>
      'هناك اثنا عشر شعورًا، من الحب إلى الملل. اختر حتى ثلاثة منها. صفحة كل فيلم تعرض ما فعله بالآخرين.';

  @override
  String get guideTakeTitle => 'اكتب رأيًا';

  @override
  String get guideTake =>
      'الرأي هو ما تظنه عن فيلم واحد، في سطر أو في صفحة كاملة. نبّه إلى الحرق، فلا يقرؤه أحد بالخطأ.';

  @override
  String get guideTakeSample => 'كنت أعرف النهاية، ومع ذلك حبست أنفاسي.';

  @override
  String get guideTopicTitle => 'افتح موضوعًا';

  @override
  String get guideTopic =>
      'الموضوع يبدأ حديثًا: سؤال أو نقاش أو تصويت أو مشهد واحد. قد يكون عن فيلم أو عن شخص يصنع الأفلام.';

  @override
  String get guideTopicSample => 'أي فيلم لم تفهمه إلا في المرة الثانية؟';

  @override
  String get guideTopTitle => 'اختر أفضل 5 لديك';

  @override
  String get guideTop =>
      'كل من يفتح ملفك يرى أفلامك الخمسة المفضلة أولًا. تختارها في المجموعات، حيث تجد أيضًا ما شاهدته وقائمة المشاهدة وقوائمك.';

  @override
  String get guideRaceTitle => 'سابق أصدقاءك';

  @override
  String get guideRace =>
      'اصنع تحديًا من 2 إلى 30 فيلمًا وادعُ أصدقاءك. يتقدم كل واحد على الشريط مع كل فيلم يشاهده.';

  @override
  String get guideRaceNext => 'شاهد فيلمًا آخر';

  @override
  String get guideRaceAgain => 'ابدأ من جديد';

  @override
  String get guideChatTitle => 'تحدّث عنه';

  @override
  String get guideChat =>
      'دردش مع صديق أو مجموعة، وأرسل إليهم رأيًا أو قائمة أو تحديًا.';

  @override
  String get guideChatOne => 'أنهيته للتو. لدي أسئلة.';

  @override
  String get guideChatTwo => 'أخيرًا! ابدأ بالنهاية.';

  @override
  String get guideChatThree => 'أعطني ساعة لأستعيد توازني.';

  @override
  String get guideEndGuest =>
      'القراءة متاحة للجميع. للنشر والرد والدردشة، أنشئ حسابًا مجانيًا.';

  @override
  String get guideEnd => 'هذا كل شيء. والباقي أفلام.';

  @override
  String get privacyTitle => 'خصوصيتك';

  @override
  String get privacyLead =>
      'ما تنشره عام. وما تكتبه في الدردشة يبقى بينك وبين المشاركين فيها. لا إعلانات في BFilm ولا أدوات تحليل، ولا نبيع بياناتك.';

  @override
  String get privacyWho => 'من يرى ماذا';

  @override
  String get privacyEveryone => 'الجميع';

  @override
  String get privacyEveryoneNote => 'حتى من دون حساب';

  @override
  String get privacyEveryoneSees =>
      'آراؤك ومواضيعك\nتعليقاتك\nقوائمك\nاسمك وصورتك بجانبها';

  @override
  String get privacyMembers => 'الأعضاء';

  @override
  String get privacyMembersNote => 'كل من سجّل الدخول إلى BFilm';

  @override
  String get privacyMembersSee =>
      'غلافك ونبذتك وأفضل 5 لديك\nما شاهدته وقائمة المشاهدة\nالتحديات العامة التي تشارك فيها ومدى تقدمك\nعدد الأيام المتتالية التي امتلأ فيها دلو الفشار، ما لم تُخفِه';

  @override
  String get privacyChosen => 'من تختارهم';

  @override
  String get privacyChosenNote => 'أصدقاؤك ومن تدعوهم';

  @override
  String get privacyChosenSee =>
      'دردشاتك وما ترسله فيها\nالتحديات الخاصة، للمشاركين فيها';

  @override
  String get privacyOnlyYou => 'أنت فقط';

  @override
  String get privacyOnlyYouNote => 'لا يظهر لأحد غيرك';

  @override
  String get privacyOnlyYouSees =>
      'بريدك الإلكتروني\nالمنشورات والقوائم التي حفظتها';

  @override
  String get privacyKeep => 'ما نحتفظ به';

  @override
  String get privacyKeepAccount =>
      'حسابك: بريدك الإلكتروني واسم المستخدم وكلمة المرور. تُخزَّن كلمة المرور بشكل مشفّر فلا يمكننا قراءتها. إذا سجّلت الدخول عبر Google، نتلقى بريدك واسمك الأول ومعرّفًا يتعرف عليك في المرة القادمة.';

  @override
  String get privacyKeepAdded =>
      'ما تضيفه: صورك ونبذتك، وأفلامك ومشاعرك وآراؤك ومواضيعك وتعليقاتك وقوائمك وتحدياتك، ومن هم أصدقاؤك، وما تحفظه.';

  @override
  String get privacyKeepChats =>
      'دردشاتك مخزّنة على خادمنا لتجدها على كل جهاز. وهي غير مشفّرة من طرف إلى طرف. في الدردشة الثنائية، يرى الشخص الآخر متى قرأتها آخر مرة.';

  @override
  String get privacyHelpers => 'من يساعدنا في تشغيل BFilm';

  @override
  String get privacyHelpersLead =>
      'لكل شركة من هذه الشركات مهمة واحدة. عندما يتصل جهازك بإحداها مباشرة، ترى عنوان IP الخاص بك، كأي موقع.';

  @override
  String get privacyRender => 'يشغّل خادمنا وقاعدة بياناتنا.';

  @override
  String get privacySupabase => 'يخزّن الصور ومقاطع الفيديو المرفوعة.';

  @override
  String get privacyGoogle =>
      'يعرض زره في صفحة تسجيل الدخول، ويسجّل دخولك إن اخترته.';

  @override
  String get privacyYoutube => 'يشغّل الإعلانات الترويجية للأفلام.';

  @override
  String get privacyPosters => 'ترسلان ملصقات الأفلام وصور الممثلين والمخرجين.';

  @override
  String get privacyTranslate =>
      'يوصل الموقع إلى متصفحك. ينقل طلبات التطبيق إلى خادمنا، ويترجم المنشور عندما تطلب ذلك. يتلقى المترجم النص، لا اسمك. وعند إنشاء حساب أو تسجيل الدخول، يتحقق من أنك إنسان باستخدام تفاصيل تقنية من متصفحك وعنوانك على الإنترنت.';

  @override
  String get privacyDevice => 'ما يبقى على جهازك';

  @override
  String get privacyDeviceBody =>
      'يتذكر BFilm هناك أنك سجّلت الدخول، والمظهر واللغة، وإظهار الحرق، وتذكير المساء، وعمليات بحثك الأخيرة، وقصص الأصدقاء التي شاهدتها. لا يُستخدم أي من ذلك لتتبعك في مواقع أخرى.';

  @override
  String get privacyDelete => 'التعديل والحذف';

  @override
  String get privacyDeleteBody =>
      'يمكنك تعديل أو حذف آرائك ومواضيعك وتعليقاتك وقوائمك وتحدياتك ورسائلك، وتغيير ملفك، متى شئت. الرسالة التي تحذفها تُمحى لدى جميع المشاركين.';

  @override
  String get privacyDeleteAccount => 'لا يوجد بعد زر لحذف حسابك بالكامل.';

  @override
  String privacyContact(String email) {
    return 'راسل $email';
  }

  @override
  String get privacyChanges => 'إذا تغيّر هذا';

  @override
  String get privacyChangesBody =>
      'عندما يبدأ BFilm في جمع أو مشاركة شيء جديد، سنذكر ذلك في هذه الصفحة.';

  @override
  String privacyChanged(String date) {
    return 'آخر تعديل في $date';
  }

  @override
  String get coverChoose => 'اختر غلافًا';

  @override
  String get coverUpload => 'استخدم صورتك';

  @override
  String get coverGradients => 'تدرجات لونية';

  @override
  String get coverColors => 'ألوان سادة';

  @override
  String get coverRemove => 'إزالة الغلاف';

  @override
  String coverColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(
      color,
      {
        'sand': 'رملي',
        'peach': 'خوخي',
        'honey': 'عسلي',
        'sage': 'أخضر مريمي',
        'sky': 'أزرق سماوي',
        'lilac': 'ليلكي',
        'brick': 'أحمر قرميدي',
        'forest': 'أخضر غابي',
        'navy': 'كحلي',
        'graphite': 'رمادي داكن',
        'other': '$color',
      },
    );
    return '$_temp0';
  }

  @override
  String get spoilerAlert => 'تنبيه: حرق للأحداث';

  @override
  String get exploreFilter => 'تصفية';

  @override
  String get exploreFilterHint => 'فيلم أو ممثل أو أحد صنّاعه';

  @override
  String get exploreFilterDone => 'تم';

  @override
  String get jobCinematographer => 'مدير التصوير';

  @override
  String get jobComposer => 'الموسيقى التصويرية';

  @override
  String get jobEditor => 'المونتاج';

  @override
  String exploreFilterClear(String name) {
    return 'إيقاف التصفية حسب $name';
  }

  @override
  String exploreFilterNothing(String name) {
    return 'لا شيء عن $name بعد.';
  }

  @override
  String get exploreFilterShowAll => 'عرض الكل';

  @override
  String get spoilersShow => 'إظهار الحرق';

  @override
  String get spoilersShowNote =>
      'تُفتح المنشورات التي فيها حرق للأحداث دون تنبيه.';

  @override
  String get postSheetTakeBody => 'اختر فيلمًا وقل ما شعرت به';

  @override
  String get postSheetTopic => 'موضوع';

  @override
  String get postSheetTopicBody => 'اطرح سؤالًا أو ابدأ نقاشًا أو استطلاعًا';

  @override
  String get postSheetList => 'قائمة';

  @override
  String get postSheetListBody => 'أفلام يجمعها شيء واحد';

  @override
  String get postSheetChallenge => 'تحدٍّ';

  @override
  String get postSheetChallengeBody => 'شاهد مجموعة أفلام مع أصدقائك';

  @override
  String get composerPageTitle => 'منشور جديد';

  @override
  String get shelfPopular => 'أفلام رائجة';

  @override
  String get shelfFriends => 'بين الأصدقاء';

  @override
  String get shelfSoon => 'القادمة';

  @override
  String shelfFriendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صديق',
      many: '$count صديقًا',
      few: '$count أصدقاء',
      two: 'صديقان',
      one: 'صديق واحد',
    );
    return '$_temp0';
  }

  @override
  String get shelfFriendsEmpty =>
      'تظهر هنا الأفلام التي يشاهدها أصدقاؤك ويحفظونها.';

  @override
  String get shelfFindFriends => 'ابحث عن أصدقاء';

  @override
  String get shelfNext => 'مزيد من الأفلام';

  @override
  String get shelfBack => 'الأفلام السابقة';

  @override
  String get activityTab => 'النشاط';

  @override
  String get activityToday => 'اليوم';

  @override
  String activityShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'شاهدتما $count فيلم كلاكما',
      many: 'شاهدتما $count فيلمًا كلاكما',
      few: 'شاهدتما $count أفلام كلاكما',
      two: 'شاهدتما فيلمين كلاكما',
      one: 'شاهدتما فيلمًا واحدًا كلاكما',
    );
    return '$_temp0';
  }

  @override
  String get activitySeenToo => 'وأنت أيضًا';

  @override
  String activityWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مشاهدة $count فيلم',
      many: 'مشاهدة $count فيلمًا',
      few: 'مشاهدة $count أفلام',
      two: 'مشاهدة فيلمين',
      one: 'المشاهدة',
    );
    return '$_temp0';
  }

  @override
  String get activityWatchlist => 'للمشاهدة لاحقًا';

  @override
  String get activityTopFive => 'أُضيف إلى الأفلام الخمسة المفضلة';

  @override
  String get activityPosted => 'منشور جديد';

  @override
  String activityReplied(String name) {
    return 'رد على $name';
  }

  @override
  String get activityRepliedYours => 'رد عليك';

  @override
  String get activityRepliedOwn => 'رد على منشوره الخاص';

  @override
  String activityLiked(String name) {
    return 'إعجاب بمنشور $name';
  }

  @override
  String get activityLikedYours => 'إعجاب بمنشورك';

  @override
  String get activityListMade => 'قائمة جديدة';

  @override
  String activityListReplied(String name) {
    return 'تعليق على قائمة $name';
  }

  @override
  String get activityListRepliedYours => 'تعليق على قائمتك';

  @override
  String get activityListRepliedOwn => 'تعليق على قائمته الخاصة';

  @override
  String activityListLiked(String name) {
    return 'إعجاب بقائمة $name';
  }

  @override
  String get activityListLikedYours => 'إعجاب بقائمتك';

  @override
  String get activityOwnNote =>
      'هذا ما يراه أصدقاؤك في ملفك الشخصي، ولا يراه أحد غيرهم.';

  @override
  String activityEmpty(String name) {
    return 'لا شيء بعد. سيظهر هنا ما يشاهده $name ويكتبه ويعجبه.';
  }

  @override
  String get activityEmptyOwn =>
      'لا شيء بعد. يظهر هنا لأصدقائك ما تشاهده وتكتبه ويعجبك.';

  @override
  String get activityOlder => 'عرض الأقدم';

  @override
  String get translateAll => 'ترجمة الكل';

  @override
  String get translateAllHint => 'ترجمة المنشور وكل الردود';

  @override
  String get translateAllBusy => 'جارٍ الترجمة…';

  @override
  String get translateNothing => 'كل شيء هنا بلغتك بالفعل.';

  @override
  String get translatePartly => 'تعذّرت ترجمة بعض النص.';

  @override
  String get tourPick =>
      'بزززز! أنا نحلة BFilm. بأي لغة ندردش؟ اختر، وسأتظاهر أنني وُلدت أتحدثها.';

  @override
  String get tourWelcome => 'أهلاً بضيوف الشرف، أوائل مستخدمينا!';

  @override
  String get tourAbout =>
      'BFilm بيت عشاق الأفلام: قل رأيك، واعرف شعور أصدقائك، واحفظ قوائمك، واعثر على فيلم الليلة. يسعدنا جداً أنك من أول المجرّبين. حتى أنني لمّعت قرون استشعاري.';

  @override
  String get tourStart => 'ابدأ الجولة';

  @override
  String get tourNext => 'التالي';

  @override
  String get tourBack => 'رجوع';

  @override
  String get tourMore => 'أخبريني المزيد';

  @override
  String get tourSkip => 'إلى الأسئلة';

  @override
  String get tourSkipAll => 'أغلق الجولة';

  @override
  String get tourReplay => 'خذ الجولة';

  @override
  String get tourComposeSay =>
      'من هذا السطر تبدأ الحكاية. المسه وقل للعالم رأيك في فيلم.';

  @override
  String get tourComposeMore =>
      'رأي أو سؤال أو تصويت أو حتى فيديو. الحرق يبقى ضبابياً حتى يجرؤ أحد. حرقت نهاية مرة، ولا أحد يكلمني حتى الآن.';

  @override
  String get tourSearchSay =>
      'تبحث عن فيلم؟ هنا الأفلام وصنّاعها والأعضاء في مكان واحد.';

  @override
  String get tourSearchMore => 'اضغط مفتاح / وسأقفز إليه. أسرع مني نحو نزهة.';

  @override
  String get tourFilmsSay =>
      'كل ملصق باب. خلفه القصة والأبطال وأين تشاهده والإعلان.';

  @override
  String get tourFilmsMore =>
      'في صفحة الفيلم اختر حتى 3 مشاعر. «جائع» ليس منها، سألتُ.';

  @override
  String get tourInboxSay => 'هنا محادثاتك، فرادى أو جماعات.';

  @override
  String get tourInboxMore =>
      'أرسل فيلماً إلى المحادثة. «لازم تشوف هذا» صار لها زر.';

  @override
  String get tourListsSay =>
      'ملفك الشخصي: أفلامك المفضلة، وما شاهدته، وما ستشاهده، وقوائمك.';

  @override
  String get tourListsMore =>
      'محتار الليلة؟ اختر عشوائياً من قائمتك ولُمني أنا.';

  @override
  String get tourChallengesSay =>
      'التحديات: أكمل سلسلة أفلام كاملة، فيلماً بعد فيلم.';

  @override
  String get tourChallengesMore =>
      'تحدَّ صديقاً. تصله بطاقة ثم تذكيرات. الفشار غير مشمول، أكلته.';

  @override
  String get tourBellSay => 'الجرس يخبرك من ردّ ومن ذكرك ومن يريد صداقتك.';

  @override
  String get tourBellMore => 'رقم أحمر يعني أن أحدهم له رأي في رأيك.';

  @override
  String get tourPostSay => 'مستعجل؟ هذا الزر يفتح الكتابة من أي صفحة.';

  @override
  String get tourPostMore => 'اكتب وهو ساخن. على عكس العسل، الآراء تبرد.';

  @override
  String get tourThemeSay => 'بومة ليل أم نحلة صباح؟ من هنا الفاتح والداكن.';

  @override
  String get tourThemeMore => 'الداكن للسينما، والفاتح للتظاهر بالعمل.';

  @override
  String get tourProfileSay => 'وهذا أنت: آراؤك وإحصاءاتك وغلافك.';

  @override
  String get tourProfileMore =>
      'غيّرت رأيك في فيلم؟ عدّله. أنا لا أحتاج ذلك أبداً، فأنا دائماً على حق.';

  @override
  String get tourAskTrip => 'قبل أن أطير: كيف كانت الرحلة؟';

  @override
  String get tourAskBetter => 'ما الذي علينا تحسينه؟ بصراحة، عندي إبرة.';

  @override
  String get tourAskHint => 'مربك، ناقص، قبيح، جميل…';

  @override
  String get tourAskFriend => 'السؤال الأخير: هل تدعو صديقاً؟';

  @override
  String get tourYes => 'نعم';

  @override
  String get tourMaybe => 'ربما';

  @override
  String get tourNotYet => 'ليس بعد';

  @override
  String get tourSend => 'أرسل';

  @override
  String get tourBye =>
      'شكراً! كانت صحبتك رائعة. التطبيق لك الآن. إن اشتقت لي فالمس النحلة الصغيرة. بزز، إلى اللقاء!';

  @override
  String get tourCopy => 'انسخ إجاباتي';

  @override
  String get tourCopied => 'تم النسخ! الصقها في رسالة لمن دعاك.';

  @override
  String get tourStay => 'ابقَ في التطبيق';

  @override
  String get tourExploreSay =>
      'هذه «استكشف»، ساحة المدينة. الكل والآراء والمواضيع والقوائم: اختر نكهتك.';

  @override
  String get tourExploreMore =>
      'الآراء عن الأفلام، والمواضيع نقاشات، والقوائم أفلام رُتّبت بحب. والمرشّح يضيّق البحث.';

  @override
  String get tourWatchTask =>
      'مهمتك الأولى! ابحث عن أي فيلم، وافتحه، واضغط «للمشاهدة». سأنتظر، معي وجبات خفيفة.';

  @override
  String get tourWatchHint =>
      'اضغط شريط البحث، واكتب عنواناً مثل Matrix، واختر الفيلم، ثم زر الساعة.';

  @override
  String get tourWatchDone =>
      'أحسنت! حُفظ. ينتظرك في المجموعات ضمن «للمشاهدة» حتى ليلة السينما.';

  @override
  String get tourOpenTask =>
      'المهمة الثانية: افتح المجموعات من الجانب. الأبطال من هنا.';

  @override
  String get tourOpenHint => 'إنها كومة البطاقات الصغيرة. يصعب ألا تراها.';

  @override
  String get tourOpenDone => 'وجدت الحلبة. سلاسل أفلام مرتبة حسب النوع.';

  @override
  String get tourJoinTask => 'المهمة الثالثة: اختر سلسلة تعجبك واضغط «انضم».';

  @override
  String get tourJoinHint =>
      'افتح بطاقة ثم اضغط «انضم». تُضاف أفلامها إلى «للمشاهدة» وحدها.';

  @override
  String get tourJoinDone =>
      'أنت معنا! كل أفلام السلسلة صارت في قائمة «للمشاهدة».';

  @override
  String get tourPretendTask =>
      'والآن لنتظاهر أنك شاهدت واحداً. علّم الدائرة الصغيرة على فيلم.';

  @override
  String get tourPretendHint =>
      'يُسجَّل الفيلم فعلاً في حسابك. اضغط مرة أخرى أو «تراجع» لإلغائه.';

  @override
  String get tourPretendDone =>
      'رائع! انتقل إلى «شوهدت»، وتقدّمت صورتك على شريط الفيلم.';

  @override
  String get tourTrackSay =>
      'هذا الشريط هو السباق. كل وجه يقف عند عدد الأفلام التي شاهدها، فترى من المتقدم.';

  @override
  String get tourTrackMore => 'أكمل كل الأفلام تفز. وإلا… يبقى الفشار.';

  @override
  String tourFriendTask(String name) {
    return 'المهمة الأخيرة: تابع أحدًا. ابحث عن $name، وافتح ملفه، ثم اضغط «متابعة».';
  }

  @override
  String tourFriendHint(String name) {
    return 'اكتب $name في البحث، واختر العضو، ثم اضغط «متابعة».';
  }

  @override
  String tourFriendDone(String name) {
    return 'تمت المتابعة! سيفرح $name. على الأرجح. أنا كنت سأفرح.';
  }

  @override
  String get tourSkipTask => 'تخطَّ المهمة';

  @override
  String get tourHide => 'إخفاء';

  @override
  String get tourGuest =>
      'بعض المهام تحتاج حساباً. أنشئ حساباً ونادني لتلعبها كلها.';

  @override
  String get tourSendNote =>
      'تصل إجاباتك إلى فريق BFilm، مع اسم المستخدم إن كنت مسجّلاً.';

  @override
  String get tourSent => 'وصلت إجاباتك إلى الفريق. ✓';

  @override
  String get tourSendFailed =>
      'تعذّر الإرسال. حاول مجدداً، أو انسخ إجاباتك وأرسلها لمن دعاك.';

  @override
  String get tourRetry => 'أعد المحاولة';

  @override
  String get privacyKeepReview =>
      'رأيك في الجولة إن أرسلته: إجاباتك ولغتك، مع حسابك إن كنت مسجّلاً. لا يقرؤه إلا فريق BFilm.';

  @override
  String get randomPick => 'اختر لي فيلمًا';

  @override
  String get randomHint => 'اضغط مطولًا وحرّك ثم أفلت للاختيار';

  @override
  String get randomClose => 'إغلاق';

  @override
  String get exploreFilterPopular => 'الرائج';

  @override
  String get shelfThisWeek => 'هذا الأسبوع';

  @override
  String get shelfThisMonth => 'هذا الشهر';

  @override
  String get sideHide => 'إخفاء';

  @override
  String get sideShow => 'إظهار';

  @override
  String get favoritesFind => 'ابحث عن فيلم لإضافته';

  @override
  String get challengePickTitle => 'ماذا ستشاهدان معًا؟';

  @override
  String challengePickNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'المتابعة مع $count مجموعة',
      many: 'المتابعة مع $count مجموعة',
      few: 'المتابعة مع $count مجموعات',
      two: 'المتابعة مع مجموعتين',
      one: 'المتابعة مع مجموعة واحدة',
      zero: 'اختر مجموعة',
    );
    return '$_temp0';
  }

  @override
  String get filmLogRewatch => 'تسجيل إعادة مشاهدة';

  @override
  String get filmWatchHistory => 'سجل المشاهدة';

  @override
  String get filmRemoveWatched => 'إزالة من المشاهَدة';

  @override
  String get filmRewatchLogged => 'سُجّلت إعادة المشاهدة';

  @override
  String filmLastWatched(String date) {
    return 'آخر مشاهدة $date';
  }

  @override
  String get filmFirstWatch => 'المشاهدة الأولى';

  @override
  String get filmRewatch => 'إعادة مشاهدة';

  @override
  String get authForgotTitle => 'نسيت كلمة المرور؟';

  @override
  String get authForgotBody =>
      'أدخل بريدك الإلكتروني وسنرسل إليك رمزًا لاختيار كلمة مرور جديدة.';

  @override
  String get authForgotSend => 'إرسال الرمز';

  @override
  String get authCodeTitle => 'تحقّق من بريدك';

  @override
  String authCodeBody(String email) {
    return 'إذا كان لـ $email حساب في BFilm، فهناك رمز من 6 أرقام في الطريق. يصلح لمدة 15 دقيقة. ابحث في الرسائل غير المرغوبة أيضًا.';
  }

  @override
  String get authCodeLabel => 'رمز من 6 أرقام';

  @override
  String get authCodeWrong => 'الرمز غير صحيح أو انتهت صلاحيته.';

  @override
  String get authCodeAgain => 'إرسال رمز جديد';

  @override
  String authCodeAgainIn(int seconds) {
    return 'رمز جديد بعد $seconds ث';
  }

  @override
  String get authNewPasswordTitle => 'اختر كلمة مرور جديدة';

  @override
  String get authNewPasswordBody => 'ستسجّل الدخول هنا وتخرج من أجهزتك الأخرى.';

  @override
  String get authNewPasswordSave => 'حفظ وتسجيل الدخول';

  @override
  String get authNewPasswordDone => 'تم تغيير كلمة المرور';

  @override
  String get authResetUnavailable =>
      'إعادة تعيين كلمة المرور غير متاحة الآن. حاول لاحقًا.';

  @override
  String get authResetTooMany =>
      'محاولات كثيرة. انتظر قليلًا ثم حاول مرة أخرى.';

  @override
  String get collectionWatchAll => 'شاهدها كلها.';

  @override
  String filmYourTakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آراؤك',
      one: 'رأيك',
    );
    return '$_temp0';
  }

  @override
  String get filmOtherTakes => 'آراء أخرى';

  @override
  String get takeWriteAgain => 'هل لديك ما تضيفه؟';

  @override
  String get takeMissingFeeling => 'اختر شعورًا أولًا';

  @override
  String takeEditLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتين',
      one: 'ساعة واحدة',
    );
    return 'يمكنك تعديله خلال $_temp0';
  }

  @override
  String takeEditLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتين',
      one: 'دقيقة واحدة',
    );
    return 'يمكنك تعديله خلال $_temp0';
  }

  @override
  String get takeEditClosed =>
      'يمكن تعديل الرأي خلال 24 ساعة. ما زال بإمكانك أرشفته أو حذفه.';

  @override
  String get takeActionArchive => 'أرشفة';

  @override
  String get takeActionUnarchive => 'استعادة';

  @override
  String get takeArchived => 'تمت الأرشفة. أنت وحدك من يراه الآن.';

  @override
  String get takeBroughtBack => 'أصبح ظاهرًا للجميع من جديد.';

  @override
  String get takeArchiveFailed => 'تعذّر ذلك. حاول مجددًا.';

  @override
  String takesArchived(int count) {
    return 'المؤرشفة: $count';
  }

  @override
  String get takesArchivedNote => 'لا يراها غيرك.';

  @override
  String get filmNoStory => 'لا يوجد وصف بعد.';

  @override
  String get streakTitle => 'دلو الفشار';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String streakInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يوم متتالٍ',
      many: 'يومًا متتاليًا',
      few: 'أيام متتالية',
      two: 'يومان متتاليان',
      one: 'يوم',
    );
    return '$_temp0';
  }

  @override
  String streakRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم متتالٍ',
      many: '$count يومًا متتاليًا',
      few: '$count أيام متتالية',
      two: 'يومان متتاليان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String streakDayNumber(int count) {
    return 'اليوم $count';
  }

  @override
  String get streakSpilled => 'انسكب فشارك.';

  @override
  String streakSpilledBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حافظت عليه $count يوم.',
      many: 'حافظت عليه $count يومًا.',
      few: 'حافظت عليه $count أيام.',
      two: 'حافظت عليه يومين.',
      one: 'حافظت عليه يومًا واحدًا.',
    );
    return '$_temp0 ابدأ بملئه من جديد اليوم.';
  }

  @override
  String get streakEmpty => 'دلوك فارغ.';

  @override
  String get streakEmptyBody => 'افعل شيئًا صغيرًا اليوم ليبدأ بالامتلاء.';

  @override
  String get streakAtRisk => 'فشارك على وشك الانسكاب.';

  @override
  String streakAtRiskBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'شيء صغير قبل منتصف الليل يحفظ $count يوم.',
      many: 'شيء صغير قبل منتصف الليل يحفظ $count يومًا.',
      few: 'شيء صغير قبل منتصف الليل يحفظ أيامك الـ$count.',
      two: 'شيء صغير قبل منتصف الليل يحفظ يوميك.',
      one: 'شيء صغير قبل منتصف الليل يحفظ يومك الأول.',
    );
    return '$_temp0';
  }

  @override
  String get streakNotYet => 'افعل شيئًا صغيرًا اليوم لتحافظ عليه.';

  @override
  String get streakFull => 'دلوك ممتلئ!';

  @override
  String streakMoreShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $count يوم ليمتلئ',
      many: 'بقي $count يومًا ليمتلئ',
      few: 'بقيت $count أيام ليمتلئ',
      two: 'بقي يومان ليمتلئ',
      one: 'بقي يوم واحد ليمتلئ',
    );
    return '$_temp0';
  }

  @override
  String get streakSafe => 'امتلأ لليوم';

  @override
  String get streakReact => 'تفاعل';

  @override
  String get streakReactBody => 'مع رأي أو فيلم';

  @override
  String get streakComment => 'علّق';

  @override
  String get streakCommentBody => 'على نقاش';

  @override
  String get streakLog => 'سجّل فيلمًا';

  @override
  String get streakLogBody => 'شاهدته';

  @override
  String get streakSavePicture => 'حفظ الصورة';

  @override
  String streakShareText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حافظت على دلو الفشار ممتلئًا $count يوم على BFilm.',
      many: 'حافظت على دلو الفشار ممتلئًا $count يومًا على BFilm.',
      few: 'حافظت على دلو الفشار ممتلئًا $count أيام على BFilm.',
      two: 'حافظت على دلو الفشار ممتلئًا يومين على BFilm.',
      one: 'حافظت على دلو الفشار ممتلئًا يومًا واحدًا على BFilm.',
    );
    return '$_temp0';
  }

  @override
  String get streakOnProfile => 'إظهاره بجانب اسمك';

  @override
  String get streakRemind => 'ذكّرني الساعة 8 مساءً';

  @override
  String get streakRemindWeb => 'يعمل ما دام BFilm مفتوحًا في متصفحك';

  @override
  String get streakRemindOff =>
      'إشعارات BFilm متوقفة. اسمح بها أولًا من الإعدادات.';

  @override
  String get guideStreakTitle => 'احضر كل يوم';

  @override
  String get guideStreak =>
      'تفاعل أو علّق أو سجّل فيلمًا. شيء صغير كل يوم يبقي دلو الفشار ممتلئًا.';

  @override
  String get guideStreakTry => 'اضغط عليه لإضافة يوم';

  @override
  String get privacyKeepStreak =>
      'دلو الفشار: الأيام التي تفاعلت فيها أو علّقت أو نشرت أو سجّلت فيلمًا، وفارق توقيت ساعتك، حتى ينتهي اليوم عند منتصف ليلك.';

  @override
  String noticeOnePerson(String name) {
    return '$name';
  }

  @override
  String noticeTwoPeople(String one, String two) {
    return '$one و$two';
  }

  @override
  String noticeManyPeople(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آخرون',
      many: '$count آخرون',
      few: '$count آخرون',
      two: 'شخصان آخران',
      one: 'شخص آخر',
    );
    return '$name و$_temp0';
  }

  @override
  String noticeBothSeen(String film) {
    return 'شاهدتما $film.';
  }

  @override
  String get noticeFriendsNow => 'أصبحتما صديقين. ابدأ الحديث بفيلم.';

  @override
  String noticePicked(String name, String film) {
    return 'اختار لك $name فيلم $film';
  }

  @override
  String noticeSentTake(String name, String film) {
    return 'أرسل لك $name رأيًا عن $film';
  }

  @override
  String noticeWatchedYours(String name, String film) {
    return 'شاهد $name فيلم $film بفضلك';
  }

  @override
  String noticeTheyFelt(String feeling) {
    return 'الانطباع: $feeling';
  }

  @override
  String noticeSaving(String name) {
    return 'حفظ $name اقتراحك لوقت لاحق';
  }

  @override
  String noticeOnTheirList(String film) {
    return '$film الآن في قائمة «للمشاهدة».';
  }

  @override
  String noticeWroteAbout(String name, String film) {
    return 'كتب $name عن $film';
  }

  @override
  String get noticeDoYouAgree => 'شاهدته أنت أيضًا. هل توافق؟';

  @override
  String noticeMadeList(String name, String list) {
    return 'أنشأ $name قائمة: $list';
  }

  @override
  String noticeListSeen(String films, int seen) {
    return '$films. شاهدت منها $seen.';
  }

  @override
  String noticeOpinion(String name) {
    return 'يريد $name رأيك';
  }

  @override
  String noticeAnsweredTake(int count, String who, String film) {
    return 'ردّ $who على رأيك في $film';
  }

  @override
  String noticeAnsweredPost(int count, String who) {
    return 'ردّ $who على منشورك';
  }

  @override
  String noticeChangedMind(String name, String film) {
    return 'غيّرت رأي $name في $film';
  }

  @override
  String noticeFairPoint(String name) {
    return 'لا يوافقك $name لكنه يراه منصفًا';
  }

  @override
  String noticeReplied(String name) {
    return 'ردّ عليك $name';
  }

  @override
  String noticeMentioned(String name) {
    return 'أشار إليك $name';
  }

  @override
  String noticeMentionedIn(String name, String list) {
    return 'أشار إليك $name في $list';
  }

  @override
  String noticeLikedTake(int count, String who, String film) {
    return 'أُعجب $who برأيك في $film';
  }

  @override
  String noticeLikedPost(int count, String who) {
    return 'أُعجب $who بمنشورك';
  }

  @override
  String noticeLikedComment(int count, String who) {
    return 'أُعجب $who بتعليقك';
  }

  @override
  String noticeLikedList(int count, String who, String list) {
    return 'أُعجب $who بقائمة $list';
  }

  @override
  String noticeListComment(int count, String who, String list) {
    return 'علّق $who على $list';
  }

  @override
  String get noticeFirstAnswer => 'وصل أول رد على سؤالك';

  @override
  String get noticeTopicBusy => 'موضوعك يشغل الناس';

  @override
  String noticeAnswersToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رد اليوم',
      many: '$count ردًا اليوم',
      few: '$count ردود اليوم',
      two: 'ردّان اليوم',
      one: 'رد واحد اليوم',
    );
    return '$_temp0';
  }

  @override
  String noticePollVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'صوّت $count شخص في استطلاعك',
      many: 'صوّت $count شخصًا في استطلاعك',
      few: 'صوّت $count أشخاص في استطلاعك',
      two: 'صوّت شخصان في استطلاعك',
      one: 'صوّت شخص واحد في استطلاعك',
    );
    return '$_temp0';
  }

  @override
  String noticeLeads(String option, int percent) {
    return 'يتصدر $option بنسبة $percent%';
  }

  @override
  String noticeTakeSaves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حفظ $count شخص منشورك',
      many: 'حفظ $count شخصًا منشورك',
      few: 'حفظ $count أشخاص منشورك',
      two: 'حفظ شخصان منشورك',
      one: 'حفظ شخص واحد منشورك',
    );
    return '$_temp0';
  }

  @override
  String noticeListSaves(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حفظ $count شخص $list',
      many: 'حفظ $count شخصًا $list',
      few: 'حفظ $count أشخاص $list',
      two: 'حفظ شخصان $list',
      one: 'حفظ شخص واحد $list',
    );
    return '$_temp0';
  }

  @override
  String get noticeComeBack => 'يريدون العودة إليه.';

  @override
  String get noticeNextFromYou => 'قد يكون فيلمهم القادم من قائمتك.';

  @override
  String noticeTakeTop(String film) {
    return 'رأيك هو الأول في $film';
  }

  @override
  String get noticeMostLiked => 'هو الأكثر إعجابًا.';

  @override
  String noticeFeltSame(String name, String film) {
    return 'شعر $name مثلك تجاه $film';
  }

  @override
  String noticeBothSaid(String feeling) {
    return 'قلتما الشيء نفسه: $feeling.';
  }

  @override
  String noticeYouLoved(String film, String name) {
    return 'أحببت $film. أما $name فلا.';
  }

  @override
  String noticeTheyLoved(String name, String film) {
    return 'أحب $name فيلم $film. أما أنت فلا.';
  }

  @override
  String get noticeExplain => 'على أحدكما أن يشرح.';

  @override
  String noticeJustWatched(String name, String film) {
    return 'شاهد $name للتو $film';
  }

  @override
  String get noticeAskThem => 'شاهدته أنت أيضًا. اسأله عن رأيه.';

  @override
  String noticeFriendsWatched(int count, String film) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'شاهد $count صديق $film هذا الأسبوع',
      many: 'شاهد $count صديقًا $film هذا الأسبوع',
      few: 'شاهد $count أصدقاء $film هذا الأسبوع',
    );
    return '$_temp0';
  }

  @override
  String get noticeNotYou => 'لم يبقَ إلا أنت.';

  @override
  String noticeWatchedFromList(String name, String film) {
    return 'شاهد $name فيلم $film من قائمتك';
  }

  @override
  String noticeFilmMatch(String who, String film) {
    return 'أنت و$who تريدان مشاهدة $film';
  }

  @override
  String get noticeMovieNight => 'سهرة سينمائية؟';

  @override
  String noticeFilmBusy(String film) {
    return 'الناس يتحدثون عن $film';
  }

  @override
  String noticeLastHour(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رد خلال ساعة',
      many: '$count ردًا خلال ساعة',
      few: '$count ردود خلال ساعة',
    );
    return '$_temp0';
  }

  @override
  String noticeChallenge(String name, String title) {
    return '$name يتحداك: $title';
  }

  @override
  String noticeWaiting(String name) {
    return '$name في انتظارك';
  }

  @override
  String noticeTookChallenge(String name) {
    return 'قبل $name تحديك';
  }

  @override
  String noticePassed(String name) {
    return 'تجاوزك $name للتو';
  }

  @override
  String get noticeOneLeft => 'بقي فيلم واحد';

  @override
  String noticeFinishWith(String title, String film) {
    return 'أكمل $title بمشاهدة $film.';
  }

  @override
  String noticeFinished(String name, String title) {
    return 'أنهى $name تحدي $title';
  }

  @override
  String noticeToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي لك $count فيلم.',
      many: 'بقي لك $count فيلمًا.',
      few: 'بقي لك $count أفلام.',
      two: 'بقي لك فيلمان.',
      one: 'بقي لك فيلم واحد.',
    );
    return '$_temp0';
  }

  @override
  String get noticeLastOne => 'أنهى الجميع إلا أنت';

  @override
  String noticeKeepSeat(String title) {
    return '$title. مقعدك محجوز.';
  }

  @override
  String noticeYouFinished(String title) {
    return 'أنهيت تحدي $title';
  }

  @override
  String get noticeBucketFull => 'دلوك ممتلئ!';

  @override
  String noticeShowOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم متتالٍ.',
      many: '$count يومًا متتاليًا.',
      few: '$count أيام متتالية.',
    );
    return '$_temp0 أرِه للجميع.';
  }

  @override
  String noticeWhy(String feeling) {
    return 'قلت: $feeling. لماذا؟';
  }

  @override
  String noticeStillFresh(String film) {
    return 'ما زال $film حاضرًا في ذهنك.';
  }

  @override
  String noticeWaits(String film) {
    return '$film ما زال بانتظارك';
  }

  @override
  String noticeWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أسبوع',
      many: '$count أسبوعًا',
      few: '$count أسابيع',
      two: 'أسبوعين',
      one: 'أسبوع',
    );
    return 'في قائمتك منذ $_temp0.';
  }

  @override
  String noticeOnService(String film, String service) {
    return '$film متاح الآن على $service';
  }

  @override
  String get noticeItsOnYours => 'إنه في قائمتك للمشاهدة.';

  @override
  String noticeOut(String film) {
    return 'صدر $film';
  }

  @override
  String get noticeWaitedFor => 'كنت تنتظره.';

  @override
  String noticeYearAgo(String film) {
    return 'قبل عام شاهدت $film';
  }

  @override
  String noticeStillTrue(String feeling) {
    return 'قلت: $feeling. هل ما زال كذلك؟';
  }

  @override
  String get noticeSeeAgain => 'حان وقت مشاهدته مجددًا؟';

  @override
  String noticeFilmCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بلغت $count فيلم',
      many: 'بلغت $count فيلمًا',
      few: 'بلغت $count أفلام',
    );
    return '$_temp0';
  }

  @override
  String noticeNumberWas(int count, String film) {
    return 'رقم $count كان $film.';
  }

  @override
  String noticeTopThree(int rank) {
    return 'كنت رقم $rank الأسبوع الماضي';
  }

  @override
  String get noticeAmongLiked => 'كانت آراؤك من الأكثر إعجابًا.';

  @override
  String get noticeWeek => 'أسبوعك في السينما';

  @override
  String noticeWeekMostly(String films, String feeling) {
    return '$films، غالبًا $feeling.';
  }

  @override
  String noticeClosest(String name) {
    return 'الأقرب إلى ذوقك: $name.';
  }

  @override
  String noticeFriendsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'شاهد أصدقاؤك $count فيلم',
      many: 'شاهد أصدقاؤك $count فيلمًا',
      few: 'شاهد أصدقاؤك $count أفلام',
    );
    return '$_temp0';
  }

  @override
  String get noticeWhileAway => 'أثناء غيابك.';

  @override
  String noticeCameUp(String film, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة',
      few: '$count مرات',
      two: 'مرتين',
    );
    return 'تكرر $film $_temp0.';
  }

  @override
  String get noticeBetterTogether => 'الأفلام أجمل مع الأصدقاء';

  @override
  String get noticeTrust => 'جد من تثق بذوقه.';

  @override
  String get noticeEditClosing => 'آخر ساعة لتعديل رأيك';

  @override
  String noticeStaysAsIs(String film) {
    return 'عن $film. بعدها يبقى كما هو.';
  }

  @override
  String noticeMinutesLeft(int count) {
    return 'باقٍ $count د';
  }

  @override
  String get noticePassword => 'تم تغيير كلمة مرورك';

  @override
  String get noticeSecure => 'لم تكن أنت؟ أمّن حسابك.';

  @override
  String get noticeEmail => 'تم تغيير بريدك الإلكتروني';

  @override
  String noticeEmailNow(String email) {
    return 'أصبح الآن $email. لم تكن أنت؟';
  }

  @override
  String get noticeAddToWatch => 'أضف للمشاهدة';

  @override
  String get noticeOnToWatch => 'في قائمة المشاهدة';

  @override
  String noticeKeptTold(String name) {
    return 'في قائمة المشاهدة. $name يعلم.';
  }

  @override
  String get noticeRead => 'اقرأ';

  @override
  String get noticeAsk => 'اسأل عنه';

  @override
  String get noticeTalk => 'تحدثا عنه';

  @override
  String get noticeSeeList => 'عرض القائمة';

  @override
  String get noticeAnswer => 'أجب';

  @override
  String get noticeJoinIn => 'شارك';

  @override
  String get noticeSeeResult => 'عرض النتيجة';

  @override
  String get noticePlan => 'اختر أمسية';

  @override
  String get noticeWatchNext => 'شاهد التالي';

  @override
  String get noticeSeeRace => 'عرض السباق';

  @override
  String get noticeCatchUp => 'الحق به';

  @override
  String get noticeCongratulate => 'هنّئه';

  @override
  String get noticeSeeIt => 'عرض';

  @override
  String get noticeStartAgain => 'ابدأ من جديد';

  @override
  String get noticeSaveBucket => 'أنقذه';

  @override
  String get noticeSeeFilm => 'عرض الفيلم';

  @override
  String get noticeSeeStats => 'عرض إحصاءاتك';

  @override
  String get noticeSeeBoard => 'عرض المتصدرين';

  @override
  String get noticeNotMe => 'لم أكن أنا';

  @override
  String get noticeYouReplied => 'تم الرد';

  @override
  String get noticeYouAreIn => 'أنت مشارك';

  @override
  String noticeDraftAsk(String film) {
    return 'ما رأيك في $film؟';
  }

  @override
  String noticeDraftNight(String film) {
    return 'ما رأيك بسهرة مع $film؟ أي مساء يناسبك؟';
  }

  @override
  String noticeDraftWellDone(String title) {
    return 'مبروك إنهاء $title!';
  }

  @override
  String get noticeTabAnswers => 'الردود';

  @override
  String get noticeTabYou => 'أنت';

  @override
  String get noticeFewer => 'أقل من هذا';

  @override
  String noticeQuietNow(String part) {
    return '$part: بصمت من الآن';
  }

  @override
  String get noticeSettingsHint => 'ما توقفه يبقى في القائمة دون رقم أو تنبيه.';

  @override
  String get noticeSetFriends => 'الأصدقاء والاقتراحات';

  @override
  String get noticeSetAnswers => 'الردود والإعجابات';

  @override
  String get noticeSetCommon => 'أفلام مشتركة';

  @override
  String get noticeSetChats => 'المحادثات';

  @override
  String get noticeSetMe => 'الفشار والتذكيرات والملخصات';

  @override
  String get noticeSetMatch => 'عندما تريدان مشاهدة الفيلم نفسه';

  @override
  String get noticeSetMatchBody =>
      'يخبرك أنت وصديقك عندما يكون الفيلم نفسه في قائمتيكما. فقط مع من فعّل هذا أيضًا.';

  @override
  String get noticeSafetyNote => 'أمان الحساب مفعّل دائمًا.';

  @override
  String noticeNewMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رسالة جديدة',
      many: '$count رسالة جديدة',
      few: '$count رسائل جديدة',
      two: 'رسالتان جديدتان',
      one: 'رسالة جديدة',
    );
    return '$_temp0';
  }

  @override
  String noticeAddedYou(String name, String group) {
    return 'أضافك $name إلى $group';
  }

  @override
  String get noticeSayHello => 'ألقِ التحية';

  @override
  String noticeChoosing(String group) {
    return '$group يختار';
  }

  @override
  String get noticeVote => 'صوّت';

  @override
  String noticeReacted(String name) {
    return 'تفاعل $name مع رسالتك';
  }

  @override
  String noticeShouldStay(String group) {
    return 'هل تبقى $group؟';
  }

  @override
  String get noticeOwnerLeaves => 'المالك يريد المغادرة. لديك 24 ساعة.';

  @override
  String noticeWhoOwns(String group) {
    return 'من يدير $group؟';
  }

  @override
  String get noticeGroupStays => 'المجموعة باقية. اختر شخصًا.';

  @override
  String noticeGroupYours(String group) {
    return '$group لك الآن';
  }

  @override
  String get noticeHourToVote => 'بقيت ساعة واحدة للتصويت';

  @override
  String get topicEditTitle => 'تعديل موضوعك';

  @override
  String get commentEditTitle => 'تعديل تعليقك';

  @override
  String get editSaved => 'تم حفظ التعديلات.';

  @override
  String get commentDeleteTitle => 'حذف هذا التعليق؟';

  @override
  String get commentDeleteBody => 'سيُحذف للجميع مع الردود عليه.';

  @override
  String get commentDeleted => 'تم حذف التعليق.';

  @override
  String get composerCover => 'فيلم أو شخص';

  @override
  String get composerOptional => 'اختياري';

  @override
  String get composerRemoveCover => 'إزالة';

  @override
  String composerRemoveChoice(int number) {
    return 'إزالة الخيار $number';
  }

  @override
  String get commentDeleteAlone => 'سيُحذف للجميع.';

  @override
  String get editDiscardBody => 'سيبقى كما كان.';

  @override
  String get editDropped => 'تم تجاهل التعديلات.';

  @override
  String get takeDiscardTitle => 'تجاهل هذا الرأي؟';
}
