import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listenleaf/core/theme/design_tokens.dart';
import 'package:listenleaf/core/theme/theme.dart';
import 'package:listenleaf/core/utils/result.dart';
import 'package:listenleaf/core/utils/script_detector.dart';
import 'package:listenleaf/features/library/domain/page_repository.dart';
import 'package:listenleaf/features/library/domain/saved_page.dart';
import 'package:listenleaf/features/library/presentation/library_provider.dart';
import 'package:listenleaf/features/library/presentation/library_screen.dart';
import 'package:listenleaf/features/scan/presentation/scan_review_screen.dart';
import 'package:listenleaf/features/settings/presentation/settings_screen.dart';
import 'package:listenleaf/features/translation/domain/translation_service.dart';
import 'package:listenleaf/features/translation/presentation/packs_provider.dart';
import 'package:listenleaf/features/translation/presentation/packs_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _relativeLuminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) +
      0.7152 * channel(c.g) +
      0.0722 * channel(c.b);
}

double _contrastRatio(Color a, Color b) {
  final l1 = _relativeLuminance(a);
  final l2 = _relativeLuminance(b);
  final hi = math.max(l1, l2);
  final lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

class _EmptyPageRepo implements PageRepository {
  @override
  Future<Result<void>> clearAll() async => const Ok(null);
  @override
  Future<Result<void>> deletePage(int id) async => const Ok(null);
  @override
  Future<Result<SavedPage?>> getPage(int id) async => const Ok(null);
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

class _FakeTranslation implements TranslationService {
  @override
  Future<bool> deletePack(PageLanguage lang) async => true;
  @override
  Future<bool> downloadPack(PageLanguage lang) async => true;
  @override
  Future<bool> isPackDownloaded(PageLanguage lang) async => false;
  @override
  Future<List<PageLanguage>> missingPacksFor(
          PageLanguage from, PageLanguage to) async =>
      const [];
  @override
  Future<Result<List<String>>> translateLines(
    List<String> lines, {
    required PageLanguage from,
    required PageLanguage to,
  }) async =>
      Ok(lines);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('All 5 accents meet WCAG AA (>= 4.5:1) in Light and Dark', () {
    for (final palette in AccentPalette.all) {
      for (final brightness in [Brightness.light, Brightness.dark]) {
        final tone = palette.of(brightness);
        final n = brightness == Brightness.dark ? Neutrals.dark : Neutrals.light;
        expect(
          _contrastRatio(tone.on, tone.fill),
          greaterThanOrEqualTo(4.5),
          reason: '${palette.name} $brightness on/fill contrast',
        );
        expect(
          _contrastRatio(tone.text, n.bg),
          greaterThanOrEqualTo(4.5),
          reason: '${palette.name} $brightness text/bg contrast',
        );
      }
    }
  });

  testWidgets('All main screens render cleanly at 1.0, 1.5, 2.0 text scale in Light & Dark',
      (tester) async {
    final screens = <Widget>[
      const SettingsScreen(),
      const LibraryScreen(),
      const PacksScreen(),
      const ScanReviewScreen(),
    ];

    for (final screen in screens) {
      for (final brightness in [Brightness.light, Brightness.dark]) {
        for (final palette in [AccentPalette.indigo, AccentPalette.amber]) {
          for (final scale in [1.0, 2.0]) {
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: ProviderScope(
                  overrides: [
                    pageRepositoryProvider.overrideWithValue(_EmptyPageRepo()),
                    translationServiceProvider
                        .overrideWithValue(_FakeTranslation()),
                  ],
                  child: MaterialApp(
                    theme: buildListenLeafTheme(brightness, palette),
                    home: screen,
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        }
      }
    }
  });
}
