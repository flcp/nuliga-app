import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/services/matches/next-matches/model/future_match.dart';
import 'package:nuliga_app/services/matches/next-matches/next_matches_service.dart';

typedef NextMatchesQuery = ({String matchesUrl, String teamName});

final nextMatchesServiceProvider = Provider<NextMatchesService>(
  (ref) => NextMatchesService(),
);

final nextMatchesForTeamProvider =
    FutureProvider.family<List<FutureMatch>, NextMatchesQuery>((ref, query) {
      final service = ref.watch(nextMatchesServiceProvider);
      return _expireAfterTwoMinutes(
        ref,
        service.getNextMatchesForTeam(query.matchesUrl, query.teamName),
      );
    });

final nextMatchesWithNextGamedaySeparateProvider =
    FutureProvider.family<
      ({List<FutureMatch> next, List<FutureMatch> later}),
      NextMatchesQuery
    >((ref, query) {
      final service = ref.watch(nextMatchesServiceProvider);
      return _expireAfterTwoMinutes(
        ref,
        service.getNextMatchesWithNextGamedaySeparate(
          query.matchesUrl,
          query.teamName,
        ),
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
