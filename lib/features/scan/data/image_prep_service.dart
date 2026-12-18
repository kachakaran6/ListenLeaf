import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../domain/image_prep_result.dart';

class PageBounds {
  const PageBounds({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  final int x;
  final int y;
  final int width;
  final int height;
}

class ImagePrepService {
  static const int maxLongEdge = 3000;
  static const int analysisLongEdge = 600;
  static const int detectLongEdge = 320;
  static const double darkLumaThreshold = 55.0;
  static const double blurVarianceThreshold = 80.0;

  Future<ImagePrepResult> prepare(
    String sourcePath, {
    bool autoDetectPage = true,
  }) async {
    final cacheDir = await getTemporaryDirectory();
    final outPath = p.join(
      cacheDir.path,
      'll_enhanced_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    return compute(
      _processInIsolate,
      _IsolateArgs(sourcePath, outPath, autoDetectPage),
    );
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

    var pageDetected = false;
    if (args.autoDetectPage) {
      final bounds = detectPageBounds(working);
      if (bounds != null) {
        working = img.copyCrop(
          working,
          x: bounds.x,
          y: bounds.y,
          width: bounds.width,
          height: bounds.height,
        );
        pageDetected = true;
      }
    }

    final quality = scoreImage(working);
    final enhanced = autoContrast(working);
    final jpgBytes = img.encodeJpg(enhanced, quality: 92);
    File(args.outputPath).writeAsBytesSync(jpgBytes, flush: true);

    return ImagePrepResult(
      enhancedPath: args.outputPath,
      quality: quality,
      pageDetected: pageDetected,
    );
  }

  /// Detects a bright document/book page against a darker background using Otsu
  /// thresholding and row/column density projection. Returns null if the image
  /// already fills the frame or no clear page boundary is found.
  static PageBounds? detectPageBounds(img.Image image) {
    final longEdge = math.max(image.width, image.height);
    final scale = longEdge > detectLongEdge ? detectLongEdge / longEdge : 1.0;
    final sample = scale < 1.0
        ? img.copyResize(
            image,
            width: math.max(1, (image.width * scale).round()),
            height: math.max(1, (image.height * scale).round()),
          )
        : image;

    final w = sample.width;
    final h = sample.height;
    final total = w * h;
    if (w < 24 || h < 24) return null;

    final luma = Uint8List(total);
    final hist = List<int>.filled(256, 0);
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final px = sample.getPixel(x, y);
        final v = (0.299 * px.r + 0.587 * px.g + 0.114 * px.b)
            .round()
            .clamp(0, 255);
        luma[y * w + x] = v;
        hist[v]++;
      }
    }

    final threshold = _otsuThreshold(hist, total);
    final rowCounts = List<int>.filled(h, 0);
    final colCounts = List<int>.filled(w, 0);
    int brightCount = 0;

    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        if (luma[y * w + x] > threshold) {
          rowCounts[y]++;
          colCounts[x]++;
          brightCount++;
        }
      }
    }

    final brightRatio = brightCount / total;
    if (brightRatio < 0.20 || brightRatio > 0.94) {
      return null;
    }

    final minRowHits = (w * 0.22).round();
    final minColHits = (h * 0.22).round();

    int top = 0;
    while (top < h && rowCounts[top] < minRowHits) {
      top++;
    }
    int bottom = h - 1;
    while (bottom > top && rowCounts[bottom] < minRowHits) {
      bottom--;
    }
    int left = 0;
    while (left < w && colCounts[left] < minColHits) {
      left++;
    }
    int right = w - 1;
    while (right > left && colCounts[right] < minColHits) {
      right--;
    }

    final cropW = right - left + 1;
    final cropH = bottom - top + 1;
    final areaRatio = (cropW * cropH) / total;
    // Only auto-crop if we found a substantial page (>20% area) and actually
    // trimmed meaningful outer border (<93% area).
    if (areaRatio < 0.20 || areaRatio > 0.93) {
      return null;
    }

    // Map back to original image coordinates with 2% safety margin.
    final invScale = 1.0 / scale;
    final padX = (image.width * 0.02).round();
    final padY = (image.height * 0.02).round();

    final origX = math.max(0, (left * invScale).floor() - padX);
    final origY = math.max(0, (top * invScale).floor() - padY);
    final origRight =
        math.min(image.width, ((right + 1) * invScale).ceil() + padX);
    final origBottom =
        math.min(image.height, ((bottom + 1) * invScale).ceil() + padY);

    final finalW = origRight - origX;
    final finalH = origBottom - origY;
    if (finalW < 24 || finalH < 24) return null;

    return PageBounds(x: origX, y: origY, width: finalW, height: finalH);
  }

  static int _otsuThreshold(List<int> hist, int total) {
    double sum = 0;
    for (int i = 0; i < 256; i++) {
      sum += i * hist[i];
    }

    double sumB = 0;
    int wB = 0;
    double maxVar = -1;
    int best = 128;

    for (int t = 0; t < 256; t++) {
      wB += hist[t];
      if (wB == 0) continue;
      final wF = total - wB;
      if (wF == 0) break;

      sumB += t * hist[t];
      final mB = sumB / wB;
      final mF = (sum - sumB) / wF;
      final between = wB * wF * (mB - mF) * (mB - mF);
      if (between > maxVar) {
        maxVar = between;
        best = t;
      }
    }
    return best;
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
  const _IsolateArgs(this.sourcePath, this.outputPath, this.autoDetectPage);
  final String sourcePath;
  final String outputPath;
  final bool autoDetectPage;
}
