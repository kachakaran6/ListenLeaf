import 'package:flutter/material.dart';
import '../../../core/l10n/strings.dart';

class VoiceMissingDialog extends StatelessWidget {
  const VoiceMissingDialog({
    super.key,
    required this.langCode,
    required this.onOpenSettings,
  });

  final String langCode;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.voiceMissingTitle),
      content: Text(
        '${AppStrings.voiceMissingBodyPrefix}$langCode${AppStrings.voiceMissingBodySuffix}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            onOpenSettings();
          },
          child: const Text(AppStrings.openVoiceSettings),
        ),
      ],
    );
  }
}
