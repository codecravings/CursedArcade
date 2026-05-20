import 'package:flutter/services.dart';

/// Centralized haptic vocab. Use these instead of HapticFeedback.* directly
/// so we can swap to a richer engine (Gemini, etc.) later without grep.
class Haptics {
  Haptics._();

  static Future<void> tap() => HapticFeedback.selectionClick();
  static Future<void> pop() => HapticFeedback.lightImpact();
  static Future<void> thump() => HapticFeedback.mediumImpact();
  static Future<void> rage() => HapticFeedback.heavyImpact();
  static Future<void> success() async {
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    await HapticFeedback.lightImpact();
  }
}
