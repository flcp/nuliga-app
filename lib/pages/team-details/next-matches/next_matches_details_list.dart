import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/shared/constants.dart';
import 'package:nuliga_app/pages/team-details/next-matches/next_matches_details_list_item.dart';
import 'package:nuliga_app/pages/shared/loading_indicator.dart';
import 'package:nuliga_app/pages/shared/nothing_to_display_indicator.dart';
import 'package:nuliga_app/services/matches/next-matches/next_matches_riverpod.dart';

class NextMatchesDetailsList extends ConsumerWidget {
  final String matchOverviewUrl;
  final String teamName;

  const NextMatchesDetailsList({
    super.key,
    required this.teamName,
    required this.matchOverviewUrl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesWatcher = ref.watch(
      nextMatchesForTeamProvider((
        matchesUrl: matchOverviewUrl,
        teamName: teamName,
      )),
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Constants.bigCardPadding),
      child: RefreshIndicator(
        // TODO: PRIO1 implement onrefresh
        onRefresh: () async {},
        child: matchesWatcher.when(
          loading: () => const LoadingIndicator(),
          error: (error, stackTrace) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              Text(AppLocalizations.of(context)!.upcomingMatchesError),
            ],
          ),
          data: (nextMatches) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              if (nextMatches.isEmpty) NothingToDisplayIndicator(),
              ...nextMatches.map(
                (match) => NextMatchesDetailsListItem(
                  match: match,
                  team: teamName,
                  matchOverviewUrl: matchOverviewUrl,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
