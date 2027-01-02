import 'dart:convert';

import 'package:film_wise_mobile/features/find/data/api_client.dart';
import 'package:film_wise_mobile/features/streak/data/streak.dart';
import 'package:film_wise_mobile/features/streak/data/streak_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final asked = <http.Request>[];

  ApiStreakRepository server(Map<String, dynamic> answer) {
    asked.clear();
    return ApiStreakRepository(
      client: ApiClient(
        baseUrl: 'https://api.test',
        httpClient: MockClient((request) async {
          asked.add(request);
          return http.Response(jsonEncode(answer), 200);
        }),
      ),
      now: () => DateTime(2027, 1, 5, 12),
    );
  }

  const answer = {
    'date': '2027-01-05',
    'days': 9,
    'today': false,
    'best': 14,
    'recent': ['2027-01-03', '2027-01-04'],
    'spilled': null,
    'on_profile': true,
  };

  test('a day is told in the time of the device', () async {
    final streak = await server(answer).fetch();
    final offset = DateTime(2027, 1, 5, 12).timeZoneOffset.inMinutes;
    expect(
        '${asked.single.url}', 'https://api.test/api/streak/?offset=$offset');
    expect(streak.date, DateTime(2027, 1, 5));
    expect(streak.recent, [DateTime(2027, 1, 3), DateTime(2027, 1, 4)]);
    expect((streak.days, streak.best, streak.today), (9, 14, false));
    expect(streak.atRisk, isTrue);
  });

  test('the bucket is full from the seventh day on', () {
    Streak on(int days) => Streak(date: DateTime(2027), days: days);
    expect([
      for (final days in [0, 1, 6, 7, 40]) on(days).level
    ], [
      0,
      1,
      6,
      7,
      7
    ]);
    expect(on(5).left, 2);
    expect(on(40).left, 0);
  });

  test('a spill says what was lost', () async {
    final streak = await server({
      ...answer,
      'days': 0,
      'spilled': {'days': 9, 'date': '2027-01-04'},
    }).fetch();
    expect(streak.spilled, Spill(days: 9, date: DateTime(2027, 1, 4)));
    expect(streak.atRisk, isFalse);
  });

  test('the number can be kept off the profile', () async {
    final streak =
        await server({...answer, 'on_profile': false}).showOnProfile(false);
    expect(asked.single.method, 'PATCH');
    expect(jsonDecode(asked.single.body), {'on_profile': false});
    expect(streak.onProfile, isFalse);
  });

  test('what is sent and saved is told, what is read or refused is not',
      () async {
    final told = <String>[];
    final listening = ApiClient.written.listen(told.add);
    addTearDown(listening.cancel);
    var status = 200;
    final client = ApiClient(
      baseUrl: 'https://api.test',
      httpClient: MockClient((_) async => http.Response('{}', status)),
    );
    await client.getJson('/read/');
    await client.putJson('/like/', body: const {});
    await client.postJson('/comment/');
    await client.postNoContent('/seen/');
    await client.deleteJson('/gone/');
    status = 400;
    await expectLater(client.postJson('/refused/'), throwsA(isA<Object>()));
    await pumpEventQueue();
    expect(told, ['/like/', '/comment/', '/seen/']);
  });
}
