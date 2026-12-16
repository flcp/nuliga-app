import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/services/league-table/model/league_team_ranking.dart';
import 'package:nuliga_app/services/settings/settings_service.dart';
import 'package:nuliga_app/services/shared/model/validation_result.dart';

final settingsServiceProvider = Provider<SettingsService>(
  (ref) => SettingsService(),
);

final rankingTableUrlValidationProvider =
    FutureProvider.family<ValidationResult, String>((ref, url) {
      final service = ref.watch(settingsServiceProvider);
      return service.validateRankingTableUrl(url);
    });

final settingsTeamRankingsProvider =
    FutureProvider.family<List<LeagueTeamRanking>, String>((ref, url) {
      final service = ref.watch(settingsServiceProvider);
      return service.fetchTeamRankings(url);
    });

final matchupsUrlFromRankingProvider = FutureProvider.family<String, String>((
  ref,
  rankingUrl,
) {
  final service = ref.watch(settingsServiceProvider);
  return service.getMatchupsUrlFromRankingUrl(rankingUrl);
});

final matchupsUrlValidationProvider = FutureProvider.family<ValidationResult, String>((
  ref,
  url,
) {
  final service = ref.watch(settingsServiceProvider);
  return service.validateMatchupsUrl(url);
});

final shortNameValidationProvider =
    Provider.autoDispose.family<ValidationResult, String>((ref, shortName) {
      return ref.watch(settingsServiceProvider).validateShortName(shortName);
    });

final teamValidationProvider =
    Provider.autoDispose.family<ValidationResult, String>((ref, teamName) {
      return ref.watch(settingsServiceProvider).validateTeam(teamName);
    });

