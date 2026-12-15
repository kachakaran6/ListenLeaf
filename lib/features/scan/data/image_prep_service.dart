import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../domain/image_prep_result.dart';

class ImagePrepService {
  static const int maxLongEdge = 3000;
  static const int analysisLongEdge = 600;
  static const double darkLumaThreshold = 55.0;
  static const double blurVarianceThreshold = 80.0;

  Future<ImagePrepResult> prepare(String sourcePath) async {
    final cacheDir = await getTemporaryDirectory();
    final outPath = p.join(
      cacheDir.path,
      'll_enhanced_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    return compute(_processInIsolate, _IsolateArgs(sourcePath, outPath));
  }

  static ImagePrepResult _processInIsolate(_IsolateArgs args) {
    final bytes = File(args.sourcePath).readAsBytesSync();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const FormatException('Could not decode image');
    }

    var working = img.bakeOrientation(decoded);
    final longEdge = math.max(working.width, working.height);
    if (longEdge > maxLongEdge) {
      final scale = maxLongEdge / longEdge;
      working = img.copyResize(
        working,
        width: (working.width * scale).round(),
        height: (working.height * scale).round(),
      );
    }

    final quality = scoreImage(working);
    final enhanced = autoContrast(working);
    final jpgBytes = img.encodeJpg(enhanced, quality: 90);
    File(args.outputPath).writeAsBytesSync(jpgBytes, flush: true);

    return ImagePrepResult(enhancedPath: args.outputPath, quality: quality);
  }

  /// Computes mean luma and Laplacian variance on a <= 600px downscale.
  static QualityReport scoreImage(img.Image image) {
    final longEdge = math.max(image.width, image.height);
    final sample = longEdge > analysisLongEdge
        ? img.copyResize(
            image,
            width: (image.width * (analysisLongEdge / longEdge)).round(),
            height: (image.height * (analysisLongEdge / longEdge)).round(),
          )
        : image;

    final w = sample.width;
    final h = sample.height;
    final luma = Float64List(w * h);
    double sumLuma = 0;

    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final px = sample.getPixel(x, y);
        final yVal = 0.299 * px.r + 0.587 * px.g + 0.114 * px.b;
        luma[y * w + x] = yVal;
        sumLuma += yVal;
      }
    }

    final meanLuma = luma.isEmpty ? 0.0 : sumLuma / luma.length;

    double lapSum = 0;
    double lapSqSum = 0;
    int lapCount = 0;

    for (int y = 1; y < h - 1; y++) {
      for (int x = 1; x < w - 1; x++) {
        final idx = y * w + x;
        final lap = luma[idx - w] +
            luma[idx + w] +
            luma[idx - 1] +
            luma[idx + 1] -
            4.0 * luma[idx];
        lapSum += lap;
        lapSqSum += lap * lap;
        lapCount++;
      }
    }

    final lapMean = lapCount == 0 ? 0.0 : lapSum / lapCount;
    final variance =
        lapCount == 0 ? 0.0 : (lapSqSum / lapCount) - (lapMean * lapMean);

    return QualityReport(
      blurVariance: variance,
      meanLuma: meanLuma,
      isBlurry: variance < blurVarianceThreshold,
      isDark: meanLuma < darkLumaThreshold,
    );
  }

  /// Histogram stretch clipping bottom 1% and top 1% of luma.
  static img.Image autoContrast(img.Image src) {
    final hist = List<int>.filled(256, 0);
    final total = src.width * src.height;
    if (total == 0) return src;

    for (int y = 0; y < src.height; y++) {
      for (int x = 0; x < src.width; x++) {
        final px = src.getPixel(x, y);
        final l = (0.299 * px.r + 0.587 * px.g + 0.114 * px.b)
            .round()
            .clamp(0, 255);
        hist[l]++;
      }
    }

    final clipCount = (total * 0.01).round();
    int low = 0;
    int acc = 0;
    while (low < 255 && acc < clipCount) {
      acc += hist[low];
      low++;
    }

    int high = 255;
    acc = 0;
    while (high > low && acc < clipCount) {
      acc += hist[high];
      high--;
    }

    if (high - low < 16) {
      return src;
    }

    final scale = 255.0 / (high - low);
    final out = img.Image.from(src);
    for (int y = 0; y < out.height; y++) {
      for (int x = 0; x < out.width; x++) {
        final px = out.getPixel(x, y);
        final r = ((px.r - low) * scale).round().clamp(0, 255);
        final g = ((px.g - low) * scale).round().clamp(0, 255);
        final b = ((px.b - low) * scale).round().clamp(0, 255);
        out.setPixelRgb(x, y, r, g, b);
      }
    }
    return out;
  }
}

class _IsolateArgs {
  const _IsolateArgs(this.sourcePath, this.outputPath);
  final String sourcePath;
  final String outputPath;
}
