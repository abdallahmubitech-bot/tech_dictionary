/// Spacing scale used across NetJargon.
///
/// Every margin, padding, and gap in the app is drawn from this 4-point
/// scale so that rhythm stays consistent on every screen size.
abstract final class AppSpacing {
  /// 4 logical pixels: hairline gaps such as icon-to-label spacing.
  static const double xxs = 4;

  /// 8 logical pixels: compact gaps between tightly related elements.
  static const double xs = 8;

  /// 12 logical pixels: default gap inside cards and between pills.
  static const double sm = 12;

  /// 16 logical pixels: standard screen padding on phones.
  static const double md = 16;

  /// 24 logical pixels: separation between distinct sections.
  static const double lg = 24;

  /// 32 logical pixels: large separation before hero content.
  static const double xl = 32;

  /// 48 logical pixels: breathable spacing on wide layouts.
  static const double xxl = 48;
}
