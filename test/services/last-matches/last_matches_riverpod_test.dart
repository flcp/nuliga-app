import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/services/matches/last-matches/last_matches_riverpod.dart';
import 'package:nuliga_app/services/matches/last-matches/model/match_result.dart';

void main() {
  test(
    'shares requests for equal queries and separates different queries',
    () async {
      final calls = <LastMatchesQuery>[];
      final pending = Completer<List<MatchResult>>();
      final container = ProviderContainer(
        overrides: [
          lastMatchesLoaderProvider.overrideWithValue((url, team) {
            calls.add((matchesUrl: url, teamName: team));
            return pending.future;
          }),
        ],
      );
      addTearDown(container.dispose);

      const query = (matchesUrl: 'url', teamName: 'team');
      final first = container.read(lastMatchesForTeamProvider(query).future);
      final repeated = container.read(
        lastMatchesForTeamProvider((
          matchesUrl: 'url',
          teamName: 'team',
        )).future,
      );
      final otherTeam = container.read(
        lastMatchesForTeamProvider((
          matchesUrl: 'url',
          teamName: 'other',
        )).future,
      );
      final otherUrl = container.read(
        lastMatchesForTeamProvider((
          matchesUrl: 'other',
          teamName: 'team',
        )).future,
      );

      expect(calls, [
        query,
        (matchesUrl: 'url', teamName: 'other'),
        (matchesUrl: 'other', teamName: 'team'),
      ]);
      final results = <MatchResult>[];
      pending.complete(results);
      expect(await first, same(results));
      expect(await repeated, same(results));
      expect(await otherTeam, same(results));
      expect(await otherUrl, same(results));
      expect(
        await container.read(lastMatchesForTeamProvider(query).future),
        same(results),
      );
      expect(calls, hasLength(3));
    },
  );

  testWidgets('expires successful results after two minutes', (tester) async {
    var calls = 0;
    final container = ProviderContainer(
      overrides: [
        lastMatchesLoaderProvider.overrideWithValue((url, team) async {
          calls++;
          return <MatchResult>[];
        }),
      ],
    );
    const query = (matchesUrl: 'url', teamName: 'team');

    await container.read(lastMatchesForTeamProvider(query).future);
    await tester.pump(const Duration(minutes: 1, seconds: 59));
    await container.read(lastMatchesForTeamProvider(query).future);
    expect(calls, 1);

    await tester.pump(const Duration(seconds: 1));
    await container.read(lastMatchesForTeamProvider(query).future);
    expect(calls, 2);
    container.dispose();
  });
}
