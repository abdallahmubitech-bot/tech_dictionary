import 'dart:async';

import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_breakpoints.dart';
import 'package:netjargon/core/constants/app_radius.dart';
import 'package:netjargon/core/constants/app_spacing.dart';
import 'package:netjargon/core/constants/app_strings.dart';
import 'package:netjargon/core/errors/app_failure.dart';
import 'package:netjargon/core/theme/app_typography.dart';
import 'package:netjargon/core/theme/theme_x.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';
import 'package:netjargon/features/dictionary/domain/entities/term_draft.dart';

/// Opens the "Add Custom Word" bottom sheet.
///
/// Resolves to the created [Term] when the word was saved, or `null` when the
/// user dismissed the sheet.
Future<Term?> showAddTermBottomSheet({
  required BuildContext context,
  required Future<Either<Failure, Term>> Function(TermDraft draft) onSubmit,
  required List<String> suggestedCategories,
}) {
  return showModalBottomSheet<Term>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.palette.surface,
    constraints: const BoxConstraints(maxWidth: AppBreakpoints.sheetMaxWidth),
    builder: (sheetContext) {
      return AddTermBottomSheet(
        onSubmit: onSubmit,
        suggestedCategories: suggestedCategories,
      );
    },
  );
}

/// Form sheet that validates and submits a custom term.
///
/// The form uses [AutovalidateMode.onUserInteraction] so mistakes are caught
/// as the user types, and it scrolls inside the sheet while staying above the
/// keyboard using the live [MediaQuery.viewInsetsOf] value.
class AddTermBottomSheet extends StatefulWidget {
  const AddTermBottomSheet({
    required this.onSubmit,
    required this.suggestedCategories,
    super.key,
  });

  /// Persists the validated draft. Provided by the caller so the sheet stays
  /// reusable and easy to test.
  final Future<Either<Failure, Term>> Function(TermDraft draft) onSubmit;

  /// Existing categories offered as quick suggestions.
  final List<String> suggestedCategories;

  @override
  State<AddTermBottomSheet> createState() => _AddTermBottomSheetState();
}

