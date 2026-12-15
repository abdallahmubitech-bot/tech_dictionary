import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_radius.dart';
import 'package:netjargon/core/constants/app_spacing.dart';
import 'package:netjargon/core/constants/app_strings.dart';
import 'package:netjargon/core/theme/app_typography.dart';
import 'package:netjargon/core/theme/theme_x.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';

/// A single dictionary row: term name, plain-English summary, category tag,
/// custom badge, and a bookmark toggle.
///
/// The row is a flat surface with a 1-pixel hairline border instead of a
/// shadow or default Material card, matching the editorial look of NetJargon.
class TermListTile extends StatelessWidget {
  const TermListTile({
    required this.term,
    required this.isBookmarked,
    required this.onTap,
    required this.onToggleBookmark,
    super.key,
  });

  /// The term to display.
  final Term term;

  /// Whether the term is currently bookmarked.
  final bool isBookmarked;

  /// Called when the row body is tapped.
  final VoidCallback onTap;

  /// Called when the bookmark button is tapped.
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shape = BorderRadius.circular(AppRadius.lg);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: shape,
        border: Border.all(color: palette.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          splashColor: palette.accent.withValues(alpha: 0.08),
          highlightColor: palette.accent.withValues(alpha: 0.04),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        term.term,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.title(color: palette.ink),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        term.simpleExplanation,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(color: palette.muted),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _CategoryTag(label: term.category),
                          if (term.isCustom)
                            const _CustomTag(
                              label: AppStrings.Dictionary.customBadge,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xxs),
                BookmarkButton(
                  isBookmarked: isBookmarked,
                  onPressed: onToggleBookmark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTag extends StatelessWidget {
  const _CategoryTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.monoTag(color: palette.muted),
        ),
      ),
    );
  }
}

class _CustomTag extends StatelessWidget {
  const _CustomTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        child: Text(
          label.toUpperCase(),
          maxLines: 1,
          style: AppTypography.monoBadge(color: palette.accentText),
        ),
      ),
    );
  }
}

/// An animated bookmark toggle used on list rows and in the detail sheet.
///
/// Swapping the icon runs through an [AnimatedSwitcher] with a scale and
/// fade, and every toggle plays a light haptic.
class BookmarkButton extends StatelessWidget {
  const BookmarkButton({
    required this.isBookmarked,
    required this.onPressed,
    this.size = 22,
    super.key,
  });

  /// Whether the bookmarked state is active.
  final bool isBookmarked;

  /// Called when the button is pressed.
  final VoidCallback onPressed;

  /// Icon size.
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tooltip = isBookmarked
        ? AppStrings.Dictionary.toggleBookmarkOnTooltip
        : AppStrings.Dictionary.toggleBookmarkTooltip;
    final duration = context.motionQuick;

    return IconButton(
      onPressed: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      tooltip: tooltip,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      icon: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeOutCubic,
        transitionBuilder: (child, animation) {
          return ScaleTransition(
            scale: animation,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: Icon(
          isBookmarked
              ? Icons.bookmark_rounded
              : Icons.bookmark_border_rounded,
          key: ValueKey<bool>(isBookmarked),
          size: size,
          color: isBookmarked ? palette.accent : palette.muted,
        ),
      ),
    );
  }
}
