import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/saved_page.dart';
import 'library_provider.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(libraryFilterProvider);
    final filterNotifier = ref.read(libraryFilterProvider.notifier);
    final asyncPages = ref.watch(libraryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.libraryTitle),
        actions: [
          IconButton(
            tooltip: filter.grid
                ? AppStrings.libraryListTooltip
                : AppStrings.libraryGridTooltip,
            icon: Icon(filter.grid ? Symbols.view_list : Symbols.grid_view),
            onPressed: filterNotifier.toggleGrid,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(LL.s3, LL.s1, LL.s3, LL.s2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: AppStrings.librarySearchHint,
                    prefixIcon: const Icon(Symbols.search),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(LL.rCardSm),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: filterNotifier.setQuery,
                ),
                const SizedBox(height: LL.s1),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilterChip(
                    label: const Text(AppStrings.libraryFavoritesFilter),
                    selected: filter.favoritesOnly,
                    onSelected: (_) => filterNotifier.toggleFavoritesOnly(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: asyncPages.when(
              loading: () => const LoadingView(),
              error: (_, _) => ErrorView(
                onRetry: () => ref.invalidate(libraryProvider),
              ),
              data: (pages) {
                if (pages.isEmpty) {
                  final hasFilter =
                      filter.query.trim().isNotEmpty || filter.favoritesOnly;
                  return EmptyView(
                    title: hasFilter
                        ? AppStrings.libraryNoMatchesTitle
                        : AppStrings.libraryEmptyTitle,
                    subtitle: hasFilter ? null : AppStrings.libraryEmptySubtitle,
                    icon: Symbols.library_books,
                  );
                }

                if (filter.grid) {
                  return GridView.builder(
                    padding: const EdgeInsets.all(LL.s3),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: LL.s2,
                      crossAxisSpacing: LL.s2,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: pages.length,
                    itemBuilder: (ctx, i) => _PageCard(
                      page: pages[i],
                      grid: true,
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(LL.s3),
                  itemCount: pages.length,
                  separatorBuilder: (_, _) => const SizedBox(height: LL.s2),
                  itemBuilder: (ctx, i) => _PageCard(
                    page: pages[i],
                    grid: false,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PageCard extends ConsumerWidget {
  const _PageCard({required this.page, required this.grid});

  final SavedPage page;
  final bool grid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ListenLeafTheme.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final notifier = ref.read(libraryProvider.notifier);

    final thumbWidget = _ThumbPreview(relativePath: page.thumbPath, t: t);
    final date = DateTime.fromMillisecondsSinceEpoch(page.createdAt);
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LL.rCard),
        boxShadow: isDark ? null : t.softShadow,
      ),
      child: Material(
        color: isDark ? t.surfaceRaised : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(LL.rCard),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/reader/${page.id}'),
          child: grid
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: thumbWidget),
                    Padding(
                      padding: const EdgeInsets.all(LL.s2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            page.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${page.language.code.toUpperCase()} • $dateStr',
                                style: theme.textTheme.labelSmall,
                              ),
                              _CardActions(page: page, notifier: notifier),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Padding(
                  padding: const EdgeInsets.all(LL.s2),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(LL.rCardSm),
                        child: SizedBox(width: 64, height: 80, child: thumbWidget),
                      ),
                      const SizedBox(width: LL.s2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              page.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${page.language.code.toUpperCase()} • $dateStr',
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: AppStrings.libraryFavoritesFilter,
                        icon: Icon(
                          Symbols.star,
                          fill: page.isFavorite ? 1 : 0,
                          color: page.isFavorite ? t.accentText : t.muted,
                        ),
                        onPressed: () => notifier.toggleFavorite(page),
                      ),
                      _CardActions(page: page, notifier: notifier),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _CardActions extends StatelessWidget {
  const _CardActions({required this.page, required this.notifier});

  final SavedPage page;
  final LibraryNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: AppStrings.moreOptions,
      icon: const Icon(Symbols.more_vert),
      onSelected: (value) async {
        if (value == 'rename') {
          await _showRenameDialog(context);
        } else if (value == 'delete') {
          await _deleteWithUndo(context);
        } else if (value == 'fav') {
          await notifier.toggleFavorite(page);
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'fav', child: Text(AppStrings.libraryFavoritesFilter)),
        const PopupMenuItem(value: 'rename', child: Text(AppStrings.rename)),
        const PopupMenuItem(value: 'delete', child: Text(AppStrings.delete)),
      ],
    );
  }

  Future<void> _showRenameDialog(BuildContext context) async {
    final controller = TextEditingController(text: page.title);
    final newTitle = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.libraryRenameTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: AppStrings.libraryRenameHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newTitle != null && newTitle.isNotEmpty) {
      await notifier.rename(page.id, newTitle);
    }
  }

  Future<void> _deleteWithUndo(BuildContext context) async {
    await notifier.delete(page);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    final controller = messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        content: const Text(AppStrings.libraryDeleted),
        action: SnackBarAction(
          label: AppStrings.undo,
          onPressed: () => notifier.restore(page),
        ),
      ),
    );
    final reason = await controller.closed;
    if (reason != SnackBarClosedReason.action) {
      await notifier.deleteFiles(page);
    }
  }
}

class _ThumbPreview extends ConsumerWidget {
  const _ThumbPreview({required this.relativePath, required this.t});

  final String relativePath;
  final ListenLeafTheme t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (relativePath.isEmpty) {
      return Container(
        color: t.activeLine,
        child: Icon(Symbols.menu_book, color: t.accentText),
      );
    }
    return FutureBuilder<File>(
      future: ref.read(fileStoreProvider).resolve(relativePath),
      builder: (context, snap) {
        final file = snap.data;
        if (file == null || !file.existsSync()) {
          return Container(
            color: t.activeLine,
            child: Icon(Symbols.menu_book, color: t.accentText),
          );
        }
        return Image.file(file, fit: BoxFit.cover);
      },
    );
  }
}
