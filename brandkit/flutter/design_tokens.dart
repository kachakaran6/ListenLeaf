// ListenLeaf design tokens. Copy to lib/core/theme/design_tokens.dart
// Source of truth: brandkit/colors/listenleaf_tokens.json. Do NOT invent new colours.
import 'package:flutter/material.dart';

class LL {
  LL._();
  // 8pt grid
  static const double s1 = 8, s2 = 16, s3 = 24, s4 = 32, s5 = 40, s6 = 48;
  static const double minTap = 48;
  // radii
  static const double rCard = 20, rCardSm = 16, rButton = 18, rChip = 14;
  // type scale (Flutter logical px)
  static const double tDisplay = 32, tTitle = 22, tBody = 18, tReader = 20, tCaption = 13;
  // motion: subtle only
  static const Duration dFast = Duration(milliseconds: 150);
  static const Duration dBase = Duration(milliseconds: 200);
  static const Duration dSlow = Duration(milliseconds: 250);
  static const Curve ease = Curves.easeOut;
  // fonts
  static const String fHead = 'Poppins', fBody = 'Inter';
  static const String fDeva = 'NotoSansDevanagari', fGuj = 'NotoSansGujarati';
  static const String fDyslexia = 'AtkinsonHyperlegible';
}

class Neutrals {
  const Neutrals(this.bg, this.surface, this.text, this.muted);
  final Color bg, surface, text, muted;
  static const light = Neutrals(Color(0xFFF7F8FA), Color(0xFFFFFFFF), Color(0xFF1B1F2A), Color(0xFF6B7280));
  static const dark = Neutrals(Color(0xFF0F1220), Color(0xFF171B2D), Color(0xFFECEFF7), Color(0xFF9AA3B8));
}

/// One mode-specific slice of an accent.
class AccentTone {
  const AccentTone({required this.fill, required this.deep, required this.text, required this.on});
  final Color fill;  // buttons, progress, chips
  final Color deep;  // 3D bottom edge of buttons
  final Color text;  // accent-coloured text/icons on bg (AA checked)
  final Color on;    // label colour ON a fill (AA checked)
}

class AccentPalette {
  const AccentPalette(this.id, this.name, this.brand, this.light, this.dark);
  final String id, name;
  final Color brand; // logo/swatch only
  final AccentTone light, dark;
  AccentTone of(Brightness b) => b == Brightness.dark ? dark : light;

  static const indigo = AccentPalette('indigo', 'Focus Indigo', Color(0xFF4F46E5),
      AccentTone(fill: Color(0xFF4F46E5), deep: Color(0xFF3730A3), text: Color(0xFF4338CA), on: Color(0xFFFFFFFF)),
      AccentTone(fill: Color(0xFF818CF8), deep: Color(0xFF4F46E5), text: Color(0xFFA5B4FC), on: Color(0xFF14172A)));
  static const green = AccentPalette('green', 'Leaf Green', Color(0xFF16A34A),
      AccentTone(fill: Color(0xFF15803D), deep: Color(0xFF166534), text: Color(0xFF15803D), on: Color(0xFFFFFFFF)),
      AccentTone(fill: Color(0xFF4ADE80), deep: Color(0xFF16A34A), text: Color(0xFF86EFAC), on: Color(0xFF14172A)));
  static const teal = AccentPalette('teal', 'Ocean Teal', Color(0xFF0D9488),
      AccentTone(fill: Color(0xFF0F766E), deep: Color(0xFF115E59), text: Color(0xFF0F766E), on: Color(0xFFFFFFFF)),
      AccentTone(fill: Color(0xFF2DD4BF), deep: Color(0xFF0D9488), text: Color(0xFF5EEAD4), on: Color(0xFF14172A)));
  static const amber = AccentPalette('amber', 'Sunrise Amber', Color(0xFFF59E0B),
      AccentTone(fill: Color(0xFFF59E0B), deep: Color(0xFFB45309), text: Color(0xFFB45309), on: Color(0xFF14172A)),
      AccentTone(fill: Color(0xFFFBBF24), deep: Color(0xFFD97706), text: Color(0xFFFCD34D), on: Color(0xFF14172A)));
  static const rose = AccentPalette('rose', 'Berry Rose', Color(0xFFE11D48),
      AccentTone(fill: Color(0xFFE11D48), deep: Color(0xFF9F1239), text: Color(0xFFBE123C), on: Color(0xFFFFFFFF)),
      AccentTone(fill: Color(0xFFFB7185), deep: Color(0xFFE11D48), text: Color(0xFFFDA4AF), on: Color(0xFF14172A)));

  static const all = [indigo, green, teal, amber, rose];
  static AccentPalette byId(String? id) => all.firstWhere((a) => a.id == id, orElse: () => indigo);
}
