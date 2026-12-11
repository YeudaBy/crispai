import 'package:crispai/app/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('$brightness theme uses Heebo on the compact scale', () {
      final theme = buildTheme(brightness);
      final body = theme.textTheme.bodyMedium!;
      expect(body.fontFamily, 'Heebo');
      expect(body.fontSize, 15);
      expect(theme.textTheme.headlineMedium!.fontWeight, FontWeight.w500);
    });

    test('$brightness theme keeps text readable on its surface', () {
      // Regression: a text theme without inherit drops the scheme's text colors.
      final theme = buildTheme(brightness);
      final color = theme.textTheme.bodyMedium!.color!;
      final ratio =
          (color.computeLuminance() + 0.05) / (theme.colorScheme.surface.computeLuminance() + 0.05);
      expect(ratio > 1 ? ratio : 1 / ratio, greaterThan(4.5));
    });
  }
}
