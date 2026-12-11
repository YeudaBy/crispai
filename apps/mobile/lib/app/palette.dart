import 'package:flutter/widgets.dart';

/// The design tokens, the same values as the website (apps/web/src/app/globals.css):
/// a near-white or near-black page, neutral greys and one warm accent.
///
/// Contrast (WCAG 2.2): [ink] and [inkSoft] are AAA on [bg] and [surface]; [inkMuted] is at
/// least 4.5:1; [accent] is at least 4.5:1 as text on [bg] and with [accentInk] on it;
/// [lineStrong] is at least 3:1 for field borders. Checked in test/theme_test.dart.
@immutable
class AppPalette {
  const AppPalette._({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.ink,
    required this.inkSoft,
    required this.inkMuted,
    required this.line,
    required this.lineStrong,
    required this.accent,
    required this.accentInk,
    required this.accentSoft,
    required this.fresh,
    required this.danger,
    required this.dangerInk,
    required this.focus,
  });

  final Brightness brightness;

  /// The page.
  final Color bg;

  /// Cards, sheets, dialogs, menus and pop-ups.
  final Color surface;

  /// Quiet fills: selected chips, pressed rows, skeletons.
  final Color surface2;
  final Color ink;
  final Color inkSoft;
  final Color inkMuted;

  /// Hairlines between rows and around cards.
  final Color line;

  /// Field borders and controls that must be seen (3:1).
  final Color lineStrong;
  final Color accent;
  final Color accentInk;
  final Color accentSoft;

  /// The logo's leaf green (the web's `leaf` token): success, "cooked", diet chips.
  final Color fresh;
  final Color danger;
  final Color dangerInk;
  final Color focus;

  static const light = AppPalette._(
    brightness: Brightness.light,
    bg: Color(0xFFFBFBFA),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF2F1EF),
    ink: Color(0xFF171615),
    inkSoft: Color(0xFF3F3C39),
    inkMuted: Color(0xFF68645F),
    line: Color(0xFFE6E4E1),
    lineStrong: Color(0xFF8A8580),
    accent: Color(0xFFB5381F),
    accentInk: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFFBE8E2),
    fresh: Color(0xFF55702E),
    danger: Color(0xFFA11B2B),
    dangerInk: Color(0xFFFFFFFF),
    focus: Color(0xFF1D4ED8),
  );

  static const dark = AppPalette._(
    brightness: Brightness.dark,
    bg: Color(0xFF0A0A0A),
    surface: Color(0xFF141414),
    surface2: Color(0xFF1F1F1F),
    ink: Color(0xFFF4F4F3),
    inkSoft: Color(0xFFD6D4D1),
    inkMuted: Color(0xFFA8A49F),
    line: Color(0xFF2B2B2A),
    lineStrong: Color(0xFF77736E),
    accent: Color(0xFFE8704F),
    accentInk: Color(0xFF0A0A0A),
    accentSoft: Color(0xFF341A12),
    fresh: Color(0xFF8FAE5E),
    danger: Color(0xFFFF8A80),
    dangerInk: Color(0xFF0A0A0A),
    focus: Color(0xFF93C5FD),
  );

  static AppPalette of(Brightness brightness) => brightness == Brightness.dark ? dark : light;
}
