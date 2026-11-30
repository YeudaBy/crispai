import 'package:flutter/widgets.dart';

/// Material 3 window size classes. Phones are compact; small tablets and phones in landscape
/// are medium; large tablets are expanded.
enum WindowSize { compact, medium, expanded }

WindowSize windowSizeFor(double width) {
  if (width < 600) return WindowSize.compact;
  if (width < 840) return WindowSize.medium;
  return WindowSize.expanded;
}

extension WindowSizeContext on BuildContext {
  WindowSize get windowSize => windowSizeFor(MediaQuery.sizeOf(this).width);
}

/// Grid columns for recipe cards at a given width (cards stay 260–420 dp wide).
int gridColumnsFor(double width) => (width / 320).floor().clamp(1, 5);

/// Readable content width on large screens.
const double maxContentWidth = 1200;