class _AddTermBottomSheetState extends State<AddTermBottomSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _termController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _simpleController = TextEditingController();
  final TextEditingController _exampleController = TextEditingController();
  final TextEditingController _technicalController = TextEditingController();

  bool _submitting = false;
  String? _submitError;
  bool _showValidation = false;

  @override
  void dispose() {
    _termController.dispose();
    _categoryController.dispose();
    _simpleController.dispose();
    _exampleController.dispose();
    _technicalController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    setState(() {
      _showValidation = true;
      _submitError = null;
    });
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
    });

    final draft = TermDraft(
      term: _termController.text,
      category: _categoryController.text,
      simpleExplanation: _simpleController.text,
      everydayExample: _exampleController.text,
      technicalDefinition: _technicalController.text,
    );
    final result = await widget.onSubmit(draft);
    if (!mounted) {
      return;
    }

    switch (result) {
      case Right(:final value):
        unawaited(HapticFeedback.lightImpact());
        Navigator.of(context).pop(value);
      case Left(:final value):
        setState(() {
          _submitting = false;
          _submitError = _messageForFailure(value);
        });
    }
  }

  String _messageForFailure(Failure failure) {
    return switch (failure) {
      DuplicateTermFailure(:final term) =>
        '"$term" is already in your dictionary.',
      ValidationFailure(:final message) => message,
      StorageFailure() => AppStrings.AddTerm.saveFailedBody,
      _ => AppStrings.AddTerm.saveFailedBody,
    };
  }

  String? _validateTerm(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) {
      return AppStrings.AddTerm.termRequired;
    }
    if (value.length < 2) {
      return AppStrings.AddTerm.termTooShort;
    }
    if (value.length > 64) {
      return AppStrings.AddTerm.termTooLong;
    }
    return null;
  }

  String? _validateCategory(String? raw) {
    final value = (raw ?? '').trim();
    if (value.length > 32) {
      return AppStrings.AddTerm.categoryTooLong;
    }
    return null;
  }

  String? _validateSimple(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) {
      return AppStrings.AddTerm.simpleRequired;
    }
    if (value.length > 600) {
      return AppStrings.AddTerm.simpleTooLong;
    }
    return null;
  }

  String? _validateExample(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) {
      return AppStrings.AddTerm.exampleRequired;
    }
    if (value.length > 800) {
      return AppStrings.AddTerm.exampleTooLong;
    }
    return null;
  }

  String? _validateTechnical(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) {
      return AppStrings.AddTerm.technicalRequired;
    }
    if (value.length > 1200) {
      return AppStrings.AddTerm.technicalTooLong;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final maxHeight = screenHeight * 0.88;
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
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
                        Text(
                          AppStrings.AddTerm.title,
                          style: AppTypography.headline(color: palette.ink),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          AppStrings.AddTerm.subtitle,
                          style: AppTypography.bodySmall(color: palette.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: AppStrings.AddTerm.closeTooltip,
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.close_rounded, color: palette.muted),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _showValidation
                      ? AutovalidateMode.always
                      : AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_submitError != null) ...[
                        _ErrorBanner(message: _submitError!),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      _FieldLabel(
                        label: AppStrings.AddTerm.termLabel,
                        required: true,
                      ),
                      TextFormField(
                        controller: _termController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.sentences,
                        maxLength: 64,
                        enabled: !_submitting,
                        autofillHints: const <String>[],
                        decoration: InputDecoration(
                          hintText: AppStrings.AddTerm.termHint,
                          counterText: '',
                        ),
                        validator: _validateTerm,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _FieldLabel(label: AppStrings.AddTerm.categoryLabel),
                      TextFormField(
                        controller: _categoryController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        maxLength: 32,
                        enabled: !_submitting,
                        decoration: InputDecoration(
                          hintText: AppStrings.AddTerm.categoryHint,
                          helperText: AppStrings.AddTerm.categoryHint,
                          counterText: '',
                        ),
                        validator: _validateCategory,
                      ),
                      if (widget.suggestedCategories.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          AppStrings.AddTerm.categorySuggestionHint,
                          style: AppTypography.bodySmall(color: palette.faint),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final category
                                in widget.suggestedCategories.take(6))
                              ActionChip(
                                label: Text(category),
                                onPressed: _submitting
                                    ? null
                                    : () {
                                        _categoryController.text = category;
                                        _categoryController.selection =
                                            TextSelection.collapsed(
                                          offset: category.length,
                                        );
                                      },
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      _FieldLabel(
                        label: AppStrings.AddTerm.simpleLabel,
                        required: true,
                      ),
                      TextFormField(
                        controller: _simpleController,
                        minLines: 3,
                        maxLines: 6,
                        maxLength: 600,
                        textCapitalization: TextCapitalization.sentences,
                        keyboardType: TextInputType.multiline,
                        enabled: !_submitting,
                        decoration: InputDecoration(
                          helperText: AppStrings.AddTerm.simpleHelper,
                          counterText: '',
                        ),
                        validator: _validateSimple,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _FieldLabel(
                        label: AppStrings.AddTerm.exampleLabel,
                        required: true,
                      ),
                      TextFormField(
                        controller: _exampleController,
                        minLines: 3,
                        maxLines: 6,
                        maxLength: 800,
                        textCapitalization: TextCapitalization.sentences,
                        keyboardType: TextInputType.multiline,
                        enabled: !_submitting,
                        decoration: InputDecoration(
                          helperText: AppStrings.AddTerm.exampleHelper,
                          counterText: '',
                        ),
                        validator: _validateExample,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _FieldLabel(
                        label: AppStrings.AddTerm.technicalLabel,
                        required: true,
                      ),
                      TextFormField(
                        controller: _technicalController,
                        minLines: 3,
                        maxLines: 8,
                        maxLength: 1200,
                        textCapitalization: TextCapitalization.sentences,
                        keyboardType: TextInputType.multiline,
                        enabled: !_submitting,
                        decoration: InputDecoration(
                          helperText: AppStrings.AddTerm.technicalHelper,
                          counterText: '',
                        ),
                        validator: _validateTechnical,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton.icon(
                        onPressed: _submitting ? null : _submit,
                        icon: _submitting
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: palette.onAccentStrong,
                                ),
                              )
                            : const Icon(Icons.add_rounded, size: 18),
                        label: const Text(AppStrings.AddTerm.submit),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextButton(
                        onPressed: _submitting
                            ? null
                            : () => Navigator.of(context).maybePop(),
                        child: const Text(AppStrings.AddTerm.cancel),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: Text.rich(
        TextSpan(
          text: label,
          style: AppTypography.meta(color: palette.ink),
          children: [
            if (required)
              TextSpan(
                text: ' *',
                style: AppTypography.meta(color: context.colors.error),
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.errorContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colors.error.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: context.colors.onErrorContainer,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                message,
                style: AppTypography.bodySmall(
                  color: context.colors.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
