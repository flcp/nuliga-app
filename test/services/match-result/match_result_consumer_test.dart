import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/match-result/match_result_page.dart';
import 'package:nuliga_app/pages/shared/loading_indicator.dart';
import 'package:nuliga_app/services/localization/localization_provider.dart';
import 'package:nuliga_app/services/match-result/match_result_riverpod.dart';
import 'package:nuliga_app/services/match-result/match_result_service.dart';
import 'package:nuliga_app/services/match-result/model/match_result_detail.dart';
import 'package:nuliga_app/services/matches/last-matches/model/match_result.dart';
import 'package:provider/provider.dart' show ChangeNotifierProvider;

class FakeMatchResultService extends MatchResultService {
  final calls = <String>[];
  final requests = <Completer<MatchResultDetail>>[];

  @override
  Future<MatchResultDetail> getMatchResultDetails(String resultDetailUrl) {
    calls.add(resultDetailUrl);
    final request = Completer<MatchResultDetail>();
    requests.add(request);
    return request.future;
  }
}

Widget page(String url) => ChangeNotifierProvider(
  create: (_) => LocalizationProvider(),
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MatchResultPage(
      teamName: 'Home team',
      matchResult: MatchResult(
        time: DateTime(2026, 1, 1),
        homeTeamName: 'Home team',
        opponentTeamName: 'Away team',
        location: '',
        homeTeamMatchesWon: 5,
        opponentTeamMatchesWon: 3,
        resultDetailUrl: url,
      ),
    ),
  ),
);

void main() {
  testWidgets('reuses results on rebuild and loads a changed URL', (
    tester,
  ) async {
    final service = FakeMatchResultService();
    final container = ProviderContainer(
      overrides: [matchResultServiceProvider.overrideWithValue(service)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: page('first')),
    );
    expect(find.byType(LoadingIndicator), findsOneWidget);
    expect(service.calls, ['first']);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: page('first')),
    );
    expect(service.calls, ['first']);
    service.requests[0].complete(MatchResultDetail(gameResults: []));
    await tester.pumpAndSettle();
    expect(find.text('Home team'), findsOneWidget);
    expect(find.text('Away team'), findsOneWidget);
    expect(find.text('5:3'), findsOneWidget);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: page('second')),
    );
    expect(service.calls, ['first', 'second']);
    expect(find.byType(LoadingIndicator), findsOneWidget);
    service.requests[1].complete(MatchResultDetail(gameResults: []));
    await tester.pumpAndSettle();
    expect(find.text('5:3'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });

  testWidgets('displays provider errors', (tester) async {
    final service = FakeMatchResultService();
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [matchResultServiceProvider.overrideWithValue(service)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: page('url')),
    );
    service.requests[0].completeError(StateError('failed'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load match result.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });
}
