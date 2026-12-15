/// A typed, user-safe description of something that went wrong.
///
/// Failures cross layer boundaries (domain use cases, repositories, data
/// sources) inside an `Either<Failure, T>` and are mapped to friendly copy
/// at the presentation edge. Each variant carries only what the UI needs,
/// never raw exception objects.
sealed class Failure {
  const Failure(this.message, {this.cause, this.stackTrace});

  /// Developer-facing summary of what happened.
  final String message;

  /// Original error object, kept for diagnostics only.
  final Object? cause;

  /// Stack trace captured where the failure originated.
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType: $message';
}

/// A bundled asset (for example the starter dictionary) could not be loaded.
final class AssetFailure extends Failure {
  const AssetFailure(
    super.message, {
    required this.assetPath,
    super.cause,
    super.stackTrace,
  });

  /// Path of the asset that failed to load.
  final String assetPath;
}

/// Stored or bundled data existed but could not be decoded as expected.
final class ParseFailure extends Failure {
  const ParseFailure(
    super.message, {
    this.source,
    super.cause,
    super.stackTrace,
  });

  /// Human-readable name of the payload, such as a file name or box name.
  final String? source;
}

/// Reading from or writing to the local database failed.
final class StorageFailure extends Failure {
  const StorageFailure(
    super.message, {
    required this.operation,
    super.cause,
    super.stackTrace,
  });

  /// Name of the storage operation that failed, e.g. `openBox`.
  final String operation;
}

/// The requested term does not exist in the dictionary.
final class TermNotFoundFailure extends Failure {
  const TermNotFoundFailure(super.message, {required this.termId});

  /// Identifier that produced no match.
  final String termId;
}

/// A custom term was submitted with invalid data.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {required this.field});

  /// Name of the form field that failed validation.
  final String field;
}

/// A custom term duplicates a word that already exists in the dictionary.
final class DuplicateTermFailure extends Failure {
  const DuplicateTermFailure(super.message, {required this.term});

  /// The normalized word that already exists.
  final String term;
}

/// Anything that does not fit a more specific category.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message, {super.cause, super.stackTrace});
}
