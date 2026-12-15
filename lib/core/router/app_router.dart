import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/reader/presentation/reader_screen.dart';
import '../../features/scan/presentation/home_screen.dart';
import '../../features/scan/presentation/scan_review_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/translation/presentation/packs_screen.dart';
import '../widgets/app_shell.dart';
import '../widgets/theme_gallery_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/library',
                builder: (context, state) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/scan/review',
        builder: (context, state) => const ScanReviewScreen(),
      ),
      GoRoute(
        path: '/reader/:pageId',
        builder: (context, state) => ReaderScreen(
          pageId: state.pathParameters['pageId'] ?? 'draft',
        ),
      ),
      GoRoute(
        path: '/settings/packs',
        builder: (context, state) => const PacksScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: '/dev/theme-gallery',
          builder: (context, state) => const ThemeGalleryScreen(),
        ),
    ],
  );
});
