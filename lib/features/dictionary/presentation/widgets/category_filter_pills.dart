import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_radius.dart';
import 'package:netjargon/core/constants/app_spacing.dart';
import 'package:netjargon/core/constants/app_strings.dart';
import 'package:netjargon/core/theme/app_typography.dart';
import 'package:netjargon/core/theme/theme_x.dart';

/// A horizontally scrolling row of category filter pills.
///
/// "All" is pinned as the first pill. The selected pill fills with the soft
/// accent tint and switches its label to the darker accent ink for contrast.
/// Every tap plays a light haptic.
class CategoryFilterPills extends StatelessWidget {
  const CategoryFilterPills({
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
    super.key,
  });

  /// Category labels in curated order, without "All".
  final List<String> categories;

  /// Active category, or `null` when "All" is selected.
  final String? selectedCategory;

  /// Called with the newly selected category, or `null` for "All".
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppStrings.A11y.categoryFilters,
      container: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          children: [
            _CategoryPill(
              label: AppStrings.Dictionary.categoryAll,
              selected: selectedCategory == null,
              onTap: () {
                HapticFeedback.lightImpact();
                onSelected(null);
              },
            ),
            for (final category in categories) ...[
              const SizedBox(width: AppSpacing.xs),
              _CategoryPill(
                label: category,
                selected: selectedCategory == category,
                onTap: () {
                  HapticFeedback.lightImpact();
                  onSelected(category);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shape = BorderRadius.circular(AppRadius.full);
    final background = selected ? palette.accentSoft : palette.surface;
    final borderColor = selected ? palette.accent : palette.border;
    final foreground = selected ? palette.accentText : palette.muted;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: context.motionQuick,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: background,
          borderRadius: shape,
          border: Border.all(color: borderColor),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: shape,
          child: InkWell(
            onTap: onTap,
            borderRadius: shape,
            excludeFromSemantics: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: AppTypography.meta(color: foreground),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
