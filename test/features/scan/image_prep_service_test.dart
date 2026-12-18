import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:listenleaf/features/scan/data/image_prep_service.dart';

void main() {
  test('scoreImage flags a uniform dark image as dark and blurry', () {
    final dark = img.Image(width: 120, height: 120);
    for (int y = 0; y < dark.height; y++) {
      for (int x = 0; x < dark.width; x++) {
        dark.setPixelRgb(x, y, 20, 20, 20);
      }
    }

    final report = ImagePrepService.scoreImage(dark);
    expect(report.isDark, isTrue);
    expect(report.isBlurry, isTrue);
    expect(report.hasWarning, isTrue);
    expect(report.meanLuma, closeTo(20, 1));
  });

  test('scoreImage flags a bright flat image as blurry but not dark', () {
    final flat = img.Image(width: 120, height: 120);
    for (int y = 0; y < flat.height; y++) {
      for (int x = 0; x < flat.width; x++) {
        flat.setPixelRgb(x, y, 220, 220, 220);
      }
    }

    final report = ImagePrepService.scoreImage(flat);
    expect(report.isDark, isFalse);
    expect(report.isBlurry, isTrue);
    expect(report.meanLuma, closeTo(220, 1));
  });

  test('scoreImage passes a sharp high-contrast checkerboard page image', () {
    final sharp = img.Image(width: 120, height: 120);
    for (int y = 0; y < sharp.height; y++) {
      for (int x = 0; x < sharp.width; x++) {
        final isBlack = ((x ~/ 4) + (y ~/ 4)) % 2 == 0;
        final v = isBlack ? 15 : 240;
        sharp.setPixelRgb(x, y, v, v, v);
      }
    }

    final report = ImagePrepService.scoreImage(sharp);
    expect(report.isDark, isFalse);
    expect(report.isBlurry, isFalse);
    expect(report.hasWarning, isFalse);
    expect(report.blurVariance, greaterThan(ImagePrepService.blurVarianceThreshold));
  });

  test('autoContrast stretches low-contrast grey image to full dynamic range', () {
    final lowContrast = img.Image(width: 40, height: 40);
    for (int y = 0; y < lowContrast.height; y++) {
      for (int x = 0; x < lowContrast.width; x++) {
        final v = x < 20 ? 90 : 170;
        lowContrast.setPixelRgb(x, y, v, v, v);
      }
    }

    final stretched = ImagePrepService.autoContrast(lowContrast);
    expect(stretched.getPixel(5, 5).r, lessThan(20));
    expect(stretched.getPixel(30, 5).r, greaterThan(235));
  });

  test('detectPageBounds finds bright page inside dark desk border', () {
    final frame = img.Image(width: 200, height: 200);
    for (int y = 0; y < 200; y++) {
      for (int x = 0; x < 200; x++) {
        final inPage = x >= 40 && x < 160 && y >= 30 && y < 170;
        final v = inPage ? 235 : 25;
        frame.setPixelRgb(x, y, v, v, v);
      }
    }

    final bounds = ImagePrepService.detectPageBounds(frame);
    expect(bounds, isNotNull);
    expect(bounds!.x, lessThanOrEqualTo(42));
    expect(bounds.y, lessThanOrEqualTo(32));
    expect(bounds.width, inInclusiveRange(115, 135));
    expect(bounds.height, inInclusiveRange(135, 155));
  });

  test('detectPageBounds returns null when page already fills frame', () {
    final full = img.Image(width: 100, height: 100);
    for (int y = 0; y < 100; y++) {
      for (int x = 0; x < 100; x++) {
        full.setPixelRgb(x, y, 240, 240, 240);
      }
    }
    expect(ImagePrepService.detectPageBounds(full), isNull);
  });
}
