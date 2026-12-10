import 'package:flutter/material.dart';
import 'package:nuliga_app/pages/shared/action_bar_open_link_button.dart';
import 'package:nuliga_app/pages/shared/constants.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/league-table/league_table_service.dart';
import 'package:nuliga_app/services/league-table/model/short_league_team_ranking.dart';
import 'package:nuliga_app/services/shared/future_async_snapshot.dart';

class LeagueInfo extends StatefulWidget {
  const LeagueInfo({super.key, required this.team});

  final FollowedClub team;

  @override
  State<LeagueInfo> createState() => _LeagueInfoState();
}

class _LeagueInfoState extends State<LeagueInfo> {
  late Future<ShortLeagueTeamRanking> _rankingFuture;
  final LeagueTableService _leagueTableService = LeagueTableService();

  @override
  void initState() {
    super.initState();
    _rankingFuture = _loadRanking();
  }

  @override
  void didUpdateWidget(covariant LeagueInfo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.team.rankingTableUrl != widget.team.rankingTableUrl ||
        oldWidget.team.name != widget.team.name) {
      setState(() => _rankingFuture = _loadRanking());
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
    final greyedOutColor = Theme.of(
      context,
    ).colorScheme.onPrimaryContainer.withAlpha(150);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Constants.pagePadding,
        Constants.pagePadding,
        Constants.pagePadding,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  widget.team.name,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ActionBarFollowedTeamOpenLinkButton(
                selectedFollowedTeam: widget.team,
                urlAccessor: (i) => widget.team.rankingTableUrl,
                color: greyedOutColor,
              ),
            ],
          ),
          FutureBuilder<ShortLeagueTeamRanking>(
            future: _rankingFuture,
            builder: (context, snapshot) {
              final shortRank = getDataOrDefault(
                snapshot,
                ShortLeagueTeamRanking.empty,
              );

              return Text(
                shortRank.leagueName,
                style: Theme.of(context).textTheme.titleMedium,
              );
            },
          ),
        ],
      ),
    );
  }
}
