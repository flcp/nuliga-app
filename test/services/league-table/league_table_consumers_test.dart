import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/dashboard/league-info/league_info.dart';
import 'package:nuliga_app/pages/dashboard/league-info/league_overview_cards.dart';
import 'package:nuliga_app/pages/team-details/league-table/league_table_details_ranking_list.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/league-table/league_table_riverpod.dart';
import 'package:nuliga_app/services/league-table/league_table_service.dart';
import 'package:nuliga_app/services/league-table/model/league_team_ranking.dart';
import 'package:nuliga_app/services/league-table/model/short_league_team_ranking.dart';

class FakeLeagueTableService extends LeagueTableService {
  final shortQueries = <LeagueTeamQuery>[];
  final rankingQueries = <String>[];
  final shortRequests = <Completer<ShortLeagueTeamRanking>>[];
  final rankingRequests = <Completer<List<LeagueTeamRanking>>>[];

  @override
  Future<ShortLeagueTeamRanking> getShortRankingForTeam(
    String leagueUrl,
    String teamName,
  ) {
    shortQueries.add((leagueUrl: leagueUrl, teamName: teamName));
    final request = Completer<ShortLeagueTeamRanking>();
    shortRequests.add(request);
    return request.future;
  }

  @override
  Future<List<LeagueTeamRanking>> getLeagueTeamRankings(String leagueUrl) {
    rankingQueries.add(leagueUrl);
    final request = Completer<List<LeagueTeamRanking>>();
    rankingRequests.add(request);
    return request.future;
  }
}

ShortLeagueTeamRanking shortRanking(String league) => ShortLeagueTeamRanking(
  rank: 2,
  wins: 3,
  playedMatches: 4,
  teamName: 'Team',
  teamUrl: '',
  totalTeams: 6,
  leagueName: league,
);

LeagueTeamRanking ranking(String name) => LeagueTeamRanking(
  rank: 1,
  teamName: name,
  teamUrl: '',
  totalMatches: 4,
  wins: 3,
  draws: 0,
  losses: 1,
  leaguePointsWon: 6,
  gamesWon: 0,
  gamesLost: 0,
  setsWon: 0,
  setsLost: 0,
);

Widget views(String url, {String teamName = 'Team'}) {
  final team = FollowedClub(
    name: teamName,
    shortName: 'T',
    rankingTableUrl: url,
    matchesUrl: '',
  );
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Column(
        children: [
          LeagueInfo(team: team),
          LeagueOverviewCards(team: team),
          Expanded(
            child: LeagueTableDetailsRankingList(
              url: url,
              teamName: teamName,
              matchOverviewUrl: '',
            ),
          ),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('views share rankings, refresh, and follow changed queries', (
    tester,
  ) async {
    final service = FakeLeagueTableService();
    final container = ProviderContainer(
      overrides: [leagueTableServiceProvider.overrideWithValue(service)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: views('first')),
    );
    expect(service.shortQueries, [(leagueUrl: 'first', teamName: 'Team')]);
    expect(service.rankingQueries, ['first']);
    service.shortRequests[0].complete(shortRanking('First league'));
    service.rankingRequests[0].complete([ranking('First standing')]);
    await tester.pumpAndSettle();
    expect(find.text('First league'), findsOneWidget);
    expect(find.text('First standing'), findsOneWidget);
    expect(find.text('2.'), findsOneWidget);

    await tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pump();
    expect(service.shortQueries, hasLength(2));
    expect(service.rankingQueries, ['first', 'first']);
    service.shortRequests[1].complete(shortRanking('Refreshed league'));
    service.rankingRequests[1].complete([ranking('Refreshed standing')]);
    await tester.pumpAndSettle();
    expect(find.text('Refreshed league'), findsOneWidget);
    expect(find.text('Refreshed standing'), findsOneWidget);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: views('second', teamName: 'Other team'),
      ),
    );
    expect(service.shortQueries.last, (
      leagueUrl: 'second',
      teamName: 'Other team',
    ));
    expect(service.rankingQueries.last, 'second');
    service.shortRequests[2].complete(shortRanking('Second league'));
    service.rankingRequests[2].complete([ranking('Second standing')]);
    await tester.pumpAndSettle();
    expect(find.text('Second league'), findsOneWidget);
    expect(find.text('Second standing'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });

  testWidgets('errors are visible and standings can be refreshed', (
    tester,
  ) async {
    final service = FakeLeagueTableService();
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [leagueTableServiceProvider.overrideWithValue(service)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: views('league')),
    );
    service.shortRequests[0].completeError(StateError('short ranking failed'));
    service.rankingRequests[0].completeError(StateError('rankings failed'));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not load league standings. Try refreshing.'),
      findsNWidgets(3),
    );
    final list = tester.widget<ListView>(find.byType(ListView));
    expect(list.physics, isA<AlwaysScrollableScrollPhysics>());
    await tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pump();
    service.shortRequests[1].complete(shortRanking('Recovered league'));
    service.rankingRequests[1].complete([ranking('Recovered standing')]);
    await tester.pumpAndSettle();
    expect(find.text('Recovered league'), findsOneWidget);
    expect(find.text('Recovered standing'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });
}
