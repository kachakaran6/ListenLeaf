import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listenleaf/app.dart';
import 'package:listenleaf/core/l10n/strings.dart';
import 'package:listenleaf/core/theme/design_tokens.dart';
import 'package:listenleaf/core/theme/theme.dart';
import 'package:listenleaf/core/utils/result.dart';
import 'package:listenleaf/core/utils/script_detector.dart';
import 'package:listenleaf/core/widgets/state_views.dart';
import 'package:listenleaf/features/library/domain/page_repository.dart';
import 'package:listenleaf/features/library/domain/saved_page.dart';
import 'package:listenleaf/features/library/presentation/library_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePageRepository implements PageRepository {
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
      const Err(StorageFailure('unused'));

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

  testWidgets('Home shell renders and switches tabs', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [pageRepositoryProvider.overrideWithValue(_FakePageRepository())],
        child: const ListenLeafApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.tagline), findsOneWidget);
    expect(find.text(AppStrings.scanPage), findsOneWidget);
    expect(find.text(AppStrings.uploadImage), findsOneWidget);

    await tester.tap(find.text(AppStrings.navLibrary));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.libraryEmptyTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.navSettings));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.settingsPreviewLabel), findsOneWidget);
  });

  testWidgets('All 5 accents build in light and dark without error', (tester) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      for (final palette in AccentPalette.all) {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildListenLeafTheme(brightness, palette),
            home: const Scaffold(
              body: EmptyView(title: 'Test', subtitle: 'Subtitle'),
            ),
          ),
        );
        expect(find.text('Test'), findsOneWidget);
      }
    }
  });

  testWidgets('HomeScreen does not overflow at 1.0, 1.5, 2.0 text scale', (tester) async {
    for (final scale in [1.0, 1.5, 2.0]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: const ProviderScope(child: ListenLeafApp()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
