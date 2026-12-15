import '../../../core/utils/line_splitter.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/script_detector.dart';

class OcrResult {
  const OcrResult({
    required this.lines,
    required this.language,
    required this.rawText,
  });

  final List<TextLine> lines;
  final PageLanguage language;
  final String rawText;
}

abstract class OcrEngine {
  Future<Result<OcrResult>> recognize(String imagePath, PageLanguage language);
}
