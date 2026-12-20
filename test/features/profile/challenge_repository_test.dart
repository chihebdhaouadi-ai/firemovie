import 'dart:convert';

import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/features/profile/data/challenge_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _json = {'content-type': 'application/json'};

Map<String, dynamic> _batman({bool joined = false}) => {
      'key': 'batman',
      'frame': 'gotham',
      'total': 3,
      'watched': 1,
      'joined': joined,
      'completed': false,
      'films': [
        {'film_id': 'tt1', 'title': 'Batman', 'year': 1989, 'watched': true},
        {'film_id': 'tt2', 'title': 'Returns', 'in_watchlist': true},
        {'film_id': 'tt3', 'title': 'Forever', 'poster_url': 'p'},
      ],
    };

void main() {
  test('parses challenges with progress and films', () async {
    final repo = ChallengeRepository(
      client: ApiClient(
        httpClient: MockClient((request) async {
          expect(request.url.path, '/api/challenges/');
          return http.Response(
            jsonEncode({
              'data': [_batman()],
            }),
            200,
            headers: _json,
          );
        }),
      ),
    );

    final [challenge] = await repo.fetchAll();
    expect(challenge.frame, 'gotham');
    expect(challenge.fraction, closeTo(1 / 3, 1e-9));
    expect(challenge.toQueue, 2);
    expect(challenge.films.first.watched, isTrue);
    expect(challenge.films[1].inWatchlist, isTrue);
    expect(challenge.films.last.posterUrl, 'p');
  });

  test('join posts to the join endpoint', () async {
    late http.Request sent;
    final repo = ChallengeRepository(
      client: ApiClient(
        httpClient: MockClient((request) async {
          sent = request;
          return http.Response(
            jsonEncode(_batman(joined: true)),
            200,
            headers: _json,
          );
        }),
      ),
    );

    final joined = await repo.join('batman');
    expect(sent.method, 'POST');
    expect(sent.url.path, '/api/challenges/batman/join/');
    expect(joined.joined, isTrue);
  });
}
