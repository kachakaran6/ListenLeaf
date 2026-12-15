import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:listenleaf/core/services/file_store.dart';
import 'package:listenleaf/core/utils/result.dart';
import 'package:listenleaf/core/utils/script_detector.dart';
import 'package:listenleaf/features/library/data/app_database.dart';
import 'package:listenleaf/features/library/data/sqflite_page_repository.dart';
import 'package:listenleaf/features/library/domain/saved_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Directory tempDir;
  late AppDatabase db;
  late FileStore fileStore;
  late SqflitePageRepository repo;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('listenleaf_lib_test_');
    db = AppDatabase(
      factory: databaseFactoryFfi,
      overridePath: '${tempDir.path}/test.db',
    );
    fileStore = FileStore(baseDirProvider: () async => tempDir);
    repo = SqflitePageRepository(database: db, fileStore: fileStore);
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('insertPage, getPage, and listPages work end-to-end', () async {
    final inserted = await repo.insertPage(
      title: 'Chapter 1',
      language: PageLanguage.en,
      sourceImagePath: '',
      text: 'Hello world.\nSecond line.',
    );
    expect(inserted.isOk, isTrue);
    final page = (inserted as Ok<SavedPage>).value;

    final fetched = await repo.getPage(page.id);
    expect((fetched as Ok<SavedPage?>).value?.title, 'Chapter 1');

    final listed = await repo.listPages();
    expect((listed as Ok<List<SavedPage>>).value.length, 1);
  });

  test('renamePage, toggleFavorite, and updateText persist changes', () async {
    final page = (await repo.insertPage(
      title: 'Old Title',
      language: PageLanguage.hi,
      sourceImagePath: '',
      text: 'नमस्ते।',
    ) as Ok<SavedPage>)
        .value;

    await repo.renamePage(page.id, 'New Title');
    await repo.toggleFavorite(page.id, true);
    await repo.updateText(page.id, 'नमस्ते दुनिया।');

    final updated = (await repo.getPage(page.id) as Ok<SavedPage?>).value!;
    expect(updated.title, 'New Title');
    expect(updated.isFavorite, isTrue);
    expect(updated.text, 'नमस्ते दुनिया।');
    expect(updated.edited, isTrue);
  });

  test('listPages filters by query and favoritesOnly', () async {
    final p1 = (await repo.insertPage(
      title: 'Physics Notes',
      language: PageLanguage.en,
      sourceImagePath: '',
      text: 'Newton laws of motion.',
    ) as Ok<SavedPage>)
        .value;
    await repo.insertPage(
      title: 'History Chapter',
      language: PageLanguage.gu,
      sourceImagePath: '',
      text: 'ગુજરાતનો ઇતિહાસ.',
    );
    await repo.toggleFavorite(p1.id, true);

    final favs = await repo.listPages(favoritesOnly: true);
    expect((favs as Ok<List<SavedPage>>).value.map((e) => e.title), ['Physics Notes']);

    final search = await repo.listPages(query: 'Newton');
    expect((search as Ok<List<SavedPage>>).value.map((e) => e.title), ['Physics Notes']);
  });

  test('deletePage and restorePage support undo', () async {
    final page = (await repo.insertPage(
      title: 'Temp Page',
      language: PageLanguage.en,
      sourceImagePath: '',
      text: 'Some text',
    ) as Ok<SavedPage>)
        .value;

    await repo.deletePage(page.id);
    expect((await repo.listPages() as Ok<List<SavedPage>>).value, isEmpty);

    await repo.restorePage(page);
    expect((await repo.listPages() as Ok<List<SavedPage>>).value.length, 1);
  });

  test('clearAll deletes all rows', () async {
    await repo.insertPage(
      title: 'A',
      language: PageLanguage.en,
      sourceImagePath: '',
      text: 'A',
    );
    await repo.clearAll();
    expect((await repo.listPages() as Ok<List<SavedPage>>).value, isEmpty);
  });
}
