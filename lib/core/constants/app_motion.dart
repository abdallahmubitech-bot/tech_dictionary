import 'package:flutter/animation.dart';

/// Motion tokens for NetJargon.
///
/// Interactions use a small, calm set of durations and curves:
/// quick feedback at 250 ms and content transitions at 350 ms, always
/// eased with [Curves.easeOutCubic].
abstract final class AppMotion {
  /// 250 milliseconds: toggles, chips, and other direct feedback.
  static const Duration quick = Duration(milliseconds: 250);

  /// 350 milliseconds: sheets, reveals, and content transitions.
  static const Duration standard = Duration(milliseconds: 350);

  /// 900 milliseconds: one shimmer sweep across a skeleton placeholder.
  static const Duration shimmerSweep = Duration(milliseconds: 900);

  /// Short pause between shimmer sweeps.
  static const Duration shimmerPause = Duration(milliseconds: 120);

  /// Easing applied to every animation token in the app.
  static const Curve curve = Curves.easeOutCubic;
}
