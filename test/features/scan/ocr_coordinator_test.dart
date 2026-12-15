import 'package:flutter_test/flutter_test.dart';
import 'package:listenleaf/core/utils/line_splitter.dart';
import 'package:listenleaf/core/utils/result.dart';
import 'package:listenleaf/core/utils/script_detector.dart';
import 'package:listenleaf/features/scan/data/ocr_coordinator.dart';
import 'package:listenleaf/features/scan/data/tesseract_ocr_engine.dart';
import 'package:listenleaf/features/scan/domain/ocr_engine.dart';
import 'package:listenleaf/features/settings/domain/app_settings.dart';

class _RecordingEngine implements OcrEngine {
  _RecordingEngine(this.responses);
  final Map<PageLanguage, Result<OcrResult>> responses;
  final List<PageLanguage> calls = [];

  @override
  Future<Result<OcrResult>> recognize(String imagePath, PageLanguage language) async {
    calls.add(language);
    return responses[language] ?? const Err(OcrEmpty());
  }
}

OcrResult _okResult(String text, PageLanguage lang) => OcrResult(
      lines: [TextLine(index: 0, text: text)],
      language: lang,
      rawText: text,
    );

void main() {
  test('Explicit language routes to the right engine', () async {
    final mlKit = _RecordingEngine({
      PageLanguage.en: Ok(_okResult('English text here.', PageLanguage.en)),
      PageLanguage.hi: Ok(_okResult('यह हिंदी पाठ है।', PageLanguage.hi)),
    });
    final tess = _RecordingEngine({
      PageLanguage.gu: Ok(_okResult('આ ગુજરાતી પાઠ છે.', PageLanguage.gu)),
    });

    final coord = OcrCoordinator(mlKitEngine: mlKit, tesseractEngine: tess);

    final en = await coord.recognize('p.jpg', DefaultPageLanguage.en);
    final hi = await coord.recognize('p.jpg', DefaultPageLanguage.hi);
    final gu = await coord.recognize('p.jpg', DefaultPageLanguage.gu);

    expect((en as Ok<OcrResult>).value.language, PageLanguage.en);
    expect((hi as Ok<OcrResult>).value.language, PageLanguage.hi);
    expect((gu as Ok<OcrResult>).value.language, PageLanguage.gu);
    expect(mlKit.calls, [PageLanguage.en, PageLanguage.hi]);
    expect(tess.calls, [PageLanguage.gu]);
  });

  test('Auto returns Hindi when ML Kit Devanagari is reliable', () async {
    final mlKit = _RecordingEngine({
      PageLanguage.hi: Ok(_okResult('यह एक अच्छी किताब है।', PageLanguage.hi)),
    });
    final tess = _RecordingEngine({});
    final coord = OcrCoordinator(mlKitEngine: mlKit, tesseractEngine: tess);

    final res = await coord.recognize('p.jpg', DefaultPageLanguage.auto);
    expect((res as Ok<OcrResult>).value.language, PageLanguage.hi);
    expect(mlKit.calls, [PageLanguage.hi]);
    expect(tess.calls, isEmpty);
  });

  test('Auto falls back to ML Kit Latin when Devanagari is not detected', () async {
    final mlKit = _RecordingEngine({
      PageLanguage.hi: const Err(OcrEmpty()),
      PageLanguage.en: Ok(_okResult('Reading aloud is helpful.', PageLanguage.en)),
    });
    final tess = _RecordingEngine({});
    final coord = OcrCoordinator(mlKitEngine: mlKit, tesseractEngine: tess);

    final res = await coord.recognize('p.jpg', DefaultPageLanguage.auto);
    expect((res as Ok<OcrResult>).value.language, PageLanguage.en);
    expect(mlKit.calls, [PageLanguage.hi, PageLanguage.en]);
    expect(tess.calls, isEmpty);
  });

  test('Auto falls back to Tesseract when ML Kit returns garbage or < 8 letters', () async {
    final mlKit = _RecordingEngine({
      PageLanguage.hi: Ok(_okResult('ab', PageLanguage.hi)),
      PageLanguage.en: Ok(_okResult('123 !@#', PageLanguage.en)),
    });
    final tess = _RecordingEngine({});
    bool fallbackCalled = false;
    final coord = OcrCoordinator(
      mlKitEngine: mlKit,
      tesseractEngine: tess,
      tesseractAutoFallback: (_) async {
        fallbackCalled = true;
        return Ok(_okResult('આ ગુજરાતી પાઠ છે.', PageLanguage.gu));
      },
    );

    final res = await coord.recognize('p.jpg', DefaultPageLanguage.auto);
    expect(fallbackCalled, isTrue);
    expect((res as Ok<OcrResult>).value.language, PageLanguage.gu);
  });

  test('TesseractOcrEngine.textToResult detects Gujarati and splits lines', () {
    final res = TesseractOcrEngine.textToResult(
      'આ પહેલું વાક્ય છે. આ બીજું વાક્ય છે.',
    );
    expect(res.isOk, isTrue);
    final ocr = (res as Ok<OcrResult>).value;
    expect(ocr.language, PageLanguage.gu);
    expect(ocr.lines.length, 2);
  });
}
