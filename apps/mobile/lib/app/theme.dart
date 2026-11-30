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
    cardTheme: CardThemeData(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    // 48 dp minimum hit targets everywhere.
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
}
