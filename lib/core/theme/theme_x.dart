import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_motion.dart';
import 'package:netjargon/core/theme/palette.dart';

/// Ergonomic access to NetJargon theme tokens from any widget.
extension ThemeX on BuildContext {
  /// The active [ThemeData].
  ThemeData get theme => Theme.of(this);

  /// The active [ColorScheme].
  ColorScheme get colors => Theme.of(this).colorScheme;

  /// The active semantic [Palette] extension.
  Palette get palette => Theme.of(this).extension<Palette>() ?? Palette.light();

  /// The active [TextTheme].
  TextTheme get textStyles => Theme.of(this).textTheme;

  /// True when the active theme is dark.
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// True when the platform asks for reduced motion.
  bool get prefersReducedMotion => MediaQuery.disableAnimationsOf(this);

  /// Standard transition duration, collapsing to zero for reduced motion.
  Duration get motionStandard =>
      prefersReducedMotion ? Duration.zero : AppMotion.standard;

  /// Quick feedback duration, collapsing to zero for reduced motion.
  Duration get motionQuick =>
      prefersReducedMotion ? Duration.zero : AppMotion.quick;
}
