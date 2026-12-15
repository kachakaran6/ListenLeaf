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
                await notifier.startScan(
                  fromCamera: state.fromCamera,
                  cropTitle: AppStrings.cropPageTitle,
                  toolbarColor: theme.colorScheme.surface,
                  toolbarWidgetColor: theme.colorScheme.onSurface,
                );
              }
            },
          ),
        ScanStep.error => ErrorView(
            onRetry: () => context.go('/'),
            retryLabel: AppStrings.navHome,
          ),
        ScanStep.qualityWarning || ScanStep.ready => _ReviewContent(
            state: state,
            t: t,
            theme: theme,
            onRetake: () async {
              final opened = await notifier.startScan(
                fromCamera: state.fromCamera,
                cropTitle: AppStrings.cropPageTitle,
                toolbarColor: theme.colorScheme.surface,
                toolbarWidgetColor: theme.colorScheme.onSurface,
              );
              if (!opened && context.mounted) {
                context.go('/');
              }
            },
            onUseAnyway: notifier.useAnyway,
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
  });

  final ScanFlowState state;
  final ListenLeafTheme t;
  final ThemeData theme;
  final VoidCallback onRetake;
  final VoidCallback onUseAnyway;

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
              onPressed: () {
                // OCR wired in M5
              },
            ),
          ],
        ],
      ),
    );
  }
}
