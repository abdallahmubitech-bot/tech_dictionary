import 'package:material_ui/material_ui.dart';

/// Brand color constants and `ColorScheme` builders for NetJargon.
///
/// Widgets should read colors through `context.palette` (see `palette.dart`)
/// or `Theme.of(context).colorScheme`. This class exists so the raw brand
/// hex values live in exactly one place.
abstract final class AppColors {
  /// Light theme raw tokens.
  static const Color lightCanvas = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightInk = Color(0xFF0F172A);
  static const Color lightMuted = Color(0xFF475569);
  static const Color lightAccent = Color(0xFF0284C7);
  static const Color lightBorder = Color(0xFFE2E8F0);

  /// Dark theme raw tokens.
  static const Color darkCanvas = Color(0xFF090D16);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkInk = Color(0xFFF1F5F9);
  static const Color darkAccent = Color(0xFF38BDF8);
  static const Color darkBorder = Color(0xFF1E293B);

  /// Fixed status colors used for validation feedback.
  static const Color lightError = Color(0xFFB91C1C);
  static const Color lightErrorContainer = Color(0xFFFEE2E2);
  static const Color lightOnErrorContainer = Color(0xFF7F1D1D);
  static const Color darkError = Color(0xFFF87171);
  static const Color darkErrorContainer = Color(0xFF451A1A);
  static const Color darkOnErrorContainer = Color(0xFFFECACA);

  /// Builds the Material [ColorScheme] for the light theme from [palette].
  static ColorScheme lightScheme(Palette palette) {
    return ColorScheme(
      brightness: Brightness.light,
      primary: palette.accentStrong,
      onPrimary: palette.onAccentStrong,
      primaryContainer: palette.accentSoft,
      onPrimaryContainer: palette.accentText,
      secondary: palette.ink,
      onSecondary: palette.surface,
      secondaryContainer: palette.surfaceMuted,
      onSecondaryContainer: palette.ink,
      tertiary: palette.accent,
      onTertiary: palette.onAccentStrong,
      tertiaryContainer: palette.accentSoft,
      onTertiaryContainer: palette.accentText,
      error: lightError,
      onError: const Color(0xFFFFFFFF),
      errorContainer: lightErrorContainer,
      onErrorContainer: lightOnErrorContainer,
      surface: palette.surface,
      onSurface: palette.ink,
      onSurfaceVariant: palette.muted,
      surfaceContainerLowest: palette.surface,
      surfaceContainerLow: palette.surface,
      surfaceContainer: palette.surface,
      surfaceContainerHigh: palette.surfaceMuted,
      surfaceContainerHighest: palette.surfaceMuted,
      outline: const Color(0xFFCBD5E1),
      outlineVariant: palette.border,
      shadow: const Color(0xFF0F172A),
      scrim: const Color(0xFF000000),
      inverseSurface: palette.ink,
      onInverseSurface: palette.surface,
      inversePrimary: palette.accent,
    );
  }

  /// Builds the Material [ColorScheme] for the dark theme from [palette].
  static ColorScheme darkScheme(Palette palette) {
    return ColorScheme(
      brightness: Brightness.dark,
      primary: palette.accentStrong,
      onPrimary: palette.onAccentStrong,
      primaryContainer: palette.accentSoft,
      onPrimaryContainer: palette.accentText,
      secondary: palette.ink,
      onSecondary: palette.canvas,
      secondaryContainer: palette.surfaceMuted,
      onSecondaryContainer: palette.ink,
      tertiary: palette.accent,
      onTertiary: palette.onAccentStrong,
      tertiaryContainer: palette.accentSoft,
      onTertiaryContainer: palette.accentText,
      error: darkError,
      onError: const Color(0xFF450A0A),
      errorContainer: darkErrorContainer,
      onErrorContainer: darkOnErrorContainer,
      surface: palette.surface,
      onSurface: palette.ink,
      onSurfaceVariant: palette.muted,
      surfaceContainerLowest: palette.canvas,
      surfaceContainerLow: palette.surface,
      surfaceContainer: palette.surface,
      surfaceContainerHigh: palette.surfaceMuted,
      surfaceContainerHighest: palette.surfaceMuted,
      outline: const Color(0xFF334155),
      outlineVariant: palette.border,
      shadow: const Color(0xFF000000),
      scrim: const Color(0xFF000000),
      inverseSurface: palette.ink,
      onInverseSurface: palette.canvas,
      inversePrimary: palette.accent,
    );
  }
}
