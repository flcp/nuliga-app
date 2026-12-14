import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show AsyncValueExtensions, ConsumerWidget, WidgetRef;
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/pages/match-result/match_result_page.dart';
import 'package:nuliga_app/pages/next-match/next_match_page.dart';
import 'package:nuliga_app/pages/shared/constants.dart';
import 'package:nuliga_app/pages/shared/nothing_to_display_indicator.dart';
import 'package:nuliga_app/services/followed-teams/model/followed_club.dart';
import 'package:nuliga_app/services/followed-teams/followed_teams_provider.dart';
import 'package:nuliga_app/services/matches/next-matchday/model/matchday_overview.dart';
import 'package:nuliga_app/services/matches/next-matchday/model/merged_team_match.dart';
import 'package:nuliga_app/services/matches/next-matchday/next_matchday_overview_riverpod.dart';
import 'package:provider/provider.dart';
import 'package:nuliga_app/services/shared/date.dart';

class NextMatchdayOverviewPage extends ConsumerWidget {
  const NextMatchdayOverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teams = context.watch<FollowedTeamsProvider>().followedTeams;
    final query = NextMatchdayQuery(teams);
    final matchdays = ref.watch(nextMatchdayOverviewProvider(query));

    return matchdays.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) =>
          Center(child: Text(AppLocalizations.of(context)!.matchdayError)),
      data: (days) {
        if (days.isEmpty) {
          return const Center(child: NothingToDisplayIndicator());
        }
        return _MatchdayPages(
          key: ValueKey(query),
          teams: query.teams,
          matchdays: days,
        );
      },
    );
  }
}

class _MatchdayPages extends StatefulWidget {
  const _MatchdayPages({
    super.key,
    required this.teams,
    required this.matchdays,
  });

  final List<FollowedClub> teams;
  final List<MatchdayOverview> matchdays;

  @override
  State<_MatchdayPages> createState() => _MatchdayPagesState();
}

class _MatchdayPagesState extends State<_MatchdayPages> {
  late final PageController _pageController;
  late int _selectedMatchdayIndex;

  @override
  void initState() {
    super.initState();
    _selectedMatchdayIndex = _defaultMatchdayIndex(widget.matchdays);
    _pageController = PageController(
      initialPage: _selectedMatchdayIndex,
      keepPage: false,
    );
  }

  @override
  void didUpdateWidget(covariant _MatchdayPages oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.matchdays, widget.matchdays)) return;

    final selectedDate = oldWidget.matchdays[_selectedMatchdayIndex].date;
    final newIndex = widget.matchdays.indexWhere(
      (matchday) => matchday.date == selectedDate,
    );
    final selectedIndex = newIndex < 0
        ? _defaultMatchdayIndex(widget.matchdays)
        : newIndex;
    if (selectedIndex != _selectedMatchdayIndex) {
      _selectedMatchdayIndex = selectedIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pageController.hasClients) {
          _pageController.jumpToPage(_selectedMatchdayIndex);
        }
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final matchdays = widget.matchdays;
    final selectedMatchday = matchdays[_selectedMatchdayIndex];
    final date = selectedMatchday.date;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton.filled(
                onPressed: _selectedMatchdayIndex > 0
                    ? () =>
                          _pageController.jumpToPage(_selectedMatchdayIndex - 1)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _resetMatchdayToDefault(matchdays),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      Text(
                        context.getDate().getLongDateWithFullMonthWithoutYear(
                          date,
                        ),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      _MatchdayIndexIndicator(
                        count: matchdays.length,
                        selectedIndex: _selectedMatchdayIndex,
                      ),
                    ],
                  ),
                ),
              ),
              IconButton.filled(
                onPressed: _selectedMatchdayIndex < matchdays.length - 1
                    ? () =>
                          _pageController.jumpToPage(_selectedMatchdayIndex + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),

        SizedBox(height: 12),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            physics: const _ThresholdPageScrollPhysics(
              dragStartDistanceMotionThreshold: 24,
            ),
            itemCount: matchdays.length,
            onPageChanged: (index) {
              setState(() => _selectedMatchdayIndex = index);
            },
            itemBuilder: (context, index) {
              final selectedDay = matchdays[index];
              final matches = selectedDay.matches;

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final team in widget.teams)
                    _TeamMatchCard(
                      team: team,
                      matches: matches
                          .where((match) => match.team.name == team.name)
                          .toList(),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  void _resetMatchdayToDefault(List<MatchdayOverview> matchdays) {
    final defaultIndex = _defaultMatchdayIndex(matchdays);
    setState(() => _selectedMatchdayIndex = defaultIndex);

    if (_pageController.hasClients) {
      _pageController.jumpToPage(defaultIndex);
    }
  }

  int _defaultMatchdayIndex(List<MatchdayOverview> matchdays) {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    for (var i = 0; i < matchdays.length; i++) {
      final matchdayDate = DateTime(
        matchdays[i].date.year,
        matchdays[i].date.month,
        matchdays[i].date.day,
      );

      if (matchdayDate == todayDate) {
        return i;
      }
    }

    for (var i = 0; i < matchdays.length; i++) {
      final matchdayDate = DateTime(
        matchdays[i].date.year,
        matchdays[i].date.month,
        matchdays[i].date.day,
      );

      if (matchdayDate.add(const Duration(days: 2)).isAfter(todayDate)) {
        return i;
      }
    }

    return matchdays.length - 1;
  }
}

class _ThresholdPageScrollPhysics extends PageScrollPhysics {
  const _ThresholdPageScrollPhysics({
    this.dragStartDistanceMotionThreshold = 24,
    super.parent,
  });

  @override
  final double dragStartDistanceMotionThreshold;

  @override
  _ThresholdPageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _ThresholdPageScrollPhysics(
      parent: buildParent(ancestor),
      dragStartDistanceMotionThreshold: dragStartDistanceMotionThreshold,
    );
  }
}

