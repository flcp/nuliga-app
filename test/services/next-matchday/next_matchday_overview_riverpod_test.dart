import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/matches/next-matchday/model/matchday_overview.dart';
import 'package:nuliga_app/services/matches/next-matchday/next_matchday_overview_riverpod.dart';
import 'package:nuliga_app/services/matches/next-matchday/next_matchday_overview_service.dart';

class FakeNextMatchdayOverviewService extends NextMatchdayOverviewService {
  final calls = <List<FollowedClub>>[];
  final requests = <Completer<List<MatchdayOverview>>>[];

  @override
  Future<List<MatchdayOverview>> loadMatchdays(List<FollowedClub> teams) {
    calls.add(teams);
    final request = Completer<List<MatchdayOverview>>();
    requests.add(request);
    return request.future;
  }
}

FollowedClub team(String name, {String rankingUrl = 'ranking'}) => FollowedClub(
  name: name,
  shortName: name,
  rankingTableUrl: rankingUrl,
  matchesUrl: 'matches',
);

void main() {
  test('shares equal queries and snapshots the team list', () async {
    final service = FakeNextMatchdayOverviewService();
    final container = ProviderContainer(
      overrides: [
        nextMatchdayOverviewServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);

    final teams = [team('one'), team('two')];
    final query = NextMatchdayQuery(teams);
    final first = container.read(nextMatchdayOverviewProvider(query).future);
    final repeated = container.read(
      nextMatchdayOverviewProvider(
        NextMatchdayQuery([team('one'), team('two')]),
      ).future,
    );
    teams.clear();
    expect(query.teams.map((team) => team.name), ['one', 'two']);
    expect(() => query.teams.clear(), throwsUnsupportedError);
    expect(service.calls, hasLength(1));
    expect(service.calls.single.map((team) => team.name), ['one', 'two']);
    final result = <MatchdayOverview>[];
    service.requests[0].complete(result);
    expect(await first, same(result));
    expect(await repeated, same(result));

    final reordered = container.read(
      nextMatchdayOverviewProvider(
        NextMatchdayQuery([team('two'), team('one')]),
      ).future,
    );
    final changed = container.read(
      nextMatchdayOverviewProvider(
        NextMatchdayQuery([team('one', rankingUrl: 'different'), team('two')]),
      ).future,
    );
    final empty = container.read(
      nextMatchdayOverviewProvider(NextMatchdayQuery([])).future,
    );
    expect(service.calls, hasLength(4));
    for (final request in service.requests.skip(1)) {
      request.complete(result);
    }
    await Future.wait([reordered, changed, empty]);
    expect(
      await container.read(nextMatchdayOverviewProvider(query).future),
      same(result),
    );
    expect(service.calls, hasLength(4));
  });

  test('propagates service errors and supports invalidation', () async {
    final service = FakeNextMatchdayOverviewService();
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        nextMatchdayOverviewServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);
    final query = NextMatchdayQuery([team('one')]);
    final request = container.read(nextMatchdayOverviewProvider(query).future);
    final error = expectLater(request, throwsStateError);
    service.requests[0].completeError(StateError('failed'));
    await error;
    container.invalidate(nextMatchdayOverviewProvider(query));
    final retry = container.read(nextMatchdayOverviewProvider(query).future);
    service.requests[1].complete([]);
    expect(await retry, isEmpty);
    expect(service.calls, hasLength(2));
  });

  testWidgets('expires successful results after two minutes', (tester) async {
    final service = FakeNextMatchdayOverviewService();
    final container = ProviderContainer(
      overrides: [
        nextMatchdayOverviewServiceProvider.overrideWithValue(service),
      ],
    );
    final query = NextMatchdayQuery([team('one')]);
    final request = container.read(nextMatchdayOverviewProvider(query).future);
    service.requests[0].complete([]);
    await request;
    await tester.pump(const Duration(minutes: 1, seconds: 59));
    await container.read(nextMatchdayOverviewProvider(query).future);
    expect(service.calls, hasLength(1));
    await tester.pump(const Duration(seconds: 1));
    final refreshed = container.read(
      nextMatchdayOverviewProvider(query).future,
    );
    expect(service.calls, hasLength(2));
    service.requests[1].complete([]);
    await refreshed;
    container.dispose();
  });
}
