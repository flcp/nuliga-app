import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/shared/action_bar_open_link_button.dart';
import 'package:nuliga_app/pages/shared/constants.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/league-table/league_table_riverpod.dart';

class LeagueInfo extends ConsumerWidget {
  const LeagueInfo({super.key, required this.team});

  final FollowedClub team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  team.name,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ActionBarFollowedTeamOpenLinkButton(
                selectedFollowedTeam: team,
                urlAccessor: (i) => team.rankingTableUrl,
                color: greyedOutColor,
              ),
            ],
          ),
          ranking.when(
            loading: () => const SizedBox.shrink(),
            error: (error, stackTrace) =>
                Text(AppLocalizations.of(context)!.leagueTableError),
            data: (shortRank) => Text(
                shortRank.leagueName,
                style: Theme.of(context).textTheme.titleMedium,
              ),
          ),
        ],
      ),
    );
  }
}
