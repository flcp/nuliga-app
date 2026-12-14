import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/matches/next-matchday/model/matchday_overview.dart';
import 'package:nuliga_app/services/matches/next-matchday/next_matchday_overview_service.dart';

class NextMatchdayQuery {
  NextMatchdayQuery(Iterable<FollowedClub> teams)
    : teams = List.unmodifiable(teams);

  final List<FollowedClub> teams;

  @override
  bool operator ==(Object other) {
    if (other is! NextMatchdayQuery || teams.length != other.teams.length) {
      return false;
    }
    for (var i = 0; i < teams.length; i++) {
      if (_teamValues(teams[i]) != _teamValues(other.teams[i])) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(teams.map(_teamValues));
}

({String name, String shortName, String rankingTableUrl, String matchesUrl})
_teamValues(FollowedClub team) => (
  name: team.name,
  shortName: team.shortName,
  rankingTableUrl: team.rankingTableUrl,
  matchesUrl: team.matchesUrl,
);

final nextMatchdayOverviewServiceProvider =
    Provider<NextMatchdayOverviewService>((ref) => NextMatchdayOverviewService());

final nextMatchdayOverviewProvider =
    FutureProvider.family<List<MatchdayOverview>, NextMatchdayQuery>((
      ref,
      query,
    ) async {
      final service = ref.watch(nextMatchdayOverviewServiceProvider);
      final result = await service.loadMatchdays(query.teams);
      if (ref.mounted) {
        final timer = Timer(const Duration(minutes: 2), ref.invalidateSelf);
        ref.onDispose(timer.cancel);
      }
      return result;
    });
