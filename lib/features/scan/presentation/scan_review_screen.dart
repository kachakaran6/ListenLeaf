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

    ref.listen<ScanStep>(
      scanFlowProvider.select((s) => s.step),
      (prev, next) {
        if (next == ScanStep.done && prev != ScanStep.done && context.mounted) {
          context.pushReplacement('/reader/draft');
        }
      },
    );

    Future<void> retake() async {
      await notifier.startScan(fromCamera: state.fromCamera);
    }

    Future<void> adjustCrop() async {
      await notifier.adjustCrop(
        cropTitle: AppStrings.cropPageTitle,
        toolbarColor: theme.colorScheme.surface,
        toolbarWidgetColor: theme.colorScheme.onSurface,
      );
    }

    final stepIndex = switch (state.step) {
      ScanStep.idle || ScanStep.picking || ScanStep.permissionDenied => 0,
      ScanStep.cropping || ScanStep.preparing => 1,
      ScanStep.qualityWarning || ScanStep.ready => 2,
      ScanStep.recognising ||
      ScanStep.ocrEmpty ||
      ScanStep.ocrError ||
      ScanStep.done =>
        3,
      ScanStep.error => 0,
    };

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.scanReviewTitle)),
      body: Column(
        children: [
          _ScanStepper(activeStep: stepIndex, t: t, theme: theme),
          Expanded(
            child: switch (state.step) {
              ScanStep.idle => EmptyView(
                  title: AppStrings.scanCancelled,
                  actionLabel: AppStrings.navHome,
                  onAction: () => context.go('/'),
                ),
              ScanStep.picking => LoadingView(
                  message: state.fromCamera
                      ? AppStrings.scanOpeningCamera
                      : AppStrings.scanOpeningGallery,
                ),
              ScanStep.cropping ||
              ScanStep.preparing ||
              ScanStep.recognising ||
              ScanStep.done =>
                _ProcessingPreview(
                  imagePath: state.enhancedPath ?? state.originalPath,
                  message: switch (state.step) {
                    ScanStep.cropping => AppStrings.scanCropping,
                    ScanStep.preparing => AppStrings.scanPreparing,
                    _ => AppStrings.scanRecognising,
                  },
                  t: t,
                  theme: theme,
                ),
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
              ScanStep.qualityWarning || ScanStep.ready => _ReviewContent(
                  state: state,
                  t: t,
                  theme: theme,
                  onRetake: retake,
                  onAdjustCrop: adjustCrop,
                  onUseAnyway: notifier.useAnyway,
                  onLanguageChanged: notifier.setLanguage,
                  onReadPage: notifier.runOcr,
                ),
            },
          ),
        ],
      ),
    );
  }
}

class _ScanStepper extends StatelessWidget {
  const _ScanStepper({
    required this.activeStep,
    required this.t,
    required this.theme,
  });

  final int activeStep;
  final ListenLeafTheme t;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    const labels = [
      AppStrings.scanStepPhoto,
      AppStrings.scanStepDetect,
      AppStrings.scanStepReview,
      AppStrings.scanStepRead,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(LL.s3, LL.s1, LL.s3, LL.s1),
      child: Row(
        children: [
          for (int i = 0; i < labels.length; i++) ...[
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: LL.dFast,
                    curve: LL.ease,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= activeStep ? t.accent : t.muted.withAlpha(60),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: i <= activeStep ? t.accentText : t.muted,
                      fontWeight: i == activeStep ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            if (i < labels.length - 1) const SizedBox(width: LL.s1),
          ],
        ],
      ),
    );
  }
}

class _ProcessingPreview extends StatelessWidget {
  const _ProcessingPreview({
    required this.imagePath,
    required this.message,
    required this.t,
    required this.theme,
  });

  final String? imagePath;
  final String message;
  final ListenLeafTheme t;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(LL.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(LL.rCard),
                boxShadow: theme.brightness == Brightness.dark ? null : t.softShadow,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (imagePath != null)
                    Opacity(
                      opacity: 0.45,
                      child: Image.file(File(imagePath!), fit: BoxFit.contain),
                    ),
                  Center(
                    child: Container(
                      margin: const EdgeInsets.all(LL.s3),
                      padding: const EdgeInsets.all(LL.s3),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withAlpha(235),
                        borderRadius: BorderRadius.circular(LL.rCard),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: t.accent),
                          const SizedBox(height: LL.s2),
                          Text(
                            message,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewContent extends StatelessWidget {
  const _ReviewContent({
    required this.state,
    required this.t,
    required this.theme,
    required this.onRetake,
    required this.onAdjustCrop,
    required this.onUseAnyway,
    required this.onLanguageChanged,
    required this.onReadPage,
  });

  final ScanFlowState state;
  final ListenLeafTheme t;
  final ThemeData theme;
  final VoidCallback onRetake;
  final VoidCallback onAdjustCrop;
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
          const SizedBox(height: LL.s1),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      state.pageDetected ? Symbols.crop_free : Symbols.check_circle,
                      size: 16,
                      color: t.accentText,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        state.pageDetected
                            ? AppStrings.scanPageDetected
                            : AppStrings.scanFullImageReady,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(color: t.accentText),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onAdjustCrop,
                style: TextButton.styleFrom(
                  minimumSize: const Size(LL.minTap, LL.minTap),
                ),
                icon: const Icon(Symbols.crop_rotate, size: 18),
                label: const Text(AppStrings.scanAdjustCrop),
              ),
            ],
          ),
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
          const SizedBox(height: LL.s2),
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
