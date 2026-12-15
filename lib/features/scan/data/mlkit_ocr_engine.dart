import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../../../core/utils/line_splitter.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/script_detector.dart';
import '../domain/ocr_engine.dart';

class MlKitOcrEngine implements OcrEngine {
  @override
  Future<Result<OcrResult>> recognize(String imagePath, PageLanguage language) async {
    final script = switch (language) {
      PageLanguage.hi => TextRecognitionScript.devanagiri,
      PageLanguage.en || PageLanguage.gu => TextRecognitionScript.latin,
    };

    final recognizer = TextRecognizer(script: script);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await recognizer.processImage(inputImage);

      final blockInputs = recognized.blocks
          .map(
            (b) => OcrBlockInput(
              top: b.boundingBox.top,
              left: b.boundingBox.left,
              lines: b.lines
                  .map(
                    (l) => OcrLineInput(
                      text: l.text,
                      top: l.boundingBox.top,
                      left: l.boundingBox.left,
                    ),
                  )
                  .toList(),
            ),
          )
          .toList();

      return blocksToResult(blockInputs, recognized.text, language);
    } catch (e) {
      return Err(OcrFailed(e.toString()));
    } finally {
      await recognizer.close();
    }
  }

  /// Pure helper for converting OCR blocks to an [OcrResult], unit-testable without native channels.
  static Result<OcrResult> blocksToResult(
    List<OcrBlockInput> blocks,
    String rawText,
    PageLanguage requestedLanguage,
  ) {
    final lines = LineSplitter.splitFromBlocks(blocks);
    if (lines.isEmpty && rawText.trim().isEmpty) {
      return const Err(OcrEmpty());
    }
    final resolvedLines =
        lines.isNotEmpty ? lines : LineSplitter.splitFromText(rawText);
    if (resolvedLines.isEmpty) {
      return const Err(OcrEmpty());
    }
    final detected = ScriptDetector.detect(
      resolvedLines.map((l) => l.text).join(' '),
    );
    return Ok(
      OcrResult(
        lines: resolvedLines,
        language: requestedLanguage == PageLanguage.en && detected != PageLanguage.en
            ? detected
            : requestedLanguage,
        rawText: resolvedLines.map((l) => l.text).join('\n'),
      ),
    );
  }
}
