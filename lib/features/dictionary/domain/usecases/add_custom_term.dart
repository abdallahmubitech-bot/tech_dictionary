import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:netjargon/core/errors/app_failure.dart';
import 'package:netjargon/features/dictionary/domain/entities/dictionary_view.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';
import 'package:netjargon/features/dictionary/domain/entities/term_draft.dart';
import 'package:netjargon/features/dictionary/domain/repositories/term_repository.dart';

/// Validates and stores a user-created dictionary term.
///
/// Rules enforced here (not only in the form, so the domain stays correct no
/// matter who calls it):
/// - the word must be 2–64 characters after trimming;
/// - the word must not already exist, compared case-insensitively and
///   whitespace-insensitively, across bundled and custom terms;
/// - the category is optional and falls back to [defaultCategoryName];
/// - every explanation field is required and capped at a readable length.
class AddCustomTerm {
  /// Creates the use case with its [TermRepository] and an id generator.
  const AddCustomTerm(
    this._repository, {
    required String Function() generateId,
  }) : _generateId = generateId;

  final TermRepository _repository;
  final String Function() _generateId;

  /// Category assigned when the user leaves the category field empty.
  static const String defaultCategoryName = 'My words';

  /// Minimum length of the term name.
  static const int minTermLength = 2;

  /// Maximum length of the term name.
  static const int maxTermLength = 64;

  /// Maximum length of the category label.
  static const int maxCategoryLength = 32;

  /// Maximum length of the plain-English explanation.
  static const int maxSimpleLength = 600;

  /// Maximum length of the everyday example.
  static const int maxExampleLength = 800;

  /// Maximum length of the technical definition.
  static const int maxTechnicalLength = 1200;

  /// Validates [draft] and persists it as a custom term.
  Future<Either<Failure, Term>> call(TermDraft draft) async {
    final validation = _validate(draft);
    if (validation != null) {
      return Left(validation);
    }

    final existingResult = await _repository.getAllTerms();
    return switch (existingResult) {
      Left(:final value) => Left<Failure, Term>(value),
      Right(:final value) => await _createAndStore(draft, value),
    };
  }

  Future<Either<Failure, Term>> _createAndStore(
    TermDraft draft,
    List<Term> existing,
  ) async {
    final termKey = _duplicateKey(draft.term);
    for (final other in existing) {
      if (_duplicateKey(other.term) == termKey) {
        return Left(
          DuplicateTermFailure(
            '"${draft.term.trim()}" already exists in your dictionary.',
            term: draft.term.trim(),
          ),
        );
      }
    }

    final customCategory = draft.category.trim();
    final term = Term(
      id: _generateId(),
      term: draft.term.trim(),
      category: customCategory.isEmpty ? defaultCategoryName : customCategory,
      simpleExplanation: draft.simpleExplanation.trim(),
      everydayExample: draft.everydayExample.trim(),
      technicalDefinition: draft.technicalDefinition.trim(),
      isCustom: true,
    );
    return _repository.addCustomTerm(term);
  }

  /// Returns the first validation failure, or `null` when [draft] is valid.
  ValidationFailure? _validate(TermDraft draft) {
    final term = draft.term.trim();
    if (term.isEmpty) {
      return const ValidationFailure(
        'Enter the word you want to add.',
        field: 'term',
      );
    }
    if (term.length < minTermLength) {
      return const ValidationFailure(
        'Use at least 2 characters for the word.',
        field: 'term',
      );
    }
    if (term.length > maxTermLength) {
      return const ValidationFailure(
        'Keep the word under 64 characters.',
        field: 'term',
      );
    }

    final category = draft.category.trim();
    if (category.length > maxCategoryLength) {
      return const ValidationFailure(
        'Keep the category under 32 characters.',
        field: 'category',
      );
    }

    final simple = draft.simpleExplanation.trim();
    if (simple.isEmpty) {
      return const ValidationFailure(
        'Add a short plain-English explanation.',
        field: 'simpleExplanation',
      );
    }
    if (simple.length > maxSimpleLength) {
      return const ValidationFailure(
        'Keep the plain-English explanation under 600 characters.',
        field: 'simpleExplanation',
      );
    }

    final example = draft.everydayExample.trim();
    if (example.isEmpty) {
      return const ValidationFailure(
        'Add an everyday example.',
        field: 'everydayExample',
      );
    }
    if (example.length > maxExampleLength) {
      return const ValidationFailure(
        'Keep the everyday example under 800 characters.',
        field: 'everydayExample',
      );
    }

    final technical = draft.technicalDefinition.trim();
    if (technical.isEmpty) {
      return const ValidationFailure(
        'Add the technical definition.',
        field: 'technicalDefinition',
      );
    }
    if (technical.length > maxTechnicalLength) {
      return const ValidationFailure(
        'Keep the technical definition under 1200 characters.',
        field: 'technicalDefinition',
      );
    }

    return null;
  }

  static String _duplicateKey(String value) {
    return TermCategory.normalize(value).replaceAll(RegExp(r'\s+'), '');
  }
}
