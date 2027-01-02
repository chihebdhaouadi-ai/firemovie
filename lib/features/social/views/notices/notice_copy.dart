import '../../../../l10n/app_localizations.dart';
import '../../../film_reviews/presentation/reaction_labels.dart';
import '../../../profile/views/widgets/watch_challenge_card.dart'
    show challengeCopy;
import '../../data/social_models.dart';

/// What the button on a card does.
enum NoticeAct {
  /// What the card is about, as a tap on the card itself.
  open,
  followBack,
  suggestFilm,
  keep,
  reply,

  /// Chats, each with a few words prepared.
  ask,
  talk,
  movieNight,
  congratulate,
  join,
  nextFilm,
  writeTake,
  edit,
  bucket,
  stats,
  board,
  findPeople,
  secure,
}

/// The words on a card: what happened in one sentence, one line that adds
/// something, and one button that says what it does.
class NoticeCopy {
  const NoticeCopy(
    this.title, {
    this.names = const [],
    this.body = '',
    this.said = '',
    this.hidden = false,
    this.act,
    this.label = '',
    this.declinable = false,
  });

  final String title;

  /// The people, films and lists in it, which stand out from the sentence.
  final List<String> names;

  /// A line of ours.
  final String body;

  /// Somebody's own words, for quotation marks.
  final String said;

  /// Those words may give the film away.
  final bool hidden;
  final NoticeAct? act;
  final String label;

  /// "No thanks" stands beside the button.
  final bool declinable;
}

String _film(AppLocalizations l10n, NoticeFilm? film) =>
    film == null || film.title.isEmpty ? l10n.storyUnknownFilm : film.title;

/// Who did it: one, two, or the first of many and how many more.
String noticeWho(AppLocalizations l10n, NotificationItem item) {
  final names = [
    for (final person in item.people) person.username,
    if (item.people.isEmpty)
      if (item.actor case final actor?) actor.username,
  ];
  if (names.isEmpty) return '';
  return switch (item.peopleCount) {
    <= 1 => l10n.noticeOnePerson(names.first),
    2 when names.length > 1 => l10n.noticeTwoPeople(names[0], names[1]),
    final many => l10n.noticeManyPeople(names.first, many - 1),
  };
}

/// The app has its own names for some sagas, in the viewer's language.
String noticeChallenge(AppLocalizations l10n, NotificationItem item) {
  final known = challengeCopy(l10n, item.challengeKey).title;
  return known == item.challengeKey ? item.message : known;
}

/// What is already done on the card, in place of its button; null when it is
/// still to do.
String? noticeDone(AppLocalizations l10n, NotificationItem item,
    {bool kept = false, bool replied = false}) {
  final act = noticeCopy(l10n, item).act;
  if (act == NoticeAct.followBack && item.isFriend) {
    return l10n.notificationsNowFriends;
  }
  if (act == NoticeAct.keep) {
    final film = item.film;
    if (film?.watched ?? false) return l10n.homeWatchedTitle;
    if (film?.inWatchlist ?? false) {
      return kept && item.kind == NotificationKind.movieSuggestion
          ? l10n.noticeKeptTold(item.actor?.username ?? '')
          : l10n.noticeOnToWatch;
    }
  }
  if (act == NoticeAct.join && (item.race?.joined ?? false)) {
    return l10n.noticeYouAreIn;
  }
  if (act == NoticeAct.reply && replied) return l10n.noticeYouReplied;
  return null;
}

