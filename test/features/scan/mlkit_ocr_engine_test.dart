import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listenleaf/core/utils/line_splitter.dart';
import 'package:listenleaf/core/utils/result.dart';
import 'package:listenleaf/core/utils/script_detector.dart';
import 'package:listenleaf/features/scan/data/mlkit_ocr_engine.dart';
import 'package:listenleaf/features/scan/data/ocr_coordinator.dart';
import 'package:listenleaf/features/scan/domain/ocr_engine.dart';
import 'package:listenleaf/features/scan/presentation/scan_flow_provider.dart';
import 'package:listenleaf/features/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeOcrEngine implements OcrEngine {
  _FakeOcrEngine(this.result);
  final Result<OcrResult> result;

  @override
  Future<Result<OcrResult>> recognize(String imagePath, PageLanguage language) async =>
      result;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('MlKitOcrEngine.blocksToResult orders English blocks top-to-bottom', () {
    final res = MlKitOcrEngine.blocksToResult(
      const [
        OcrBlockInput(
          top: 120,
          lines: [OcrLineInput(text: 'Second paragraph.', top: 120)],
        ),
        OcrBlockInput(
          top: 20,
          lines: [OcrLineInput(text: 'First paragraph.', top: 20)],
        ),
      ],
      'Second paragraph.\nFirst paragraph.',
      PageLanguage.en,
    );

    expect(res.isOk, isTrue);
    final ocr = (res as Ok<OcrResult>).value;
    expect(ocr.lines.map((l) => l.text).toList(), [
      'First paragraph.',
      'Second paragraph.',
    ]);
    expect(ocr.language, PageLanguage.en);
  });

  test('MlKitOcrEngine.blocksToResult splits Hindi danda lines cleanly', () {
    final res = MlKitOcrEngine.blocksToResult(
      const [
        OcrBlockInput(
          top: 10,
          lines: [
            OcrLineInput(text: 'यह एक किताब है। पढ़ना आसान है।', top: 10),
          ],
        ),
      ],
      'यह एक किताब है। पढ़ना आसान है।',
      PageLanguage.hi,
    );

    expect(res.isOk, isTrue);
    final ocr = (res as Ok<OcrResult>).value;
    expect(ocr.lines.map((l) => l.text).toList(), [
      'यह एक किताब है।',
      'पढ़ना आसान है।',
    ]);
    expect(ocr.language, PageLanguage.hi);
  });

  test('MlKitOcrEngine.blocksToResult returns OcrEmpty when empty', () {
    final res = MlKitOcrEngine.blocksToResult(const [], '   ', PageLanguage.en);
    expect(res.isErr, isTrue);
    expect((res as Err<OcrResult>).failure, isA<OcrEmpty>());
  });

  test('ScanFlowNotifier transitions to done on OCR success', () async {
    final fake = _FakeOcrEngine(
      const Ok(
        OcrResult(
          lines: [TextLine(index: 0, text: 'Hello world.')],
          language: PageLanguage.en,
          rawText: 'Hello world.',
        ),
      ),
    );
    final container = ProviderContainer(
      overrides: [
        ocrCoordinatorProvider.overrideWithValue(
          OcrCoordinator(mlKitEngine: fake, tesseractEngine: fake),
        ),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(scanFlowProvider.notifier);
    notifier.state = const ScanFlowState(
      step: ScanStep.ready,
      enhancedPath: 'dummy.jpg',
      selectedLanguage: DefaultPageLanguage.en,
    );

    await notifier.runOcr();
    final state = container.read(scanFlowProvider);
    expect(state.step, ScanStep.done);
    expect(state.ocrResult?.lines.length, 1);
  });

  test('ScanFlowNotifier transitions to ocrEmpty on OcrEmpty', () async {
    final fake = _FakeOcrEngine(const Err(OcrEmpty()));
    final container = ProviderContainer(
      overrides: [
        ocrCoordinatorProvider.overrideWithValue(
          OcrCoordinator(mlKitEngine: fake, tesseractEngine: fake),
        ),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(scanFlowProvider.notifier);
    notifier.state = const ScanFlowState(
      step: ScanStep.ready,
      enhancedPath: 'dummy.jpg',
    );

    await notifier.runOcr();
    expect(container.read(scanFlowProvider).step, ScanStep.ocrEmpty);
  });
}
