import 'package:flutter/material.dart';

class AppColors {
  static const Color _primarySeed = Color(0xFF8B4513);
  static const Color _secondarySeed = Color(0xFFD2691E);

  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF8B4513),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFFDCC6),
    onPrimaryContainer: Color(0xFF2D1600),
    secondary: Color(0xFFD2691E),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFFE0CC),
    onSecondaryContainer: Color(0xFF331B00),
    tertiary: Color(0xFF228B22),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFA8F5A8),
    onTertiaryContainer: Color(0xFF002200),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFFFFBFF),
    onSurface: Color(0xFF1F1B16),
    surfaceVariant: Color(0xFFF0E0CF),
    onSurfaceVariant: Color(0xFF4F4539),
    outline: Color(0xFF81746A),
    outlineVariant: Color(0xFFD3C4B4),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF34302A),
    onInverseSurface: Color(0xFFF9EFE7),
    inversePrimary: Color(0xFFFFB68A),
    surfaceTint: Color(0xFF8B4513),
    surfaceContainer: Color(0xFFF5F0EA),
    surfaceContainerHigh: Color(0xFFEDE5DE),
    surfaceContainerHighest: Color(0xFFE7DAD2),
  );

  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFFB68A),
    onPrimary: Color(0xFF4A2800),
    primaryContainer: Color(0xFF693C00),
    onPrimaryContainer: Color(0xFFFFDCC6),
    secondary: Color(0xFFFFCC99),
    onSecondary: Color(0xFF522D00),
    secondaryContainer: Color(0xFF754000),
    onSecondaryContainer: Color(0xFFFFE0CC),
    tertiary: Color(0xFF8CDA8C),
    onTertiary: Color(0xFF003A00),
    tertiaryContainer: Color(0xFF005200),
    onTertiaryContainer: Color(0xFFA8F5A8),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF16120D),
    onSurface: Color(0xFFE7DAD2),
    surfaceVariant: Color(0xFF4F4539),
    onSurfaceVariant: Color(0xFFD3C4B4),
    outline: Color(0xFF9C8F84),
    outlineVariant: Color(0xFF4F4539),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE7DAD2),
    onInverseSurface: Color(0xFF34302A),
    inversePrimary: Color(0xFF8B4513),
    surfaceTint: Color(0xFFFFB68A),
    surfaceContainer: Color(0xFF1E1A15),
    surfaceContainerHigh: Color(0xFF29241F),
    surfaceContainerHighest: Color(0xFF342F29),
  );

  static const Color successLight = Color(0xFF228B22);
  static const Color successDark = Color(0xFF8CDA8C);
  static const Color warningLight = Color(0xFFFF8C00);
  static const Color warningDark = Color(0xFFFFCC99);
  static const Color infoLight = Color(0xFF2196F3);
  static const Color infoDark = Color(0xFF90CAF9);

  static const Color shimmerBaseLight = Color(0xFFE0E0E0);
  static const Color shimmerHighlightLight = Color(0xFFF5F5F5);
  static const Color shimmerBaseDark = Color(0xFF424242);
  static const Color shimmerHighlightDark = Color(0xFF616161);

  static const Color dividerLight = Color(0xFFE0E0E0);
  static const Color dividerDark = Color(0xFF424242);

  static Color getSuccessColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? successLight
        : successDark;
  }

  static Color getWarningColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? warningLight
        : warningDark;
  }

  static Color getInfoColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? infoLight
        : infoDark;
  }

  static Color getShimmerBase(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? shimmerBaseLight
        : shimmerBaseDark;
  }

  static Color getShimmerHighlight(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? shimmerHighlightLight
        : shimmerHighlightDark;
  }
}
