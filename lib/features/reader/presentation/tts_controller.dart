import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/script_detector.dart';
import '../data/flutter_tts_engine.dart';
import '../domain/reader_state.dart';
import '../domain/tts_engine.dart';

enum TtsPlaybackStatus { idle, playing, paused, waitingGap }

class TtsState {
  const TtsState({
    this.status = TtsPlaybackStatus.idle,
    this.currentIndex = 0,
    this.missingVoiceLang,
    this.errorMessage,
  });

  final TtsPlaybackStatus status;
  final int currentIndex;
  final String? missingVoiceLang;
  final String? errorMessage;

  bool get isPlaying =>
      status == TtsPlaybackStatus.playing ||
      status == TtsPlaybackStatus.waitingGap;

  TtsState copyWith({
    TtsPlaybackStatus? status,
    int? currentIndex,
    String? missingVoiceLang,
    bool clearMissingVoice = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TtsState(
      status: status ?? this.status,
      currentIndex: currentIndex ?? this.currentIndex,
      missingVoiceLang: clearMissingVoice
          ? null
          : (missingVoiceLang ?? this.missingVoiceLang),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class TtsPlaybackRequest {
  const TtsPlaybackRequest({
    required this.lines,
    required this.languageForIndex,
    required this.speed,
    required this.pitch,
    required this.gapSeconds,
    required this.autoAdvance,
    required this.onIndexChanged,
  });

  final List<ReaderLine> lines;
  final PageLanguage Function(int index) languageForIndex;
  final double speed;
  final double pitch;
  final int gapSeconds;
  final bool autoAdvance;
  final void Function(int index) onIndexChanged;
}

final ttsEngineProvider = Provider<TtsEngine>((ref) {
  final engine = FlutterTtsEngine();
  ref.onDispose(engine.dispose);
  return engine;
});

class TtsController extends Notifier<TtsState> {
  int _sessionToken = 0;
  TtsPlaybackRequest? _activeRequest;

  @override
  TtsState build() {
    final engine = ref.read(ttsEngineProvider);
    engine.setHandlers(
      onComplete: _handleUtteranceComplete,
      onError: _handleError,
    );
    ref.onDispose(() {
      _sessionToken++;
      engine.stop();
    });
    return const TtsState();
  }

  Future<void> playAt(
    int index,
    TtsPlaybackRequest request, {
    bool withHaptic = false,
  }) async {
    if (request.lines.isEmpty || index < 0 || index >= request.lines.length) {
      return;
    }
    if (withHaptic) Haptics.playPause();

    _sessionToken++;
    final token = _sessionToken;
    _activeRequest = request;

    final engine = ref.read(ttsEngineProvider);
    await engine.stop();
    if (token != _sessionToken) return;

    final lang = request.languageForIndex(index);
    final available = await engine.isOfflineVoiceAvailable(lang.ttsLocale);
    if (token != _sessionToken) return;

    if (!available) {
      state = TtsState(
        status: TtsPlaybackStatus.idle,
        currentIndex: index,
        missingVoiceLang: lang.ttsLocale,
      );
      return;
    }

    request.onIndexChanged(index);
    state = TtsState(status: TtsPlaybackStatus.playing, currentIndex: index);

    await engine.setLanguage(lang.ttsLocale);
    await engine.setSpeechRate(request.speed);
    await engine.setPitch(request.pitch);
    if (token != _sessionToken) return;

    await engine.speak(request.lines[index].displayedText);
  }

  Future<void> pause({bool withHaptic = false}) async {
    if (withHaptic) Haptics.playPause();
    _sessionToken++;
    await ref.read(ttsEngineProvider).stop();
    state = state.copyWith(status: TtsPlaybackStatus.paused);
  }

  Future<void> stop() async {
    _sessionToken++;
    await ref.read(ttsEngineProvider).stop();
    state = const TtsState(status: TtsPlaybackStatus.idle);
  }

  Future<void> next(TtsPlaybackRequest request) async {
    final nextIdx = state.currentIndex + 1;
    if (nextIdx < request.lines.length) {
      await playAt(nextIdx, request);
    }
  }

  Future<void> previous(TtsPlaybackRequest request) async {
    final prevIdx = state.currentIndex - 1;
    if (prevIdx >= 0) {
      await playAt(prevIdx, request);
    }
  }

  Future<void> repeat(TtsPlaybackRequest request) async {
    await playAt(state.currentIndex, request);
  }

  void clearMissingVoice() {
    state = state.copyWith(clearMissingVoice: true);
  }

  Future<void> openVoiceSettings() async {
    await ref.read(ttsEngineProvider).openVoiceSettings();
  }

  Future<void> _handleUtteranceComplete() async {
    final req = _activeRequest;
    final token = _sessionToken;
    if (req == null || state.status != TtsPlaybackStatus.playing) return;

    final nextIndex = state.currentIndex + 1;
    if (!req.autoAdvance || nextIndex >= req.lines.length) {
      state = state.copyWith(status: TtsPlaybackStatus.idle);
      return;
    }

    if (req.gapSeconds > 0) {
      state = state.copyWith(status: TtsPlaybackStatus.waitingGap);
      await Future<void>.delayed(Duration(seconds: req.gapSeconds));
      if (token != _sessionToken) return;
    }

    await playAt(nextIndex, req);
  }

  void _handleError(String message) {
    _sessionToken++;
    state = state.copyWith(
      status: TtsPlaybackStatus.idle,
      errorMessage: message,
    );
  }
}

final ttsProvider = NotifierProvider<TtsController, TtsState>(
  TtsController.new,
);
