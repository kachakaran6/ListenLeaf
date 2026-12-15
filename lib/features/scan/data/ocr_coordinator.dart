import '../../../core/utils/result.dart';
import '../../../core/utils/script_detector.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/ocr_engine.dart';

class OcrCoordinator {
  OcrCoordinator({
    required this.mlKitEngine,
    required this.tesseractEngine,
    this.tesseractAutoFallback,
  });

  final OcrEngine mlKitEngine;
  final OcrEngine tesseractEngine;
  final Future<Result<OcrResult>> Function(String imagePath)?
      tesseractAutoFallback;

  Future<Result<OcrResult>> recognize(
    String imagePath,
    DefaultPageLanguage choice,
  ) async {
    return switch (choice) {
      DefaultPageLanguage.en => mlKitEngine.recognize(imagePath, PageLanguage.en),
      DefaultPageLanguage.hi => mlKitEngine.recognize(imagePath, PageLanguage.hi),
      DefaultPageLanguage.gu =>
        tesseractEngine.recognize(imagePath, PageLanguage.gu),
      DefaultPageLanguage.auto => _recognizeAuto(imagePath),
    };
  }

  Future<Result<OcrResult>> _recognizeAuto(String imagePath) async {
    // 1. Try ML Kit Devanagari first (DECISIONS D6).
    final hiRes = await mlKitEngine.recognize(imagePath, PageLanguage.hi);
    if (hiRes is Ok<OcrResult> &&
        ScriptDetector.isReliableMlKitResult(hiRes.value.rawText) &&
        ScriptDetector.detect(hiRes.value.rawText) == PageLanguage.hi) {
      return hiRes;
    }

    // 2. Try ML Kit Latin.
    final enRes = await mlKitEngine.recognize(imagePath, PageLanguage.en);
    if (enRes is Ok<OcrResult> &&
        ScriptDetector.isReliableMlKitResult(enRes.value.rawText) &&
        ScriptDetector.detect(enRes.value.rawText) == PageLanguage.en) {
      return enRes;
    }

    // 3. Fallback to Tesseract (guj+hin+eng) for Gujarati or hard pages.
    if (tesseractAutoFallback != null) {
      return tesseractAutoFallback!(imagePath);
    }
    return tesseractEngine.recognize(imagePath, PageLanguage.gu);
  }
}
