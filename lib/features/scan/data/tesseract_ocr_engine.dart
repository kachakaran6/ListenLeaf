import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';
import '../../../core/utils/line_splitter.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/script_detector.dart';
import '../domain/ocr_engine.dart';

class TesseractOcrEngine implements OcrEngine {
  @override
  Future<Result<OcrResult>> recognize(
    String imagePath,
    PageLanguage language, {
    String? overrideTessLang,
  }) async {
    final tessLang = overrideTessLang ??
        switch (language) {
          PageLanguage.gu => 'guj+eng',
          PageLanguage.hi => 'hin+eng',
          PageLanguage.en => 'eng',
        };

    try {
      final rawText = await FlutterTesseractOcr.extractText(
        imagePath,
        language: tessLang,
        args: const {'preserve_interword_spaces': '1'},
      );
      return textToResult(rawText, fallbackLanguage: language);
    } catch (e) {
      return Err(OcrFailed(e.toString()));
    }
  }

  static Result<OcrResult> textToResult(
    String rawText, {
    PageLanguage fallbackLanguage = PageLanguage.gu,
  }) {
    final lines = LineSplitter.splitFromText(rawText);
    if (lines.isEmpty) {
      return const Err(OcrEmpty());
    }
    final joined = lines.map((l) => l.text).join('\n');
    final detected = ScriptDetector.letterCount(joined) >= 4
        ? ScriptDetector.detect(joined)
        : fallbackLanguage;
    return Ok(
      OcrResult(
        lines: lines,
        language: detected,
        rawText: joined,
      ),
    );
  }
}
