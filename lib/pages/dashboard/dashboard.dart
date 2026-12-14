import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ConsumerState, ConsumerStatefulWidget;
import 'package:nuliga_app/pages/dashboard/dashboard_team_section.dart';
import 'package:nuliga_app/pages/shared/nothing_to_display_indicator.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/pages/dashboard/dashboard_header_navigation.dart';
import 'package:nuliga_app/pages/team-details/team_details_page.dart';
import 'package:nuliga_app/services/followed-teams/followed_teams_provider.dart';
import 'package:nuliga_app/services/league-table/league_table_riverpod.dart';
import 'package:nuliga_app/services/matches/last-matches/last_matches_riverpod.dart';
import 'package:nuliga_app/services/shared/http_client.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class TeamOverviewPage extends ConsumerStatefulWidget {
  const TeamOverviewPage({super.key});

  @override
  ConsumerState<TeamOverviewPage> createState() => _TeamOverviewPageState();
}

class _TeamOverviewPageState extends ConsumerState<TeamOverviewPage> {
  HttpClient httpClient = HttpClient();

  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener =
      ItemPositionsListener.create();

  Future<void> refresh() {
    httpClient.clearCache();
    ref.invalidate(lastMatchesForTeamProvider);
    ref.invalidate(shortLeagueRankingForTeamProvider);
    ref.invalidate(leagueTeamRankingsProvider);
    ref.invalidate(closestLeagueRankingsToTeamProvider);
    setState(() {});
    return Future.value();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FollowedTeamsProvider>();
    final teams = provider.followedTeams;

    return RefreshIndicator(
      onRefresh: refresh,
      child: Column(
        children: [
          SizedBox(
            height: 45,
            child: DashboardHeaderNavigation(
              teams: teams,
              itemPositionsListener: _itemPositionsListener,
              itemScrollController: _itemScrollController,
            ),
          ),
          Expanded(
            child: teams.isEmpty
                ? NothingToDisplayIndicatorWithSettingsButton()
                : ScrollablePositionedList.builder(
                    itemScrollController: _itemScrollController,
                    itemPositionsListener: _itemPositionsListener,
                    itemCount: teams.length,
                    itemBuilder: (context, index) {
                      final team = teams[index];
                      return DashboardTeamSection(team: team);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void goToNextMatches(FollowedClub team) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TeamDetailsPage(team: team)),
    );
  }

  void goToResults(FollowedClub team) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TeamDetailsPage(team: team, startIndex: 2),
      ),
    );
  }
}
