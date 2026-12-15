import 'package:netjargon/core/errors/app_failure.dart';
import 'package:netjargon/core/errors/either.dart';
import 'package:netjargon/features/dictionary/domain/entities/dictionary_view.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';

/// Contract between the dictionary domain and its data sources.
///
/// Every method reports errors through `Either<Failure, T>` so callers never
/// have to catch exceptions.
abstract interface class TermRepository {
  /// Returns all bundled starter terms together with the user's custom
  /// terms. Custom terms are appended so they appear after the curated set.
  Future<Either<Failure, List<Term>>> getAllTerms();

  /// Returns the user's custom terms only, ordered by creation time.
  Future<Either<Failure, List<Term>>> getCustomTerms();

  /// Returns the user's bookmarks and mastery snapshot.
  Future<Either<Failure, DictionaryUserState>> getUserState();

  /// Adds [term] to the user's custom terms and returns the stored entity.
  Future<Either<Failure, Term>> addCustomTerm(Term term);

  /// Sets whether [termId] is bookmarked and returns the new state.
  Future<Either<Failure, bool>> setBookmarked({
    required String termId,
    required bool bookmarked,
  });

  /// Sets the mastery level (0–2) for [termId].
  Future<Either<Failure, Unit>> setMastery({
    required String termId,
    required int level,
  });
}
