import 'package:film_wise_mobile/features/profile/views/widgets/collection_quotes.dart';
import 'package:flutter_test/flutter_test.dart';

/// The lines under the names of the app's own collections. Which film each is
/// from was checked against the server's collections when they were written.
void main() {
  test('each names a film and is a line, not a speech', () {
    expect(collectionQuotes.length, greaterThan(150));
    for (final MapEntry(:key, value: (film, line))
        in collectionQuotes.entries) {
      expect(film, matches(r'^tt\d{7,8}$'), reason: key);
      expect(line.split(' ').length, lessThanOrEqualTo(14), reason: key);
      expect(line, matches(r'[.!?…]$'), reason: key);
      // Quotation marks are drawn around it.
      expect(line, isNot(matches('[“”"]')), reason: key);
    }
  });

  test('no two collections say the same', () {
    final lines = [for (final (_, line) in collectionQuotes.values) line];
    expect(lines.toSet().length, lines.length);
  });

  test('a collection whose line is not certain has none', () {
    for (final key in ['blade', 'the_raid', 'hotel_transylvania']) {
      expect(collectionQuotes, isNot(contains(key)));
    }
  });
}
