import 'package:flutter/material.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/state_views.dart';

class PacksScreen extends StatelessWidget {
  const PacksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.packsTitle)),
      body: const EmptyView(
        title: AppStrings.packsTitle,
        subtitle: AppStrings.packsComingSoon,
      ),
    );
  }
}
