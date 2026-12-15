import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../l10n/strings.dart';
import '../theme/design_tokens.dart';
import '../theme/theme.dart';
import 'chunky_button.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = AppStrings.loadingDefault});

  final String message;

  @override
  Widget build(BuildContext context) {
    final t = ListenLeafTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(LL.s3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: t.accent),
            const SizedBox(height: LL.s2),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: t.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Symbols.menu_book,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = ListenLeafTheme.of(context);
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(LL.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: t.activeLine,
                borderRadius: BorderRadius.circular(LL.rCard),
              ),
              child: Icon(icon, size: 36, color: t.accentText),
            ),
            const SizedBox(height: LL.s3),
            Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
            if (subtitle != null) ...[
              const SizedBox(height: LL.s1),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: t.muted),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: LL.s3),
              ChunkyButton(
                label: actionLabel!,
                onPressed: onAction,
                expanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    this.title = AppStrings.errorDefault,
    this.subtitle,
    this.onRetry,
    this.retryLabel = AppStrings.retry,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final t = ListenLeafTheme.of(context);
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(LL.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withAlpha(28),
                borderRadius: BorderRadius.circular(LL.rCard),
              ),
              child: Icon(Symbols.error_outline, size: 36, color: theme.colorScheme.error),
            ),
            const SizedBox(height: LL.s3),
            Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
            if (subtitle != null) ...[
              const SizedBox(height: LL.s1),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: t.muted),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: LL.s3),
              ChunkyButton(
                label: retryLabel,
                icon: Symbols.refresh,
                onPressed: onRetry,
                expanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
