class QualityReport {
  const QualityReport({
    required this.blurVariance,
    required this.meanLuma,
    required this.isBlurry,
    required this.isDark,
  });

  final double blurVariance;
  final double meanLuma;
  final bool isBlurry;
  final bool isDark;

  bool get hasWarning => isBlurry || isDark;
}

class ImagePrepResult {
  const ImagePrepResult({
    required this.enhancedPath,
    required this.quality,
    this.pageDetected = false,
  });

  final String enhancedPath;
  final QualityReport quality;
  final bool pageDetected;
}
