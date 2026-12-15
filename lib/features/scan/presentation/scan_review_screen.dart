import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/chunky_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../library/presentation/library_provider.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/image_prep_result.dart';
import 'scan_flow_provider.dart';

class ScanReviewScreen extends ConsumerWidget {
  const ScanReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scanFlowProvider);
    final notifier = ref.read(scanFlowProvider.notifier);
    final t = ListenLeafTheme.of(context);
    final theme = Theme.of(context);

    Future<void> retake() async {
      final opened = await notifier.startScan(
        fromCamera: state.fromCamera,
        cropTitle: AppStrings.cropPageTitle,
        toolbarColor: theme.colorScheme.surface,
        toolbarWidgetColor: theme.colorScheme.onSurface,
      );
      if (!opened && context.mounted) {
        context.go('/');
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.scanReviewTitle)),
      body: switch (state.step) {
        ScanStep.idle => EmptyView(
            title: AppStrings.scanCancelled,
            actionLabel: AppStrings.navHome,
            onAction: () => context.go('/'),
          ),
        ScanStep.picking || ScanStep.cropping =>
          const LoadingView(message: AppStrings.scanPicking),
        ScanStep.preparing =>
          const LoadingView(message: AppStrings.scanPreparing),
        ScanStep.recognising =>
          const LoadingView(message: AppStrings.scanRecognising),
        ScanStep.permissionDenied => EmptyView(
            title: AppStrings.scanPermissionTitle,
            subtitle: state.permanentlyDenied
                ? AppStrings.scanPermissionPermanentBody
                : AppStrings.scanPermissionBody,
            icon: Symbols.no_photography,
            actionLabel: state.permanentlyDenied
                ? AppStrings.openSettings
                : AppStrings.retry,
            onAction: () async {
              if (state.permanentlyDenied) {
                await notifier.openAppSettings();
              } else {
                await retake();
              }
            },
          ),
        ScanStep.ocrEmpty => EmptyView(
            title: AppStrings.scanOcrEmptyTitle,
            subtitle: AppStrings.scanOcrEmptyBody,
            icon: Symbols.document_scanner,
            actionLabel: AppStrings.retake,
            onAction: retake,
          ),
        ScanStep.ocrError => ErrorView(
            title: AppStrings.scanOcrErrorTitle,
            subtitle: AppStrings.scanOcrErrorBody,
            onRetry: notifier.runOcr,
          ),
        ScanStep.error => ErrorView(
            onRetry: () => context.go('/'),
            retryLabel: AppStrings.navHome,
          ),
        ScanStep.done => _OcrPreviewList(
            state: state,
            t: t,
            theme: theme,
          ),
        ScanStep.qualityWarning || ScanStep.ready => _ReviewContent(
            state: state,
            t: t,
            theme: theme,
            onRetake: retake,
            onUseAnyway: notifier.useAnyway,
            onLanguageChanged: notifier.setLanguage,
            onReadPage: notifier.runOcr,
          ),
      },
    );
  }
}

class _ReviewContent extends StatelessWidget {
  const _ReviewContent({
    required this.state,
    required this.t,
    required this.theme,
    required this.onRetake,
    required this.onUseAnyway,
    required this.onLanguageChanged,
    required this.onReadPage,
  });

  final ScanFlowState state;
  final ListenLeafTheme t;
  final ThemeData theme;
  final VoidCallback onRetake;
  final VoidCallback onUseAnyway;
  final ValueChanged<DefaultPageLanguage> onLanguageChanged;
  final VoidCallback onReadPage;

  String _warningText(QualityReport q) {
    if (q.isBlurry && q.isDark) return AppStrings.scanQualityBlurryDark;
    if (q.isBlurry) return AppStrings.scanQualityBlurry;
    return AppStrings.scanQualityDark;
  }

