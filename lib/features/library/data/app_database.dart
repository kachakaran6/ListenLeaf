import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase({DatabaseFactory? factory, this.overridePath})
      : _factory = factory ?? databaseFactory;

  static const int version = 1;
  static const String dbName = 'listenleaf.db';

  final DatabaseFactory _factory;
  final String? overridePath;
  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    final path = overridePath ?? p.join(await _factory.getDatabasesPath(), dbName);
    _db = await _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        language TEXT NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        image_path TEXT NOT NULL,
        thumb_path TEXT NOT NULL,
        text TEXT NOT NULL,
        edited INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('CREATE INDEX idx_pages_created ON pages(created_at DESC)');
    await db.execute('CREATE INDEX idx_pages_fav ON pages(is_favorite)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future migrations go here via switch (oldVersion) without dropping user data.
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }
}
