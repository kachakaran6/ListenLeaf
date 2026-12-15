import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/utils/script_detector.dart';
import '../data/mlkit_translation_service.dart';
import '../domain/translation_service.dart';

final translationServiceProvider = Provider<TranslationService>(
  (ref) => MlKitTranslationService(),
);

class PacksNotifier extends AsyncNotifier<List<LanguagePackInfo>> {
  @override
  Future<List<LanguagePackInfo>> build() => _loadAll();

  Future<List<LanguagePackInfo>> _loadAll() async {
    final service = ref.read(translationServiceProvider);
    final entries = [
      (PageLanguage.en, AppStrings.settingsLangEn, 30, null),
      (PageLanguage.hi, AppStrings.settingsLangHi, 30, AppStrings.packsDependencyNote),
      (PageLanguage.gu, AppStrings.settingsLangGu, 30, AppStrings.packsDependencyNote),
    ];

    final out = <LanguagePackInfo>[];
    for (final (lang, label, sizeMb, note) in entries) {
      final downloaded = await service.isPackDownloaded(lang);
      out.add(
        LanguagePackInfo(
          language: lang,
          label: label,
          approxSizeMb: sizeMb,
          status: downloaded ? PackStatus.ready : PackStatus.notDownloaded,
          dependencyNote: note,
        ),
      );
    }
    return out;
  }

  Future<bool> download(PageLanguage lang) async {
    final current = state.value ?? await _loadAll();
    state = AsyncData([
      for (final p in current)
        p.language == lang ? p.copyWith(status: PackStatus.downloading) : p,
    ]);

    bool ok = false;
    try {
      ok = await ref.read(translationServiceProvider).downloadPack(lang);
    } catch (_) {
      ok = false;
    }
    state = AsyncData(await _loadAll());
    return ok;
  }

  Future<void> delete(PageLanguage lang) async {
    await ref.read(translationServiceProvider).deletePack(lang);
    state = AsyncData(await _loadAll());
  }
}

final packsProvider = AsyncNotifierProvider<PacksNotifier, List<LanguagePackInfo>>(
  PacksNotifier.new,
);
