import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuliga_app/services/league-table/model/league_team_ranking.dart';
import 'package:nuliga_app/services/settings/settings_riverpod.dart';
import 'package:nuliga_app/services/settings/settings_service.dart';
import 'package:nuliga_app/services/shared/model/validation_result.dart';

class FakeSettingsService extends SettingsService {
  final calls = <String>[];
  final rankings = <LeagueTeamRanking>[LeagueTeamRanking.empty];

  @override
  Future<ValidationResult> validateRankingTableUrl(String url) async {
    calls.add('ranking:$url');
    if (url == 'error') throw StateError('failed');
    return ValidationResult.valid;
  }

  @override
  Future<List<LeagueTeamRanking>> fetchTeamRankings(String url) async {
    calls.add('teams:$url');
    return rankings;
  }

  @override
  Future<String> getMatchupsUrlFromRankingUrl(String rankingUrl) async {
    calls.add('matchups:$rankingUrl');
    return 'derived:$rankingUrl';
  }

  @override
  Future<ValidationResult> validateMatchupsUrl(String matchupsUrl) async {
    calls.add('validate-matchups:$matchupsUrl');
    return ValidationResult.invalid;
  }

  @override
  ValidationResult validateShortName(String shortName) {
    calls.add('short:$shortName');
    return super.validateShortName(shortName);
  }

  @override
  ValidationResult validateTeam(String selectedTeamName) {
    calls.add('team:$selectedTeamName');
    return super.validateTeam(selectedTeamName);
  }
}

void main() {
  test('delegates and caches each asynchronous operation by URL', () async {
    final service = FakeSettingsService();
    final container = ProviderContainer(
      overrides: [settingsServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    Future<void> check(String url) async {
      expect(
        await container.read(rankingTableUrlValidationProvider(url).future),
        ValidationResult.valid,
      );
      expect(
        await container.read(settingsTeamRankingsProvider(url).future),
        same(service.rankings),
      );
      expect(
        await container.read(matchupsUrlFromRankingProvider(url).future),
        'derived:$url',
      );
      expect(
        await container.read(matchupsUrlValidationProvider(url).future),
        ValidationResult.invalid,
      );
    }

    await check('first');
    await check('first');
    await check('second');
    expect(service.calls, [
      'ranking:first',
      'teams:first',
      'matchups:first',
      'validate-matchups:first',
      'ranking:second',
      'teams:second',
      'matchups:second',
      'validate-matchups:second',
    ]);
  });

  test('delegates synchronous validation and preserves empty inputs', () async {
    final service = FakeSettingsService();
    final container = ProviderContainer(
      overrides: [settingsServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);
    expect(
      container.read(shortNameValidationProvider('')),
      ValidationResult.invalid,
    );
    expect(
      container.read(shortNameValidationProvider('1234567')),
      ValidationResult.valid,
    );
    expect(
      container.read(shortNameValidationProvider('12345678')),
      ValidationResult.invalid,
    );
    expect(
      container.read(teamValidationProvider('')),
      ValidationResult.invalid,
    );
    expect(
      container.read(teamValidationProvider('team')),
      ValidationResult.valid,
    );
    expect(service.calls, [
      'short:',
      'short:1234567',
      'short:12345678',
      'team:',
      'team:team',
    ]);

    final real = ProviderContainer();
    addTearDown(real.dispose);
    expect(
      await real.read(rankingTableUrlValidationProvider('').future),
      ValidationResult.invalid,
    );
    expect(await real.read(settingsTeamRankingsProvider('').future), isEmpty);
    expect(await real.read(matchupsUrlFromRankingProvider('').future), '');
    expect(
      await real.read(matchupsUrlValidationProvider('').future),
      ValidationResult.invalid,
    );
  });

  test('propagates asynchronous validation errors', () async {
    final service = FakeSettingsService();
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [settingsServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);
    await expectLater(
      container.read(rankingTableUrlValidationProvider('error').future),
      throwsStateError,
    );
  });

  testWidgets('asynchronous results stay cached until invalidated', (
    tester,
  ) async {
    final service = FakeSettingsService();
    final container = ProviderContainer(
      overrides: [settingsServiceProvider.overrideWithValue(service)],
    );

    Future<void> readAll() async {
      await container.read(rankingTableUrlValidationProvider('url').future);
      await container.read(settingsTeamRankingsProvider('url').future);
      await container.read(matchupsUrlFromRankingProvider('url').future);
      await container.read(matchupsUrlValidationProvider('url').future);
    }

    await readAll();
    await tester.pump(const Duration(minutes: 3));
    await readAll();
    expect(service.calls, hasLength(4));
    container.invalidate(rankingTableUrlValidationProvider('url'));
    container.invalidate(settingsTeamRankingsProvider('url'));
    container.invalidate(matchupsUrlFromRankingProvider('url'));
    container.invalidate(matchupsUrlValidationProvider('url'));
    await readAll();
    expect(service.calls, hasLength(8));
    container.dispose();
  });
}
