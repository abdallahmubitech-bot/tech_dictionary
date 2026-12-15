import 'package:netjargon/core/errors/app_failure.dart';
import 'package:netjargon/core/errors/either.dart';
import 'package:netjargon/core/errors/error_mapper.dart';
import 'package:netjargon/features/dictionary/data/datasources/hive_term_data_source.dart';
import 'package:netjargon/features/dictionary/data/datasources/local_json_data_source.dart';
import 'package:netjargon/features/dictionary/data/models/term_model.dart';
import 'package:netjargon/features/dictionary/domain/entities/dictionary_view.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';
import 'package:netjargon/features/dictionary/domain/repositories/term_repository.dart';

/// Merges the bundled starter dictionary with the user's custom terms,
/// bookmarks, and mastery levels.
///
/// Sources of truth:
/// - bundled terms come from [LocalJsonDataSource] (read-only asset);
/// - custom terms, bookmarks, and mastery come from [HiveTermDataSource].
///
/// The bundled list is cached in memory after the first successful read
/// because it cannot change during a session. Custom terms and user state
/// are always read fresh so multiple screens stay consistent.
class TermRepositoryImpl implements TermRepository {
  TermRepositoryImpl({
    required LocalJsonDataSource bundledSource,
    required HiveTermDataSource hiveSource,
  })  : _bundledSource = bundledSource,
        _hiveSource = hiveSource;

  final LocalJsonDataSource _bundledSource;
  final HiveTermDataSource _hiveSource;

  List<Term>? _bundledCache;

  @override
  Future<Either<Failure, List<Term>>> getAllTerms() async {
    final bundledResult = await _loadBundled();
    return switch (bundledResult) {
      Left(:final value) => Left<Failure, List<Term>>(value),
      Right(:final value) => _mergeWithCustom(value),
    };
  }

  @override
  Future<Either<Failure, List<Term>>> getCustomTerms() async {
    try {
      final models = await _hiveSource.readCustomTerms();
      return Right<Failure, List<Term>>(
        List<Term>.unmodifiable([for (final model in models) model.toEntity()]),
      );
    } on Object catch (error, stackTrace) {
      return Left(ErrorMapper.fromException(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, DictionaryUserState>> getUserState() async {
    try {
      final bookmarks = await _hiveSource.readBookmarkedIds();
      final mastery = await _hiveSource.readMasteryLevels();
      return Right<Failure, DictionaryUserState>(
        DictionaryUserState(
          bookmarkedIds: Set<String>.unmodifiable(bookmarks),
          masteryByTermId: Map<String, int>.unmodifiable(mastery),
        ),
      );
    } on Object catch (error, stackTrace) {
      return Left(ErrorMapper.fromException(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, Term>> addCustomTerm(Term term) async {
    try {
      final model = TermModel.fromEntity(term).asCustom();
      final updated = await _hiveSource.appendCustomTerm(model);
      final stored = updated.isEmpty ? model : updated.last;
      return Right<Failure, Term>(stored.toEntity());
    } on Object catch (error, stackTrace) {
      return Left(ErrorMapper.fromException(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, bool>> setBookmarked({
    required String termId,
    required bool bookmarked,
  }) async {
    try {
      await _hiveSource.writeBookmark(termId: termId, bookmarked: bookmarked);
      return Right<Failure, bool>(bookmarked);
    } on Object catch (error, stackTrace) {
      return Left(ErrorMapper.fromException(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, Unit>> setMastery({
    required String termId,
    required int level,
  }) async {
    if (level < 0 || level > 2) {
      return const Left(
        ValidationFailure(
          'Mastery level must be 0, 1, or 2.',
          field: 'level',
        ),
      );
    }
    try {
      await _hiveSource.writeMastery(termId: termId, level: level);
      return const Right<Unit>(unit);
    } on Object catch (error, stackTrace) {
      return Left(ErrorMapper.fromException(error, stackTrace));
    }
  }

  Future<Either<Failure, List<Term>>> _loadBundled() async {
    final cached = _bundledCache;
    if (cached != null) {
      return Right(cached);
    }
    try {
      final models = await _bundledSource.loadBundledTerms();
      final terms = List<Term>.unmodifiable([
        for (final model in models) model.asBundled().toEntity(),
      ]);
      _bundledCache = terms;
      return Right(terms);
    } on Object catch (error, stackTrace) {
      return Left(ErrorMapper.fromException(error, stackTrace));
    }
  }

  Future<Either<Failure, List<Term>>> _mergeWithCustom(
    List<Term> bundled,
  ) async {
    final customResult = await getCustomTerms();
    return switch (customResult) {
      Left(:final value) => Left<Failure, List<Term>>(value),
      Right(:final value) => Right<Failure, List<Term>>(
          List<Term>.unmodifiable([...bundled, ...value]),
        ),
    };
  }
}
