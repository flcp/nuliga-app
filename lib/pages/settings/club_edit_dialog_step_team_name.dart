import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/services/league-table/model/league_team_ranking.dart';
import 'package:nuliga_app/pages/shared/loading_indicator.dart';
import 'package:nuliga_app/services/settings/settings_riverpod.dart';

class ClubEditDialogStepTeamName extends ConsumerWidget {
  final String initialValue;
  final String rankingUrl;
  final ValueChanged<String> onTeamNameChanged;

  const ClubEditDialogStepTeamName({
    super.key,
    required this.initialValue,
    required this.rankingUrl,
    required this.onTeamNameChanged,
  });

  // TODO: I did not understand this implementation

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;

    return rankingUrl.isEmpty
        ? Text(localization.pleaseEnterLeagueUrlInStep1)
        : ref
              .watch(settingsTeamRankingsProvider(rankingUrl))
              .when(
                loading: () => const LoadingIndicator(),
                error: (error, stackTrace) =>
                    Text(localization.settingsTeamsError),
                data: (teamRankings) => _TeamSelection(
                  key: ValueKey(rankingUrl),
                  rankings: teamRankings,
                  initialValue: initialValue,
                  onChanged: onTeamNameChanged,
                ),
              );
  }
}

class _TeamSelection extends StatefulWidget {
  const _TeamSelection({
    super.key,
    required this.rankings,
    required this.initialValue,
    required this.onChanged,
  });

  final List<LeagueTeamRanking> rankings;
  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  State<_TeamSelection> createState() => _TeamSelectionState();
}

class _TeamSelectionState extends State<_TeamSelection> {
  late String _selectedName;

  @override
  void initState() {
    super.initState();
    _selectedName = _availableName(widget.initialValue);
    _notifySelection();
  }

  @override
  void didUpdateWidget(covariant _TeamSelection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final preferred = oldWidget.initialValue != widget.initialValue
        ? widget.initialValue
        : _selectedName;
    final selected = _availableName(preferred);
    if (selected != _selectedName) {
      _selectedName = selected;
      _notifySelection();
    }
  }

  String _availableName(String preferred) {
    if (widget.rankings.any((team) => team.teamName == preferred)) {
      return preferred;
    }
    return widget.rankings.isEmpty ? '' : widget.rankings.first.teamName;
  }

  void _notifySelection() {
    final selected = _selectedName;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _selectedName == selected) widget.onChanged(selected);
    });
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final rankings = widget.rankings;
    final initialSelection = rankings
        .where((team) => team.teamName == _selectedName)
        .firstOrNull;

    return Column(
      children: [
        const SizedBox(height: 8),
        DropdownMenu<LeagueTeamRanking>(
          width: double.infinity,
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          label: rankings.isNotEmpty
              ? Text(localization.team)
              : Text(localization.noTeamFound),
          enabled: rankings.isNotEmpty,
          initialSelection: initialSelection,
          onSelected: (selected) {
            setState(() => _selectedName = selected?.teamName ?? '');
            widget.onChanged(_selectedName);
          },
          dropdownMenuEntries: rankings.map((teamRanking) {
            return DropdownMenuEntry<LeagueTeamRanking>(
              value: teamRanking,
              label: teamRanking.teamName,
            );
          }).toList(),
        ),
      ],
    );
  }
}
