import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../l10n/strings.dart';
import '../theme/theme.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final t = ListenLeafTheme.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        backgroundColor: scheme.surface,
        indicatorColor: t.activeLine,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Symbols.home),
            selectedIcon: Icon(Symbols.home, fill: 1, color: t.accentText),
            label: AppStrings.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Symbols.library_books),
            selectedIcon: Icon(Symbols.library_books, fill: 1, color: t.accentText),
            label: AppStrings.navLibrary,
          ),
          NavigationDestination(
            icon: const Icon(Symbols.settings),
            selectedIcon: Icon(Symbols.settings, fill: 1, color: t.accentText),
            label: AppStrings.navSettings,
          ),
        ],
      ),
    );
  }
}
