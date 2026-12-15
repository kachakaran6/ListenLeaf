import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class FileStore {
  FileStore({Future<Directory> Function()? baseDirProvider})
      : _baseDirProvider = baseDirProvider ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _baseDirProvider;

  Future<Directory> _baseDir() => _baseDirProvider();

  Future<({String imagePath, String thumbPath})> savePageImages({
    required String sourcePath,
    required String fileKey,
  }) async {
    final base = await _baseDir();
    final pagesDir = Directory(p.join(base.path, 'pages'));
    final thumbsDir = Directory(p.join(base.path, 'thumbs'));
    if (!await pagesDir.exists()) await pagesDir.create(recursive: true);
    if (!await thumbsDir.exists()) await thumbsDir.create(recursive: true);

    final relImage = p.join('pages', '$fileKey.jpg');
    final relThumb = p.join('thumbs', '$fileKey.jpg');
    final absImage = p.join(base.path, relImage);
    final absThumb = p.join(base.path, relThumb);

    await File(sourcePath).copy(absImage);
    await compute(_createThumbInIsolate, _ThumbArgs(absImage, absThumb));

    return (imagePath: relImage, thumbPath: relThumb);
  }

  static void _createThumbInIsolate(_ThumbArgs args) {
    final bytes = File(args.sourcePath).readAsBytesSync();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      File(args.sourcePath).copySync(args.thumbPath);
      return;
    }
    final thumb = decoded.width > 320
        ? img.copyResize(decoded, width: 320)
        : decoded;
    File(args.thumbPath)
        .writeAsBytesSync(img.encodeJpg(thumb, quality: 82), flush: true);
  }

  Future<File> resolve(String relativePath) async {
    final base = await _baseDir();
    return File(p.join(base.path, relativePath));
  }

  Future<void> deletePageFiles(String imagePath, String thumbPath) async {
    for (final rel in [imagePath, thumbPath]) {
      if (rel.isEmpty) continue;
      final f = await resolve(rel);
      if (await f.exists()) {
        await f.delete();
      }
    }
  }

  Future<void> clearAllFiles() async {
    final base = await _baseDir();
    for (final dirName in ['pages', 'thumbs']) {
      final dir = Directory(p.join(base.path, dirName));
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    }
  }
}

class _ThumbArgs {
  const _ThumbArgs(this.sourcePath, this.thumbPath);
  final String sourcePath;
  final String thumbPath;
}
