import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/services/matches/last-matches/last_matches_service.dart';
import 'package:nuliga_app/services/matches/last-matches/model/match_result.dart';

typedef LastMatchesQuery = ({String matchesUrl, String teamName});
typedef LastMatchesLoader =
    Future<List<MatchResult>> Function(String matchesUrl, String teamName);

final lastMatchesLoaderProvider = Provider<LastMatchesLoader>(
  (ref) => LastMatchesService.getLastMatchesForTeam,
);

final lastMatchesForTeamProvider =
    FutureProvider.family<List<MatchResult>, LastMatchesQuery>((
      ref,
      query,
    ) async {
      final load = ref.watch(lastMatchesLoaderProvider);
      final result = await load(query.matchesUrl, query.teamName);
      if (ref.mounted) {
        final timer = Timer(const Duration(minutes: 2), ref.invalidateSelf);
        ref.onDispose(timer.cancel);
      }
      return result;
    });
