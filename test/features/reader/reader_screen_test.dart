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
import 'package:listenleaf/features/reader/presentation/reader_provider.dart';
import 'package:listenleaf/features/reader/presentation/reader_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePageRepo implements PageRepository {
  _FakePageRepo(this.page);
  final SavedPage page;

  @override
  Future<Result<void>> clearAll() async => const Ok(null);

  @override
  Future<Result<void>> deletePage(int id) async => const Ok(null);

  @override
  Future<Result<SavedPage?>> getPage(int id) async => Ok(page);

  @override
  Future<Result<SavedPage>> insertPage({
    required String title,
    required PageLanguage language,
    required String sourceImagePath,
    required String text,
  }) async =>
      Ok(page);

  @override
  Future<Result<List<SavedPage>>> listPages({
    String? query,
    bool favoritesOnly = false,
  }) async =>
      Ok([page]);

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

SavedPage _samplePage() => const SavedPage(
      id: 1,
      title: 'Sample Chapter',
      createdAt: 1700000000000,
      updatedAt: 1700000000000,
      language: PageLanguage.en,
      isFavorite: false,
      imagePath: '',
      thumbPath: '',
      text: 'First line.\nSecond line.\nThird line.',
      edited: false,
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('ReaderScreen renders lines, selects on tap, and toggles focus mode',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pageRepositoryProvider.overrideWithValue(_FakePageRepo(_samplePage())),
        ],
        child: MaterialApp(
          theme: buildListenLeafTheme(Brightness.light, AccentPalette.indigo),
          home: const ReaderScreen(pageId: '1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('First line.'), findsOneWidget);
    expect(find.text('Second line.'), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);

    await tester.tap(find.text('Second line.'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);

    // Toggle focus mode off -> all lines at opacity 1.0
    await tester.tap(find.byTooltip(AppStrings.readerFocusMode));
    await tester.pumpAndSettle();
    final opacities = tester.widgetList<AnimatedOpacity>(
      find.byType(AnimatedOpacity),
    );
    expect(opacities.every((o) => o.opacity == 1.0), isTrue);
  });

  testWidgets('ReaderScreen supports per-line original/translated toggle',
      (tester) async {
    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pageRepositoryProvider.overrideWithValue(_FakePageRepo(_samplePage())),
        ],
        child: Builder(
          builder: (ctx) {
            container = ProviderScope.containerOf(ctx);
            return MaterialApp(
              theme: buildListenLeafTheme(Brightness.dark, AccentPalette.amber),
              home: const ReaderScreen(pageId: '1'),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    container.read(readerProvider('1').notifier).applyTranslations(
          translatedLines: ['पहली पंक्ति।', 'दूसरी पंक्ति।', 'तीसरी पंक्ति।'],
          targetLanguage: PageLanguage.hi,
        );
    await tester.pumpAndSettle();

    expect(find.text('पहली पंक्ति।'), findsOneWidget);

    await tester.tap(find.text(AppStrings.readerShowOriginal).first);
    await tester.pumpAndSettle();
    expect(find.text('First line.'), findsOneWidget);
  });

  testWidgets('ReaderScreen builds without overflow at 1.0, 1.5, 2.0 text scale',
      (tester) async {
    for (final scale in [1.0, 1.5, 2.0]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: ProviderScope(
            overrides: [
              pageRepositoryProvider
                  .overrideWithValue(_FakePageRepo(_samplePage())),
            ],
            child: MaterialApp(
              theme: buildListenLeafTheme(Brightness.dark, AccentPalette.indigo),
              home: const ReaderScreen(pageId: '1'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