class _MatchdayIndexIndicator extends StatelessWidget {
  const _MatchdayIndexIndicator({
    required this.count,
    required this.selectedIndex,
  });

  final int count;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    if (count <= 1) {
      return SizedBox(height: 8);
    }

    final theme = Theme.of(context);
    final selectedColor = theme.colorScheme.primary;
    final unselectedColor = theme.colorScheme.outlineVariant;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(count, (index) {
            final isSelected = index == selectedIndex;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                width: isSelected ? 18 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isSelected ? selectedColor : unselectedColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _TeamMatchCard extends StatelessWidget {
  const _TeamMatchCard({required this.team, required this.matches});

  final FollowedClub team;
  final List<MergedTeamMatch> matches;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            team.shortName,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        Card(
          // margin: const EdgeInsets.only(bottom: Constants.bigCardListSpacing),
          child: Padding(
            padding: const EdgeInsets.all(Constants.bigCardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                if (matches.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(localization.nothingToDisplay),
                  )
                else
                  ...matches.map(
                    (match) => InkWell(
                      onTap: () => _goToMatchDetails(context, match),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: _buildTeamName(
                                context,
                                name: match.scheduled.homeTeam,
                                isFollowedTeam:
                                    match.scheduled.homeTeam == team.name,
                                textAlign: TextAlign.left,
                              ),
                            ),
                            const SizedBox(width: 12),
                            _buildMatchState(context, match),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTeamName(
                                context,
                                name: match.scheduled.opponentTeam,
                                isFollowedTeam:
                                    match.scheduled.opponentTeam == team.name,
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  void _goToMatchDetails(BuildContext context, MergedTeamMatch match) {
    final result = match.result;

    if (result != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              MatchResultPage(matchResult: result, teamName: team.name),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            NextMatchPage(match: match.scheduled, teamName: team.name),
      ),
    );
  }

  Widget _buildTeamName(
    BuildContext context, {
    required String name,
    required bool isFollowedTeam,
    required TextAlign textAlign,
  }) {
    final theme = Theme.of(context);

    return Text(
      name,
      textAlign: textAlign,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: isFollowedTeam
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurface,
        fontWeight: isFollowedTeam ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildMatchState(BuildContext context, MergedTeamMatch match) {
    final theme = Theme.of(context);
    final result = match.result;

    if (result != null) {
      final score =
          '${result.homeTeamMatchesWon}:${result.opponentTeamMatchesWon}';
      return Text(
        score,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
        ),
      );
    }

    final time = match.scheduled.time.toLocal();
    final formattedTime =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    return Text(
      formattedTime,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
