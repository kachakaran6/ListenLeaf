abstract class TtsEngine {
  Future<bool> isOfflineVoiceAvailable(String locale);
  Future<void> setLanguage(String locale);
  Future<void> setSpeechRate(double uiSpeed);
  Future<void> setPitch(double pitch);
  Future<void> speak(String text);
  Future<void> stop();
  void setHandlers({
    required void Function() onComplete,
    required void Function(String message) onError,
  });
  Future<void> openVoiceSettings();
  void dispose();
}
