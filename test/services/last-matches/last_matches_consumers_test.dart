import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/dashboard/last-matches/last_matches.dart';
import 'package:nuliga_app/pages/team-details/last-matches/last_matches_details_list.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/localization/localization_provider.dart';
import 'package:nuliga_app/services/matches/last-matches/last_matches_riverpod.dart';
import 'package:nuliga_app/services/matches/last-matches/model/match_result.dart';
import 'package:provider/provider.dart' show ChangeNotifierProvider;

MatchResult match(String opponent) => MatchResult(
  time: DateTime(2026, 1, 1, 12),
  homeTeamName: 'Team',
  opponentTeamName: opponent,
  location: '',
  homeTeamMatchesWon: 5,
  opponentTeamMatchesWon: 3,
  resultDetailUrl: '',
);

Widget views(String url) => ChangeNotifierProvider(
  create: (_) => LocalizationProvider(),
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Column(
        children: [
          LastMatches(
            team: FollowedClub(
              name: 'Team',
              shortName: 'T',
              rankingTableUrl: '',
              matchesUrl: url,
            ),
          ),
          Expanded(
            child: LastMatchesDetailsList(
              matchOverviewUrl: url,
              teamName: 'Team',
            ),
          ),
        ],
      ),
    ),
  ),
);

void main() {
  testWidgets('views share data, refresh together, and follow query changes', (
    tester,
  ) async {
    final calls = <String>[];
    final requests = <Completer<List<MatchResult>>>[];
    final container = ProviderContainer(
      overrides: [
        lastMatchesLoaderProvider.overrideWithValue((url, team) {
          calls.add('$url:$team');
          final request = Completer<List<MatchResult>>();
          requests.add(request);
          return request.future;
        }),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: views('first')),
    );
    expect(calls, ['first:Team']);
    expect(find.text('Loading'), findsOneWidget);

    requests[0].complete([match('First opponent')]);
    await tester.pumpAndSettle();
    expect(find.text('First opponent'), findsNWidgets(2));

    await tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pump();
    expect(calls, ['first:Team', 'first:Team']);
    requests[1].complete([match('Refreshed opponent')]);
    await tester.pumpAndSettle();
    expect(find.text('Refreshed opponent'), findsNWidgets(2));
    expect(find.text('First opponent'), findsNothing);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: views('second')),
    );
    expect(calls, ['first:Team', 'first:Team', 'second:Team']);
    requests[2].complete([match('New opponent')]);
    await tester.pumpAndSettle();
    expect(find.text('New opponent'), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });

  testWidgets('errors are visible and the details view can refresh', (
    tester,
  ) async {
    var calls = 0;
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        lastMatchesLoaderProvider.overrideWithValue((url, team) async {
          calls++;
          if (calls == 1) throw StateError('failed');
          return [match('Recovered opponent')];
        }),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: views('url')),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Could not load recent matches. Try refreshing.'),
      findsNWidgets(2),
    );
    await tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('Recovered opponent'), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });
}
