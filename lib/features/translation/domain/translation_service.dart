import '../../../core/utils/result.dart';
import '../../../core/utils/script_detector.dart';

enum PackStatus { notDownloaded, downloading, ready }

class LanguagePackInfo {
  const LanguagePackInfo({
    required this.language,
    required this.label,
    required this.approxSizeMb,
    required this.status,
    this.dependencyNote,
  });

  final PageLanguage language;
  final String label;
  final int approxSizeMb;
  final PackStatus status;
  final String? dependencyNote;

  LanguagePackInfo copyWith({PackStatus? status}) {
    return LanguagePackInfo(
      language: language,
      label: label,
      approxSizeMb: approxSizeMb,
      status: status ?? this.status,
      dependencyNote: dependencyNote,
    );
  }
}

abstract class TranslationService {
  Future<bool> isPackDownloaded(PageLanguage lang);
  Future<bool> downloadPack(PageLanguage lang);
  Future<bool> deletePack(PageLanguage lang);

  /// Returns any missing packs required for [from] -> [to] (including English pivot per D12).
  Future<List<PageLanguage>> missingPacksFor(PageLanguage from, PageLanguage to);

  Future<Result<List<String>>> translateLines(
    List<String> lines, {
    required PageLanguage from,
    required PageLanguage to,
  });
}
