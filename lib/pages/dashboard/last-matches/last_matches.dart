import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/pages/dashboard/last-matches/last_matches_card.dart';
import 'package:nuliga_app/services/matches/last-matches/last_matches_riverpod.dart';

class LastMatches extends ConsumerWidget {
  final FollowedClub team;

  const LastMatches({super.key, required this.team});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final matches = ref.watch(
      lastMatchesForTeamProvider((
        matchesUrl: team.matchesUrl,
        teamName: team.name,
      )),
    );

    return matches.when(
      loading: () => Text(localization.loading),
      error: (error, stackTrace) => Text(localization.lastMatchesError),
      data: (results) {
        final matchResults = results.reversed.toList();
        final lastMatchResults = matchResults.take(2).toList();

        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: lastMatchResults.asMap().entries.map((mapEntry) {
            final numberOfMatch = matchResults.length - mapEntry.key;
            final result = mapEntry.value;
            return LastMatchesCard(
              matchResult: result,
              teamName: team.name,
              numberOfMatch: numberOfMatch,
            );
          }).toList(),
        );
      },
    );
  }
}
