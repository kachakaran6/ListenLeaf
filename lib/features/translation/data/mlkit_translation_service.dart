import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/script_detector.dart';
import '../domain/translation_service.dart';

class MlKitTranslationService implements TranslationService {
  MlKitTranslationService({OnDeviceTranslatorModelManager? modelManager})
      : _modelManager = modelManager ?? OnDeviceTranslatorModelManager();

  final OnDeviceTranslatorModelManager _modelManager;

  static TranslateLanguage _toMlKit(PageLanguage lang) => switch (lang) {
        PageLanguage.en => TranslateLanguage.english,
        PageLanguage.hi => TranslateLanguage.hindi,
        PageLanguage.gu => TranslateLanguage.gujarati,
      };

  @override
  Future<bool> isPackDownloaded(PageLanguage lang) async {
    return _modelManager.isModelDownloaded(_toMlKit(lang).bcpCode);
  }

  @override
  Future<bool> downloadPack(PageLanguage lang) async {
    return _modelManager.downloadModel(
      _toMlKit(lang).bcpCode,
      isWifiRequired: false,
    );
  }

  @override
  Future<bool> deletePack(PageLanguage lang) async {
    return _modelManager.deleteModel(_toMlKit(lang).bcpCode);
  }

  @override
  Future<List<PageLanguage>> missingPacksFor(
    PageLanguage from,
    PageLanguage to,
  ) async {
    if (from == to) return const [];
    final required = <PageLanguage>{from, to};
    // DECISIONS D12: non-English pairs pivot via English.
    if (from != PageLanguage.en && to != PageLanguage.en) {
      required.add(PageLanguage.en);
    }
    final missing = <PageLanguage>[];
    for (final lang in required) {
      if (!await isPackDownloaded(lang)) {
        missing.add(lang);
      }
    }
    return missing;
  }

  @override
  Future<Result<List<String>>> translateLines(
    List<String> lines, {
    required PageLanguage from,
    required PageLanguage to,
  }) async {
    if (from == to || lines.isEmpty) {
      return Ok(lines);
    }

    final missing = await missingPacksFor(from, to);
    if (missing.isNotEmpty) {
      return Err(PackMissing(missing.first.code));
    }

    final translator = OnDeviceTranslator(
      sourceLanguage: _toMlKit(from),
      targetLanguage: _toMlKit(to),
    );
    try {
      final out = <String>[];
      for (final line in lines) {
        if (line.trim().isEmpty) {
          out.add(line);
        } else {
          out.add(await translator.translateText(line));
        }
      }
      return Ok(out);
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    } finally {
      await translator.close();
    }
  }
}
