import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/utils/line_splitter.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/script_detector.dart';
import '../../library/domain/saved_page.dart';
import '../../library/presentation/library_provider.dart';
import '../../scan/presentation/scan_flow_provider.dart';
import '../../settings/presentation/settings_provider.dart';
import '../../translation/presentation/packs_provider.dart';
import '../domain/reader_state.dart';

class ReaderNotifier extends Notifier<ReaderState> {
  ReaderNotifier(this.pageId);
  final String pageId;
  Timer? _chromeTimer;
  final Map<PageLanguage, List<String>> _translationCache = {};

  @override
  ReaderState build() {
    ref.onDispose(() => _chromeTimer?.cancel());
    final initialFocus = ref.read(settingsProvider).value?.focusMode ?? true;
    Future.microtask(() => _load(initialFocus));
    return ReaderState(pageId: pageId, focusMode: initialFocus);
  }

  Future<void> _load(bool initialFocus) async {
    if (pageId == 'draft') {
      final scan = ref.read(scanFlowProvider);
      final ocr = scan.ocrResult;
      if (ocr == null) {
        state = ReaderState(
          pageId: pageId,
          focusMode: initialFocus,
          isLoading: false,
          failure: const OcrEmpty(),
        );
        return;
      }
      final first = ocr.lines.isNotEmpty
          ? ocr.lines.first.text
          : AppStrings.readerDraftTitle;
      final title = first.length > 40 ? '${first.substring(0, 40)}...' : first;
      state = ReaderState(
        pageId: pageId,
        title: title,
        originalLanguage: ocr.language,
        lines: ocr.lines
            .map((l) => ReaderLine(index: l.index, originalText: l.text))
            .toList(),
        focusMode: initialFocus,
        isLoading: false,
        isSaved: false,
        sourceImagePath: scan.enhancedPath ?? '',
      );
      return;
    }

    final id = int.tryParse(pageId);
    if (id == null) {
      state = ReaderState(
        pageId: pageId,
        focusMode: initialFocus,
        isLoading: false,
        failure: const StorageFailure('Invalid page id'),
      );
      return;
    }

    final res = await ref.read(pageRepositoryProvider).getPage(id);
    res.when(
      ok: (page) {
        if (page == null) {
          state = ReaderState(
            pageId: pageId,
            focusMode: initialFocus,
            isLoading: false,
            failure: const StorageFailure('Page not found'),
          );
          return;
        }
        final split = LineSplitter.splitFromText(page.text);
        state = ReaderState(
          pageId: pageId,
          savedPageId: page.id,
          title: page.title,
          originalLanguage: page.language,
          lines: split
              .map((l) => ReaderLine(index: l.index, originalText: l.text))
              .toList(),
          focusMode: initialFocus,
          isLoading: false,
          isSaved: true,
          sourceImagePath: page.imagePath,
        );
      },
      err: (f) {
        state = ReaderState(
          pageId: pageId,
          focusMode: initialFocus,
          isLoading: false,
          failure: f,
        );
      },
    );
  }

  void selectLine(int index) {
    if (index < 0 || index >= state.lines.length) return;
    state = state.copyWith(currentIndex: index, chromeVisible: true);
    _scheduleChromeAutoHide();
  }

  void toggleFocusMode() {
    state = state.copyWith(focusMode: !state.focusMode);
  }

  void toggleLineViewMode(int index) {
    if (index < 0 || index >= state.lines.length) return;
    final line = state.lines[index];
    if (line.translatedText == null) return;
    final nextMode = line.viewMode == LineViewMode.original
        ? LineViewMode.translated
        : LineViewMode.original;
    final updated = [...state.lines];
    updated[index] = line.copyWith(viewMode: nextMode);
    state = state.copyWith(lines: updated);
  }

