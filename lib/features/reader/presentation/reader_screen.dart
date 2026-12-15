import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/script_detector.dart';
import '../../../core/widgets/state_views.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_provider.dart';
import '../../translation/presentation/packs_prompt_dialog.dart';
import '../domain/reader_state.dart';
import 'edit_text_screen.dart';
import 'reader_provider.dart';
import 'tts_controller.dart';
import 'voice_missing_dialog.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key, required this.pageId});
  final String pageId;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  final Map<int, GlobalKey> _lineKeys = {};

  GlobalKey _keyFor(int index) =>
      _lineKeys.putIfAbsent(index, () => GlobalKey());

  void _scrollToIndex(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _lineKeys[index]?.currentContext;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.5,
          duration: LL.dBase,
          curve: LL.ease,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(readerProvider(widget.pageId));
    final notifier = ref.read(readerProvider(widget.pageId).notifier);
    final ttsState = ref.watch(ttsProvider);
    final tts = ref.read(ttsProvider.notifier);
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final t = ListenLeafTheme.of(context);
    final theme = Theme.of(context);

    TtsPlaybackRequest buildRequest() => TtsPlaybackRequest(
          lines: state.lines,
          languageForIndex: state.displayedLanguageFor,
          speed: settings.ttsSpeed,
          pitch: settings.ttsPitch,
          gapSeconds: settings.gapSeconds,
          autoAdvance: settings.autoAdvance,
          onIndexChanged: notifier.selectLine,
        );

    ref.listen<int>(
      readerProvider(widget.pageId).select((s) => s.currentIndex),
      (prev, next) {
        if (prev != next) _scrollToIndex(next);
      },
    );

    ref.listen<bool>(
      ttsProvider.select((s) => s.isPlaying),
      (prev, next) {
        if (prev != next) notifier.setPlaying(next);
      },
    );

    ref.listen<String?>(
      ttsProvider.select((s) => s.missingVoiceLang),
      (prev, next) {
        if (next != null && prev != next) {
          showDialog<void>(
            context: context,
            builder: (_) => VoiceMissingDialog(
              langCode: next,
              onOpenSettings: tts.openVoiceSettings,
            ),
          ).then((_) => tts.clearMissingVoice());
        }
      },
    );

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: AnimatedOpacity(
          opacity: state.chromeVisible ? 1.0 : 0.0,
          duration: LL.dBase,
          curve: LL.ease,
          child: IgnorePointer(
            ignoring: !state.chromeVisible,
            child: AppBar(
              title: Text(
                state.title.isEmpty ? AppStrings.readerTitle : state.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                IconButton(
                  tooltip: AppStrings.readerFocusMode,
                  icon: Icon(
                    Symbols.center_focus_strong,
                    fill: state.focusMode ? 1 : 0,
                    color: state.focusMode ? t.accentText : t.muted,
                  ),
                  onPressed: notifier.toggleFocusMode,
                ),
                if (!state.isSaved && state.lines.isNotEmpty)
                  IconButton(
                    tooltip: AppStrings.saveToLibrary,
                    icon: const Icon(Symbols.bookmark_add),
                    onPressed: () async {
                      final saved = await notifier.saveDraftIfNeeded();
                      if (saved != null && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text(AppStrings.savedToLibrary)),
                        );
                      }
                    },
                  ),
                if (state.lines.isNotEmpty) ...[
                  IconButton(
                    tooltip: AppStrings.readerEditText,
                    icon: const Icon(Symbols.edit_note),
                    onPressed: () async {
                      final raw =
                          state.lines.map((l) => l.originalText).join('\n');
                      final updated = await Navigator.of(context).push<String>(
                        MaterialPageRoute(
                          builder: (_) => EditTextScreen(
                            initialText: raw,
                            title: state.title,
                          ),
                        ),
                      );
                      if (updated != null) {
                        await notifier.saveEditedText(updated);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(AppStrings.readerSavedChanges),
                            ),
                          );
                        }
                      }
                    },
                  ),
                  IconButton(
                    tooltip: AppStrings.readerShare,
                    icon: const Icon(Symbols.share),
                    onPressed: () {
                      final text =
                          state.lines.map((l) => l.displayedText).join('\n');
                      if (text.trim().isEmpty) return;
                      SharePlus.instance.share(
                        ShareParams(text: text, subject: state.title),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: notifier.revealChrome,
        child: _buildBody(context, state, notifier, settings, t, theme),
      ),
      bottomNavigationBar: state.lines.isEmpty
          ? null
          : AnimatedOpacity(
              opacity: state.chromeVisible ? 1.0 : 0.0,
              duration: LL.dBase,
              curve: LL.ease,
              child: IgnorePointer(
                ignoring: !state.chromeVisible,
                child: _ReaderControlBar(
                  state: state,
                  ttsState: ttsState,
                  onPlayPause: () {
                    if (ttsState.isPlaying) {
                      tts.pause(withHaptic: true);
                    } else {
                      tts.playAt(
                        state.currentIndex,
                        buildRequest(),
                        withHaptic: true,
                      );
                    }
                  },
                  onPrev: () => tts.playAt(
                    state.currentIndex - 1,
                    buildRequest(),
                  ),
                  onNext: () => tts.playAt(
                    state.currentIndex + 1,
                    buildRequest(),
                  ),
                  onRepeat: () => tts.playAt(
                    state.currentIndex,
                    buildRequest(),
                  ),
                  t: t,
                  theme: theme,
                ),
              ),
            ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ReaderState state,
    ReaderNotifier notifier,
    AppSettings settings,
    ListenLeafTheme t,
    ThemeData theme,
  ) {
    if (state.isLoading) {
      return const LoadingView();
    }
    if (state.failure != null) {
      return ErrorView(
        title: AppStrings.errorDefault,
        subtitle: state.failure?.details,
      );
    }
    if (state.lines.isEmpty) {
      return const EmptyView(
        title: AppStrings.readerNoLines,
        icon: Symbols.menu_book,
      );
    }

    return Column(
      children: [
        if (state.chromeVisible)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(LL.s3, LL.s1, LL.s3, LL.s1),
            child: Row(
              children: [
                _translationChip(
                  context,
                  notifier,
                  label: AppStrings.readerShowOriginal,
                  selected: state.targetLanguage == null,
                  target: null,
                ),
                const SizedBox(width: LL.s1),
                _translationChip(
                  context,
                  notifier,
                  label: AppStrings.settingsLangEn,
                  selected: state.targetLanguage == PageLanguage.en,
                  target: PageLanguage.en,
                ),
                const SizedBox(width: LL.s1),
                _translationChip(
                  context,
                  notifier,
                  label: AppStrings.settingsLangHi,
                  selected: state.targetLanguage == PageLanguage.hi,
                  target: PageLanguage.hi,
                ),
                const SizedBox(width: LL.s1),
                _translationChip(
                  context,
                  notifier,
                  label: AppStrings.settingsLangGu,
                  selected: state.targetLanguage == PageLanguage.gu,
                  target: PageLanguage.gu,
                ),
              ],
            ),
          ),
        if (state.isTranslating) const LinearProgressIndicator(),
        Expanded(
          child: ListView.builder(
            padding:
                const EdgeInsets.symmetric(horizontal: LL.s3, vertical: LL.s2),
            itemCount: state.lines.length,
            itemBuilder: (context, index) {
        final line = state.lines[index];
        final isActive = index == state.currentIndex;
        final opacity = (!state.focusMode || isActive) ? 1.0 : 0.38;

        return Padding(
          key: _keyFor(index),
          padding: const EdgeInsets.only(bottom: LL.s1),
          child: AnimatedOpacity(
            opacity: opacity,
            duration: LL.dBase,
            curve: LL.ease,
            child: InkWell(
              onTap: () => notifier.selectLine(index),
              borderRadius: BorderRadius.circular(LL.rCardSm),
              child: AnimatedContainer(
                duration: LL.dFast,
                curve: LL.ease,
                padding: const EdgeInsets.symmetric(
                  horizontal: LL.s2,
                  vertical: LL.s2,
                ),
                decoration: BoxDecoration(
                  color: isActive ? t.activeLine : Colors.transparent,
                  borderRadius: BorderRadius.circular(LL.rCardSm),
                  border: Border(
                    left: BorderSide(
                      color: isActive ? t.accent : Colors.transparent,
                      width: 4,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.displayedText,
                      style: readerTextStyle(
                        context,
                        size: settings.fontSize,
                        lineHeight: settings.lineSpacing,
                        dyslexiaFont: settings.dyslexiaFont,
                      ),
                    ),
                    if (line.translatedText != null) ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => notifier.toggleLineViewMode(index),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(LL.minTap, LL.minTap),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(
                            line.viewMode == LineViewMode.translated
                                ? AppStrings.readerShowOriginal
                                : AppStrings.readerShowTranslated,
                            style: theme.textTheme.labelSmall
                                ?.copyWith(color: t.accentText),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
          ),
        ),
      ],
    );
  }

  Widget _translationChip(
    BuildContext context,
    ReaderNotifier notifier, {
    required String label,
    required bool selected,
    required PageLanguage? target,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) async {
        final ok = await notifier.setTargetLanguage(target);
        if (!ok && context.mounted) {
          await showDialog<void>(
            context: context,
            builder: (_) => PacksPromptDialog(
              onOpenManager: () => context.push('/settings/packs'),
            ),
          );
        }
      },
    );
  }
}

class _ReaderControlBar extends StatelessWidget {
  const _ReaderControlBar({
    required this.state,
    required this.ttsState,
    required this.onPlayPause,
    required this.onPrev,
    required this.onNext,
    required this.onRepeat,
    required this.t,
    required this.theme,
  });

  final ReaderState state;
  final TtsState ttsState;
  final VoidCallback onPlayPause;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onRepeat;
  final ListenLeafTheme t;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final total = state.lines.length;
    final progress = total == 0 ? 0.0 : (state.currentIndex + 1) / total;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(LL.s3, LL.s1, LL.s3, LL.s2),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          boxShadow:
              theme.brightness == Brightness.dark ? null : t.softShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(value: progress),
            const SizedBox(height: LL.s1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${state.currentIndex + 1} / $total',
                  style: theme.textTheme.labelSmall,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: AppStrings.readerPrev,
                      icon: const Icon(Symbols.skip_previous),
                      onPressed: state.currentIndex > 0 ? onPrev : null,
                    ),
                    IconButton.filled(
                      tooltip: ttsState.isPlaying
                          ? AppStrings.readerPause
                          : AppStrings.readerPlay,
                      style: IconButton.styleFrom(
                        backgroundColor: t.accent,
                        foregroundColor: t.onAccent,
                        minimumSize: const Size(52, 52),
                      ),
                      icon: Icon(
                        ttsState.isPlaying ? Symbols.pause : Symbols.play_arrow,
                        fill: 1,
                      ),
                      onPressed: onPlayPause,
                    ),
                    IconButton(
                      tooltip: AppStrings.readerNext,
                      icon: const Icon(Symbols.skip_next),
                      onPressed: state.currentIndex < total - 1 ? onNext : null,
                    ),
                  ],
                ),
                IconButton(
                  tooltip: AppStrings.readerRepeat,
                  icon: const Icon(Symbols.replay),
                  onPressed: onRepeat,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
