import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/translation_service.dart';
import 'packs_provider.dart';

class PacksScreen extends ConsumerWidget {
  const PacksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPacks = ref.watch(packsProvider);
    final notifier = ref.read(packsProvider.notifier);
    final t = ListenLeafTheme.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.packsTitle)),
      body: asyncPacks.when(
        loading: () => const LoadingView(),
        error: (_, _) => ErrorView(onRetry: () => ref.invalidate(packsProvider)),
        data: (packs) => ListView(
          padding: const EdgeInsets.all(LL.s3),
          children: [
            Container(
              padding: const EdgeInsets.all(LL.s2),
              decoration: BoxDecoration(
                color: t.activeLine,
                borderRadius: BorderRadius.circular(LL.rCardSm),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Symbols.wifi, color: t.accentText),
                  const SizedBox(width: LL.s1),
                  Expanded(
                    child: Text(
                      AppStrings.packsWifiHint,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: LL.s3),
            ...packs.map((pack) {
              final statusText = switch (pack.status) {
                PackStatus.ready => AppStrings.packsStatusReady,
                PackStatus.downloading => AppStrings.packsStatusDownloading,
                PackStatus.notDownloaded => AppStrings.packsStatusMissing,
              };
              return Padding(
                padding: const EdgeInsets.only(bottom: LL.s2),
                child: Container(
                  padding: const EdgeInsets.all(LL.s2),
                  decoration: BoxDecoration(
                    color: isDark ? t.surfaceRaised : theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(LL.rCard),
                    boxShadow: isDark ? null : t.softShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(pack.label, style: theme.textTheme.titleMedium),
                                const SizedBox(height: 4),
                                Text(
                                  '$statusText • ~${pack.approxSizeMb} MB',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: pack.status == PackStatus.ready
                                        ? t.accentText
                                        : t.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (pack.status == PackStatus.downloading)
                            const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            )
                          else if (pack.status == PackStatus.ready)
                            IconButton(
                              tooltip: AppStrings.packsDelete,
                              icon: Icon(
                                Symbols.delete_outline,
                                color: theme.colorScheme.error,
                              ),
                              onPressed: () => notifier.delete(pack.language),
                            )
                          else
                            FilledButton.tonalIcon(
                              onPressed: () async {
                                final ok = await notifier.download(pack.language);
                                if (!ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(AppStrings.packsDownloadFailed),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Symbols.download, size: 18),
                              label: const Text(AppStrings.packsDownload),
                            ),
                        ],
                      ),
                      if (pack.dependencyNote != null) ...[
                        const SizedBox(height: LL.s1),
                        Text(
                          pack.dependencyNote!,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
