import 'package:flutter/services.dart';

/// The haptic levels in docs/interaction-feedback.md. Widgets call these, never
/// `HapticFeedback` directly, so each kind of action feels the same everywhere. Android skips
/// them when the phone's touch vibration is off. Every call has a visual twin on screen.
abstract final class AppFeedback {
  /// Chips, checkboxes, steppers, tabs, moving between steps.
  static void tick() => HapticFeedback.selectionClick();

  /// Like, save, follow, rating, a posted comment, a copied link.
  static void confirm() => HapticFeedback.lightImpact();

  /// A published recipe, an "I cooked this" post, the last step done.
  static void success() => HapticFeedback.mediumImpact();

  /// Something to fix next to the control (a field that needs another look).
  static void warning() => HapticFeedback.mediumImpact();

  /// Work that failed (saving, sending, no connection).
  static void error() => HapticFeedback.vibrate();

  /// A timer that finished: three strong taps, 400 ms apart.
  static Future<void> attention() async {
    for (var i = 0; i < 3; i++) {
      if (i > 0) await Future<void>.delayed(const Duration(milliseconds: 400));
      await HapticFeedback.heavyImpact();
    }
  }
}
