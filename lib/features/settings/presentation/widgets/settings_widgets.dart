import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/theme.dart';

class SettingsSectionCard extends StatelessWidget {
  const SettingsSectionCard({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = ListenLeafTheme.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: LL.s1),
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(color: t.accentText),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(LL.rCard),
            boxShadow: isDark ? null : t.softShadow,
          ),
          child: Material(
            color: isDark ? t.surfaceRaised : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(LL.rCard),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(LL.s2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class AccentSwatchPicker extends StatelessWidget {
  const AccentSwatchPicker({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Wrap(
      spacing: LL.s2,
      runSpacing: LL.s2,
      children: AccentPalette.all.map((palette) {
        final selected = palette.id == selectedId;
        final tone = palette.of(theme.brightness);
        return Semantics(
          button: true,
          selected: selected,
          label: palette.name,
          child: InkWell(
            onTap: () => onSelected(palette.id),
            borderRadius: BorderRadius.circular(LL.rChip),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: LL.minTap, minHeight: LL.minTap),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: LL.dFast,
                      curve: LL.ease,
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: tone.fill,
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(
                                color: isDark ? theme.colorScheme.onSurface : tone.deep,
                                width: 3,
                              )
                            : null,
                      ),
                      child: selected
                          ? Icon(Symbols.check, color: tone.on, size: 24)
                          : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      palette.name.split(' ').last,
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
