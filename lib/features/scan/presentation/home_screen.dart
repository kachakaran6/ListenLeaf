import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/chunky_button.dart';
import '../../../core/widgets/listenleaf_logo.dart';
import 'scan_flow_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _startScan(BuildContext context, WidgetRef ref, bool fromCamera) async {
    final theme = Theme.of(context);
    final opened = await ref.read(scanFlowProvider.notifier).startScan(
          fromCamera: fromCamera,
          cropTitle: AppStrings.cropPageTitle,
          toolbarColor: theme.colorScheme.surface,
          toolbarWidgetColor: theme.colorScheme.onSurface,
        );
    if (opened && context.mounted) {
      context.push('/scan/review');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ListenLeafTheme.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: LL.s3, vertical: LL.s3),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - LL.s3 * 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: LL.s2,
                  runSpacing: LL.s1,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListenLeafLogo(
                          size: 36,
                          page: t.accent,
                          arcs: t.accent,
                        ),
                        const SizedBox(width: LL.s1),
                        Text(AppStrings.appName, style: theme.textTheme.titleLarge),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: t.activeLine,
                        borderRadius: BorderRadius.circular(LL.rChip),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Symbols.offline_bolt, size: 16, color: t.accentText),
                          const SizedBox(width: 6),
                          Text(
                            AppStrings.offlineBadge,
                            style: theme.textTheme.labelSmall?.copyWith(color: t.accentText),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LL.s3),
                Container(
                  padding: const EdgeInsets.all(LL.s3),
                  decoration: BoxDecoration(
                    color: isDark ? t.surfaceRaised : theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(LL.rCard),
                    boxShadow: isDark ? null : t.softShadow,
                  ),
                  child: Column(
                    children: [
                      ListenLeafLogo(
                        size: 96,
                        page: t.accent,
                        arcs: t.accent,
                      ),
                      const SizedBox(height: LL.s2),
                      Text(
                        AppStrings.tagline,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: t.accentText,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: LL.s2),
                      Text(
                        AppStrings.homeHeroTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: LL.s1),
                      Text(
                        AppStrings.homeHeroSubtitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: LL.s3),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ChunkyButton(
                      label: AppStrings.scanPage,
                      icon: Symbols.photo_camera,
                      onPressed: () => _startScan(context, ref, true),
                    ),
                    const SizedBox(height: LL.s2),
                    ChunkyButton(
                      label: AppStrings.uploadImage,
                      icon: Symbols.photo_library,
                      tone: ChunkyTone.neutral,
                      onPressed: () => _startScan(context, ref, false),
                    ),
                    if (kDebugMode) ...[
                      const SizedBox(height: LL.s2),
                      Center(
                        child: TextButton.icon(
                          onPressed: () => context.push('/dev/theme-gallery'),
                          icon: const Icon(Symbols.palette, size: 18),
                          label: const Text(AppStrings.devThemeGallery),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(LL.minTap, LL.minTap),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
