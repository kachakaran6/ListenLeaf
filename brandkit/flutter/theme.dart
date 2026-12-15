// ListenLeaf theme. Copy to lib/core/theme/theme.dart
import 'package:flutter/material.dart';
import 'design_tokens.dart';

@immutable
class ListenLeafTheme extends ThemeExtension<ListenLeafTheme> {
  const ListenLeafTheme({
    required this.accent, required this.accentDeep, required this.accentText, required this.onAccent,
    required this.activeLine, required this.muted, required this.surfaceRaised, required this.softShadow,
  });
  final Color accent, accentDeep, accentText, onAccent;
  final Color activeLine;     // accent @ 15% - active reader line
  final Color muted, surfaceRaised;
  final List<BoxShadow> softShadow;

  static ListenLeafTheme of(BuildContext c) => Theme.of(c).extension<ListenLeafTheme>()!;

  @override
  ListenLeafTheme copyWith({Color? accent, Color? accentDeep, Color? accentText, Color? onAccent, Color? activeLine,
      Color? muted, Color? surfaceRaised, List<BoxShadow>? softShadow}) =>
      ListenLeafTheme(
        accent: accent ?? this.accent, accentDeep: accentDeep ?? this.accentDeep,
        accentText: accentText ?? this.accentText, onAccent: onAccent ?? this.onAccent,
        activeLine: activeLine ?? this.activeLine, muted: muted ?? this.muted,
        surfaceRaised: surfaceRaised ?? this.surfaceRaised, softShadow: softShadow ?? this.softShadow);

  @override
  ListenLeafTheme lerp(ThemeExtension<ListenLeafTheme>? other, double t) {
    if (other is! ListenLeafTheme) return this;
    return ListenLeafTheme(
      accent: Color.lerp(accent, other.accent, t)!, accentDeep: Color.lerp(accentDeep, other.accentDeep, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!, onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      activeLine: Color.lerp(activeLine, other.activeLine, t)!, muted: Color.lerp(muted, other.muted, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      softShadow: t < .5 ? softShadow : other.softShadow);
  }
}

ThemeData buildListenLeafTheme(Brightness b, AccentPalette palette) {
  final n = b == Brightness.dark ? Neutrals.dark : Neutrals.light;
  final a = palette.of(b);
  final isDark = b == Brightness.dark;

  final scheme = ColorScheme(
    brightness: b,
    primary: a.fill, onPrimary: a.on,
    secondary: a.fill, onSecondary: a.on,
    error: isDark ? const Color(0xFFF2B8B5) : const Color(0xFFB3261E),
    onError: isDark ? const Color(0xFF601410) : Colors.white,
    surface: n.surface, onSurface: n.text,
    outline: n.muted, outlineVariant: n.muted.withAlpha(60),
  );

  TextStyle head(double s, FontWeight w) =>
      TextStyle(fontFamily: LL.fHead, fontSize: s, fontWeight: w, color: n.text, height: 1.25);
  TextStyle body(double s, [FontWeight w = FontWeight.w400, Color? c]) => TextStyle(
      fontFamily: LL.fBody, fontSize: s, fontWeight: w, color: c ?? n.text, height: 1.5,
      fontFamilyFallback: const [LL.fDeva, LL.fGuj]);

  final text = TextTheme(
    displayLarge: head(LL.tDisplay, FontWeight.w700),
    headlineMedium: head(26, FontWeight.w500),
    titleLarge: head(LL.tTitle, FontWeight.w500),
    titleMedium: head(18, FontWeight.w500),
    bodyLarge: body(LL.tBody),
    bodyMedium: body(16),
    bodySmall: body(LL.tCaption, FontWeight.w400, n.muted),
    labelLarge: body(16, FontWeight.w600),
    labelSmall: body(LL.tCaption, FontWeight.w500, n.muted),
  );

  final shadowColor = isDark ? const Color(0x66000000) : const Color(0x141B1F2A);
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: n.bg,
    textTheme: text,
    fontFamily: LL.fBody,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    appBarTheme: AppBarTheme(
      backgroundColor: n.bg, foregroundColor: n.text, elevation: 0, scrolledUnderElevation: 0,
      titleTextStyle: head(LL.tTitle, FontWeight.w500)),
    cardTheme: CardThemeData(
      color: n.surface, elevation: 0, margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LL.rCard))),
    chipTheme: ChipThemeData(
      backgroundColor: n.surface, selectedColor: a.fill, labelStyle: body(15, FontWeight.w500),
      secondaryLabelStyle: body(15, FontWeight.w600, a.on),
      side: BorderSide(color: n.muted.withAlpha(70)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LL.rChip))),
    sliderTheme: SliderThemeData(activeTrackColor: a.fill, thumbColor: a.fill,
        inactiveTrackColor: n.muted.withAlpha(60)),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: a.fill),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? a.on : n.muted),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? a.fill : n.muted.withAlpha(60))),
    dividerTheme: DividerThemeData(color: n.muted.withAlpha(50), space: 1),
    extensions: [
      ListenLeafTheme(
        accent: a.fill, accentDeep: a.deep, accentText: a.text, onAccent: a.on,
        activeLine: a.fill.withAlpha(38), // 15%
        muted: n.muted,
        surfaceRaised: isDark ? const Color(0xFF1E2340) : Colors.white,
        softShadow: [BoxShadow(color: shadowColor, blurRadius: 24, offset: const Offset(0, 8))],
      ),
    ],
  );
}

/// Reader text. Honour system text scaling: do NOT clamp it below 1.0.
TextStyle readerTextStyle(BuildContext c, {required double size, required double lineHeight,
    required bool dyslexiaFont, Color? color}) {
  final t = ListenLeafTheme.of(c);
  return TextStyle(
    fontFamily: dyslexiaFont ? LL.fDyslexia : LL.fBody,
    fontFamilyFallback: const [LL.fDeva, LL.fGuj],
    fontSize: size, height: lineHeight,
    color: color ?? Theme.of(c).colorScheme.onSurface,
    letterSpacing: dyslexiaFont ? 0.3 : 0,
  );
}
