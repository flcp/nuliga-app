import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/settings/club_edit_dialog_step_final_check.dart';
import 'package:nuliga_app/pages/settings/club_edit_dialog_step_league_url.dart';
import 'package:nuliga_app/pages/settings/club_edit_dialog_step_matchups_url.dart';
import 'package:nuliga_app/pages/settings/club_edit_dialog_step_team_name.dart';
import 'package:nuliga_app/pages/settings/club_edit_dialog_step_team_short_name.dart';
import 'package:nuliga_app/services/league-table/model/league_team_ranking.dart';
import 'package:nuliga_app/services/settings/settings_riverpod.dart';
import 'package:nuliga_app/services/settings/settings_service.dart';
import 'package:nuliga_app/services/shared/model/validation_result.dart';

class FakeSettingsService extends SettingsService {
  final rankingCalls = <String>[];
  final matchesCalls = <String>[];
  final teamCalls = <String>[];
  final generationCalls = <String>[];
  final rankingRequests = <Completer<ValidationResult>>[];
  final matchesRequests = <Completer<ValidationResult>>[];
  final teamRequests = <Completer<List<LeagueTeamRanking>>>[];
  final generationRequests = <Completer<String>>[];

  @override
  Future<ValidationResult> validateRankingTableUrl(String url) {
    rankingCalls.add(url);
    final request = Completer<ValidationResult>();
    rankingRequests.add(request);
    return request.future;
  }

  @override
  Future<ValidationResult> validateMatchupsUrl(String url) {
    matchesCalls.add(url);
    final request = Completer<ValidationResult>();
    matchesRequests.add(request);
    return request.future;
  }

  @override
  Future<List<LeagueTeamRanking>> fetchTeamRankings(String url) {
    teamCalls.add(url);
    final request = Completer<List<LeagueTeamRanking>>();
    teamRequests.add(request);
    return request.future;
  }

  @override
  Future<String> getMatchupsUrlFromRankingUrl(String url) {
    generationCalls.add(url);
    final request = Completer<String>();
    generationRequests.add(request);
    return request.future;
  }
}

LeagueTeamRanking ranking(String name) => LeagueTeamRanking(
  rank: 1,
  teamName: name,
  teamUrl: '',
  totalMatches: 0,
  wins: 0,
  draws: 0,
  losses: 0,
  leaguePointsWon: 0,
  gamesWon: 0,
  gamesLost: 0,
  setsWon: 0,
  setsLost: 0,
);

