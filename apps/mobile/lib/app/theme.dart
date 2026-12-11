import 'package:material_ui/material_ui.dart';

/// Mirrors the web design tokens (brown + mint, apps/web/src/app/globals.css).
class AppColors {
  static const brown50 = Color(0xFFFDF7F0);
  static const brown100 = Color(0xFFF3E6D5);
  static const brown400 = Color(0xFFF5AE84);
  static const brown700 = Color(0xFF7D5235);
  static const brown900 = Color(0xFF3D291E);
  static const brown950 = Color(0xFF2A1C14);
  static const mint600 = Color(0xFF5D7A6A);
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.brown700,
    brightness: brightness,
    primary: dark ? AppColors.brown400 : AppColors.brown700,
    secondary: AppColors.mint600,
    surface: dark ? AppColors.brown950 : AppColors.brown50,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: 'Heebo',
    textTheme: _compactText(Typography.englishLike2021),
    scaffoldBackgroundColor: scheme.surface,
    // Fine shapes to match the web: 10 to 14 dp corners, and buttons that firm up when pressed.
    cardTheme: CardThemeData(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: ButtonStyle(shape: _pressMorph)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: ButtonStyle(shape: _pressMorph)),
    textButtonTheme: TextButtonThemeData(style: ButtonStyle(shape: _pressMorph)),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    // 48 dp minimum hit targets everywhere.
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
}

final WidgetStateProperty<OutlinedBorder> _pressMorph = WidgetStateProperty.resolveWith(
  (states) => states.contains(WidgetState.pressed)
      ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))
      : RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
);

/// The web's compact scale (docs/design.md): 15 sp body, light headings at weight 500.
/// Colors stay unset and `inherit` on, so the color scheme still colors the text.
TextTheme _compactText(TextTheme base) {
  TextStyle? size(TextStyle? s, double px, FontWeight weight, {double height = 1.3}) => s?.copyWith(
    inherit: true,
    fontSize: px,
    fontWeight: weight,
    height: height,
    letterSpacing: 0,
  );
  const regular = FontWeight.w400;
  const medium = FontWeight.w500;
  return base
      .copyWith(
        displayLarge: size(base.displayLarge, 40, medium, height: 1.15),
        displayMedium: size(base.displayMedium, 34, medium, height: 1.15),
        displaySmall: size(base.displaySmall, 28, medium, height: 1.2),
        headlineLarge: size(base.headlineLarge, 26, medium, height: 1.2),
        headlineMedium: size(base.headlineMedium, 24, medium, height: 1.25),
        headlineSmall: size(base.headlineSmall, 20, medium),
        titleLarge: size(base.titleLarge, 18, medium),
        titleMedium: size(base.titleMedium, 16, medium),
        titleSmall: size(base.titleSmall, 14, medium),
        bodyLarge: size(base.bodyLarge, 16, regular, height: 1.55),
        bodyMedium: size(base.bodyMedium, 15, regular, height: 1.55),
        bodySmall: size(base.bodySmall, 13, regular, height: 1.45),
        labelLarge: size(base.labelLarge, 14, medium),
        labelMedium: size(base.labelMedium, 13, medium),
        labelSmall: size(base.labelSmall, 12, medium),
      )
      .apply(fontFamily: 'Heebo');
}
