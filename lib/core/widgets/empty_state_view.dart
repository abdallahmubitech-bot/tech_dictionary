import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_radius.dart';
import 'package:netjargon/core/constants/app_spacing.dart';
import 'package:netjargon/core/theme/app_typography.dart';
import 'package:netjargon/core/theme/theme_x.dart';

/// A centered, friendly empty state with an icon, explanation, and optional
/// actions.
///
/// Used for empty search results, error states, and the placeholder tabs so
/// "nothing here" never looks like a bug.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    required this.icon,
    required this.title,
    required this.message,
    this.primaryAction,
    this.secondaryAction,
    super.key,
  });

  /// Icon shown inside a tinted circle above the title.
  final IconData icon;

  /// Short heading that names the situation.
  final String title;

  /// One or two sentences that explain what to do next.
  final String message;

  /// Optional primary call to action.
  final Widget? primaryAction;

  /// Optional quieter secondary action shown below the primary one.
  final Widget? secondaryAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: palette.accentSoft,
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.border),
                ),
                child: Icon(icon, size: 32, color: palette.accentText),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.title(color: palette.ink),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.body(color: palette.muted),
              ),
              if (primaryAction != null) ...[
                const SizedBox(height: AppSpacing.lg),
                primaryAction!,
              ],
              if (secondaryAction != null) ...[
                const SizedBox(height: AppSpacing.xs),
                secondaryAction!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A compact inline error state with a retry button.
class InlineErrorView extends StatelessWidget {
  const InlineErrorView({
    required this.title,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    super.key,
  });

  /// Short heading describing the failure.
  final String title;

  /// Friendly explanation of what happened.
  final String message;

  /// Label for the retry button.
  final String retryLabel;

  /// Called when the user asks to try again.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline_rounded, color: context.colors.error),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.title(color: palette.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(message, style: AppTypography.body(color: palette.muted)),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(retryLabel),
          ),
        ],
      ),
    );
  }
}
