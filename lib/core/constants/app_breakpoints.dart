/// Layout thresholds and size limits that drive responsiveness.
abstract final class AppBreakpoints {
  /// Widths below this are treated as compact phone layouts.
  static const double compact = 600;

  /// Widths at or above this switch to the desktop navigation rail.
  static const double expanded = 1024;

  /// Maximum width of the centered reading column on phones and tablets.
  static const double contentMaxWidth = 680;

  /// Maximum width of modal bottom sheets on large screens.
  static const double sheetMaxWidth = 680;

  /// Maximum width of a single dictionary row inside the centered column.
  static const double cardMaxWidth = 680;

  /// Width of the navigation rail on expanded layouts.
  static const double railWidth = 88;

  /// Hit target size for tappable icons and chips.
  static const double minTapTarget = 48;

  /// Width of the fixed-width part of a skeleton placeholder title.
  static const double skeletonTitleWidth = 160;

  /// Width of the fixed-width part of a skeleton placeholder subtitle.
  static const double skeletonSubtitleWidth = 96;
}
