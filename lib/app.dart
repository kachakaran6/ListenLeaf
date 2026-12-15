import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/l10n/strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/theme.dart';
import 'features/settings/presentation/settings_provider.dart';

class ListenLeafApp extends ConsumerWidget {
  const ListenLeafApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeConfig = ref.watch(themeConfigProvider);
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      themeMode: themeConfig.mode,
      theme: buildListenLeafTheme(Brightness.light, themeConfig.accent),
      darkTheme: buildListenLeafTheme(Brightness.dark, themeConfig.accent),
      routerConfig: router,
    );
  }
}
