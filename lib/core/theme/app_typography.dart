import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Type scale for NetJargon.
///
/// Headings use Plus Jakarta Sans with tight -0.5 tracking and bold weights,
/// body copy uses Inter with a 1.5 line height for comfortable reading, and
/// JetBrains Mono is reserved for badges and tags.
abstract final class AppTypography {
  /// Largest display style for hero numerals and empty-state glyphs.
  static TextStyle display({Color? color}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 36,
      height: 1.1,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: color,
    );
  }

  /// Headline style used for page titles.
  static TextStyle headline({Color? color}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 24,
      height: 1.2,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: color,
    );
  }

  /// Title style used for card headings and sheet titles.
  static TextStyle title({Color? color}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 18,
      height: 1.25,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: color,
    );
  }

  /// Compact section label in the heading family.
  static TextStyle subtitle({Color? color}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 15,
      height: 1.3,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: color,
    );
  }

  /// Default reading style: Inter regular, 1.5 line height.
  static TextStyle body({Color? color}) {
    return GoogleFonts.inter(
      fontSize: 15,
      height: 1.5,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }

  /// Emphasised reading style for lead paragraphs.
  static TextStyle bodyStrong({Color? color}) {
    return GoogleFonts.inter(
      fontSize: 15,
      height: 1.5,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  /// Small supporting copy such as helper text and captions.
  static TextStyle bodySmall({Color? color}) {
    return GoogleFonts.inter(
      fontSize: 13,
      height: 1.5,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }

  /// Medium-weight small copy for metadata rows.
  static TextStyle meta({Color? color}) {
    return GoogleFonts.inter(
      fontSize: 13,
      height: 1.4,
      fontWeight: FontWeight.w500,
      color: color,
    );
  }

  /// Text style for button labels.
  static TextStyle button({Color? color}) {
    return GoogleFonts.inter(
      fontSize: 15,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: color,
    );
  }

  /// Uppercase-style badge and tag style: JetBrains Mono, bold, tracked out.
  static TextStyle monoBadge({Color? color}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: 11,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.6,
      color: color,
    );
  }

  /// Secondary tag style: JetBrains Mono medium for category labels.
  static TextStyle monoTag({Color? color}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: 12,
      height: 1.3,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
      color: color,
    );
  }

  /// Label style for bottom navigation bar and rail destinations.
  static TextStyle navLabel({required Color color, required bool selected}) {
    return GoogleFonts.inter(
      fontSize: 12,
      height: 1.3,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      color: color,
    );
  }

  /// Assembles the Material [TextTheme] for a theme with the given colors.
  static TextTheme textTheme({required Color ink, required Color muted}) {
    return TextTheme(
      displayLarge: GoogleFonts.plusJakartaSans(
        fontSize: 40,
        height: 1.1,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: ink,
      ),
      displayMedium: display(color: ink),
      displaySmall: GoogleFonts.plusJakartaSans(
        fontSize: 30,
        height: 1.15,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: ink,
      ),
      headlineLarge: headline(color: ink),
      headlineMedium: GoogleFonts.plusJakartaSans(
        fontSize: 22,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: ink,
      ),
      headlineSmall: GoogleFonts.plusJakartaSans(
        fontSize: 20,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: ink,
      ),
      titleLarge: title(color: ink),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        height: 1.3,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: ink,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        height: 1.35,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: ink,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: ink,
      ),
      bodyMedium: body(color: ink),
      bodySmall: bodySmallCopy(muted),
      labelLarge: button(color: ink),
      labelMedium: GoogleFonts.inter(
        fontSize: 13,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      labelSmall: monoBadge(color: muted),
    );
  }

  /// Small supporting copy in the muted color, used for [TextTheme.bodySmall].
  static TextStyle bodySmallCopy(Color color) {
    return GoogleFonts.inter(
      fontSize: 13,
      height: 1.5,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }
}
