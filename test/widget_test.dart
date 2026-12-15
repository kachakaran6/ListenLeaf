import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listenleaf/app.dart';
import 'package:listenleaf/core/l10n/strings.dart';
import 'package:listenleaf/core/theme/design_tokens.dart';
import 'package:listenleaf/core/theme/theme.dart';
import 'package:listenleaf/core/widgets/state_views.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home shell renders and switches tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ListenLeafApp()));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.tagline), findsOneWidget);
    expect(find.text(AppStrings.scanPage), findsOneWidget);
    expect(find.text(AppStrings.uploadImage), findsOneWidget);

    await tester.tap(find.text(AppStrings.navLibrary));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.libraryEmptyTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.navSettings));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.settingsPreviewLabel), findsOneWidget);
  });

  testWidgets('All 5 accents build in light and dark without error', (tester) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      for (final palette in AccentPalette.all) {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildListenLeafTheme(brightness, palette),
            home: const Scaffold(
              body: EmptyView(title: 'Test', subtitle: 'Subtitle'),
            ),
          ),
        );
        expect(find.text('Test'), findsOneWidget);
      }
    }
  });

  testWidgets('HomeScreen does not overflow at 1.0, 1.5, 2.0 text scale', (tester) async {
    for (final scale in [1.0, 1.5, 2.0]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: const ProviderScope(child: ListenLeafApp()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
