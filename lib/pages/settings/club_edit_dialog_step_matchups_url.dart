import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/services/shared/model/validation_result.dart';
import 'package:nuliga_app/pages/settings/club_edit_dialog_shared.dart';
import 'package:nuliga_app/services/settings/settings_riverpod.dart';

class ClubEditDialogStepMatchupsUrl extends ConsumerStatefulWidget {
  final String initialValue;
  final String rankingUrl;
  final ValueChanged<String> onMatchupsUrlChanged;

  const ClubEditDialogStepMatchupsUrl({
    super.key,
    required this.initialValue,
    required this.rankingUrl,
    required this.onMatchupsUrlChanged,
  });

  @override
  ConsumerState<ClubEditDialogStepMatchupsUrl> createState() =>
      _ClubEditDialogStepMatchupsUrlState();
}

class _ClubEditDialogStepMatchupsUrlState
    extends ConsumerState<ClubEditDialogStepMatchupsUrl> {
  late TextEditingController _matchupsUrlController;

  Timer? _debounceTimer;
  late String _debouncedMatchupsUrl;

  @override
  void initState() {
    super.initState();
    _matchupsUrlController = TextEditingController(text: widget.initialValue);
    _debouncedMatchupsUrl = _matchupsUrlController.text;
    _matchupsUrlController.addListener(() {
      widget.onMatchupsUrlChanged(_matchupsUrlController.text);

      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 1000), () {
        setState(() {
          _debouncedMatchupsUrl = _matchupsUrlController.text;
        });
      });
    });
  }

  @override
  void dispose() {
    _matchupsUrlController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final validation = ref.watch(
      matchupsUrlValidationProvider(_debouncedMatchupsUrl),
    );
    final matchupsUrlValidationResult =
        validation.asData?.value ?? ValidationResult.unknown;

    return Column(
      children: [
        const SizedBox(height: 8),
        buildDialogTextField(
          localization.matchPlanOverallUrl,
          _matchupsUrlController,
          isValid: matchupsUrlValidationResult,
          validationText: localization.invalidUrl,
          hasError: validation.hasError,
          errorText: localization.settingsValidationError,
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () {
            if (_matchupsUrlController.text.isNotEmpty) {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(localization.confirmOverwrite),
                  content: Text(localization.confirmOverwriteMatchPlanUrl),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(localization.cancel_button),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();

                        _fillMatchupsUrlFromRankingUrl();
                      },
                      child: Text(localization.overwrite_button),
                    ),
                  ],
                ),
              );
            } else {
              _fillMatchupsUrlFromRankingUrl();
            }
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_fix_high),
              const SizedBox(width: 8),
              Text(localization.generateFromLeagueUrl_button),
            ],
          ),
        ),
      ],
    );
  }

  void _fillMatchupsUrlFromRankingUrl() async {
    final rankingUrl = widget.rankingUrl;
    final previousUrl = _matchupsUrlController.text;
    try {
      final generatedUrl = await ref.read(
        matchupsUrlFromRankingProvider(rankingUrl).future,
      );
      if (!mounted) return;
      if (widget.rankingUrl == rankingUrl &&
          _matchupsUrlController.text == previousUrl) {
        _matchupsUrlController.text = generatedUrl;
      }
    } catch (error, stackTrace) {
      developer.log(
        'Failed to generate matchups URL',
        name: 'ClubEditDialogStepMatchupsUrl',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.matchupsUrlGenerationError,
            ),
          ),
        );
      }
    }
  }
}
