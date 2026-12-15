import 'package:flutter/material.dart';

/// AceCoach look: vivid emerald (tennis court), deep navy and an optic-yellow
/// tennis-ball accent, with the Barlow font (bundled in assets/fonts, so it
/// also works offline). Both a light and a dark theme are provided.
class AppTheme {
  AppTheme._();

  static const fontFamily = 'Barlow';

  // Brand colours
  static const emerald = Color(0xFF0E9F6E);
  static const emeraldBright = Color(0xFF34D399);
  static const navy = Color(0xFF0B1F3A);
  static const ballYellow = Color(0xFFC6F432);
  static const royalBlue = Color(0xFF2563EB);

  /// Navy-to-emerald gradient used for the login background and hero cards.
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B1F3A), Color(0xFF0B5D4B), Color(0xFF0E9F6E)],
    stops: [0.0, 0.6, 1.0],
  );

  static ThemeData light() => _build(_lightScheme());
  static ThemeData dark() => _build(_darkScheme());

  static ColorScheme _lightScheme() => ColorScheme.fromSeed(
        seedColor: emerald,
        brightness: Brightness.light,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        primary: emerald,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFD1FAE5),
        onPrimaryContainer: const Color(0xFF064E3B),
        secondary: royalBlue,
        onSecondary: Colors.white,
        secondaryContainer: const Color(0xFFDBEAFE),
        onSecondaryContainer: const Color(0xFF1E3A8A),
        tertiary: ballYellow,
        onTertiary: const Color(0xFF1A2E05),
        error: const Color(0xFFE11D48),
        errorContainer: const Color(0xFFFFE4E6),
        onErrorContainer: const Color(0xFF881337),
        surface: const Color(0xFFF4F7FB),
        onSurface: const Color(0xFF0F172A),
        onSurfaceVariant: const Color(0xFF475569),
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: Colors.white,
        surfaceContainer: const Color(0xFFEEF2F7),
        surfaceContainerHigh: const Color(0xFFE6ECF3),
        surfaceContainerHighest: const Color(0xFFDDE5EE),
        outline: const Color(0xFF94A3B8),
        outlineVariant: const Color(0xFFE2E8F0),
      );

  static ColorScheme _darkScheme() => ColorScheme.fromSeed(
        seedColor: emerald,
        brightness: Brightness.dark,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ).copyWith(
        primary: emeraldBright,
        onPrimary: const Color(0xFF022C22),
        primaryContainer: const Color(0xFF065F46),
        onPrimaryContainer: const Color(0xFFD1FAE5),
        secondary: const Color(0xFF60A5FA),
        onSecondary: const Color(0xFF0B1F3A),
        secondaryContainer: const Color(0xFF1E3A8A),
        onSecondaryContainer: const Color(0xFFDBEAFE),
        tertiary: ballYellow,
        onTertiary: const Color(0xFF1A2E05),
        error: const Color(0xFFFB7185),
        errorContainer: const Color(0xFF4C0519),
        onErrorContainer: const Color(0xFFFFE4E6),
        surface: const Color(0xFF0B1220),
        onSurface: const Color(0xFFE2E8F0),
        onSurfaceVariant: const Color(0xFF94A3B8),
        surfaceContainerLowest: const Color(0xFF080E1A),
        surfaceContainerLow: const Color(0xFF111A2E),
        surfaceContainer: const Color(0xFF16213A),
        surfaceContainerHigh: const Color(0xFF1C2944),
        surfaceContainerHighest: const Color(0xFF243352),
        outline: const Color(0xFF64748B),
        outlineVariant: const Color(0xFF1E293B),
      );

  static ThemeData _build(ColorScheme scheme) {
    final dark = scheme.brightness == Brightness.dark;
    final base = ThemeData(useMaterial3: true, fontFamily: fontFamily, colorScheme: scheme);

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: base.textTheme.copyWith(
        headlineMedium: base.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        headlineSmall: base.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: scheme.onSurface,
          fontSize: 24,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? scheme.surfaceContainer : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: dark ? scheme.surfaceContainerHighest : const Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontFamily: fontFamily, fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          side: BorderSide(color: scheme.primary, width: 1.5),
          textStyle: const TextStyle(fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        extendedTextStyle: const TextStyle(fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? scheme.surfaceContainerLow : Colors.white,
        indicatorColor: scheme.primary.withValues(alpha: dark ? 0.25 : 0.14),
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
            )),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              fontFamily: fontFamily,
              fontSize: 13,
              fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
              color: states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
            )),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: dark ? scheme.surfaceContainerLow : Colors.white,
        indicatorColor: scheme.primary.withValues(alpha: dark ? 0.25 : 0.14),
        selectedIconTheme: IconThemeData(color: scheme.primary),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, color: scheme.primary),
        unselectedLabelTextStyle: TextStyle(fontFamily: fontFamily, color: scheme.onSurfaceVariant),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected) ? scheme.primary : (dark ? scheme.surfaceContainer : Colors.white)),
          foregroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected) ? scheme.onPrimary : scheme.onSurface),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600, fontSize: 14),
          ),
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        selectedColor: scheme.primary,
        secondarySelectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        labelStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600, color: scheme.onSurface),
        secondaryLabelStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, color: scheme.onPrimary),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: dark ? scheme.surfaceContainer : Colors.white,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
