import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/file_store.dart';
import '../../../core/utils/script_detector.dart';
import '../data/app_database.dart';
import '../data/sqflite_page_repository.dart';
import '../domain/page_repository.dart';
import '../domain/saved_page.dart';

final fileStoreProvider = Provider<FileStore>((ref) => FileStore());
final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase());
final pageRepositoryProvider = Provider<PageRepository>((ref) {
  return SqflitePageRepository(
    database: ref.read(appDatabaseProvider),
    fileStore: ref.read(fileStoreProvider),
  );
});

class LibraryFilterNotifier extends Notifier<({String query, bool favoritesOnly, bool grid})> {
  @override
  ({String query, bool favoritesOnly, bool grid}) build() =>
      (query: '', favoritesOnly: false, grid: false);

  void setQuery(String q) => state = (
        query: q,
        favoritesOnly: state.favoritesOnly,
        grid: state.grid,
      );

  void toggleFavoritesOnly() => state = (
        query: state.query,
        favoritesOnly: !state.favoritesOnly,
        grid: state.grid,
      );

  void toggleGrid() => state = (
        query: state.query,
        favoritesOnly: state.favoritesOnly,
        grid: !state.grid,
      );
}

final libraryFilterProvider = NotifierProvider<LibraryFilterNotifier,
    ({String query, bool favoritesOnly, bool grid})>(
  LibraryFilterNotifier.new,
);

class LibraryNotifier extends AsyncNotifier<List<SavedPage>> {
  @override
  Future<List<SavedPage>> build() async {
    final filter = ref.watch(libraryFilterProvider);
    final res = await ref.read(pageRepositoryProvider).listPages(
          query: filter.query,
          favoritesOnly: filter.favoritesOnly,
        );
    return res.when(
      ok: (pages) => pages,
      err: (f) => throw Exception(f.details ?? 'Database error'),
    );
  }

  Future<SavedPage?> savePage({
    required String title,
    required PageLanguage language,
    required String sourceImagePath,
    required String text,
  }) async {
    final res = await ref.read(pageRepositoryProvider).insertPage(
          title: title,
          language: language,
          sourceImagePath: sourceImagePath,
          text: text,
        );
    return res.when(
      ok: (page) {
        ref.invalidateSelf();
        return page;
      },
      err: (_) => null,
    );
  }

  Future<void> rename(int id, String newTitle) async {
    await ref.read(pageRepositoryProvider).renamePage(id, newTitle);
    ref.invalidateSelf();
  }

  Future<void> toggleFavorite(SavedPage page) async {
    await ref
        .read(pageRepositoryProvider)
        .toggleFavorite(page.id, !page.isFavorite);
    ref.invalidateSelf();
  }

  Future<void> delete(SavedPage page) async {
    await ref.read(pageRepositoryProvider).deletePage(page.id);
    ref.invalidateSelf();
  }

  Future<void> restore(SavedPage page) async {
    await ref.read(pageRepositoryProvider).restorePage(page);
    ref.invalidateSelf();
  }

  Future<void> deleteFiles(SavedPage page) async {
    await ref
        .read(fileStoreProvider)
        .deletePageFiles(page.imagePath, page.thumbPath);
  }

  Future<void> clearAll() async {
    await ref.read(pageRepositoryProvider).clearAll();
    ref.invalidateSelf();
  }
}

final libraryProvider = AsyncNotifierProvider<LibraryNotifier, List<SavedPage>>(
  LibraryNotifier.new,
);
