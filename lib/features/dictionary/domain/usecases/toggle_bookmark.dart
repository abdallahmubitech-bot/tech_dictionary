import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:netjargon/core/errors/app_failure.dart';
import 'package:netjargon/features/dictionary/domain/repositories/term_repository.dart';

/// Bookmark toggle use case.
///
/// Flips a term's bookmark status using the current local state so callers
/// only have to say "toggle this id" and receive the resulting boolean.
class ToggleBookmark {
  /// Creates the use case with its [TermRepository].
  const ToggleBookmark(this._repository);

  final TermRepository _repository;

  /// Toggles the bookmark for [termId] and returns the new status.
  Future<Either<Failure, bool>> call(String termId) async {
    if (termId.trim().isEmpty) {
      return const Left(
        ValidationFailure(
          'A term id is required to toggle a bookmark.',
          field: 'termId',
        ),
      );
    }

    final stateResult = await _repository.getUserState();
    return switch (stateResult) {
      Left(:final value) => Left<Failure, bool>(value),
      Right(:final value) => await _setAndReturn(
        termId: termId,
        bookmarked: !value.isBookmarked(termId),
      ),
    };
  }

  /// Sets the bookmark for [termId] to an explicit [bookmarked] value.
  Future<Either<Failure, bool>> set({
    required String termId,
    required bool bookmarked,
  }) {
    return _setAndReturn(termId: termId, bookmarked: bookmarked);
  }

  Future<Either<Failure, bool>> _setAndReturn({
    required String termId,
    required bool bookmarked,
  }) async {
    final result = await _repository.setBookmarked(
      termId: termId,
      bookmarked: bookmarked,
    );
    return result.map((_) => bookmarked);
  }
}
