import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/design_tokens.dart';
import '../data/prefs_settings_repository.dart';
import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return PrefsSettingsRepository();
});

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    return ref.read(settingsRepositoryProvider).load();
  }

  Future<void> updateSettings(AppSettings Function(AppSettings current) transform) async {
    final current = state.value ?? const AppSettings();
    final updated = transform(current);
    state = AsyncData(updated);
    await ref.read(settingsRepositoryProvider).save(updated);
  }

  Future<void> resetAll() async {
    await ref.read(settingsRepositoryProvider).clearAll();
    state = const AsyncData(AppSettings());
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class ThemeConfig {
  const ThemeConfig({required this.mode, required this.accent});
  final ThemeMode mode;
  final AccentPalette accent;
}

final themeConfigProvider = Provider<ThemeConfig>((ref) {
  final settings = ref.watch(settingsProvider).value ?? const AppSettings();
  final mode = switch (settings.themePreference) {
    AppThemePreference.system => ThemeMode.system,
    AppThemePreference.light => ThemeMode.light,
    AppThemePreference.dark => ThemeMode.dark,
  };
  return ThemeConfig(
    mode: mode,
    accent: AccentPalette.byId(settings.accentId),
  );
});
