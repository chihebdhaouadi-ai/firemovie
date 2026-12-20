import 'package:film_wise_mobile/core/poster_url.dart';
import 'package:flutter_test/flutter_test.dart';

const _stored = 'https://m.media-amazon.com/images/M/MV5Babc@'
    '._V1_QL75_UX380_CR0,0,380,562_.jpg';

void main() {
  test('small slots keep the stored poster', () {
    expect(posterUrlForWidth(_stored, 200), _stored);
    expect(posterUrlForWidth(_stored, 380), _stored);
  });

  test('larger slots ask Amazon for the next width step', () {
    expect(posterUrlForWidth(_stored, 381),
        'https://m.media-amazon.com/images/M/MV5Babc@._V1_QL85_UX700_.jpg');
    expect(posterUrlForWidth(_stored, 900), endsWith('._V1_QL85_UX1000_.jpg'));
    expect(posterUrlForWidth(_stored, 5000), endsWith('._V1_QL85_UX1400_.jpg'));
  });

  test('other hosts and odd URLs are left alone', () {
    const tmdb = 'https://image.tmdb.org/t/p/w500/x.jpg';
    expect(posterUrlForWidth(tmdb, 1200), tmdb);
    const noResize = 'https://m.media-amazon.com/images/M/abc.png';
    expect(posterUrlForWidth(noResize, 1200), noResize);
  });

  test('covering a tall box needs the poster height, not the box width', () {
    // Wide banner: the box width decides.
    expect(posterCoverPixelWidth(600, 300, 2), 1200);
    // Tall narrow tile: 300 high needs a 200 wide poster.
    expect(posterCoverPixelWidth(100, 300, 2), 400);
  });
}
