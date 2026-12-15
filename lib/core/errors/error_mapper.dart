import 'package:netjargon/core/errors/app_exception.dart';
import 'package:netjargon/core/errors/app_failure.dart';

/// Converts low-level [AppException]s and arbitrary errors into [Failure]s.
///
/// Repositories call [fromException] in their `catch` blocks so that the
/// domain layer only ever sees the sealed [Failure] hierarchy.
abstract final class ErrorMapper {
  /// Maps any thrown object into a typed [Failure].
  static Failure fromException(Object error, StackTrace stackTrace) {
    if (error is Failure) {
      return error;
    }
    return switch (error) {
      AssetLoadException(:final message, :final assetPath, :final cause) =>
        AssetFailure(
          message,
          assetPath: assetPath,
          cause: cause,
          stackTrace: stackTrace,
        ),
      JsonDecodeException(:final message, :final source, :final cause) =>
        ParseFailure(
          message,
          source: source,
          cause: cause,
          stackTrace: stackTrace,
        ),
      HiveOperationException(:final message, :final operation, :final cause) =>
        StorageFailure(
          message,
          operation: operation,
          cause: cause,
          stackTrace: stackTrace,
        ),
      InvalidDataException(:final message) => ValidationFailure(
        message,
        field: 'data',
      ),
      _ => UnexpectedFailure(
        error.toString(),
        cause: error,
        stackTrace: stackTrace,
      ),
    };
  }
}
