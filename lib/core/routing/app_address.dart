/// Every page's address on the web, in one place. The same strings name the
/// pages in the browser's history, in shared links and in the address bar.
abstract final class AppAddress {
  static const home = '/';
  static const explore = '/explore';
  static const inbox = '/inbox';
  static const collections = '/collections';

  static const search = '/search';
  static const challenges = '/challenges';
  static const notifications = '/notifications';
  static const profile = '/profile';

  /// About BFilm itself; open to everyone.
  static const newHere = '/new-here';
  static const story = '/our-story';
  static const privacy = '/privacy';

  static const login = '/login';
  static const onboarding = '/onboarding';

  /// The shell's own pages: Home and the tabs beside it. The others open on
  /// top of one of these.
  static const roots = {home, explore, inbox, collections};

  /// Whether the page at [address] only makes sense with an account. Someone
  /// following a link to one signs in first; the rest is open to read.
  static bool needsAccount(String address) =>
      const {notifications, profile, challenges}.contains(address) ||
      address.startsWith('/user/') ||
      address.startsWith('/challenge/');

  /// Steps on the way in; never worth coming back to.
  static const passing = {login, onboarding};

  static String film(String imdbId) => '/film/$imdbId';
  static String take(int id) => '/take/$id';
  static String list(int id) => '/list/$id';
  static String challenge(String key) => '/challenge/$key';
  static String person(String id) => '/person/$id';
  static String user(int id) => '/user/$id';
}

/// A page that can be reached by its [address]: it shows in the address bar
/// while the page is open, and opening it again brings the page back.
///
/// The widget a route builds implements this; nothing else is needed where
/// the page is opened. Null means this one has no address (a draft, say).
abstract interface class AddressedPage {
  String? get address;
}
