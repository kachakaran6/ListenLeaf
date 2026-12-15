import '../../../core/utils/result.dart';
import '../../../core/utils/script_detector.dart';

enum LineViewMode { original, translated }

class ReaderLine {
  const ReaderLine({
    required this.index,
    required this.originalText,
    this.translatedText,
    this.viewMode = LineViewMode.original,
  });

  final int index;
  final String originalText;
  final String? translatedText;
  final LineViewMode viewMode;

  String get displayedText =>
      viewMode == LineViewMode.translated && translatedText != null
          ? translatedText!
          : originalText;

  ReaderLine copyWith({
    String? originalText,
    String? translatedText,
    LineViewMode? viewMode,
  }) {
    return ReaderLine(
      index: index,
      originalText: originalText ?? this.originalText,
      translatedText: translatedText ?? this.translatedText,
      viewMode: viewMode ?? this.viewMode,
    );
  }
}

class ReaderState {
  const ReaderState({
    required this.pageId,
    this.savedPageId,
    this.title = '',
    this.originalLanguage = PageLanguage.en,
    this.targetLanguage,
    this.lines = const [],
    this.currentIndex = 0,
    this.focusMode = true,
    this.isLoading = true,
    this.isTranslating = false,
    this.isPlaying = false,
    this.chromeVisible = true,
    this.isSaved = false,
    this.sourceImagePath = '',
    this.failure,
  });

  final String pageId;
  final int? savedPageId;
  final String title;
  final PageLanguage originalLanguage;
  final PageLanguage? targetLanguage;
  final List<ReaderLine> lines;
  final int currentIndex;
  final bool focusMode;
  final bool isLoading;
  final bool isTranslating;
  final bool isPlaying;
  final bool chromeVisible;
  final bool isSaved;
  final String sourceImagePath;
  final AppFailure? failure;

  PageLanguage displayedLanguageFor(int index) {
    if (index < 0 || index >= lines.length) return originalLanguage;
    final line = lines[index];
    if (line.viewMode == LineViewMode.translated &&
        line.translatedText != null &&
        targetLanguage != null) {
      return targetLanguage!;
    }
    return originalLanguage;
  }

  ReaderState copyWith({
    int? savedPageId,
    String? title,
    PageLanguage? originalLanguage,
    PageLanguage? targetLanguage,
    bool clearTargetLanguage = false,
    List<ReaderLine>? lines,
    int? currentIndex,
    bool? focusMode,
    bool? isLoading,
    bool? isTranslating,
    bool? isPlaying,
    bool? chromeVisible,
    bool? isSaved,
    String? sourceImagePath,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return ReaderState(
      pageId: pageId,
      savedPageId: savedPageId ?? this.savedPageId,
      title: title ?? this.title,
      originalLanguage: originalLanguage ?? this.originalLanguage,
      targetLanguage:
          clearTargetLanguage ? null : (targetLanguage ?? this.targetLanguage),
      lines: lines ?? this.lines,
      currentIndex: currentIndex ?? this.currentIndex,
      focusMode: focusMode ?? this.focusMode,
      isLoading: isLoading ?? this.isLoading,
      isTranslating: isTranslating ?? this.isTranslating,
      isPlaying: isPlaying ?? this.isPlaying,
      chromeVisible: chromeVisible ?? this.chromeVisible,
      isSaved: isSaved ?? this.isSaved,
      sourceImagePath: sourceImagePath ?? this.sourceImagePath,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}
