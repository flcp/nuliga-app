import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nuliga_app/localization/app_localizations.dart';
import 'package:nuliga_app/services/shared/model/validation_result.dart';
import 'package:nuliga_app/pages/settings/club_edit_dialog_shared.dart';
import 'package:nuliga_app/services/settings/settings_riverpod.dart';

class ClubEditDialogStepShortName extends ConsumerStatefulWidget {
  final String initialValue;
  final ValueChanged<String> onShortNameChanged;

  const ClubEditDialogStepShortName({
    super.key,
    required this.initialValue,
    required this.onShortNameChanged,
  });

  @override
  ConsumerState<ClubEditDialogStepShortName> createState() =>
      _ClubEditDialogStepShortNameState();
}

class _ClubEditDialogStepShortNameState
    extends ConsumerState<ClubEditDialogStepShortName> {
  late TextEditingController _shortNameController;

  @override
  void initState() {
    super.initState();
    _shortNameController = TextEditingController(text: widget.initialValue);
    _shortNameController.addListener(() {
      widget.onShortNameChanged(_shortNameController.text);

      setState(() {});
    });
  }

  @override
  void dispose() {
    _shortNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;

    return Column(
      children: [
        const SizedBox(height: 8),
        buildDialogTextField(
          localization.teamShortName,
          _shortNameController,
          isValid: ref.watch(
            shortNameValidationProvider(_shortNameController.text),
          ),
          validationText: localization.shortNameMaxLength,
        ),
      ],
    );
  }
}