  @override
  Widget build(BuildContext context) {
    final isWarning = state.step == ScanStep.qualityWarning && state.quality != null;
    final path = state.enhancedPath;

    return Padding(
      padding: const EdgeInsets.all(LL.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isWarning) ...[
            Container(
              padding: const EdgeInsets.all(LL.s2),
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withAlpha(24),
                borderRadius: BorderRadius.circular(LL.rCardSm),
                border: Border.all(color: theme.colorScheme.error.withAlpha(90)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Symbols.warning, color: theme.colorScheme.error),
                  const SizedBox(width: LL.s1),
                  Expanded(
                    child: Text(
                      _warningText(state.quality!),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: LL.s2),
          ],
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(LL.rCard),
                boxShadow: theme.brightness == Brightness.dark ? null : t.softShadow,
              ),
              clipBehavior: Clip.antiAlias,
              child: path != null
                  ? Image.file(File(path), fit: BoxFit.contain)
                  : const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: LL.s2),
          Text(AppStrings.scanLanguageLabel, style: theme.textTheme.labelSmall),
          const SizedBox(height: LL.s1),
          Wrap(
            spacing: LL.s1,
            runSpacing: LL.s1,
            children: [
              _langChip(DefaultPageLanguage.auto, AppStrings.settingsLangAuto),
              _langChip(DefaultPageLanguage.en, AppStrings.settingsLangEn),
              _langChip(DefaultPageLanguage.hi, AppStrings.settingsLangHi),
              _langChip(DefaultPageLanguage.gu, AppStrings.settingsLangGu),
            ],
          ),
          const SizedBox(height: LL.s3),
          if (isWarning) ...[
            ChunkyButton(
              label: AppStrings.retake,
              icon: Symbols.photo_camera,
              onPressed: onRetake,
            ),
            const SizedBox(height: LL.s2),
            ChunkyButton(
              label: AppStrings.useAnyway,
              tone: ChunkyTone.neutral,
              onPressed: onUseAnyway,
            ),
          ] else ...[
            ChunkyButton(
              label: AppStrings.readPage,
              icon: Symbols.auto_stories,
              onPressed: onReadPage,
            ),
          ],
        ],
      ),
    );
  }

  Widget _langChip(DefaultPageLanguage lang, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: state.selectedLanguage == lang,
      onSelected: (_) => onLanguageChanged(lang),
    );
  }
}

class _OcrPreviewList extends ConsumerWidget {
  const _OcrPreviewList({
    required this.state,
    required this.t,
    required this.theme,
  });

  final ScanFlowState state;
  final ListenLeafTheme t;
  final ThemeData theme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ocr = state.ocrResult;
    final lines = ocr?.lines ?? const [];
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(LL.s3),
            itemCount: lines.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: LL.s1),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: LL.s1),
                  child: Text(
                    '${AppStrings.scanExtractedTitle} (${lines.length})',
                    style: theme.textTheme.titleMedium?.copyWith(color: t.accentText),
                  ),
                );
              }
              final line = lines[index - 1];
              return Container(
                padding: const EdgeInsets.all(LL.s2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(LL.rCardSm),
                ),
                child: Text(line.text, style: theme.textTheme.bodyMedium),
              );
            },
          ),
        ),
        if (ocr != null)
          Padding(
            padding: const EdgeInsets.all(LL.s3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ChunkyButton(
                  label: AppStrings.readerOpenReader,
                  icon: Symbols.auto_stories,
                  onPressed: () => context.push('/reader/draft'),
                ),
                const SizedBox(height: LL.s2),
                ChunkyButton(
                  label: AppStrings.saveToLibrary,
                  icon: Symbols.bookmark_add,
                  tone: ChunkyTone.neutral,
                  onPressed: () async {
                    final firstLine =
                        lines.isNotEmpty ? lines.first.text : AppStrings.appName;
                    final title = firstLine.length > 40
                        ? '${firstLine.substring(0, 40)}...'
                        : firstLine;
                    await ref.read(libraryProvider.notifier).savePage(
                          title: title,
                          language: ocr.language,
                          sourceImagePath: state.enhancedPath ?? '',
                          text: ocr.rawText,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text(AppStrings.savedToLibrary)),
                      );
                      context.go('/library');
                    }
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}
