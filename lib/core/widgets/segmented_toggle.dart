import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_radius.dart';
import 'package:netjargon/core/constants/app_spacing.dart';
import 'package:netjargon/core/theme/app_typography.dart';
import 'package:netjargon/core/theme/theme_x.dart';

/// A two-or-more option segmented control with a sliding indicator.
///
/// Used for the "Plain English" | "Technical" switch in the term detail
/// sheet and available for future filters. The selected segment is shown by
/// an [AnimatedPositioned] pill that slides between segments on an ease-out
/// curve, with a light haptic tap on every selection change.
class SegmentedToggle<T> extends StatelessWidget {
  const SegmentedToggle({
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.semanticLabel,
    super.key,
  }) : assert(segments.length > 1, 'A segmented toggle needs at least 2 options.');

  /// Segments in display order.
  final List<SegmentedToggleSegment<T>> segments;

  /// Currently selected value.
  final T selected;

  /// Called with the new value when a different segment is tapped.
  final ValueChanged<T> onChanged;

  /// Accessibility label for the whole control.
  final String? semanticLabel;

  int get _selectedIndex {
    final index = segments.indexWhere((segment) => segment.value == selected);
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final selectedIndex = _selectedIndex;
    final count = segments.length;

    return Semantics(
      label: semanticLabel,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xxs),
        decoration: BoxDecoration(
          color: palette.surfaceMuted,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(color: palette.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final segmentWidth = constraints.maxWidth / count;
              return Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedAlign(
                      duration: context.motionQuick,
                      curve: Curves.easeOutCubic,
                      alignment: Alignment(
                        count == 1 ? 0 : -1 + (2 * selectedIndex) / (count - 1),
                        0,
                      ),
                      child: FractionallySizedBox(
                        widthFactor: 1 / count,
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            border: Border.all(color: palette.border),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < count; i++)
                        Expanded(
                          child: _SegmentButton<T>(
                            segment: segments[i],
                            selected: i == selectedIndex,
                            onTap: () {
                              if (i == selectedIndex) {
                                return;
                              }
                              HapticFeedback.lightImpact();
                              onChanged(segments[i].value);
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// One option inside a [SegmentedToggle].
@immutable
class SegmentedToggleSegment<T> {
  const SegmentedToggleSegment({
    required this.value,
    required this.label,
    this.icon,
  });

  /// Value reported through `onChanged` when this segment is chosen.
  final T value;

  /// Short label shown inside the segment.
  final String label;

  /// Optional leading icon.
  final IconData? icon;
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.segment,
    required this.selected,
    required this.onTap,
  });

  final SegmentedToggleSegment<T> segment;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = selected ? palette.ink : palette.muted;

    return Semantics(
      button: true,
      selected: selected,
      label: segment.label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.full),
          excludeFromSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (segment.icon != null) ...[
                    Icon(segment.icon, size: 16, color: foreground),
                    const SizedBox(width: AppSpacing.xxs),
                  ],
                  Flexible(
                    child: AnimatedDefaultTextStyle(
                      duration: context.motionQuick,
                      curve: Curves.easeOutCubic,
                      style: AppTypography.button(color: foreground),
                      child: Text(
                        segment.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
