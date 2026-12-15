import 'package:flutter/services.dart';

class Haptics {
  Haptics._();

  /// Light haptic feedback on play/pause only (CONSTRAINTS C5).
  static void playPause() {
    HapticFeedback.lightImpact();
  }
}
