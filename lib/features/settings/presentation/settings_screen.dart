import 'package:flutter/material.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/state_views.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: const EmptyView(
        title: AppStrings.settingsTitle,
        subtitle: AppStrings.settingsComingSoon,
      ),
    );
  }
}
