import 'package:flutter/material.dart';
import 'social_tokens.dart';

enum ScreenSize { compact, medium, expanded, large, extraLarge }

TextTheme createTextTheme(BuildContext context) => Theme.of(context).textTheme;

class MaterialThemeColor {
  const MaterialThemeColor(this.value);
  final Color value;
}

/// Brandbook Social Distribuidora — laranja operacional + vermelho secundário.
class MaterialTheme {
  MaterialTheme(this.textTheme);

  final TextTheme textTheme;

  /// Compat: antigo “lime” de promoção JS → laranja suave da marca.
  static const lime500 = MaterialThemeColor(SoColor.primarySoft);

  static const Color brandOrange = SoColor.primary;
  static const Color brandOrangeHover = SoColor.primaryHover;
  static const Color brandOrangeTint = SoColor.primaryTint;
  static const Color brandRed = SoColor.danger;
  static const Color offWhite = SoColor.offWhite;
  static const Color pageBg = SoColor.background;
  static const Color neutral600 = SoColor.muted;
  static const Color neutral400 = SoColor.neutral400;
  static const Color neutral200 = SoColor.border;
  static const Color ink = SoColor.ink;

  static ColorScheme _lightScheme() => const ColorScheme(
        brightness: Brightness.light,
        primary: brandOrange,
        onPrimary: Color(0xFFFFFFFF),
        primaryContainer: brandOrangeTint,
        onPrimaryContainer: ink,
        secondary: brandRed,
        onSecondary: Color(0xFFFFFFFF),
        secondaryContainer: neutral400,
        onSecondaryContainer: ink,
        tertiary: brandOrangeHover,
        onTertiary: Color(0xFFFFFFFF),
        error: brandRed,
        onError: Color(0xFFFFFFFF),
        surface: Color(0xFFFFFFFF),
        onSurface: ink,
        surfaceDim: offWhite,
        surfaceBright: Color(0xFFFFFFFF),
        surfaceContainerLowest: Color(0xFFFFFFFF),
        surfaceContainerLow: pageBg,
        surfaceContainer: offWhite,
        surfaceContainerHigh: neutral200,
        surfaceContainerHighest: neutral200,
        onSurfaceVariant: neutral600,
        outline: neutral200,
        outlineVariant: neutral200,
        shadow: Color(0xFF000000),
        scrim: Color(0xFF000000),
        inverseSurface: Color(0xFF000000),
        onInverseSurface: offWhite,
        inversePrimary: brandOrangeHover,
      );

  static ColorScheme _darkScheme() => const ColorScheme(
        brightness: Brightness.dark,
        primary: brandOrange,
        onPrimary: Color(0xFF000000),
        primaryContainer: Color(0xFF4A2800),
        onPrimaryContainer: brandOrangeTint,
        secondary: brandRed,
        onSecondary: Color(0xFFFFFFFF),
        secondaryContainer: Color(0xFF6B6B6B),
        onSecondaryContainer: offWhite,
        tertiary: brandOrangeHover,
        onTertiary: Color(0xFF000000),
        error: brandRed,
        onError: Color(0xFFFFFFFF),
        surface: Color(0xFF1A1A1A),
        onSurface: offWhite,
        surfaceDim: Color(0xFF000000),
        surfaceBright: Color(0xFF2A2A2A),
        surfaceContainerLowest: Color(0xFF000000),
        surfaceContainerLow: Color(0xFF141414),
        surfaceContainer: Color(0xFF1A1A1A),
        surfaceContainerHigh: Color(0xFF242424),
        surfaceContainerHighest: Color(0xFF2E2E2E),
        onSurfaceVariant: neutral400,
        outline: Color(0xFF3A3A3A),
        outlineVariant: Color(0xFF3A3A3A),
        shadow: Color(0xFF000000),
        scrim: Color(0xFF000000),
        inverseSurface: offWhite,
        onInverseSurface: ink,
        inversePrimary: brandOrange,
      );

  ThemeData light() => ThemeData(
        useMaterial3: true,
        textTheme: textTheme,
        colorScheme: _lightScheme(),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return brandOrange;
            return null;
          }),
        ),
      );

  ThemeData dark() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        textTheme: textTheme,
        colorScheme: _darkScheme(),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return brandOrange;
            return null;
          }),
        ),
      );

  static ScreenSize getScreenSize(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) return ScreenSize.compact;
    if (width < 1024) return ScreenSize.medium;
    if (width < 1440) return ScreenSize.expanded;
    return ScreenSize.large;
  }

  static bool isCompactScreen(BuildContext context) =>
      getScreenSize(context) == ScreenSize.compact;

  static TextScaler getTextScaler(BuildContext context) =>
      MediaQuery.textScalerOf(context);
}
