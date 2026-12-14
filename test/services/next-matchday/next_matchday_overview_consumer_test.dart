import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/next-matchday/next_matchday_overview_page.dart';
import 'package:nuliga_app/services/followed-teams/followed_teams_provider.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/localization/localization_provider.dart';
import 'package:nuliga_app/services/matches/next-matchday/model/matchday_overview.dart';
import 'package:nuliga_app/services/matches/next-matchday/model/merged_team_match.dart';
import 'package:nuliga_app/services/matches/next-matchday/next_matchday_overview_riverpod.dart';
import 'package:nuliga_app/services/matches/next-matchday/next_matchday_overview_service.dart';
import 'package:nuliga_app/services/matches/next-matches/model/future_match.dart';
import 'package:nuliga_app/services/shared/date.dart';
import 'package:provider/provider.dart' as legacy;

class FakeFollowedTeams extends FollowedTeamsProvider {
  FakeFollowedTeams(this.teams);

  List<FollowedClub> teams;

  @override
  List<FollowedClub> get followedTeams => teams;

  void update(List<FollowedClub> value) {
    teams = value;
    notifyListeners();
  }
}

class FakeMatchdayService extends NextMatchdayOverviewService {
  final calls = <NextMatchdayQuery>[];
  final requests = <Completer<List<MatchdayOverview>>>[];

  @override
  Future<List<MatchdayOverview>> loadMatchdays(List<FollowedClub> teams) {
    calls.add(NextMatchdayQuery(teams));
    final request = Completer<List<MatchdayOverview>>();
    requests.add(request);
    return request.future;
  }
}

FollowedClub team(String name) => FollowedClub(
  name: name,
  shortName: name,
  rankingTableUrl: '',
  matchesUrl: name,
);

MatchdayOverview day(DateTime date, FollowedClub team, String opponent) =>
    MatchdayOverview(
      date: date,
      matches: [
        MergedTeamMatch(
          scheduled: FutureMatch(
            time: date,
            homeTeam: team.name,
            opponentTeam: opponent,
          ),
          result: null,
          team: team,
        ),
      ],
    );

Widget page(FakeFollowedTeams teams) => legacy.MultiProvider(
  providers: [
    legacy.ChangeNotifierProvider<FollowedTeamsProvider>.value(value: teams),
    legacy.ChangeNotifierProvider<LocalizationProvider>(
      create: (_) => LocalizationProvider(),
    ),
  ],
  child: const MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: NextMatchdayOverviewPage()),
  ),
);

void main() {
  testWidgets('selects and navigates days, handles refresh and team changes', (
    tester,
  ) async {
    final service = FakeMatchdayService();
    final container = ProviderContainer(
      overrides: [
        nextMatchdayOverviewServiceProvider.overrideWithValue(service),
      ],
    );
    final firstTeam = team('First team');
    final followed = FakeFollowedTeams([firstTeam]);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 12);
    final days = [
      day(today.subtract(const Duration(days: 7)), firstTeam, 'Past opponent'),
      day(today, firstTeam, 'Today opponent'),
      day(today.add(const Duration(days: 7)), firstTeam, 'Future opponent'),
    ];

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: page(followed)),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(service.calls, hasLength(1));
    service.requests[0].complete(days);
    await tester.pumpAndSettle();
    expect(find.text('Today opponent'), findsOneWidget);

    followed.update([team('First team')]);
    await tester.pump();
    expect(service.calls, hasLength(1));
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('Future opponent'), findsOneWidget);
    await tester.tap(
      find.text(
        Date(locale: 'de').getLongDateWithFullMonthWithoutYear(days[2].date),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Today opponent'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();

    container.invalidate(nextMatchdayOverviewProvider(service.calls[0]));
    await tester.pump();
    expect(service.calls, hasLength(2));
    service.requests[1].complete(days.skip(1).toList());
    await tester.pumpAndSettle();
    expect(find.text('Future opponent'), findsOneWidget);

    container.invalidate(nextMatchdayOverviewProvider(service.calls[0]));
    await tester.pump();
    expect(service.calls, hasLength(3));
    service.requests[2].complete([days[1]]);
    await tester.pumpAndSettle();
    expect(find.text('Today opponent'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final secondTeam = team('Second team');
    followed.update([secondTeam]);
    await tester.pump();
    expect(service.calls.last.teams.single.name, 'Second team');
    service.requests[3].complete([
      day(today.subtract(const Duration(days: 7)), secondTeam, 'Old opponent'),
      day(today, secondTeam, 'New opponent'),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('New opponent'), findsOneWidget);
    expect(find.text('Second team'), findsNWidgets(2));

    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    followed.dispose();
  });

  testWidgets('shows errors and empty results separately', (tester) async {
    final service = FakeMatchdayService();
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        nextMatchdayOverviewServiceProvider.overrideWithValue(service),
      ],
    );
    final followed = FakeFollowedTeams([team('First team')]);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: page(followed)),
    );
    service.requests[0].completeError(StateError('failed'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load matchdays.'), findsOneWidget);

    followed.update([team('Second team')]);
    await tester.pump();
    service.requests[1].complete([]);
    await tester.pumpAndSettle();
    expect(
      find.text('Nothing to display. Try refreshing or another URL'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    followed.dispose();
  });
}
