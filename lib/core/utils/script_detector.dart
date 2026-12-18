enum PageLanguage {
  en('en', 'en-IN'),
  hi('hi', 'hi-IN'),
  gu('gu', 'gu-IN');

  const PageLanguage(this.code, this.ttsLocale);
  final String code;
  final String ttsLocale;

  static PageLanguage fromCode(String? code) => PageLanguage.values.firstWhere(
        (e) => e.code == code,
        orElse: () => PageLanguage.en,
      );
}

class ScriptDetector {
  ScriptDetector._();

  static PageLanguage detect(String text) {
    int deva = 0;
    int guj = 0;
    int latin = 0;

    for (final rune in text.runes) {
      if (rune >= 0x0900 && rune <= 0x097F) {
        deva++;
      } else if (rune >= 0x0A80 && rune <= 0x0AFF) {
        guj++;
      } else if ((rune >= 0x0041 && rune <= 0x005A) ||
          (rune >= 0x0061 && rune <= 0x007A)) {
        latin++;
      }
    }

    if (guj > deva && guj >= latin && guj > 0) {
      return PageLanguage.gu;
    }
    if (deva >= guj && deva > latin && deva > 0) {
      return PageLanguage.hi;
    }
    return PageLanguage.en;
  }

  /// Counts recognizable letters across Latin, Devanagari, and Gujarati.
  static int letterCount(String text) {
    int count = 0;
    for (final rune in text.runes) {
      if ((rune >= 0x0900 && rune <= 0x097F) ||
          (rune >= 0x0A80 && rune <= 0x0AFF) ||
          (rune >= 0x0041 && rune <= 0x005A) ||
          (rune >= 0x0061 && rune <= 0x007A)) {
        count++;
      }
    }
    return count;
  }

  /// True when text has enough recognizable letters (>= 8), low replacement chars,
  /// and a reasonable letter-to-symbol ratio (rejects noisy misread Gujarati as Latin).
  static bool isReliableMlKitResult(String text) {
    final letters = letterCount(text);
    if (letters < 8) return false;
    final replacementChars = text.runes.where((r) => r == 0xFFFD).length;
    if (replacementChars * 3 >= letters) return false;

    final nonWhitespace =
        text.runes.where((r) => r != 0x20 && r != 0x0A && r != 0x0D && r != 0x09).length;
    if (nonWhitespace > 0 && letters / nonWhitespace < 0.55) {
      return false;
    }
    return true;
  }
}
