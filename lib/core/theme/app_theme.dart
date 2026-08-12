import 'package:flutter/material.dart';

/// Design tokens lifted from the PeraGo dark "glassmorphism" mockups:
/// deep near-black surfaces, a mint/emerald primary, Lexend for
/// headlines/numbers and Inter for body text.
class AppTheme {
  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF4EDEA3),
    onPrimary: Color(0xFF003824),
    primaryContainer: Color(0xFF10B981),
    onPrimaryContainer: Color(0xFF00422B),
    secondary: Color(0xFFADC6FF),
    onSecondary: Color(0xFF002E6A),
    secondaryContainer: Color(0xFF0566D9),
    onSecondaryContainer: Color(0xFFE6ECFF),
    tertiary: Color(0xFFBEC6E0),
    onTertiary: Color(0xFF283044),
    tertiaryContainer: Color(0xFF9BA2BB),
    onTertiaryContainer: Color(0xFF31394D),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF0E1511),
    onSurface: Color(0xFFDDE4DD),
    surfaceContainerLowest: Color(0xFF09100C),
    surfaceContainerLow: Color(0xFF161D19),
    surfaceContainer: Color(0xFF1A211D),
    surfaceContainerHigh: Color(0xFF242C27),
    surfaceContainerHighest: Color(0xFF2F3632),
    surfaceDim: Color(0xFF0E1511),
    surfaceBright: Color(0xFF343B36),
    onSurfaceVariant: Color(0xFFBBCABF),
    outline: Color(0xFF86948A),
    outlineVariant: Color(0xFF3C4A42),
    inverseSurface: Color(0xFFDDE4DD),
    onInverseSurface: Color(0xFF2B322D),
    inversePrimary: Color(0xFF006C49),
    shadow: Colors.black,
    scrim: Colors.black,
  );

  static const debtRed = Color(0xFFEF4444);

  /// No light mockups were provided; this derives a stylistically
  /// consistent light counterpart (same fonts/shapes) from the primary
  /// seed color for users who prefer System/Light appearance.
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF10B981), brightness: Brightness.light);
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: Brightness.light);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: _textTheme(scheme),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.w600, fontSize: 24, color: scheme.primary),
      ),
      cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          textStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = _darkScheme;
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: Brightness.dark);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: _textTheme(scheme),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface.withValues(alpha: 0.7),
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Lexend',
          fontWeight: FontWeight.w600,
          fontSize: 24,
          height: 32 / 24,
          color: scheme.primary,
        ),
        iconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      ),
      cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
      dividerColor: Colors.white.withValues(alpha: 0.08),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary),
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer.withValues(alpha: 0.7),
        indicatorColor: scheme.primary.withValues(alpha: 0.15),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Inter',
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            fontSize: 11,
            letterSpacing: 0.05,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? scheme.primary : scheme.onSurfaceVariant);
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primary.withValues(alpha: 0.2),
        labelStyle: TextStyle(color: scheme.onSurface, fontFamily: 'Inter'),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: Colors.white.withValues(alpha: 0.08),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.primary,
        labelStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
      ),
    );
  }

  static TextTheme _textTheme(ColorScheme scheme) {
    TextStyle lexend(double size, double height, FontWeight w, {double? spacing}) => TextStyle(
          fontFamily: 'Lexend',
          fontSize: size,
          height: height / size,
          fontWeight: w,
          letterSpacing: spacing,
          color: scheme.onSurface,
        );
    TextStyle inter(double size, double height, FontWeight w, {double? spacing}) => TextStyle(
          fontFamily: 'Inter',
          fontSize: size,
          height: height / size,
          fontWeight: w,
          letterSpacing: spacing,
          color: scheme.onSurface,
        );
    return TextTheme(
      displayLarge: lexend(40, 48, FontWeight.w700, spacing: -0.8),
      headlineLarge: lexend(32, 40, FontWeight.w600, spacing: -0.32),
      headlineMedium: lexend(24, 32, FontWeight.w600),
      headlineSmall: lexend(20, 28, FontWeight.w600),
      titleLarge: lexend(20, 28, FontWeight.w600),
      titleMedium: inter(16, 24, FontWeight.w600),
      titleSmall: inter(14, 20, FontWeight.w600),
      bodyLarge: inter(18, 28, FontWeight.w400),
      bodyMedium: inter(16, 24, FontWeight.w400),
      bodySmall: inter(14, 20, FontWeight.w400, spacing: 0).copyWith(color: scheme.onSurfaceVariant),
      labelLarge: inter(14, 20, FontWeight.w600),
      labelMedium: inter(12, 16, FontWeight.w600, spacing: 0.6).copyWith(color: scheme.onSurfaceVariant),
      labelSmall: inter(11, 16, FontWeight.w600, spacing: 0.5).copyWith(color: scheme.onSurfaceVariant),
    );
  }

  /// Large numeric money display (e.g. Wallet balance, transaction amount).
  static TextStyle numericDisplay(ColorScheme scheme, {double size = 36}) => TextStyle(
        fontFamily: 'Lexend',
        fontSize: size,
        height: 40 / size,
        fontWeight: FontWeight.w700,
        letterSpacing: -size * 0.02,
        color: scheme.onSurface,
      );
}

Color colorFromHex(String hex) {
  var h = hex.replaceFirst('#', '');
  if (h.length == 6) h = 'FF$h';
  return Color(int.parse(h, radix: 16));
}
