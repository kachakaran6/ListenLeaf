import 'package:flutter_test/flutter_test.dart';
import 'package:listenleaf/features/settings/data/prefs_settings_repository.dart';
import 'package:listenleaf/features/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('PrefsSettingsRepository loads defaults when empty', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = PrefsSettingsRepository();
    final loaded = await repo.load();

    expect(loaded.themePreference, AppThemePreference.system);
    expect(loaded.accentId, 'indigo');
    expect(loaded.fontSize, 20.0);
    expect(loaded.lineSpacing, 1.6);
    expect(loaded.dyslexiaFont, isFalse);
    expect(loaded.defaultLang, DefaultPageLanguage.auto);
    expect(loaded.ttsSpeed, 1.0);
    expect(loaded.ttsPitch, 1.0);
    expect(loaded.gapSeconds, 0);
    expect(loaded.autoAdvance, isTrue);
    expect(loaded.focusMode, isTrue);
  });

  test('PrefsSettingsRepository persists and reloads all settings', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = PrefsSettingsRepository();
    const updated = AppSettings(
      themePreference: AppThemePreference.dark,
      accentId: 'teal',
      fontSize: 24.0,
      lineSpacing: 1.9,
      dyslexiaFont: true,
      defaultLang: DefaultPageLanguage.hi,
      ttsSpeed: 1.2,
      ttsPitch: 0.9,
      gapSeconds: 3,
      autoAdvance: false,
      focusMode: false,
      packsPromptSeen: true,
      ttsVoices: {'en': 'en-in-x-end-local'},
    );

    await repo.save(updated);
    final reloaded = await PrefsSettingsRepository().load();

    expect(reloaded.themePreference, AppThemePreference.dark);
    expect(reloaded.accentId, 'teal');
    expect(reloaded.fontSize, 24.0);
    expect(reloaded.lineSpacing, 1.9);
    expect(reloaded.dyslexiaFont, isTrue);
    expect(reloaded.defaultLang, DefaultPageLanguage.hi);
    expect(reloaded.ttsSpeed, 1.2);
    expect(reloaded.ttsPitch, 0.9);
    expect(reloaded.gapSeconds, 3);
    expect(reloaded.autoAdvance, isFalse);
    expect(reloaded.focusMode, isFalse);
    expect(reloaded.packsPromptSeen, isTrue);
    expect(reloaded.ttsVoices, {'en': 'en-in-x-end-local'});
  });

  test('PrefsSettingsRepository clearAll resets to defaults', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = PrefsSettingsRepository();
    await repo.save(const AppSettings(accentId: 'rose', fontSize: 28));
    await repo.clearAll();
    final afterClear = await repo.load();

    expect(afterClear.accentId, 'indigo');
    expect(afterClear.fontSize, 20.0);
  });
}
