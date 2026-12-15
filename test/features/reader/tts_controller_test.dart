import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listenleaf/core/utils/script_detector.dart';
import 'package:listenleaf/features/reader/domain/reader_state.dart';
import 'package:listenleaf/features/reader/domain/tts_engine.dart';
import 'package:listenleaf/features/reader/presentation/tts_controller.dart';

class _FakeTtsEngine implements TtsEngine {
  bool voiceAvailable = true;
  final List<String> spoken = [];
  final List<String> languages = [];
  final List<double> speeds = [];
  final List<double> pitches = [];
  int stopCount = 0;
  bool openedSettings = false;
  void Function()? _onComplete;

  @override
  Future<bool> isOfflineVoiceAvailable(String locale) async => voiceAvailable;

  @override
  Future<void> setLanguage(String locale) async => languages.add(locale);

  @override
  Future<void> setSpeechRate(double uiSpeed) async => speeds.add(uiSpeed);

  @override
  Future<void> setPitch(double pitch) async => pitches.add(pitch);

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async => stopCount++;

  @override
  void setHandlers({
    required void Function() onComplete,
    required void Function(String message) onError,
  }) {
    _onComplete = onComplete;
  }

  Future<void> simulateComplete() async {
    _onComplete?.call();
    await Future<void>.delayed(Duration.zero);
  }

  @override
  Future<void> openVoiceSettings() async => openedSettings = true;

  @override
  void dispose() {}
}

void main() {
  const lines = [
    ReaderLine(index: 0, originalText: 'Line one.'),
    ReaderLine(index: 1, originalText: 'Line two.'),
    ReaderLine(index: 2, originalText: 'Line three.'),
  ];

  TtsPlaybackRequest makeReq(
    List<int> indexChanges, {
    int gapSeconds = 0,
    bool autoAdvance = true,
  }) =>
      TtsPlaybackRequest(
        lines: lines,
        languageForIndex: (_) => PageLanguage.en,
        speed: 1.2,
        pitch: 1.0,
        gapSeconds: gapSeconds,
        autoAdvance: autoAdvance,
        onIndexChanged: indexChanges.add,
      );

  test('playAt speaks line and sets language/speed/pitch', () async {
    final fake = _FakeTtsEngine();
    final container = ProviderContainer(
      overrides: [ttsEngineProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    final changes = <int>[];
    final controller = container.read(ttsProvider.notifier);
    await controller.playAt(0, makeReq(changes));

    expect(container.read(ttsProvider).status, TtsPlaybackStatus.playing);
    expect(fake.spoken, ['Line one.']);
    expect(fake.languages, ['en-IN']);
    expect(fake.speeds, [1.2]);
    expect(changes, [0]);
  });

  test('autoAdvance moves to next line on completion', () async {
    final fake = _FakeTtsEngine();
    final container = ProviderContainer(
      overrides: [ttsEngineProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    final changes = <int>[];
    final controller = container.read(ttsProvider.notifier);
    await controller.playAt(0, makeReq(changes));
    await fake.simulateComplete();

    expect(container.read(ttsProvider).currentIndex, 1);
    expect(fake.spoken, ['Line one.', 'Line two.']);
  });

  test('pause cancels pending gap and stops engine', () async {
    final fake = _FakeTtsEngine();
    final container = ProviderContainer(
      overrides: [ttsEngineProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    final changes = <int>[];
    final controller = container.read(ttsProvider.notifier);
    await controller.playAt(0, makeReq(changes, gapSeconds: 1));
    await fake.simulateComplete();
    expect(container.read(ttsProvider).status, TtsPlaybackStatus.waitingGap);

    await controller.pause();
    expect(container.read(ttsProvider).status, TtsPlaybackStatus.paused);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    expect(fake.spoken, ['Line one.']);
  });

  test('next, previous, and repeat speak expected lines', () async {
    final fake = _FakeTtsEngine();
    final container = ProviderContainer(
      overrides: [ttsEngineProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    final req = makeReq([]);
    final controller = container.read(ttsProvider.notifier);
    await controller.playAt(0, req);
    await controller.next(req);
    await controller.repeat(req);
    await controller.previous(req);

    expect(fake.spoken, ['Line one.', 'Line two.', 'Line two.', 'Line one.']);
  });

  test('missing offline voice stops playback and sets missingVoiceLang', () async {
    final fake = _FakeTtsEngine()..voiceAvailable = false;
    final container = ProviderContainer(
      overrides: [ttsEngineProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    final controller = container.read(ttsProvider.notifier);
    await controller.playAt(0, makeReq([]));

    final state = container.read(ttsProvider);
    expect(state.status, TtsPlaybackStatus.idle);
    expect(state.missingVoiceLang, 'en-IN');
    expect(fake.spoken, isEmpty);
  });
}
