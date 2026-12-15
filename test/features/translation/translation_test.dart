import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listenleaf/core/l10n/strings.dart';
import 'package:listenleaf/core/theme/design_tokens.dart';
import 'package:listenleaf/core/theme/theme.dart';
import 'package:listenleaf/core/utils/result.dart';
import 'package:listenleaf/core/utils/script_detector.dart';
import 'package:listenleaf/features/library/domain/page_repository.dart';
import 'package:listenleaf/features/library/domain/saved_page.dart';
import 'package:listenleaf/features/library/presentation/library_provider.dart';
import 'package:listenleaf/features/reader/domain/reader_state.dart';
import 'package:listenleaf/features/reader/presentation/reader_provider.dart';
import 'package:listenleaf/features/translation/domain/translation_service.dart';
import 'package:listenleaf/features/translation/presentation/packs_provider.dart';
import 'package:listenleaf/features/translation/presentation/packs_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeTranslationService implements TranslationService {
  final Set<PageLanguage> downloaded = {PageLanguage.en};

  @override
  Future<bool> isPackDownloaded(PageLanguage lang) async =>
      downloaded.contains(lang);

  @override
  Future<bool> downloadPack(PageLanguage lang) async {
    downloaded.add(lang);
    return true;
  }

  @override
  Future<bool> deletePack(PageLanguage lang) async {
    downloaded.remove(lang);
    return true;
  }

  @override
  Future<List<PageLanguage>> missingPacksFor(
    PageLanguage from,
    PageLanguage to,
  ) async {
    if (from == to) return const [];
    final req = <PageLanguage>{from, to};
    if (from != PageLanguage.en && to != PageLanguage.en) {
      req.add(PageLanguage.en);
    }
    return req.where((l) => !downloaded.contains(l)).toList();
  }

  @override
  Future<Result<List<String>>> translateLines(
    List<String> lines, {
    required PageLanguage from,
    required PageLanguage to,
  }) async {
    final missing = await missingPacksFor(from, to);
    if (missing.isNotEmpty) {
      return Err(PackMissing(missing.first.code));
    }
    return Ok(lines.map((l) => '[${to.code}] $l').toList());
  }
}

class _FakePageRepo implements PageRepository {
  @override
  Future<Result<void>> clearAll() async => const Ok(null);
  @override
  Future<Result<void>> deletePage(int id) async => const Ok(null);
  @override
  Future<Result<SavedPage?>> getPage(int id) async => const Ok(
        SavedPage(
          id: 1,
          title: 'Test',
          createdAt: 0,
          updatedAt: 0,
          language: PageLanguage.en,
          isFavorite: false,
          imagePath: '',
          thumbPath: '',
          text: 'Hello.\nWorld.',
          edited: false,
        ),
      );
  @override
  Future<Result<SavedPage>> insertPage({
    required String title,
    required PageLanguage language,
    required String sourceImagePath,
    required String text,
  }) async =>
      const Err(StorageFailure());
  @override
  Future<Result<List<SavedPage>>> listPages({
    String? query,
    bool favoritesOnly = false,
  }) async =>
      const Ok([]);
  @override
  Future<Result<void>> renamePage(int id, String title) async => const Ok(null);
  @override
  Future<Result<void>> restorePage(SavedPage page) async => const Ok(null);
  @override
  Future<Result<void>> toggleFavorite(int id, bool isFavorite) async =>
      const Ok(null);
  @override
  Future<Result<void>> updateText(int id, String text) async => const Ok(null);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('PacksNotifier downloads and deletes packs', () async {
    final service = _FakeTranslationService();
    final container = ProviderContainer(
      overrides: [translationServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    final initial = await container.read(packsProvider.future);
    expect(
      initial.firstWhere((p) => p.language == PageLanguage.en).status,
      PackStatus.ready,
    );
    expect(
      initial.firstWhere((p) => p.language == PageLanguage.hi).status,
      PackStatus.notDownloaded,
    );

    await container.read(packsProvider.notifier).download(PageLanguage.hi);
    final afterDl = container.read(packsProvider).value!;
    expect(
      afterDl.firstWhere((p) => p.language == PageLanguage.hi).status,
      PackStatus.ready,
    );

    await container.read(packsProvider.notifier).delete(PageLanguage.hi);
    final afterDel = container.read(packsProvider).value!;
    expect(
      afterDel.firstWhere((p) => p.language == PageLanguage.hi).status,
      PackStatus.notDownloaded,
    );
  });

  test('Hindi to Gujarati requires English pivot pack (D12)', () async {
    final service = _FakeTranslationService()
      ..downloaded.clear()
      ..downloaded.addAll({PageLanguage.hi, PageLanguage.gu});
    final missing = await service.missingPacksFor(PageLanguage.hi, PageLanguage.gu);
    expect(missing, [PageLanguage.en]);
  });

  test('ReaderNotifier translates, updates TTS displayedLanguage, and toggles per line',
      () async {
    final service = _FakeTranslationService()..downloaded.add(PageLanguage.hi);
    final container = ProviderContainer(
      overrides: [
        translationServiceProvider.overrideWithValue(service),
        pageRepositoryProvider.overrideWithValue(_FakePageRepo()),
      ],
    );
    addTearDown(container.dispose);

    container.read(readerProvider('1'));
    await Future<void>.delayed(Duration.zero);

    final notifier = container.read(readerProvider('1').notifier);
    final ok = await notifier.setTargetLanguage(PageLanguage.hi);
    expect(ok, isTrue);

    final state = container.read(readerProvider('1'));
    expect(state.lines[0].displayedText, '[hi] Hello.');
    expect(state.displayedLanguageFor(0), PageLanguage.hi);

    notifier.toggleLineViewMode(0);
    final toggled = container.read(readerProvider('1'));
    expect(toggled.lines[0].viewMode, LineViewMode.original);
    expect(toggled.displayedLanguageFor(0), PageLanguage.en);
    expect(toggled.displayedLanguageFor(1), PageLanguage.hi);
  });

  test('ReaderNotifier returns false when pack is missing', () async {
    final service = _FakeTranslationService();
    final container = ProviderContainer(
      overrides: [
        translationServiceProvider.overrideWithValue(service),
        pageRepositoryProvider.overrideWithValue(_FakePageRepo()),
      ],
    );
    addTearDown(container.dispose);

    container.read(readerProvider('1'));
    await Future<void>.delayed(Duration.zero);

    final ok = await container
        .read(readerProvider('1').notifier)
        .setTargetLanguage(PageLanguage.gu);
    expect(ok, isFalse);
    expect(container.read(readerProvider('1')).targetLanguage, isNull);
  });

  testWidgets('PacksScreen renders status and dependency note', (tester) async {
    final service = _FakeTranslationService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [translationServiceProvider.overrideWithValue(service)],
        child: MaterialApp(
          theme: buildListenLeafTheme(Brightness.light, AccentPalette.indigo),
          home: const PacksScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.packsTitle), findsOneWidget);
    expect(find.textContaining(AppStrings.packsStatusReady), findsOneWidget);
    expect(find.text(AppStrings.packsDependencyNote), findsNWidgets(2));
  });
}