Widget page(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  testWidgets('URL validation is shared with review and remains debounced', (
    tester,
  ) async {
    final service = FakeSettingsService();
    final container = ProviderContainer(
      overrides: [settingsServiceProvider.overrideWithValue(service)],
    );
    var changed = '';
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: page(
          Column(
            children: [
              ClubEditDialogStepLeagueUrl(
                initialValue: 'ranking',
                onUrlChanged: (value) => changed = value,
              ),
              const ClubEditDialogStepFinalCheck(
                rankingUrl: 'ranking',
                matchesUrl: 'matches',
                selectedTeamName: 'team',
                shortName: 'T',
              ),
            ],
          ),
        ),
      ),
    );
    expect(service.rankingCalls, ['ranking']);
    expect(service.matchesCalls, ['matches']);
    service.rankingRequests[0].complete(ValidationResult.valid);
    service.matchesRequests[0].complete(ValidationResult.valid);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check), findsNWidgets(4));

    await tester.enterText(find.byType(TextField), 'new ranking');
    expect(changed, 'new ranking');
    await tester.pump(const Duration(milliseconds: 999));
    expect(service.rankingCalls, ['ranking']);
    await tester.pump(const Duration(milliseconds: 1));
    expect(service.rankingCalls, ['ranking', 'new ranking']);
    service.rankingRequests[1].complete(ValidationResult.invalid);
    await tester.pumpAndSettle();
    expect(find.text('Invalid URL'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });

  testWidgets('URL generation preserves edits made during the request', (
    tester,
  ) async {
    final service = FakeSettingsService();
    final container = ProviderContainer(
      overrides: [settingsServiceProvider.overrideWithValue(service)],
    );
    var changed = '';
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: page(
          ClubEditDialogStepMatchupsUrl(
            initialValue: '',
            rankingUrl: 'ranking',
            onMatchupsUrlChanged: (value) => changed = value,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Generate from League URL'));
    await tester.pump();
    expect(service.generationCalls, ['ranking']);
    await tester.enterText(find.byType(TextField), 'manual');
    service.generationRequests[0].complete('generated');
    await tester.pump();
    expect(changed, 'manual');
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'manual',
    );

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('Generate from League URL'));
    await tester.pumpAndSettle();
    expect(changed, 'generated');
    expect(service.generationCalls, ['ranking']);
    await tester.pump(const Duration(seconds: 1));
    expect(service.matchesCalls, ['generated']);
    service.matchesRequests[0].complete(ValidationResult.valid);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Generate from League URL'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Overwrite'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(changed, 'generated');
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });

  testWidgets(
    'team selection survives provider refresh and URL changes reload',
    (tester) async {
      final service = FakeSettingsService();
      final container = ProviderContainer(
        overrides: [settingsServiceProvider.overrideWithValue(service)],
      );
      var selected = '';
      Widget teamPage(String url) => page(
        ClubEditDialogStepTeamName(
          initialValue: '',
          rankingUrl: url,
          onTeamNameChanged: (value) => selected = value,
        ),
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: teamPage('first'),
        ),
      );
      service.teamRequests[0].complete([ranking('Alpha'), ranking('Beta')]);
      await tester.pumpAndSettle();
      expect(selected, 'Alpha');
      await tester.tap(find.byType(DropdownMenu<LeagueTeamRanking>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beta').last);
      await tester.pumpAndSettle();
      expect(selected, 'Beta');

      container.invalidate(settingsTeamRankingsProvider('first'));
      await tester.pump();
      service.teamRequests[1].complete([ranking('Alpha'), ranking('Beta')]);
      await tester.pumpAndSettle();
      expect(selected, 'Beta');
      expect(
        tester
            .widget<DropdownMenu<LeagueTeamRanking>>(
              find.byType(DropdownMenu<LeagueTeamRanking>),
            )
            .initialSelection
            ?.teamName,
        'Beta',
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: teamPage('second'),
        ),
      );
      expect(service.teamCalls, ['first', 'first', 'second']);
      service.teamRequests[2].complete([ranking('Gamma')]);
      await tester.pumpAndSettle();
      expect(selected, 'Gamma');
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
    },
  );

  testWidgets('settings errors are visible and short names still validate', (
    tester,
  ) async {
    final service = FakeSettingsService();
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [settingsServiceProvider.overrideWithValue(service)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: page(
          Column(
            children: [
              ClubEditDialogStepLeagueUrl(
                initialValue: 'error',
                onUrlChanged: (_) {},
              ),
              ClubEditDialogStepShortName(
                initialValue: '',
                onShortNameChanged: (_) {},
              ),
              const ClubEditDialogStepFinalCheck(
                rankingUrl: 'error',
                matchesUrl: 'matches',
                selectedTeamName: '',
                shortName: '',
              ),
            ],
          ),
        ),
      ),
    );
    service.rankingRequests[0].completeError(StateError('failed'));
    service.matchesRequests[0].complete(ValidationResult.valid);
    await tester.pumpAndSettle();
    expect(find.text('Could not validate this URL.'), findsOneWidget);
    expect(find.byTooltip('Could not validate this URL.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '12345678');
    await tester.pump();
    expect(
      find.text('Abbreviation may be maximum 7 characters long'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });

  testWidgets('review displays errors for both URL validations', (
    tester,
  ) async {
    final service = FakeSettingsService();
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [settingsServiceProvider.overrideWithValue(service)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: page(
          const ClubEditDialogStepFinalCheck(
            rankingUrl: 'ranking',
            matchesUrl: 'matches',
            selectedTeamName: 'team',
            shortName: 'T',
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.help), findsNWidgets(2));
    service.rankingRequests[0].completeError(StateError('ranking failed'));
    service.matchesRequests[0].completeError(StateError('matches failed'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.error_outline), findsNWidgets(2));
    expect(find.byTooltip('Could not validate this URL.'), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });

  testWidgets('validation list item displays an error result', (tester) async {
    await tester.pumpWidget(
      page(
        const ValidationListItem(
          title: 'URL',
          value: 'example',
          isValid: ValidationResult.error,
        ),
      ),
    );
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.byTooltip('Could not validate this URL.'), findsOneWidget);
  });

  testWidgets('generation and team-loading errors are visible', (tester) async {
    final service = FakeSettingsService();
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [settingsServiceProvider.overrideWithValue(service)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: page(
          ClubEditDialogStepMatchupsUrl(
            initialValue: '',
            rankingUrl: 'ranking',
            onMatchupsUrlChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('Generate from League URL'));
    await tester.pump();
    service.generationRequests[0].completeError(StateError('failed'));
    await tester.pumpAndSettle();
    expect(find.text('Could not generate the match plan URL.'), findsOneWidget);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNotNull,
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: page(
          ClubEditDialogStepTeamName(
            initialValue: '',
            rankingUrl: 'ranking',
            onTeamNameChanged: (_) {},
          ),
        ),
      ),
    );
    service.teamRequests[0].completeError(StateError('failed'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load teams.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
  });
}
