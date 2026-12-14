import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/shared/constants.dart';
import 'package:nuliga_app/pages/team-details/league-table/league_table_details_ranking_list_item.dart';
import 'package:nuliga_app/pages/shared/loading_indicator.dart';
import 'package:nuliga_app/pages/shared/nothing_to_display_indicator.dart';
import 'package:nuliga_app/services/league-table/league_table_riverpod.dart';
import 'package:nuliga_app/services/shared/http_client.dart';

class LeagueTableDetailsRankingList extends ConsumerStatefulWidget {
  final String url;
  final String teamName;
  final String matchOverviewUrl;

  const LeagueTableDetailsRankingList({
    required this.url,
    required this.teamName,
    super.key,
    required this.matchOverviewUrl,
  });

  @override
  ConsumerState<LeagueTableDetailsRankingList> createState() =>
      _LeagueTableDetailsRankingListState();
}

class _LeagueTableDetailsRankingListState
    extends ConsumerState<LeagueTableDetailsRankingList> {
  final httpClient = HttpClient();

  Future<void> refresh() {
    httpClient.clearCache();
    ref.invalidate(leagueTeamRankingsProvider(widget.url));
    ref.invalidate(shortLeagueRankingForTeamProvider);
    ref.invalidate(closestLeagueRankingsToTeamProvider);
    return Future.value();
  }

  @override
  Widget build(BuildContext context) {
    final rankings = ref.watch(leagueTeamRankingsProvider(widget.url));
    return RefreshIndicator(
          onRefresh: refresh,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Constants.pagePadding,
            ),
            child: rankings.when(
              loading: () => const LoadingIndicator(),
              error: (error, stackTrace) => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [Text(AppLocalizations.of(context)!.leagueTableError)],
              ),
              data: (teamStandings) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (teamStandings.isEmpty) NothingToDisplayIndicator(),
                if (teamStandings.isNotEmpty) ...[
                  SizedBox(height: Constants.smallCardPadding),
                  ...teamStandings.map(
                    (teamStanding) => LeagueTableDetailsRankingListItem(
                      teamStanding: teamStanding,
                      team: widget.teamName,
                      matchOverviewUrl: widget.matchOverviewUrl,
                    ),
                  ),
                ],
              ],
              ),
            ),
          ),
    );
  }
}
