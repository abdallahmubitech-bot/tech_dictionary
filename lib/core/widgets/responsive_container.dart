import 'package:flutter/widgets.dart';
import 'package:netjargon/core/constants/app_breakpoints.dart';
import 'package:netjargon/core/constants/app_spacing.dart';

/// Centers its child in a column no wider than [maxWidth] and applies
/// horizontal gutters that grow gently on wider screens.
///
/// This keeps reading lines comfortable on tablets, foldables, and desktop
/// web while still filling the full width of a 360 dp phone.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    required this.child,
    this.maxWidth = AppBreakpoints.contentMaxWidth,
    this.padding = EdgeInsets.zero,
    this.alignment = Alignment.topCenter,
    super.key,
  });

  /// Content that is centered and width-limited.
  final Widget child;

  /// Maximum width of the centered column.
  final double maxWidth;

  /// Padding applied inside the width limit.
  final EdgeInsets padding;

  /// Horizontal alignment of the limited column.
  final Alignment alignment;

  /// Horizontal gutter for the given viewport width.
  static double horizontalPadding(double width) {
    if (width >= AppBreakpoints.expanded) {
      return AppSpacing.xl;
    }
    if (width >= AppBreakpoints.compact) {
      return AppSpacing.lg;
    }
    return AppSpacing.md;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = horizontalPadding(constraints.maxWidth);
        return Align(
          alignment: alignment,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: padding.add(EdgeInsets.symmetric(horizontal: gutter)),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
