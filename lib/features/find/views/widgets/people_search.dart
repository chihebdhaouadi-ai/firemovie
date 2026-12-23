import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/brand.dart';
import '../../../../core/l10n_context.dart';
import '../../../../core/theme/home_look.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/take_summary_card.dart' show TakeAvatar;
import '../../../profile/views/profile_screen.dart';
import '../../../social/data/social_models.dart';
import '../../../social/data/social_repository.dart';

/// Finds people while someone types, asking the server once they pause.
class PeopleSearch extends ChangeNotifier {
  PeopleSearch(this._repository);

  static const minLength = 2;
  static const _pause = Duration(milliseconds: 350);

  final SocialRepository _repository;
  Timer? _timer;
  String _query = '';

  /// Null until there is an answer for the current words.
  List<SocialUser>? _people;
  bool _failed = false;

  /// The words searched for; empty when there are too few letters.
  String get query => _query;
  List<SocialUser>? get people => _people;
  bool get failed => _failed;
  bool get loading => _query.isNotEmpty && _people == null && !_failed;

  void search(String text, {bool now = false}) {
    final trimmed = text.trim();
    final query = trimmed.length < minLength ? '' : trimmed;
    if (query == _query && !(now && _failed)) return;
    _timer?.cancel();
    _query = query;
    _people = null;
    _failed = false;
    notifyListeners();
    if (query.isEmpty) return;
    _timer = Timer(now ? Duration.zero : _pause, () => _fetch(query));
  }

  void retry() => search(_query, now: true);

  Future<void> _fetch(String query) async {
    List<SocialUser>? found;
    try {
      found = await _repository.searchUsers(query);
    } catch (_) {
      // Said on the page, with a way to try again.
    }
    if (_disposed || query != _query) return;
    _people = found;
    _failed = found == null;
    notifyListeners();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

/// People in the search results: a photo and a name that open the profile.
class PeopleResults extends StatelessWidget {
  const PeopleResults({super.key, required this.people});

  final List<SocialUser> people;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final person in people)
            CalmTap(
              key: ValueKey('search-person-${person.id}'),
              radius: 14,
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => ProfileScreen(userId: person.id),
                ),
              ),
              builder: (context, hovered) => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: HomeLook.soft.withValues(alpha: hovered ? 1 : 0),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    TakeAvatar(
                      name: person.username,
                      url: person.avatarUrl,
                      size: 44,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        person.username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HomeLook.text(16,
                            weight: FontWeight.w600, color: HomeLook.ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
}

/// The state of a people search as one block: loading, failed, nobody, or
/// the first [limit] people.
class PeopleBlock extends StatelessWidget {
  const PeopleBlock({super.key, required this.search, this.limit});

  final PeopleSearch search;
  final int? limit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final people = search.people;
    // In line with the names.
    Widget note(String text) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(text, style: HomeLook.text(15, color: HomeLook.muted)),
          ),
        );
    if (search.failed) {
      return Row(
        children: [
          Expanded(
            child: note(l10n.searchPeopleFailed),
          ),
          CalmPill(
            key: const ValueKey('search-people-retry'),
            text: l10n.findErrorRetry,
            icon: BootstrapIcons.arrow_clockwise,
            onTap: search.retry,
          ),
        ],
      );
    }
    if (people == null) {
      return search.loading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: BeeLoader(size: 48),
              ),
            )
          : note(l10n.searchPeopleMinChars);
    }
    if (people.isEmpty) {
      return note(l10n.searchPeopleEmpty);
    }
    final limit = this.limit;
    return PeopleResults(
      people: limit == null ? people : people.take(limit).toList(),
    );
  }
}
