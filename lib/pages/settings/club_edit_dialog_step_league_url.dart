import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/services/shared/model/validation_result.dart';
import 'package:nuliga_app/pages/settings/club_edit_dialog_shared.dart';
import 'package:nuliga_app/services/settings/settings_riverpod.dart';
import 'package:nuliga_app/services/shared/http_urls.dart';

class ClubEditDialogStepLeagueUrl extends ConsumerStatefulWidget {
  final String initialValue;
  final ValueChanged<String> onUrlChanged;

  const ClubEditDialogStepLeagueUrl({
    super.key,
    required this.initialValue,
    required this.onUrlChanged,
  });

  @override
  ConsumerState<ClubEditDialogStepLeagueUrl> createState() =>
      _ClubEditDialogStepLeagueUrlState();
}

class _ClubEditDialogStepLeagueUrlState
    extends ConsumerState<ClubEditDialogStepLeagueUrl> {
  late TextEditingController _rankingUrlController;
  Timer? _debounceTimer;
  late String _debouncedRankingUrl;

  @override
  void initState() {
    super.initState();
    _rankingUrlController = TextEditingController(text: widget.initialValue);
    _debouncedRankingUrl = _rankingUrlController.text;

    _rankingUrlController.addListener(() {
      widget.onUrlChanged(_rankingUrlController.text);

      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 1000), () {
        setState(() {
          _debouncedRankingUrl = _rankingUrlController.text;
        });
      });
    });
  }

  @override
  void didUpdateWidget(ClubEditDialogStepLeagueUrl oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue != widget.initialValue) {
      _debouncedRankingUrl = _rankingUrlController.text;
    }
  }

  @override
  void dispose() {
    _rankingUrlController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final validation = ref.watch(
      rankingTableUrlValidationProvider(_debouncedRankingUrl),
    );
    final rankingUrlValidationResult =
        validation.asData?.value ?? ValidationResult.unknown;

    return Column(
      children: [
        const SizedBox(height: 8),
        buildDialogTextField(
          localization.leagueOverviewUrl,
          _rankingUrlController,
          isValid: rankingUrlValidationResult,
          validationText: localization.invalidUrl,
          hasError: validation.hasError,
          errorText: localization.settingsValidationError,
        ),
        const SizedBox(height: 16),
        ExpansionTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),

          title: Text(localization.instructions),
          children: [
            _TutorialRow(
              index: 1,
              subtitle: Text(localization.exampleAssociationUrl),
              trailing: IconButton(
                onPressed: () async {
                  await HttpUrls.openUrl("https://badminton.liga.nu/");
                },
                icon: Icon(Icons.open_in_new),
              ),
              child: Text(localization.openYourAssociationWebsite),
            ),
            const SizedBox(height: 8),
            _TutorialRow(
              index: 2,
              subtitle: Text(localization.exampleLeaguePath),
              child: Text(localization.navigateToYourLeague),
            ),
            const SizedBox(height: 8),
            _TutorialRow(
              index: 3,
              child: Text(localization.copyUrlAndPasteAbove),
            ),
          ],
        ),
      ],
    );
  }
}

class _TutorialRow extends StatelessWidget {
  final Widget child;
  final int index;
  final Widget? trailing;
  final Widget? subtitle;

  const _TutorialRow({
    required this.child,
    required this.index,
    this.trailing,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$index.", style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DefaultTextStyle(
                style: Theme.of(context).textTheme.bodyLarge!,
                child: child,
              ),
              DefaultTextStyle(
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withAlpha(150),
                ),
                child: subtitle ?? Container(),
              ),
            ],
          ),
        ),
        trailing ?? Container(),
      ],
    );
  }
}
