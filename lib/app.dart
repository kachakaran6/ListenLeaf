import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/l10n/strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/design_tokens.dart';
import 'core/theme/theme.dart';

class ListenLeafApp extends ConsumerWidget {
  const ListenLeafApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: buildListenLeafTheme(Brightness.light, AccentPalette.indigo),
      darkTheme: buildListenLeafTheme(Brightness.dark, AccentPalette.indigo),
      routerConfig: router,
    );
  }
}
