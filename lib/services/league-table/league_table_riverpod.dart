import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/league-table/league_table_service.dart';
import 'package:nuliga_app/services/league-table/model/league_team_ranking.dart';
import 'package:nuliga_app/services/league-table/model/short_league_team_ranking.dart';

typedef LeagueTeamQuery = ({String leagueUrl, String teamName});

class ClosestLeagueRankingsQuery {
  const ClosestLeagueRankingsQuery({required this.leagueUrl, required this.team});

  final String leagueUrl;
  final FollowedClub team;

  @override
  bool operator ==(Object other) =>
      other is ClosestLeagueRankingsQuery &&
      leagueUrl == other.leagueUrl &&
      team.name == other.team.name &&
      team.shortName == other.team.shortName &&
      team.rankingTableUrl == other.team.rankingTableUrl &&
      team.matchesUrl == other.team.matchesUrl;

  @override
  int get hashCode => Object.hash(
    leagueUrl,
    team.name,
    team.shortName,
    team.rankingTableUrl,
    team.matchesUrl,
  );
}

final leagueTableServiceProvider = Provider<LeagueTableService>(
  (ref) => LeagueTableService(),
);

final shortLeagueRankingForTeamProvider =
    FutureProvider.family<ShortLeagueTeamRanking, LeagueTeamQuery>((ref, query) {
      final service = ref.watch(leagueTableServiceProvider);
      return _expireAfterTwoMinutes(
        ref,
        service.getShortRankingForTeam(query.leagueUrl, query.teamName),
      );
    });

final leagueTeamRankingsProvider =
    FutureProvider.family<List<LeagueTeamRanking>, String>((ref, leagueUrl) {
      final service = ref.watch(leagueTableServiceProvider);
      return _expireAfterTwoMinutes(
        ref,
        service.getLeagueTeamRankings(leagueUrl),
      );
    });

final closestLeagueRankingsToTeamProvider =
    FutureProvider.family<List<LeagueTeamRanking>, ClosestLeagueRankingsQuery>((
      ref,
      query,
    ) {
      final service = ref.watch(leagueTableServiceProvider);
      return _expireAfterTwoMinutes(
        ref,
        service.getClosestRankingsToTeam(query.leagueUrl, query.team),
      );
    });

Future<T> _expireAfterTwoMinutes<T>(Ref ref, Future<T> request) async {
  final result = await request;
  if (ref.mounted) {
    final timer = Timer(const Duration(minutes: 2), ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }
  return result;
}
