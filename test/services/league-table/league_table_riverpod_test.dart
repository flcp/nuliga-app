import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/league-table/league_table_riverpod.dart';
import 'package:nuliga_app/services/league-table/league_table_service.dart';
import 'package:nuliga_app/services/league-table/model/league_team_ranking.dart';
import 'package:nuliga_app/services/league-table/model/short_league_team_ranking.dart';

class FakeLeagueTableService extends LeagueTableService {
  final shortCalls = <LeagueTeamQuery>[];
  final rankingCalls = <String>[];
  final closestCalls = <ClosestLeagueRankingsQuery>[];
  final rankings = <LeagueTeamRanking>[];
  final shortRanking = ShortLeagueTeamRanking.empty;

  @override
  Future<ShortLeagueTeamRanking> getShortRankingForTeam(
    String leagueUrl,
    String teamName,
  ) async {
    shortCalls.add((leagueUrl: leagueUrl, teamName: teamName));
    return shortRanking;
  }

  @override
  Future<List<LeagueTeamRanking>> getLeagueTeamRankings(
    String leagueUrl,
  ) async {
    rankingCalls.add(leagueUrl);
    return rankings;
  }

  @override
  Future<List<LeagueTeamRanking>> getClosestRankingsToTeam(
    String leagueUrl,
    FollowedClub team,
  ) async {
    closestCalls.add(
      ClosestLeagueRankingsQuery(leagueUrl: leagueUrl, team: team),
    );
    return rankings;
  }
}

FollowedClub team({String name = 'team', String shortName = 'T'}) =>
    FollowedClub(
      name: name,
      shortName: shortName,
      rankingTableUrl: 'ranking',
      matchesUrl: 'matches',
    );

void main() {
  test('providers delegate and cache each method by its query', () async {
    final service = FakeLeagueTableService();
    final container = ProviderContainer(
      overrides: [leagueTableServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    const shortQuery = (leagueUrl: 'league', teamName: 'team');
    final closestQuery = ClosestLeagueRankingsQuery(
      leagueUrl: 'league',
      team: team(),
    );
    expect(
      await container.read(
        shortLeagueRankingForTeamProvider(shortQuery).future,
      ),
      same(service.shortRanking),
    );
    expect(
      await container.read(leagueTeamRankingsProvider('league').future),
      same(service.rankings),
    );
    expect(
      await container.read(
        closestLeagueRankingsToTeamProvider(closestQuery).future,
      ),
      same(service.rankings),
    );

    await container.read(shortLeagueRankingForTeamProvider(shortQuery).future);
    await container.read(leagueTeamRankingsProvider('league').future);
    await container.read(
      closestLeagueRankingsToTeamProvider(
        ClosestLeagueRankingsQuery(leagueUrl: 'league', team: team()),
      ).future,
    );
    expect(service.shortCalls, [shortQuery]);
    expect(service.rankingCalls, ['league']);
    expect(service.closestCalls, [closestQuery]);

    await container.read(
      shortLeagueRankingForTeamProvider((
        leagueUrl: 'league',
        teamName: 'other',
      )).future,
    );
    await container.read(leagueTeamRankingsProvider('other').future);
    await container.read(
      closestLeagueRankingsToTeamProvider(
        ClosestLeagueRankingsQuery(
          leagueUrl: 'league',
          team: team(shortName: 'different'),
        ),
      ).future,
    );
    expect(service.shortCalls, hasLength(2));
    expect(service.rankingCalls, ['league', 'other']);
    expect(service.closestCalls, hasLength(2));
    expect(service.closestCalls.last.team.shortName, 'different');
  });

  testWidgets('all three method caches expire after two minutes', (
    tester,
  ) async {
    final service = FakeLeagueTableService();
    final container = ProviderContainer(
      overrides: [leagueTableServiceProvider.overrideWithValue(service)],
    );
    const shortQuery = (leagueUrl: 'league', teamName: 'team');
    final closestQuery = ClosestLeagueRankingsQuery(
      leagueUrl: 'league',
      team: team(),
    );

    Future<void> readAll() async {
      await container.read(
        shortLeagueRankingForTeamProvider(shortQuery).future,
      );
      await container.read(leagueTeamRankingsProvider('league').future);
      await container.read(
        closestLeagueRankingsToTeamProvider(closestQuery).future,
      );
    }

    await readAll();
    await tester.pump(const Duration(minutes: 1, seconds: 59));
    await readAll();
    expect(service.shortCalls, hasLength(1));
    expect(service.rankingCalls, hasLength(1));
    expect(service.closestCalls, hasLength(1));
    await tester.pump(const Duration(seconds: 1));
    await readAll();
    expect(service.shortCalls, hasLength(2));
    expect(service.rankingCalls, hasLength(2));
    expect(service.closestCalls, hasLength(2));
    container.dispose();
  });
}
