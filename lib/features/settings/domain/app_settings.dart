enum DefaultPageLanguage {
  auto('auto'),
  en('en'),
  hi('hi'),
  gu('gu');

  const DefaultPageLanguage(this.code);
  final String code;

  static DefaultPageLanguage fromCode(String? code) =>
      DefaultPageLanguage.values.firstWhere(
        (e) => e.code == code,
        orElse: () => DefaultPageLanguage.auto,
      );
}

enum AppThemePreference {
  system('system'),
  light('light'),
  dark('dark');

  const AppThemePreference(this.code);
  final String code;

  static AppThemePreference fromCode(String? code) =>
      AppThemePreference.values.firstWhere(
        (e) => e.code == code,
        orElse: () => AppThemePreference.system,
      );
}

class AppSettings {
  const AppSettings({
    this.themePreference = AppThemePreference.system,
    this.accentId = 'indigo',
    this.fontSize = 20.0,
    this.lineSpacing = 1.6,
    this.dyslexiaFont = false,
    this.defaultLang = DefaultPageLanguage.auto,
    this.ttsSpeed = 1.0,
    this.ttsPitch = 1.0,
    this.gapSeconds = 0,
    this.autoAdvance = true,
    this.focusMode = true,
    this.packsPromptSeen = false,
    this.ttsVoices = const {},
  });

  final AppThemePreference themePreference;
  final String accentId;
  final double fontSize;
  final double lineSpacing;
  final bool dyslexiaFont;
  final DefaultPageLanguage defaultLang;
  final double ttsSpeed;
  final double ttsPitch;
  final int gapSeconds;
  final bool autoAdvance;
  final bool focusMode;
  final bool packsPromptSeen;
  final Map<String, String> ttsVoices;

  AppSettings copyWith({
    AppThemePreference? themePreference,
    String? accentId,
    double? fontSize,
    double? lineSpacing,
    bool? dyslexiaFont,
    DefaultPageLanguage? defaultLang,
    double? ttsSpeed,
    double? ttsPitch,
    int? gapSeconds,
    bool? autoAdvance,
    bool? focusMode,
    bool? packsPromptSeen,
    Map<String, String>? ttsVoices,
  }) {
    return AppSettings(
      themePreference: themePreference ?? this.themePreference,
      accentId: accentId ?? this.accentId,
      fontSize: fontSize ?? this.fontSize,
      lineSpacing: lineSpacing ?? this.lineSpacing,
      dyslexiaFont: dyslexiaFont ?? this.dyslexiaFont,
      defaultLang: defaultLang ?? this.defaultLang,
      ttsSpeed: ttsSpeed ?? this.ttsSpeed,
      ttsPitch: ttsPitch ?? this.ttsPitch,
      gapSeconds: gapSeconds ?? this.gapSeconds,
      autoAdvance: autoAdvance ?? this.autoAdvance,
      focusMode: focusMode ?? this.focusMode,
      packsPromptSeen: packsPromptSeen ?? this.packsPromptSeen,
      ttsVoices: ttsVoices ?? this.ttsVoices,
    );
  }
}
