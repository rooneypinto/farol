import 'package:flutter/material.dart';

/// Brand palette: paper, ink, deep teal and a warm beacon.
class FarolColors {
  const FarolColors._();

  static const Color teal = Color(0xFF0D5C55);
  static const Color tealBright = Color(0xFF8BD6C9);
  static const Color beacon = Color(0xFFC87F27);
  static const Color beaconSoft = Color(0xFFF1C78A);
}

ThemeData buildFarolTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = isDark ? _darkScheme : _lightScheme;

  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    fontFamily: 'Inter',
    visualDensity: VisualDensity.standard,
  );

  final textTheme = base.textTheme
      .apply(
        fontFamily: 'Inter',
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      )
      .copyWith(
        displayLarge: TextStyle(
          fontFamily: 'Newsreader',
          fontSize: 56,
          height: 1.02,
          fontWeight: FontWeight.w600,
          letterSpacing: -1.2,
          color: scheme.onSurface,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Newsreader',
          fontSize: 42,
          height: 1.05,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.8,
          color: scheme.onSurface,
        ),
        displaySmall: TextStyle(
          fontFamily: 'Newsreader',
          fontSize: 34,
          height: 1.08,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
          color: scheme.onSurface,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Newsreader',
          fontSize: 28,
          height: 1.12,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: scheme.onSurface,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Newsreader',
          fontSize: 24,
          height: 1.15,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          height: 1.3,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
          color: scheme.onSurface,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          height: 1.35,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          height: 1.55,
          color: scheme.onSurface,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.55,
          color: scheme.onSurface,
        ),
        bodySmall: TextStyle(
          fontSize: 12.5,
          height: 1.45,
          color: scheme.onSurfaceVariant,
        ),
        labelLarge: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        labelMedium: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: scheme.onSurfaceVariant,
        ),
      );

  return base.copyWith(
    textTheme: textTheme,
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.6),
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.onSurface,
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        side: BorderSide(color: scheme.outlineVariant),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark
          ? const Color(0xFF131A20)
          : const Color(0xFFFFFCF7),
      indicatorColor: isDark
          ? const Color(0xFF234A47)
          : const Color(0xFFDCEDE8),
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: 'Inter',
          fontSize: 11.5,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 23,
          color: selected ? scheme.primary : scheme.onSurfaceVariant,
        );
      }),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: scheme.primary,
      inactiveTrackColor: scheme.outlineVariant,
      thumbColor: scheme.primary,
      overlayColor: scheme.primary.withValues(alpha: 0.12),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark
          ? const Color(0xFFE9E4DA)
          : const Color(0xFF18212A),
      contentTextStyle: TextStyle(
        fontFamily: 'Inter',
        color: isDark ? const Color(0xFF18212A) : Colors.white,
        fontSize: 13.5,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

const ColorScheme _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF0D5C55),
  onPrimary: Colors.white,
  primaryContainer: Color(0xFFD5EBE5),
  onPrimaryContainer: Color(0xFF053B36),
  secondary: Color(0xFFC87F27),
  onSecondary: Colors.white,
  secondaryContainer: Color(0xFFF6E2C8),
  onSecondaryContainer: Color(0xFF4B2E09),
  tertiary: Color(0xFF5C6B7A),
  onTertiary: Colors.white,
  tertiaryContainer: Color(0xFFDDE4EB),
  onTertiaryContainer: Color(0xFF1F2A35),
  error: Color(0xFFB3261E),
  onError: Colors.white,
  errorContainer: Color(0xFFF9DEDC),
  onErrorContainer: Color(0xFF410E0B),
  surface: Color(0xFFFAF7F1),
  onSurface: Color(0xFF18212A),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFF6F1E8),
  surfaceContainer: Color(0xFFF0EADF),
  surfaceContainerHigh: Color(0xFFEAE3D7),
  surfaceContainerHighest: Color(0xFFE3DBCE),
  onSurfaceVariant: Color(0xFF5B635F),
  outline: Color(0xFF8B857A),
  outlineVariant: Color(0xFFD8D0C2),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFF2D363E),
  onInverseSurface: Color(0xFFF1F0EC),
  inversePrimary: Color(0xFF8BD6C9),
);

const ColorScheme _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF8BD6C9),
  onPrimary: Color(0xFF003732),
  primaryContainer: Color(0xFF0D4E48),
  onPrimaryContainer: Color(0xFFB6EFE5),
  secondary: Color(0xFFF0B56E),
  onSecondary: Color(0xFF442A08),
  secondaryContainer: Color(0xFF5C3D14),
  onSecondaryContainer: Color(0xFFFFDCB0),
  tertiary: Color(0xFFB3C5D6),
  onTertiary: Color(0xFF1E2D3A),
  tertiaryContainer: Color(0xFF334454),
  onTertiaryContainer: Color(0xFFD3E4F5),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: Color(0xFF0E1419),
  onSurface: Color(0xFFE9E4DA),
  surfaceContainerLowest: Color(0xFF090D11),
  surfaceContainerLow: Color(0xFF131A20),
  surfaceContainer: Color(0xFF172027),
  surfaceContainerHigh: Color(0xFF1E2931),
  surfaceContainerHighest: Color(0xFF26333C),
  onSurfaceVariant: Color(0xFFA9B1B0),
  outline: Color(0xFF8B949C),
  outlineVariant: Color(0xFF3C4850),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFFE9E4DA),
  onInverseSurface: Color(0xFF18212A),
  inversePrimary: Color(0xFF0D5C55),
);
