import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/services/settings/settings_riverpod.dart';
import 'package:nuliga_app/services/shared/model/validation_result.dart';

class ClubEditDialogStepFinalCheck extends ConsumerWidget {
  final String rankingUrl;
  final String matchesUrl;
  final String selectedTeamName;
  final String shortName;

  const ClubEditDialogStepFinalCheck({
    super.key,
    required this.rankingUrl,
    required this.matchesUrl,
    required this.selectedTeamName,
    required this.shortName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context)!;
    final ranking = ref.watch(rankingTableUrlValidationProvider(rankingUrl));
    final matches = ref.watch(matchupsUrlValidationProvider(matchesUrl));

    return Column(
      children: [
        ValidationListItem(
          title: localization.leagueOverviewUrl,
          value: rankingUrl,
          isValid: ranking.asData?.value ?? ValidationResult.unknown,
          hasError: ranking.hasError,
        ),
        ValidationListItem(
          title: localization.matchesUrl,
          value: matchesUrl,
          isValid: matches.asData?.value ?? ValidationResult.unknown,
          hasError: matches.hasError,
        ),
        ValidationListItem(
          title: localization.team,
          value: selectedTeamName,
          isValid: ref.watch(teamValidationProvider(selectedTeamName)),
        ),
        ValidationListItem(
          title: localization.teamShortName,
          value: shortName,
          isValid: ref.watch(shortNameValidationProvider(shortName)),
        ),
      ],
    );
  }
}

class ValidationListItem extends StatelessWidget {
  final ValidationResult isValid;
  final bool hasError;
  final String title;
  final String value;

  const ValidationListItem({
    super.key,
    required this.isValid,
    this.hasError = false,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      trailing: hasError
          ? Tooltip(
              message: AppLocalizations.of(context)!.settingsValidationError,
              child: const Icon(Icons.error_outline, color: Colors.red),
            )
          : switch (isValid) {
              ValidationResult.valid => const Icon(
                Icons.check,
                color: Colors.green,
              ),
              ValidationResult.invalid => const Icon(
                Icons.close,
                color: Colors.red,
              ),
              _ => const Icon(Icons.help, color: Colors.grey),
            },
      title: Text(title),
      subtitle: Text(value),
    );
  }
}
