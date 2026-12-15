import '../../../core/services/file_store.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/script_detector.dart';
import '../domain/page_repository.dart';
import '../domain/saved_page.dart';
import 'app_database.dart';

class SqflitePageRepository implements PageRepository {
  SqflitePageRepository({
    required this.database,
    required this.fileStore,
  });

  final AppDatabase database;
  final FileStore fileStore;

  @override
  Future<Result<List<SavedPage>>> listPages({
    String? query,
    bool favoritesOnly = false,
  }) async {
    try {
      final db = await database.database;
      final whereClauses = <String>[];
      final whereArgs = <Object?>[];

      if (favoritesOnly) {
        whereClauses.add('is_favorite = ?');
        whereArgs.add(1);
      }
      if (query != null && query.trim().isNotEmpty) {
        final like = '%${query.trim()}%';
        whereClauses.add('(title LIKE ? OR text LIKE ?)');
        whereArgs.addAll([like, like]);
      }

      final rows = await db.query(
        'pages',
        where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
        whereArgs: whereArgs.isEmpty ? null : whereArgs,
        orderBy: 'created_at DESC',
      );
      return Ok(rows.map(_fromRow).toList());
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<SavedPage?>> getPage(int id) async {
    try {
      final db = await database.database;
      final rows = await db.query('pages', where: 'id = ?', whereArgs: [id]);
      if (rows.isEmpty) return const Ok(null);
      return Ok(_fromRow(rows.first));
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<SavedPage>> insertPage({
    required String title,
    required PageLanguage language,
    required String sourceImagePath,
    required String text,
  }) async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final fileKey = 'page_$now';
      String imagePath = '';
      String thumbPath = '';

      if (sourceImagePath.isNotEmpty) {
        final saved = await fileStore.savePageImages(
          sourcePath: sourceImagePath,
          fileKey: fileKey,
        );
        imagePath = saved.imagePath;
        thumbPath = saved.thumbPath;
      }

      final db = await database.database;
      final id = await db.insert('pages', {
        'title': title,
        'created_at': now,
        'updated_at': now,
        'language': language.code,
        'is_favorite': 0,
        'image_path': imagePath,
        'thumb_path': thumbPath,
        'text': text,
        'edited': 0,
      });

      return Ok(
        SavedPage(
          id: id,
          title: title,
          createdAt: now,
          updatedAt: now,
          language: language,
          isFavorite: false,
          imagePath: imagePath,
          thumbPath: thumbPath,
          text: text,
          edited: false,
        ),
      );
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> renamePage(int id, String title) async {
    try {
      final db = await database.database;
      await db.update(
        'pages',
        {
          'title': title,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      return const Ok(null);
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> toggleFavorite(int id, bool isFavorite) async {
    try {
      final db = await database.database;
      await db.update(
        'pages',
        {
          'is_favorite': isFavorite ? 1 : 0,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      return const Ok(null);
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateText(int id, String text) async {
    try {
      final db = await database.database;
      await db.update(
        'pages',
        {
          'text': text,
          'edited': 1,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      return const Ok(null);
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deletePage(int id) async {
    try {
      final db = await database.database;
      await db.delete('pages', where: 'id = ?', whereArgs: [id]);
      return const Ok(null);
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> restorePage(SavedPage page) async {
    try {
      final db = await database.database;
      await db.insert('pages', {
        'id': page.id,
        'title': page.title,
        'created_at': page.createdAt,
        'updated_at': page.updatedAt,
        'language': page.language.code,
        'is_favorite': page.isFavorite ? 1 : 0,
        'image_path': page.imagePath,
        'thumb_path': page.thumbPath,
        'text': page.text,
        'edited': page.edited ? 1 : 0,
      });
      return const Ok(null);
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> clearAll() async {
    try {
      final db = await database.database;
      await db.delete('pages');
      await fileStore.clearAllFiles();
      return const Ok(null);
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  SavedPage _fromRow(Map<String, Object?> row) {
    return SavedPage(
      id: row['id']! as int,
      title: row['title']! as String,
      createdAt: row['created_at']! as int,
      updatedAt: row['updated_at']! as int,
      language: PageLanguage.fromCode(row['language'] as String?),
      isFavorite: (row['is_favorite'] as int? ?? 0) == 1,
      imagePath: row['image_path'] as String? ?? '',
      thumbPath: row['thumb_path'] as String? ?? '',
      text: row['text'] as String? ?? '',
      edited: (row['edited'] as int? ?? 0) == 1,
    );
  }
}
