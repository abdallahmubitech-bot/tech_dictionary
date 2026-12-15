import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_motion.dart';
import 'package:netjargon/core/constants/app_radius.dart';
import 'package:netjargon/core/constants/app_spacing.dart';
import 'package:netjargon/core/constants/app_strings.dart';
import 'package:netjargon/core/theme/app_typography.dart';
import 'package:netjargon/core/theme/theme_x.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';

/// The "Word of the Day" hero panel at the top of Explore.
///
/// The only place in NetJargon that uses a gradient: a deep, desaturated
/// petrol background with a soft top-left highlight, an editorial badge, the
/// featured term, its plain-English summary, and a read-more affordance.
class WordOfTheDayCard extends StatelessWidget {
  const WordOfTheDayCard({
    required this.term,
    required this.onTap,
    super.key,
  });

  /// The featured term.
  final Term term;

  /// Called when the card is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final border = BorderRadius.circular(AppRadius.xl);

    return Semantics(
      button: true,
      label: AppStrings.A11y.openWordOfTheDay,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: border,
          border: Border.all(color: palette.heroStart, width: 1),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.heroStart, palette.heroEnd],
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: border,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
            splashColor: palette.onHero.withValues(alpha: 0.08),
            highlightColor: palette.onHero.withValues(alpha: 0.04),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: palette.heroChipBg,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          AppStrings.Dictionary.wordOfTheDay.toUpperCase(),
                          style: AppTypography.monoBadge(
                            color: palette.heroChipInk,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          term.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.monoTag(
                            color: palette.heroMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    term.term,
                    style: AppTypography.display(color: palette.onHero),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    term.simpleExplanation,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(color: palette.heroMuted),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Text(
                        AppStrings.Dictionary.readWord,
                        style: AppTypography.button(color: palette.onHero),
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: palette.onHero,
                      ),
                    ],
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

/// A small animated reveal used when the hero card mounts.
class HeroReveal extends StatelessWidget {
  const HeroReveal({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = context.motionStandard;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: duration,
      curve: AppMotion.curve,
      builder: (context, value, animatedChild) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: animatedChild,
          ),
        );
      },
      child: child,
    );
  }
}