NoticeCopy noticeCopy(AppLocalizations l10n, NotificationItem item) {
  final name = item.actor?.username ?? '';
  final film = _film(l10n, item.film);
  final who = noticeWho(l10n, item);
  final count = item.peopleCount;
  final people = [
    name,
    for (final person in item.people) person.username,
  ];
  final take = item.take;
  final list = item.list?.name ?? '';
  final ownWords = take == null
      ? ''
      : take.title.isNotEmpty
          ? take.title
          : take.body;
  final words = item.words;
  // A photo alone still says something.
  final said = words == null
      ? ''
      : words.body.isEmpty && words.photo
          ? l10n.chatPhoto
          : words.body;
  final hidden = words?.spoiler ?? take?.spoiler ?? false;
  // A take is about a film; anything else is a post.
  final aboutFilm = (take?.isReview ?? false) && item.film != null;
  final saga =
      item.challengeKey.isEmpty ? item.message : noticeChallenge(l10n, item);
  final race = item.race;

  NoticeCopy answer(String title, {String? label, NoticeAct? act}) =>
      NoticeCopy(
        title,
        names: [...people, if (aboutFilm) film, if (list.isNotEmpty) list],
        said: said,
        hidden: hidden,
        act: act ?? NoticeAct.reply,
        label: label ?? l10n.reviewReply,
      );

  return switch (item.kind) {
    // --- From friends ------------------------------------------------------
    NotificationKind.friendRequest => NoticeCopy(
        l10n.notificationFriendRequest(name),
        names: [name],
        body: switch (item.sharedFilms) {
          0 => '',
          1 => l10n.noticeBothSeen(_film(l10n, item.sharedFilm)),
          final many => l10n.activityShared(many),
        },
        act: NoticeAct.followBack,
        label: l10n.friendAccept,
        declinable: true,
      ),
    NotificationKind.friendAccepted => NoticeCopy(
        l10n.notificationFriendAccepted(name),
        names: [name],
        body: l10n.noticeFriendsNow,
        act: NoticeAct.suggestFilm,
        label: l10n.suggestMovieAction,
      ),
    NotificationKind.movieSuggestion => NoticeCopy(
        l10n.noticePicked(
            name, item.film == null ? item.suggestion!.title : film),
        names: [name, item.suggestion!.title, film],
        said: item.suggestion!.comment,
        act: NoticeAct.keep,
        label: l10n.noticeAddToWatch,
      ),
    NotificationKind.takeShared => NoticeCopy(
        aboutFilm
            ? l10n.noticeSentTake(name, film)
            : l10n.notificationTakeShared(name),
        names: [name, film],
        // What they say about it comes before what it says.
        said: item.message.isNotEmpty ? item.message : ownWords,
        hidden: item.message.isEmpty && take!.spoiler,
        act: NoticeAct.open,
        label: l10n.noticeRead,
      ),
    NotificationKind.suggestionWatched => NoticeCopy(
        l10n.noticeWatchedYours(name, film),
        names: [name, film],
        body: _felt(l10n, item),
        act: NoticeAct.ask,
        label: l10n.noticeAsk,
      ),
    NotificationKind.suggestionSaved => NoticeCopy(
        l10n.noticeSaving(name),
        names: [name],
        body: l10n.noticeOnTheirList(film),
      ),
    NotificationKind.friendTake => NoticeCopy(
        l10n.noticeWroteAbout(name, film),
        names: [name, film],
        body: l10n.noticeDoYouAgree,
        act: NoticeAct.open,
        label: l10n.noticeRead,
      ),
    NotificationKind.friendList => NoticeCopy(
        l10n.noticeMadeList(name, list),
        names: [name, list],
        body: l10n.noticeListSeen(
            l10n.listFilmCount(item.list!.films), item.list!.seen),
        act: NoticeAct.open,
        label: l10n.noticeSeeList,
      ),
    NotificationKind.friendTopic => NoticeCopy(
        l10n.noticeOpinion(name),
        names: [name],
        said: ownWords,
        hidden: take!.spoiler,
        // A poll is answered on the card.
        act: item.poll == null ? NoticeAct.open : null,
        label: l10n.noticeAnswer,
      ),

    // --- People answer what you made ---------------------------------------
    NotificationKind.takeComment => answer(aboutFilm
        ? l10n.noticeAnsweredTake(count, who, film)
        : l10n.noticeAnsweredPost(count, who)),
    NotificationKind.changedMind =>
      answer(l10n.noticeChangedMind(name, film), act: NoticeAct.reply),
    NotificationKind.fairPoint => answer(l10n.noticeFairPoint(name)),
    NotificationKind.commentReply => answer(l10n.noticeReplied(name)),
    NotificationKind.takeMention => answer(l10n.noticeMentioned(name)),
    NotificationKind.listMention => answer(l10n.noticeMentionedIn(name, list)),
    NotificationKind.takeLikes => NoticeCopy(
        aboutFilm
            ? l10n.noticeLikedTake(count, who, film)
            : l10n.noticeLikedPost(count, who),
        names: [...people, if (aboutFilm) film],
        body: aboutFilm ? '' : ownWords,
      ),
    NotificationKind.commentLikes => NoticeCopy(
        l10n.noticeLikedComment(count, who),
        names: people,
        said: said,
      ),
    NotificationKind.firstAnswer => NoticeCopy(
        l10n.noticeFirstAnswer,
        // The title has no room for who gave it.
        body: name,
        said: said,
        hidden: hidden,
        act: NoticeAct.reply,
        label: l10n.reviewReply,
      ),
    NotificationKind.topicBusy => NoticeCopy(
        l10n.noticeTopicBusy,
        body: l10n.noticeAnswersToday(item.fact('count')),
        act: NoticeAct.open,
        label: l10n.noticeJoinIn,
      ),
    NotificationKind.pollVotes => NoticeCopy(
        l10n.noticePollVotes(item.fact('count')),
        names: ['${item.fact('count')}'],
        body: l10n.noticeLeads(item.text('leader') ?? '', item.fact('percent')),
        act: NoticeAct.open,
        label: l10n.noticeSeeResult,
      ),
    NotificationKind.takeSaves => NoticeCopy(
        l10n.noticeTakeSaves(item.fact('count')),
        names: ['${item.fact('count')}'],
        body: l10n.noticeComeBack,
      ),
    NotificationKind.takeTop => NoticeCopy(
        l10n.noticeTakeTop(film),
        names: [film],
        body: l10n.noticeMostLiked,
        act: NoticeAct.open,
        label: l10n.noticeSeeIt,
      ),
    NotificationKind.listLikes => NoticeCopy(
        l10n.noticeLikedList(count, who, list),
        names: [...people, list],
      ),
    NotificationKind.listComment =>
      answer(l10n.noticeListComment(count, who, list)),
    NotificationKind.listSaves => NoticeCopy(
        l10n.noticeListSaves(item.fact('count'), list),
        names: ['${item.fact('count')}', list],
        body: l10n.noticeNextFromYou,
      ),

    // --- Films in common ---------------------------------------------------
    NotificationKind.sameFeeling => NoticeCopy(
        l10n.noticeFeltSame(name, film),
        names: [name, film],
        body: switch (item.feeling('feeling')) {
          final feeling? => l10n.noticeBothSaid(reactionLabel(l10n, feeling)),
          null => '',
        },
        act: NoticeAct.talk,
        label: l10n.noticeTalk,
      ),
    NotificationKind.oppositeFeeling => NoticeCopy(
        // The one who loved it comes first.
        _cold(item.text('theirs'))
            ? l10n.noticeYouLoved(film, name)
            : l10n.noticeTheyLoved(name, film),
        names: [name, film],
        body: l10n.noticeExplain,
        act: NoticeAct.talk,
        label: l10n.noticeTalk,
      ),
    NotificationKind.friendWatched => NoticeCopy(
        l10n.noticeJustWatched(name, film),
        names: [name, film],
        body: item.feelings.isEmpty ? l10n.noticeAskThem : _felt(l10n, item),
        act: NoticeAct.ask,
        label: l10n.noticeAsk,
      ),
    NotificationKind.friendsWatched => NoticeCopy(
        l10n.noticeFriendsWatched(count, film),
        names: ['$count', film],
        body: l10n.noticeNotYou,
        act: NoticeAct.keep,
        label: l10n.noticeAddToWatch,
      ),
    NotificationKind.friendWatchedYours => NoticeCopy(
        l10n.noticeWatchedFromList(name, film),
        names: [name, film],
        body: _felt(l10n, item),
        act: NoticeAct.ask,
        label: l10n.noticeAsk,
      ),
    NotificationKind.filmMatch => NoticeCopy(
        l10n.noticeFilmMatch(who, film),
        names: [...people, film],
        body: l10n.noticeMovieNight,
        act: NoticeAct.movieNight,
        label: l10n.noticePlan,
      ),
    NotificationKind.filmBusy => NoticeCopy(
        l10n.noticeFilmBusy(film),
        names: [film],
        body: l10n.noticeLastHour(item.fact('count')),
        act: NoticeAct.open,
        label: l10n.noticeJoinIn,
      ),

    // --- Challenges --------------------------------------------------------
    NotificationKind.challenge => NoticeCopy(
        l10n.noticeChallenge(name, saga),
        names: [name, saga],
        body: race == null ? '' : l10n.listFilmCount(race.total),
        act: NoticeAct.join,
        label: l10n.challengeJoin,
        declinable: true,
      ),
    NotificationKind.challengeReminder => NoticeCopy(
        l10n.noticeWaiting(name),
        names: [name],
        body: saga,
        act: race?.next == null ? NoticeAct.open : NoticeAct.nextFilm,
        label: l10n.noticeWatchNext,
      ),
    NotificationKind.challengeJoined => NoticeCopy(
        l10n.noticeTookChallenge(name),
        names: [name],
        body: saga,
        act: NoticeAct.open,
        label: l10n.noticeSeeRace,
      ),
    NotificationKind.challengePassed => NoticeCopy(
        l10n.noticePassed(name),
        names: [name],
        body: saga,
        act: race?.next == null ? NoticeAct.open : NoticeAct.nextFilm,
        label: l10n.noticeCatchUp,
      ),
    NotificationKind.challengeOneLeft => NoticeCopy(
        l10n.noticeOneLeft,
        body: l10n.noticeFinishWith(saga, _film(l10n, race?.next)),
        act: race?.next == null ? NoticeAct.open : NoticeAct.nextFilm,
        label: l10n.noticeSeeFilm,
      ),
    NotificationKind.challengeFriendDone => NoticeCopy(
        l10n.noticeFinished(name, saga),
        names: [name, saga],
        body: race == null || race.left == 0 ? '' : l10n.noticeToGo(race.left),
        act: NoticeAct.congratulate,
        label: l10n.noticeCongratulate,
      ),
    NotificationKind.challengeLastOne => NoticeCopy(
        l10n.noticeLastOne,
        body: l10n.noticeKeepSeat(saga),
        act: race?.next == null ? NoticeAct.open : NoticeAct.nextFilm,
        label: l10n.noticeWatchNext,
      ),
    NotificationKind.challengeDone => NoticeCopy(
        l10n.noticeYouFinished(saga),
        names: [saga],
        body: race == null ? '' : l10n.listFilmCount(race.total),
        act: NoticeAct.open,
        label: l10n.noticeSeeIt,
      ),

    // --- Just for you ------------------------------------------------------
    NotificationKind.bucketShaky => NoticeCopy(
        _plain(l10n.streakAtRisk),
        body: l10n.streakAtRiskBody(item.fact('count')),
        act: NoticeAct.bucket,
        label: l10n.noticeSaveBucket,
      ),
    NotificationKind.bucketFull => NoticeCopy(
        l10n.noticeBucketFull,
        body: l10n.noticeShowOff(item.fact('count')),
        act: NoticeAct.bucket,
        label: l10n.reviewShare,
      ),
    NotificationKind.bucketSpilled => NoticeCopy(
        _plain(l10n.streakSpilled),
        body: l10n.streakSpilledBody(item.fact('count')),
        act: NoticeAct.bucket,
        label: l10n.noticeStartAgain,
      ),
    NotificationKind.feelingWhy => NoticeCopy(
        l10n.noticeWhy(_feeling(l10n, item)),
        names: [_feeling(l10n, item)],
        body: l10n.noticeStillFresh(film),
        act: NoticeAct.writeTake,
        label: l10n.listFilmWriteTake,
      ),
    NotificationKind.watchlistWaiting => NoticeCopy(
        l10n.noticeWaits(film),
        names: [film],
        body: l10n.noticeWeeks(item.fact('weeks')),
        act: NoticeAct.open,
        label: l10n.noticeSeeFilm,
      ),
    NotificationKind.onService => NoticeCopy(
        l10n.noticeOnService(film, item.text('service') ?? ''),
        names: [film, item.text('service') ?? ''],
        body: l10n.noticeItsOnYours,
        act: NoticeAct.open,
        label: l10n.noticeSeeFilm,
      ),
    NotificationKind.released => NoticeCopy(
        l10n.noticeOut(film),
        names: [film],
        body: l10n.noticeWaitedFor,
        act: NoticeAct.open,
        label: l10n.noticeSeeFilm,
      ),
    NotificationKind.yearAgo => NoticeCopy(
        l10n.noticeYearAgo(film),
        names: [film],
        body: item.feeling('feeling') == null
            ? l10n.noticeSeeAgain
            : l10n.noticeStillTrue(_feeling(l10n, item)),
        act: NoticeAct.open,
        label: l10n.noticeSeeFilm,
      ),
    NotificationKind.filmCount => NoticeCopy(
        l10n.noticeFilmCount(item.fact('count')),
        names: ['${item.fact('count')}'],
        body: l10n.noticeNumberWas(item.fact('count'), film),
        act: NoticeAct.stats,
        label: l10n.noticeSeeStats,
      ),
    NotificationKind.topThree => NoticeCopy(
        l10n.noticeTopThree(item.fact('rank')),
        names: ['${item.fact('rank')}'],
        body: l10n.noticeAmongLiked,
        act: NoticeAct.board,
        label: l10n.noticeSeeBoard,
      ),
    NotificationKind.week => NoticeCopy(
        l10n.noticeWeek,
        body: [
          switch (item.feeling('feeling')) {
            final feeling? => l10n.noticeWeekMostly(
                l10n.listFilmCount(item.fact('count')),
                reactionLabel(l10n, feeling)),
            null => '${l10n.listFilmCount(item.fact('count'))}.',
          },
          if (item.closest case final friend?)
            l10n.noticeClosest(friend.username),
        ].join(' '),
        act: NoticeAct.stats,
        label: l10n.noticeSeeStats,
      ),
    NotificationKind.friendsAway => NoticeCopy(
        l10n.noticeFriendsAway(item.fact('count')),
        names: ['${item.fact('count')}'],
        body: [
          l10n.noticeWhileAway,
          if (item.fact('most') > 1 && item.films.isNotEmpty)
            l10n.noticeCameUp(_film(l10n, item.films.first), item.fact('most')),
        ].join(' '),
        act: NoticeAct.open,
        label: l10n.noticeCatchUp,
      ),
    NotificationKind.findPeople => NoticeCopy(
        l10n.noticeBetterTogether,
        body: l10n.noticeTrust,
        act: NoticeAct.findPeople,
        label: l10n.searchPeopleTitle,
      ),
    NotificationKind.editClosing => NoticeCopy(
        l10n.noticeEditClosing,
        body: l10n.noticeStaysAsIs(film),
        act: NoticeAct.edit,
        label: l10n.takeActionEdit,
      ),

    // --- The account -------------------------------------------------------
    NotificationKind.passwordChanged => NoticeCopy(
        l10n.noticePassword,
        body: l10n.noticeSecure,
        act: NoticeAct.secure,
        label: l10n.noticeNotMe,
      ),
    NotificationKind.emailChanged => NoticeCopy(
        l10n.noticeEmail,
        names: [item.text('email') ?? ''],
        body: l10n.noticeEmailNow(item.text('email') ?? ''),
        act: NoticeAct.secure,
        label: l10n.noticeNotMe,
      ),
  };
}

/// Headings elsewhere end with a full stop; the title of a card does not.
String _plain(String sentence) => sentence.replaceFirst(RegExp(r'[.。]$'), '');

bool _cold(String? feeling) => feeling == 'bored' || feeling == 'disappointed';

String _feeling(AppLocalizations l10n, NotificationItem item) =>
    switch (item.feeling('feeling')) {
      final feeling? => reactionLabel(l10n, feeling),
      null => '',
    };

/// "They felt: Thrilling"; nothing while they have not said.
String _felt(AppLocalizations l10n, NotificationItem item) =>
    item.feelings.isEmpty
        ? ''
        : l10n.noticeTheyFelt([
            for (final feeling in item.feelings) reactionLabel(l10n, feeling),
          ].join(', '));
