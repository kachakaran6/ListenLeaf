import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listenleaf/core/utils/result.dart';
import 'package:listenleaf/core/utils/script_detector.dart';
import 'package:listenleaf/features/library/domain/page_repository.dart';
import 'package:listenleaf/features/library/domain/saved_page.dart';
import 'package:listenleaf/features/library/presentation/library_provider.dart';
import 'package:listenleaf/features/reader/presentation/reader_provider.dart';
import 'package:listenleaf/features/settings/domain/app_settings.dart';
import 'package:listenleaf/features/settings/presentation/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TrackingPageRepo implements PageRepository {
  SavedPage page = const SavedPage(
    id: 7,
    title: 'Initial Title',
    createdAt: 0,
    updatedAt: 0,
    language: PageLanguage.en,
    isFavorite: false,
    imagePath: '',
    thumbPath: '',
    text: 'Old line.',
    edited: false,
  );
  bool cleared = false;

  @override
  Future<Result<void>> clearAll() async {
    cleared = true;
    return const Ok(null);
  }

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
      Ok(cleared ? [] : [page]);

  @override
  Future<Result<void>> renamePage(int id, String title) async {
    page = page.copyWith(title: title);
    return const Ok(null);
  }

  @override
  Future<Result<void>> restorePage(SavedPage page) async => const Ok(null);

  @override
  Future<Result<void>> toggleFavorite(int id, bool isFavorite) async =>
      const Ok(null);

  @override
  Future<Result<void>> updateText(int id, String text) async {
    page = page.copyWith(text: text, edited: true);
    return const Ok(null);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saveEditedText persists to repo and re-splits lines', () async {
    final repo = _TrackingPageRepo();
    final container = ProviderContainer(
      overrides: [pageRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    container.read(readerProvider('7'));
    await Future<void>.delayed(Duration.zero);

    await container
        .read(readerProvider('7').notifier)
        .saveEditedText('First sentence. Second sentence!\nThird line.');

    final state = container.read(readerProvider('7'));
    expect(state.lines.map((l) => l.originalText).toList(), [
      'First sentence.',
      'Second sentence!',
      'Third line.',
    ]);
    expect(repo.page.edited, isTrue);
    expect(repo.page.text, 'First sentence. Second sentence!\nThird line.');
  });

  test('renamePage persists title to repo and state', () async {
    final repo = _TrackingPageRepo();
    final container = ProviderContainer(
      overrides: [pageRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    container.read(readerProvider('7'));
    await Future<void>.delayed(Duration.zero);

    await container.read(readerProvider('7').notifier).renamePage('Physics Ch 2');
    expect(container.read(readerProvider('7')).title, 'Physics Ch 2');
    expect(repo.page.title, 'Physics Ch 2');
  });

  test('clearAll clears both library repo and settings', () async {
    final repo = _TrackingPageRepo();
    final container = ProviderContainer(
      overrides: [pageRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    await container
        .read(settingsProvider.notifier)
        .updateSettings((s) => s.copyWith(accentId: 'teal'));
    await container.read(libraryProvider.notifier).clearAll();
    await container.read(settingsProvider.notifier).resetAll();

    expect(repo.cleared, isTrue);
    expect(
      container.read(settingsProvider).value?.accentId,
      const AppSettings().accentId,
    );
  });
}
