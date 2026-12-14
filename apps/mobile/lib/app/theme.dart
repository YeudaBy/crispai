import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_icon.dart';
import 'palette.dart';

/// Corners for fields, buttons and panels (the web's `--radius-card`, 10 px).
const double kRadius = 10;

/// Every control is at least 48 dp tall on Android.
const double kControlHeight = 48;

/// The shadcn_ui theme: the components the app is built from.
ShadThemeData buildShadTheme(Brightness brightness) {
  final p = AppPalette.of(brightness);
  final colors = ShadColorScheme(
    background: p.bg,
    foreground: p.ink,
    card: p.surface,
    cardForeground: p.ink,
    popover: p.surface,
    popoverForeground: p.ink,
    primary: p.accent,
    primaryForeground: p.accentInk,
    secondary: p.surface2,
    secondaryForeground: p.ink,
    muted: p.surface2,
    mutedForeground: p.inkMuted,
    accent: p.surface2,
    accentForeground: p.ink,
    destructive: p.danger,
    destructiveForeground: p.dangerInk,
    border: p.line,
    input: p.lineStrong,
    ring: p.focus,
    selection: p.accent.withValues(alpha: 0.3),
  );
  TextStyle style(double size, FontWeight weight, double height, {Color? color}) => TextStyle(
    fontFamily: 'Heebo',
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: 0,
    color: color,
    decoration: TextDecoration.none,
    leadingDistribution: TextLeadingDistribution.even,
  );
  const regular = FontWeight.w400;
  const medium = FontWeight.w500;
  final text = ShadTextTheme(
    family: 'Heebo',
    h1Large: style(34, medium, 1.15),
    h1: style(28, medium, 1.2),
    h2: style(24, medium, 1.25),
    h3: style(20, medium, 1.3),
    h4: style(18, medium, 1.3),
    p: style(15, regular, 1.55),
    lead: style(17, regular, 1.5, color: p.inkSoft),
    large: style(16, medium, 1.4),
    small: style(14, medium, 1.3),
    muted: style(13, regular, 1.45, color: p.inkMuted),
    list: style(15, regular, 1.55),
    blockquote: style(15, regular, 1.55),
    table: style(14, medium, 1.4),
  );
  const radius = BorderRadius.all(Radius.circular(kRadius));
  const size = ShadButtonSizeTheme(
    height: kControlHeight,
    padding: EdgeInsets.symmetric(horizontal: 18),
  );
  return ShadThemeData(
    brightness: brightness,
    colorScheme: colors,
    textTheme: text,
    radius: radius,
    // shadcn's primary is near-black; ours is the accent. Outline and ghost buttons keep the
    // ink colour so only the main action is orange.
    outlineButtonTheme: ShadButtonTheme(
      foregroundColor: p.ink,
      hoverForegroundColor: p.ink,
      pressedForegroundColor: p.ink,
    ),
    ghostButtonTheme: ShadButtonTheme(
      foregroundColor: p.ink,
      hoverForegroundColor: p.ink,
      pressedForegroundColor: p.ink,
    ),
    toggleGroupTheme: const ShadToggleGroupTheme(itemPadding: EdgeInsets.symmetric(horizontal: 8)),
    buttonSizesTheme: const ShadButtonSizesTheme(
      regular: size,
      sm: ShadButtonSizeTheme(
        height: kControlHeight,
        padding: EdgeInsets.symmetric(horizontal: 12),
      ),
      lg: ShadButtonSizeTheme(height: 52, padding: EdgeInsets.symmetric(horizontal: 24)),
      icon: ShadButtonSizeTheme(
        height: kControlHeight,
        width: kControlHeight,
        padding: EdgeInsets.zero,
      ),
    ),
    inputTheme: ShadInputTheme(
      // 16 px so the text matches the web fields; ink, not the muted grey of the defaults.
      style: style(16, regular, 1.4, color: p.ink),
      placeholderStyle: style(16, regular, 1.4, color: p.inkMuted),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: ShadDecoration(
        border: ShadBorder.all(width: 1, color: p.lineStrong, radius: radius),
      ),
    ),
    toggleSizesTheme: const ShadButtonSizesTheme(
      regular: ShadButtonSizeTheme(
        height: kControlHeight,
        padding: EdgeInsets.symmetric(horizontal: 12),
      ),
      sm: ShadButtonSizeTheme(height: 36, padding: EdgeInsets.symmetric(horizontal: 12)),
      lg: ShadButtonSizeTheme(height: 52, padding: EdgeInsets.symmetric(horizontal: 16)),
    ),
    // Chips: a hairline when off, the website's soft brand fill when on (`ChipSelect`).
    outlineToggleTheme: ShadToggleTheme(
      backgroundColor: p.surface,
      hoverBackgroundColor: p.surface2,
      selectedBackgroundColor: p.accentSoft,
      selectedHoverBackgroundColor: p.accentSoft,
      foregroundColor: p.inkSoft,
      hoverForegroundColor: p.ink,
      selectedForegroundColor: p.ink,
      selectedHoverForegroundColor: p.ink,
      textStyle: style(14, medium, 1.2),
      decoration: ShadDecoration(
        border: ShadBorder.all(radius: radius, color: p.lineStrong, width: 1),
      ),
      gap: 6,
    ),
    cardTheme: ShadCardTheme(
      backgroundColor: p.surface,
      radius: const BorderRadius.all(Radius.circular(14)),
      border: ShadBorder.all(color: p.line, width: 1),
      shadows: const [],
    ),
  );
}

