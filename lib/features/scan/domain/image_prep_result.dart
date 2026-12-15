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
  });

  final String enhancedPath;
  final QualityReport quality;
}
