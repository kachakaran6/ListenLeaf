import 'package:shared_preferences/shared_preferences.dart';
import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository([SharedPreferences? prefs]) : _prefs = prefs;

  SharedPreferences? _prefs;

  static const _kThemeMode = 'theme_mode';
  static const _kAccentId = 'accent_id';
  static const _kFontSize = 'font_size';
  static const _kLineSpacing = 'line_spacing';
  static const _kDyslexiaFont = 'dyslexia_font';
  static const _kDefaultLang = 'default_lang';
  static const _kTtsSpeed = 'tts_speed';
  static const _kTtsPitch = 'tts_pitch';
  static const _kGapSeconds = 'gap_seconds';
  static const _kAutoAdvance = 'auto_advance';
  static const _kFocusMode = 'focus_mode';
  static const _kPacksPromptSeen = 'packs_prompt_seen';
  static const _kVoicePrefix = 'tts_voice_';

  Future<SharedPreferences> _instance() async =>
      _prefs ??= await SharedPreferences.getInstance();

  @override
  Future<AppSettings> load() async {
    final p = await _instance();
    final voices = <String, String>{};
    for (final lang in ['en', 'hi', 'gu']) {
      final v = p.getString('$_kVoicePrefix$lang');
      if (v != null && v.isNotEmpty) {
        voices[lang] = v;
      }
    }
    return AppSettings(
      themePreference: AppThemePreference.fromCode(p.getString(_kThemeMode)),
      accentId: p.getString(_kAccentId) ?? 'indigo',
      fontSize: (p.getDouble(_kFontSize) ?? 20.0).clamp(16.0, 32.0),
      lineSpacing: (p.getDouble(_kLineSpacing) ?? 1.6).clamp(1.2, 2.2),
      dyslexiaFont: p.getBool(_kDyslexiaFont) ?? false,
      defaultLang: DefaultPageLanguage.fromCode(p.getString(_kDefaultLang)),
      ttsSpeed: (p.getDouble(_kTtsSpeed) ?? 1.0).clamp(0.5, 1.5),
      ttsPitch: (p.getDouble(_kTtsPitch) ?? 1.0).clamp(0.5, 1.5),
      gapSeconds: (p.getInt(_kGapSeconds) ?? 0).clamp(0, 5),
      autoAdvance: p.getBool(_kAutoAdvance) ?? true,
      focusMode: p.getBool(_kFocusMode) ?? true,
      packsPromptSeen: p.getBool(_kPacksPromptSeen) ?? false,
      ttsVoices: voices,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    final p = await _instance();
    await p.setString(_kThemeMode, settings.themePreference.code);
    await p.setString(_kAccentId, settings.accentId);
    await p.setDouble(_kFontSize, settings.fontSize);
    await p.setDouble(_kLineSpacing, settings.lineSpacing);
    await p.setBool(_kDyslexiaFont, settings.dyslexiaFont);
    await p.setString(_kDefaultLang, settings.defaultLang.code);
    await p.setDouble(_kTtsSpeed, settings.ttsSpeed);
    await p.setDouble(_kTtsPitch, settings.ttsPitch);
    await p.setInt(_kGapSeconds, settings.gapSeconds);
    await p.setBool(_kAutoAdvance, settings.autoAdvance);
    await p.setBool(_kFocusMode, settings.focusMode);
    await p.setBool(_kPacksPromptSeen, settings.packsPromptSeen);
    for (final lang in ['en', 'hi', 'gu']) {
      final v = settings.ttsVoices[lang];
      if (v != null && v.isNotEmpty) {
        await p.setString('$_kVoicePrefix$lang', v);
      } else {
        await p.remove('$_kVoicePrefix$lang');
      }
    }
  }

  @override
  Future<void> clearAll() async {
    final p = await _instance();
    await p.clear();
  }
}
