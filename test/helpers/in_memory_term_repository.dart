import 'package:netjargon/core/errors/app_failure.dart';
import 'package:netjargon/core/errors/either.dart';
import 'package:netjargon/features/dictionary/domain/entities/dictionary_view.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';
import 'package:netjargon/features/dictionary/domain/repositories/term_repository.dart';

/// A deterministic in-memory [TermRepository] for use case and widget tests.
class InMemoryTermRepository implements TermRepository {
  InMemoryTermRepository({
    List<Term> bundled = const <Term>[],
    List<Term> custom = const <Term>[],
    Set<String> bookmarked = const <String>{},
    Map<String, int> mastery = const <String, int>{},
  })  : _bundled = List<Term>.from(bundled),
        _custom = List<Term>.from(custom),
        _bookmarked = Set<String>.from(bookmarked),
        _mastery = Map<String, int>.from(mastery);

  final List<Term> _bundled;
  final List<Term> _custom;
  final Set<String> _bookmarked;
  final Map<String, int> _mastery;

  /// Optional failure injected into [getAllTerms].
  Failure? failureOnRead;

  /// Optional failure injected into [addCustomTerm].
  Failure? failureOnWrite;

  int addCallCount = 0;

  @override
  Future<Either<Failure, List<Term>>> getAllTerms() async {
    final failure = failureOnRead;
    if (failure != null) {
      return Left(failure);
    }
    return Right(List<Term>.unmodifiable(<Term>[..._bundled, ..._custom]));
  }

  @override
  Future<Either<Failure, List<Term>>> getCustomTerms() async {
    return Right(List<Term>.unmodifiable(_custom));
  }

  @override
  Future<Either<Failure, DictionaryUserState>> getUserState() async {
    return Right(
      DictionaryUserState(
        bookmarkedIds: Set<String>.unmodifiable(_bookmarked),
        masteryByTermId: Map<String, int>.unmodifiable(_mastery),
      ),
    );
  }

  @override
  Future<Either<Failure, Term>> addCustomTerm(Term term) async {
    addCallCount += 1;
    final failure = failureOnWrite;
    if (failure != null) {
      return Left(failure);
    }
    _custom.add(term);
    return Right(term);
  }

  @override
  Future<Either<Failure, bool>> setBookmarked({
    required String termId,
    required bool bookmarked,
  }) async {
    if (bookmarked) {
      _bookmarked.add(termId);
    } else {
      _bookmarked.remove(termId);
    }
    return Right(bookmarked);
  }

  @override
  Future<Either<Failure, Unit>> setMastery({
    required String termId,
    required int level,
  }) async {
    _mastery[termId] = level;
    return const Right<Unit>(unit);
  }
}
