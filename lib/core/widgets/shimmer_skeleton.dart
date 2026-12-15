import 'package:flutter/widgets.dart';
import 'package:netjargon/core/constants/app_motion.dart';
import 'package:netjargon/core/constants/app_radius.dart';
import 'package:netjargon/core/theme/theme_x.dart';

/// A shimmering placeholder block used while content is loading.
///
/// The highlight sweeps left to right on a loop. When the platform asks for
/// reduced motion (`MediaQuery.disableAnimationsOf`), the sweep is replaced
/// by a calm, static block in [Palette.skeletonBase].
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    required this.width,
    required this.height,
    this.borderRadius = AppRadius.md,
    this.semanticLabel,
    super.key,
  });

  /// Width of the placeholder. Use `double.infinity` to fill available space.
  final double width;

  /// Height of the placeholder.
  final double height;

  /// Corner radius of the placeholder.
  final double borderRadius;

  /// Optional accessibility label announced while loading.
  final String? semanticLabel;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.shimmerSweep,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.prefersReducedMotion) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final block = ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: context.prefersReducedMotion
            ? ColoredBox(color: palette.skeletonBase)
            : AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final position = _controller.value * 2 - 1;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(position - 1, 0),
                        end: Alignment(position + 1, 0),
                        colors: [
                          palette.skeletonBase,
                          palette.skeletonHighlight,
                          palette.skeletonBase,
                        ],
                        stops: const [0.2, 0.5, 0.8],
                      ),
                    ),
                  );
                },
              ),
      ),
    );

    if (widget.semanticLabel == null) {
      return ExcludeSemantics(child: block);
    }

    return Semantics(
      label: widget.semanticLabel,
      child: ExcludeSemantics(child: block),
    );
  }
}

/// A placeholder that mirrors the layout of a dictionary term row.
class TermRowSkeleton extends StatelessWidget {
  const TermRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: context.palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: ShimmerBox(width: double.infinity, height: 20)),
              const SizedBox(width: 24),
              const ShimmerBox(width: 28, height: 28, borderRadius: AppRadius.full),
            ],
          ),
          const SizedBox(height: 12),
          const ShimmerBox(width: double.infinity, height: 14),
          const SizedBox(height: 8),
          const FractionallySizedBox(
            widthFactor: 0.72,
            child: ShimmerBox(width: double.infinity, height: 14),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              ShimmerBox(width: 84, height: 22, borderRadius: AppRadius.full),
              SizedBox(width: 8),
              ShimmerBox(width: 112, height: 22, borderRadius: AppRadius.full),
            ],
          ),
        ],
      ),
    );
  }
}

/// A full loading state shown while the dictionary boots or refreshes.
class DictionaryLoadingView extends StatelessWidget {
  const DictionaryLoadingView({required this.label, super.key});

  /// Accessibility label describing what is loading.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(
            width: double.infinity,
            height: 168,
            borderRadius: AppRadius.xl,
          ),
          const SizedBox(height: 24),
          const Row(
            children: [
              ShimmerBox(width: 72, height: 34, borderRadius: AppRadius.full),
              SizedBox(width: 8),
              ShimmerBox(width: 96, height: 34, borderRadius: AppRadius.full),
              SizedBox(width: 8),
              ShimmerBox(width: 84, height: 34, borderRadius: AppRadius.full),
            ],
          ),
          const SizedBox(height: 24),
          const TermRowSkeleton(),
          const SizedBox(height: 12),
          const TermRowSkeleton(),
          const SizedBox(height: 12),
          const TermRowSkeleton(),
        ],
      ),
    );
  }
}
