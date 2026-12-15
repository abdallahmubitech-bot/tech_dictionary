import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic colors for NetJargon beyond the Material [ColorScheme].
///
/// Attached to both themes through `ThemeData.extensions` and read in widgets
/// with `context.palette`, so every surface uses the exact brand hex values.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.canvas,
    required this.surface,
    required this.surfaceMuted,
    required this.ink,
    required this.muted,
    required this.faint,
    required this.accent,
    required this.accentText,
    required this.accentSoft,
    required this.accentStrong,
    required this.onAccentStrong,
    required this.border,
    required this.heroStart,
    required this.heroEnd,
    required this.onHero,
    required this.heroMuted,
    required this.heroChipBg,
    required this.heroChipInk,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.shadow,
  });

  /// Page background behind every screen.
  final Color canvas;

  /// Raised panels, sheets, and input backgrounds.
  final Color surface;

  /// Quiet fills such as unselected chips and nested panels.
  final Color surfaceMuted;

  /// Primary text color.
  final Color ink;

  /// Secondary text color for descriptions.
  final Color muted;

  /// Tertiary text color for placeholders and hints.
  final Color faint;

  /// Brand accent used for icons, indicators, and decoration.
  final Color accent;

  /// Accessible accent-toned text on [canvas], [surface], or [accentSoft].
  final Color accentText;

  /// Tinted background for selected chips and accent highlights.
  final Color accentSoft;

  /// Background of filled primary buttons.
  final Color accentStrong;

  /// Text and icon color on top of [accentStrong].
  final Color onAccentStrong;

  /// 1-pixel hairline borders.
  final Color border;

  /// Top color of the Word of the Day hero gradient.
  final Color heroStart;

  /// Bottom color of the Word of the Day hero gradient.
  final Color heroEnd;

  /// Primary text color on the hero panel.
  final Color onHero;

  /// Secondary text color on the hero panel.
  final Color heroMuted;

  /// Badge background on the hero panel.
  final Color heroChipBg;

  /// Badge text color on the hero panel.
  final Color heroChipInk;

  /// Base color of skeleton placeholders.
  final Color skeletonBase;

  /// Shimmer highlight swept across skeleton placeholders.
  final Color skeletonHighlight;

  /// Rarely used shadow tint for floating elements.
  final Color shadow;

  /// Light theme tokens: canvas #F8FAFC, surface #FFFFFF, ink #0F172A,
  /// muted #475569, accent #0284C7, hairline border #E2E8F0.
  factory Palette.light() {
    const ink = Color(0xFF0F172A);
    const accent = Color(0xFF0284C7);
    return Palette(
      canvas: const Color(0xFFF8FAFC),
      surface: const Color(0xFFFFFFFF),
      surfaceMuted: const Color(0xFFF1F5F9),
      ink: ink,
      muted: const Color(0xFF475569),
      faint: const Color(0xFF64748B),
      accent: accent,
      accentText: const Color(0xFF075985),
      accentSoft: const Color(0xFFE0F2FE),
      accentStrong: const Color(0xFF0369A1),
      onAccentStrong: const Color(0xFFFFFFFF),
      border: const Color(0xFFE2E8F0),
      heroStart: const Color(0xFF0F2B46),
      heroEnd: const Color(0xFF0C4A6E),
      onHero: const Color(0xFFF8FAFC),
      heroMuted: const Color(0xFFCBD5E1),
      heroChipBg: const Color(0xFF38BDF8),
      heroChipInk: const Color(0xFF082F49),
      skeletonBase: const Color(0xFFE2E8F0),
      skeletonHighlight: const Color(0xFFF8FAFC),
      shadow: ink,
    );
  }

  /// Dark theme tokens: background #090D16, surface #111827,
  /// text #F1F5F9, accent #38BDF8.
  factory Palette.dark() {
    const ink = Color(0xFFF1F5F9);
    const accent = Color(0xFF38BDF8);
    return Palette(
      canvas: const Color(0xFF090D16),
      surface: const Color(0xFF111827),
      surfaceMuted: const Color(0xFF172033),
      ink: ink,
      muted: const Color(0xFF94A3B8),
      faint: const Color(0xFF7C8AA0),
      accent: accent,
      accentText: const Color(0xFF7DD3FC),
      accentSoft: const Color(0xFF0C2E44),
      accentStrong: accent,
      onAccentStrong: const Color(0xFF082F49),
      border: const Color(0xFF1E293B),
      heroStart: const Color(0xFF0C2740),
      heroEnd: const Color(0xFF123F63),
      onHero: ink,
      heroMuted: const Color(0xFFA9C4DA),
      heroChipBg: accent,
      heroChipInk: const Color(0xFF082F49),
      skeletonBase: const Color(0xFF1E293B),
      skeletonHighlight: const Color(0xFF334155),
      shadow: const Color(0xFF000000),
    );
  }

  @override
  Palette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceMuted,
    Color? ink,
    Color? muted,
    Color? faint,
    Color? accent,
    Color? accentText,
    Color? accentSoft,
    Color? accentStrong,
    Color? onAccentStrong,
    Color? border,
    Color? heroStart,
    Color? heroEnd,
    Color? onHero,
    Color? heroMuted,
    Color? heroChipBg,
    Color? heroChipInk,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? shadow,
  }) {
    return Palette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      faint: faint ?? this.faint,
      accent: accent ?? this.accent,
      accentText: accentText ?? this.accentText,
      accentSoft: accentSoft ?? this.accentSoft,
      accentStrong: accentStrong ?? this.accentStrong,
      onAccentStrong: onAccentStrong ?? this.onAccentStrong,
      border: border ?? this.border,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      onHero: onHero ?? this.onHero,
      heroMuted: heroMuted ?? this.heroMuted,
      heroChipBg: heroChipBg ?? this.heroChipBg,
      heroChipInk: heroChipInk ?? this.heroChipInk,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) {
    if (other is! Palette) {
      return this;
    }
    return Palette(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t) ?? surfaceMuted,
      ink: Color.lerp(ink, other.ink, t) ?? ink,
      muted: Color.lerp(muted, other.muted, t) ?? muted,
      faint: Color.lerp(faint, other.faint, t) ?? faint,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentText: Color.lerp(accentText, other.accentText, t) ?? accentText,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      accentStrong: Color.lerp(accentStrong, other.accentStrong, t) ?? accentStrong,
      onAccentStrong:
          Color.lerp(onAccentStrong, other.onAccentStrong, t) ?? onAccentStrong,
      border: Color.lerp(border, other.border, t) ?? border,
      heroStart: Color.lerp(heroStart, other.heroStart, t) ?? heroStart,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t) ?? heroEnd,
      onHero: Color.lerp(onHero, other.onHero, t) ?? onHero,
      heroMuted: Color.lerp(heroMuted, other.heroMuted, t) ?? heroMuted,
      heroChipBg: Color.lerp(heroChipBg, other.heroChipBg, t) ?? heroChipBg,
      heroChipInk: Color.lerp(heroChipInk, other.heroChipInk, t) ?? heroChipInk,
      skeletonBase:
          Color.lerp(skeletonBase, other.skeletonBase, t) ?? skeletonBase,
      skeletonHighlight:
          Color.lerp(skeletonHighlight, other.skeletonHighlight, t) ??
          skeletonHighlight,
      shadow: Color.lerp(shadow, other.shadow, t) ?? shadow,
    );
  }
}
