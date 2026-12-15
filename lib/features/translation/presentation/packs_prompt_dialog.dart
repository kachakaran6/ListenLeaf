import 'package:flutter/material.dart';
import '../../../core/l10n/strings.dart';

class PacksPromptDialog extends StatelessWidget {
  const PacksPromptDialog({super.key, required this.onOpenManager});
  final VoidCallback onOpenManager;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.packsPromptTitle),
      content: const Text(AppStrings.packsPromptBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop();
            onOpenManager();
          },
          child: const Text(AppStrings.packsOpenManager),
        ),
      ],
    );
  }
}
