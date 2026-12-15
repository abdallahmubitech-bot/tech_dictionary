import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_breakpoints.dart';
import 'package:netjargon/core/constants/app_radius.dart';
import 'package:netjargon/core/constants/app_spacing.dart';
import 'package:netjargon/core/constants/app_strings.dart';
import 'package:netjargon/core/theme/app_typography.dart';
import 'package:netjargon/core/theme/theme_x.dart';
import 'package:netjargon/core/widgets/segmented_toggle.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';
import 'package:netjargon/features/dictionary/presentation/widgets/term_list_tile.dart';

/// The two ways a term can be explained in the detail sheet.
enum TermExplanationMode {
  /// Default view: short, friendly, analogy-driven.
  plainEnglish,

  /// Formal documentation-style definition.
  technical,
}

/// Shows the detail sheet for [term].
///
/// [isBookmarked] reports whether a given term id is currently bookmarked and
/// [onToggleBookmark] flips it, so the sheet stays correct even after the
/// user jumps to a related term. [resolveTerm] looks up related terms by id.
Future<void> showTermDetailSheet({
  required BuildContext context,
  required Term term,
  required bool Function(String termId) isBookmarked,
  required Term? Function(String termId) resolveTerm,
  required Future<bool> Function(String termId) onToggleBookmark,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.palette.surface,
    constraints: const BoxConstraints(maxWidth: AppBreakpoints.sheetMaxWidth),
    builder: (sheetContext) {
      return TermDetailSheet(
        term: term,
        isBookmarked: isBookmarked,
        onToggleBookmark: onToggleBookmark,
        resolveTerm: resolveTerm,
      );
    },
  );
}

/// The content of the term detail bottom sheet.
class TermDetailSheet extends StatefulWidget {
  const TermDetailSheet({
    required this.term,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.resolveTerm,
    super.key,
  });

  /// Term shown when the sheet opens.
  final Term term;

  /// Reports bookmark status for a term id from the live dictionary state.
  final bool Function(String termId) isBookmarked;

  /// Persists a bookmark change and resolves to the new status.
  final Future<bool> Function(String termId) onToggleBookmark;

  /// Looks up a related term by id; returns `null` when it is missing.
  final Term? Function(String termId) resolveTerm;

  @override
  State<TermDetailSheet> createState() => _TermDetailSheetState();
}

class _TermDetailSheetState extends State<TermDetailSheet> {
  late Term _term;
  TermExplanationMode _mode = TermExplanationMode.plainEnglish;
  bool _toggling = false;

  @override
  void initState() {
    super.initState();
    _term = widget.term;
  }

  void _selectRelated(Term next) {
    HapticFeedback.lightImpact();
    setState(() {
      _term = next;
      _mode = TermExplanationMode.plainEnglish;
    });
  }

  Future<void> _toggleBookmark() async {
    if (_toggling) {
      return;
    }
    setState(() {
      _toggling = true;
    });
    await widget.onToggleBookmark(_term.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _toggling = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final media = MediaQuery.of(context);
    final viewInsets = media.viewInsets.bottom;
    final maxHeight = media.size.height * 0.86;

    final related = <Term>[];
    for (final id in _term.related) {
      final resolved = widget.resolveTerm(id);
      if (resolved != null) {
        related.add(resolved);
      }
    }

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _SheetTag(label: _term.category),
                            if (_term.isCustom)
                              const _SheetTag(
                                label: AppStrings.Dictionary.customBadge,
                                highlighted: true,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _term.term,
                          style: AppTypography.headline(color: palette.ink),
                        ),
                      ],
                    ),
                  ),
                  BookmarkButton(
                    isBookmarked: widget.isBookmarked(_term.id),
                    size: 24,
                    onPressed: _toggleBookmark,
                  ),
                  IconButton(
                    tooltip: AppStrings.Dictionary.sheetCloseTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.close_rounded, color: palette.muted),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SegmentedToggle<TermExplanationMode>(
                      selected: _mode,
                      onChanged: (mode) {
                        setState(() {
                          _mode = mode;
                        });
                      },
                      segments: const [
                        SegmentedToggleSegment<TermExplanationMode>(
                          value: TermExplanationMode.plainEnglish,
                          label: AppStrings.Detail.plainEnglish,
                          icon: Icons.chat_bubble_outline_rounded,
                        ),
                        SegmentedToggleSegment<TermExplanationMode>(
                          value: TermExplanationMode.technical,
                          label: AppStrings.Detail.technical,
                          icon: Icons.notes_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AnimatedSize(
                      duration: context.motionStandard,
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: AnimatedSwitcher(
                        duration: context.motionQuick,
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeOutCubic,
                        child: _mode == TermExplanationMode.plainEnglish
                            ? _PlainEnglishBody(
                                key: ValueKey<String>('plain-${_term.id}'),
                                term: _term,
                              )
                            : _TechnicalBody(
                                key: ValueKey<String>('technical-${_term.id}'),
                                term: _term,
                              ),
                      ),
                    ),
                    if (related.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        AppStrings.Detail.relatedHeading,
                        style: AppTypography.subtitle(color: palette.ink),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        AppStrings.Detail.relatedHint,
                        style: AppTypography.bodySmall(color: palette.muted),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final relatedTerm in related)
                            _RelatedTermChip(
                              term: relatedTerm,
                              onTap: () => _selectRelated(relatedTerm),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetTag extends StatelessWidget {
  const _SheetTag({required this.label, this.highlighted = false});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: highlighted ? palette.accentSoft : palette.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        child: Text(
          highlighted ? label.toUpperCase() : label,
          style: highlighted
              ? AppTypography.monoBadge(color: palette.accentText)
              : AppTypography.monoTag(color: palette.muted),
        ),
      ),
    );
  }
}

class _PlainEnglishBody extends StatelessWidget {
  const _PlainEnglishBody({required this.term, super.key});

  final Term term;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          term.simpleExplanation,
          style: AppTypography.bodyStrong(color: palette.ink),
        ),
        const SizedBox(height: AppSpacing.lg),
        _ExamplePanel(
          heading: AppStrings.Detail.everydayExample,
          icon: Icons.wb_sunny_outlined,
          body: term.everydayExample,
        ),
      ],
    );
  }
}

class _TechnicalBody extends StatelessWidget {
  const _TechnicalBody({required this.term, super.key});

  final Term term;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.Detail.technicalDefinition.toUpperCase(),
          style: AppTypography.monoBadge(color: palette.muted),
        ),
        const SizedBox(height: AppSpacing.xs),
        DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surfaceMuted,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: palette.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              term.technicalDefinition,
              style: AppTypography.body(color: palette.ink),
            ),
          ),
        ),
      ],
    );
  }
}

class _ExamplePanel extends StatelessWidget {
  const _ExamplePanel({
    required this.heading,
    required this.icon,
    required this.body,
  });

  final String heading;
  final IconData icon;
  final String body;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: palette.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: palette.accentText),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    heading.toUpperCase(),
                    style: AppTypography.monoBadge(color: palette.accentText),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(body, style: AppTypography.body(color: palette.ink)),
          ],
        ),
      ),
    );
  }
}

class _RelatedTermChip extends StatelessWidget {
  const _RelatedTermChip({required this.term, required this.onTap});

  final Term term;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shape = BorderRadius.circular(AppRadius.full);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: shape,
        border: Border.all(color: palette.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: shape,
        child: InkWell(
          onTap: onTap,
          borderRadius: shape,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  term.term,
                  style: AppTypography.meta(color: palette.ink),
                ),
                const SizedBox(width: AppSpacing.xxs),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: palette.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
