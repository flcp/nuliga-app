import 'package:flutter/material.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/shared/constants.dart';
import 'package:nuliga_app/pages/shared/surface_card.dart';
import 'package:nuliga_app/pages/team-details/team_details_page.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/league-table/model/short_league_team_ranking.dart';
import 'package:nuliga_app/services/league-table/league_table_service.dart';
import 'package:nuliga_app/services/shared/future_async_snapshot.dart';

class LeagueOverviewCards extends StatefulWidget {
  const LeagueOverviewCards({super.key, required this.team});

  final FollowedClub team;

  @override
  State<LeagueOverviewCards> createState() => _LeagueOverviewCardsState();
}

class _LeagueOverviewCardsState extends State<LeagueOverviewCards> {
  late Future<ShortLeagueTeamRanking> rankingFuture;
  final LeagueTableService _leagueTableService = LeagueTableService();

  @override
  void initState() {
    super.initState();
    rankingFuture = _loadRanking();
  }

  @override
  void didUpdateWidget(covariant LeagueOverviewCards oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.team.rankingTableUrl != widget.team.rankingTableUrl ||
        oldWidget.team.name != widget.team.name) {
      setState(() => rankingFuture = _loadRanking());
    }
  }

  Future<ShortLeagueTeamRanking> _loadRanking() {
    return _leagueTableService.getShortRankingForTeam(
      widget.team.rankingTableUrl,
      widget.team.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final greyedOutColor = Theme.of(
      context,
    ).colorScheme.onPrimaryContainer.withAlpha(150);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Constants.pagePadding),
      child: FutureBuilder<ShortLeagueTeamRanking>(
        future: rankingFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return SizedBox(
              height: 125,
              child: Row(
                children: [
                  Expanded(child: SquareSurfaceCard(child: const Center())),
                  const SizedBox(width: 8),
                  Expanded(child: SquareSurfaceCard(child: const Center())),
                ],
              ),
            );
          }

          final shortRank = getDataOrDefault(
            snapshot,
            ShortLeagueTeamRanking.empty,
          );

          return SizedBox(
            height: 125,
            child: Row(
              children: [
                Expanded(
                  child: SquareSurfaceCard(
                    title: localization.rank,
                    onTap: () => navigateToTeamDetails(context),
                    highlighted: true,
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
        builder: (context) => TeamDetailsPage(team: widget.team, startIndex: 1),
      ),
    );
  }

  void navigateToResults(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TeamDetailsPage(team: widget.team, startIndex: 2),
      ),
    );
  }
}
