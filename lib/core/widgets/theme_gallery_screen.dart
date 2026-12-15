import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../l10n/strings.dart';
import '../theme/design_tokens.dart';
import '../theme/theme.dart';
import 'chunky_button.dart';

class ThemeGalleryScreen extends StatefulWidget {
  const ThemeGalleryScreen({super.key});

  @override
  State<ThemeGalleryScreen> createState() => _ThemeGalleryScreenState();
}

class _ThemeGalleryScreenState extends State<ThemeGalleryScreen> {
  Brightness _brightness = Brightness.light;
  AccentPalette _palette = AccentPalette.indigo;

  @override
  Widget build(BuildContext context) {
    final previewTheme = buildListenLeafTheme(_brightness, _palette);
    return Theme(
      data: previewTheme,
      child: Builder(
        builder: (ctx) {
          final t = ListenLeafTheme.of(ctx);
          final textTheme = Theme.of(ctx).textTheme;
          final isDark = _brightness == Brightness.dark;
          return Scaffold(
            appBar: AppBar(
              title: const Text(AppStrings.themeGalleryTitle),
              actions: [
                IconButton(
                  tooltip: isDark ? AppStrings.themeGalleryLight : AppStrings.themeGalleryDark,
                  icon: Icon(isDark ? Symbols.light_mode : Symbols.dark_mode),
                  onPressed: () => setState(() {
                    _brightness = isDark ? Brightness.light : Brightness.dark;
                  }),
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(LL.s3),
              children: [
                Wrap(
                  spacing: LL.s1,
                  runSpacing: LL.s1,
                  children: AccentPalette.all.map((p) {
                    final selected = p.id == _palette.id;
                    return ChoiceChip(
                      label: Text(p.name),
                      selected: selected,
                      onSelected: (_) => setState(() => _palette = p),
                    );
                  }).toList(),
                ),
                const SizedBox(height: LL.s3),
                Container(
                  padding: const EdgeInsets.all(LL.s2),
                  decoration: BoxDecoration(
                    color: t.activeLine,
                    border: Border(left: BorderSide(color: t.accent, width: 4)),
                    borderRadius: BorderRadius.circular(LL.rCardSm),
                  ),
                  child: Text(
                    AppStrings.themeGallerySampleLine,
                    style: readerTextStyle(
                      ctx,
                      size: LL.tReader,
                      lineHeight: 1.6,
                      dyslexiaFont: false,
                    ),
                  ),
                ),
                const SizedBox(height: LL.s3),
                ChunkyButton(
                  label: AppStrings.scanPage,
                  icon: Symbols.photo_camera,
                  onPressed: () {},
                ),
                const SizedBox(height: LL.s2),
                ChunkyButton(
                  label: AppStrings.uploadImage,
                  icon: Symbols.photo_library,
                  tone: ChunkyTone.neutral,
                  onPressed: () {},
                ),
                const SizedBox(height: LL.s2),
                const ChunkyButton(
                  label: 'Disabled',
                  onPressed: null,
                ),
                const SizedBox(height: LL.s2),
                Text(
                  '${_palette.name} • ${isDark ? AppStrings.themeGalleryDark : AppStrings.themeGalleryLight}',
                  style: textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
