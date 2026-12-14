import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/shared/constants.dart';
import 'package:nuliga_app/pages/shared/surface_card.dart';
import 'package:nuliga_app/pages/team-details/team_details_page.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/league-table/league_table_riverpod.dart';

class LeagueOverviewCards extends ConsumerWidget {
  const LeagueOverviewCards({super.key, required this.team});

  final FollowedClub team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final ranking = ref.watch(
      shortLeagueRankingForTeamProvider((
        leagueUrl: team.rankingTableUrl,
        teamName: team.name,
      )),
    );
    final greyedOutColor = Theme.of(
      context,
    ).colorScheme.onPrimaryContainer.withAlpha(150);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Constants.pagePadding),
      child: ranking.when(
        loading: () => SizedBox(
              height: 125,
              child: Row(
                children: [
                  Expanded(child: SquareSurfaceCard(child: const Center())),
                  const SizedBox(width: 8),
                  Expanded(child: SquareSurfaceCard(child: const Center())),
                ],
              ),
            ),
        error: (error, stackTrace) => Text(localization.leagueTableError),
        data: (shortRank) {
          return SizedBox(
            height: 125,
            child: Row(
              children: [
                Expanded(
                  child: SquareSurfaceCard(
                    title: localization.rank,
                    onTap: () => navigateToTeamDetails(context),
                    child: Text(
                      '${shortRank.rank}.',
                      style: Theme.of(context).textTheme.displayMedium!
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SquareSurfaceCard(
                    title: localization.matchesPlayed,
                    onTap: () => navigateToResults(context),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          shortRank.playedMatches.toString(),
                          style: Theme.of(context).textTheme.displayMedium!
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '  / ${(shortRank.totalTeams - 1) * 2}',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: greyedOutColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void navigateToTeamDetails(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TeamDetailsPage(team: team, startIndex: 1),
      ),
    );
  }

  void navigateToResults(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TeamDetailsPage(team: team, startIndex: 2),
      ),
    );
  }
}