/// The Material theme, for the Material widgets that remain (scaffolds, app bars, pages).
/// Built from the same tokens, so both kinds of widget look the same.
ThemeData buildTheme(Brightness brightness) {
  final p = AppPalette.of(brightness);
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.accent,
    onPrimary: p.accentInk,
    primaryContainer: p.accentSoft,
    onPrimaryContainer: p.ink,
    secondary: p.ink,
    onSecondary: p.bg,
    secondaryContainer: p.surface2,
    onSecondaryContainer: p.ink,
    tertiary: p.fresh,
    onTertiary: p.bg,
    error: p.danger,
    onError: p.dangerInk,
    errorContainer: dark ? const Color(0xFF3A1215) : const Color(0xFFFBE4E6),
    onErrorContainer: dark ? const Color(0xFFFFDAD6) : const Color(0xFF5C0F18),
    surface: p.bg,
    onSurface: p.ink,
    onSurfaceVariant: p.inkMuted,
    surfaceDim: p.bg,
    surfaceBright: p.surface,
    surfaceContainerLowest: p.bg,
    surfaceContainerLow: p.surface,
    surfaceContainer: p.surface,
    surfaceContainerHigh: p.surface2,
    surfaceContainerHighest: p.surface2,
    outline: p.lineStrong,
    outlineVariant: p.line,
    inverseSurface: p.ink,
    onInverseSurface: p.bg,
    inversePrimary: p.accentSoft,
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );
  const shape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(kRadius)));
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: 'Heebo',
    textTheme: _compactText(Typography.englishLike2021),
    scaffoldBackgroundColor: p.bg,
    canvasColor: p.bg,
    dividerColor: p.line,
    dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
    splashFactory: InkSparkle.splashFactory,
    // Back and close buttons use the app's line icons, not Material's. Back points to the
    // reading start: right in Hebrew.
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) => AppIcon(
        Directionality.of(context) == TextDirection.rtl
            ? TablerIcon.arrowRight
            : TablerIcon.arrowLeft,
      ),
      closeButtonIconBuilder: (context) => const AppIcon(TablerIcon.close),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Heebo',
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: p.ink,
      ),
      shape: Border(bottom: BorderSide(color: p.line)),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: p.ink,
      unselectedLabelColor: p.inkMuted,
      indicatorColor: p.ink,
      dividerColor: p.line,
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: const TextStyle(fontFamily: 'Heebo', fontSize: 15, fontWeight: FontWeight.w500),
      unselectedLabelStyle: const TextStyle(fontFamily: 'Heebo', fontSize: 15),
      overlayColor: WidgetStatePropertyAll(p.surface2),
    ),
    cardTheme: CardThemeData(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: p.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, kControlHeight), shape: shape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, kControlHeight),
        shape: shape,
        foregroundColor: p.ink,
        side: BorderSide(color: p.lineStrong),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, kControlHeight), shape: shape),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: p.accent,
      foregroundColor: p.accentInk,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
      elevation: 2,
      highlightElevation: 2,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kRadius),
        borderSide: BorderSide(color: p.lineStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kRadius),
        borderSide: BorderSide(color: p.lineStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kRadius),
        borderSide: BorderSide(color: p.ink, width: 1.5),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: p.line),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: p.surface,
      dragHandleColor: p.lineStrong,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kRadius),
        side: BorderSide(color: p.line),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: p.bg,
      indicatorColor: p.surface2,
      selectedIconTheme: IconThemeData(color: p.ink),
      unselectedIconTheme: IconThemeData(color: p.inkMuted),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: p.ink,
      linearTrackColor: p.surface2,
      circularTrackColor: Colors.transparent,
    ),
    // 48 dp minimum hit targets everywhere.
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
}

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

/// Buttons keep the fixed control height at the normal text size. When the phone asks for
/// larger text, they grow with their labels instead of cutting them off.
class ButtonsFollowTextSize extends StatelessWidget {
  const ButtonsFollowTextSize({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    if (scaler.scale(14) <= 14.5) return child;
    final theme = ShadTheme.of(context);
    // Height 0 lets a shadcn button size itself to its content.
    ShadButtonSizeTheme grow(double horizontal) => ShadButtonSizeTheme(
      height: 0,
      padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 14),
    );
    return ShadTheme(
      data: theme.copyWith(
        buttonSizesTheme: ShadButtonSizesTheme(
          regular: grow(18),
          sm: grow(12),
          lg: grow(24),
          icon: theme.buttonSizesTheme.icon,
        ),
      ),
      child: child,
    );
  }
}
