import '../../../core/utils/result.dart';
import '../../../core/utils/script_detector.dart';
import 'saved_page.dart';

abstract class PageRepository {
  Future<Result<List<SavedPage>>> listPages({
    String? query,
    bool favoritesOnly = false,
  });

  Future<Result<SavedPage?>> getPage(int id);

  Future<Result<SavedPage>> insertPage({
    required String title,
    required PageLanguage language,
    required String sourceImagePath,
    required String text,
  });

  Future<Result<void>> renamePage(int id, String title);

  Future<Result<void>> toggleFavorite(int id, bool isFavorite);

  Future<Result<void>> updateText(int id, String text);

  Future<Result<void>> deletePage(int id);

  Future<Result<void>> restorePage(SavedPage page);

  Future<Result<void>> clearAll();
}