  void applyTranslations({
    required List<String> translatedLines,
    required PageLanguage? targetLanguage,
  }) {
    final updated = <ReaderLine>[];
    for (int i = 0; i < state.lines.length; i++) {
      final line = state.lines[i];
      if (targetLanguage == null) {
        updated.add(
          ReaderLine(
            index: line.index,
            originalText: line.originalText,
            translatedText: null,
            viewMode: LineViewMode.original,
          ),
        );
      } else {
        final tr = i < translatedLines.length ? translatedLines[i] : line.originalText;
        updated.add(
          line.copyWith(
            translatedText: tr,
            viewMode: LineViewMode.translated,
          ),
        );
      }
    }
    state = state.copyWith(
      lines: updated,
      targetLanguage: targetLanguage,
      clearTargetLanguage: targetLanguage == null,
    );
  }

  Future<bool> setTargetLanguage(PageLanguage? target) async {
    if (target == null || target == state.originalLanguage) {
      applyTranslations(translatedLines: const [], targetLanguage: null);
      return true;
    }

    final cached = _translationCache[target];
    if (cached != null) {
      applyTranslations(translatedLines: cached, targetLanguage: target);
      return true;
    }

    state = state.copyWith(isTranslating: true);
    final originals = state.lines.map((l) => l.originalText).toList();
    final res = await ref.read(translationServiceProvider).translateLines(
          originals,
          from: state.originalLanguage,
          to: target,
        );

    return res.when(
      ok: (translated) {
        _translationCache[target] = translated;
        state = state.copyWith(isTranslating: false);
        applyTranslations(translatedLines: translated, targetLanguage: target);
        return true;
      },
      err: (f) {
        state = state.copyWith(isTranslating: false);
        if (f is PackMissing) {
          return false;
        }
        state = state.copyWith(failure: f);
        return true;
      },
    );
  }

  void setPlaying(bool playing) {
    state = state.copyWith(isPlaying: playing);
    if (playing) {
      _scheduleChromeAutoHide();
    } else {
      _chromeTimer?.cancel();
      state = state.copyWith(chromeVisible: true);
    }
  }

  void revealChrome() {
    if (!state.chromeVisible) {
      state = state.copyWith(chromeVisible: true);
    }
    _scheduleChromeAutoHide();
  }

  void _scheduleChromeAutoHide() {
    _chromeTimer?.cancel();
    if (!state.isPlaying) return;
    _chromeTimer = Timer(const Duration(seconds: 3), () {
      if (state.isPlaying) {
        state = state.copyWith(chromeVisible: false);
      }
    });
  }

  Future<SavedPage?> saveDraftIfNeeded() async {
    if (state.isSaved && state.savedPageId != null) return null;
    if (state.lines.isEmpty) return null;
    final rawText = state.lines.map((l) => l.originalText).join('\n');
    final saved = await ref.read(libraryProvider.notifier).savePage(
          title: state.title.isEmpty ? AppStrings.readerDraftTitle : state.title,
          language: state.originalLanguage,
          sourceImagePath: state.sourceImagePath,
          text: rawText,
        );
    if (saved != null) {
      state = state.copyWith(savedPageId: saved.id, isSaved: true);
    }
    return saved;
  }

  Future<void> saveEditedText(String newText) async {
    _translationCache.clear();
    if (state.savedPageId != null) {
      await ref
          .read(pageRepositoryProvider)
          .updateText(state.savedPageId!, newText);
      ref.invalidate(libraryProvider);
    }
    reloadFromText(title: state.title, newText: newText);
  }

  Future<void> renamePage(String newTitle) async {
    if (newTitle.trim().isEmpty) return;
    final trimmed = newTitle.trim();
    if (state.savedPageId != null) {
      await ref
          .read(pageRepositoryProvider)
          .renamePage(state.savedPageId!, trimmed);
      ref.invalidate(libraryProvider);
    }
    state = state.copyWith(title: trimmed);
  }

  void reloadFromText({required String title, required String newText}) {
    final split = LineSplitter.splitFromText(newText);
    state = state.copyWith(
      title: title,
      lines: split
          .map((l) => ReaderLine(index: l.index, originalText: l.text))
          .toList(),
      currentIndex: 0,
      clearTargetLanguage: true,
    );
  }
}

final readerProvider =
    NotifierProvider.family<ReaderNotifier, ReaderState, String>(
  ReaderNotifier.new,
);
