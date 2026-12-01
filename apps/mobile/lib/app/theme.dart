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
    scaffoldBackgroundColor: scheme.surface,
    // Expressive shapes: large, soft corners; pill buttons that square up a little when pressed.
    cardTheme: CardThemeData(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: ButtonStyle(shape: _pressMorph)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: ButtonStyle(shape: _pressMorph)),
    textButtonTheme: TextButtonThemeData(style: ButtonStyle(shape: _pressMorph)),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 2,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    // 48 dp minimum hit targets everywhere.
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
}

final WidgetStateProperty<OutlinedBorder> _pressMorph = WidgetStateProperty.resolveWith(
  (states) => states.contains(WidgetState.pressed)
      ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))
      : const StadiumBorder(),
);
