/// Low-level exceptions thrown by data sources and infrastructure.
///
/// Exceptions never cross into the domain layer: repositories catch them
/// and convert each one into a [Failure] so callers deal with a single,
/// explicit error channel.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause, this.stackTrace});

  /// Developer-facing summary of what happened.
  final String message;

  /// Original error object, when one exists.
  final Object? cause;

  /// Stack trace captured where the exception originated.
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType: $message';
}

/// An asset could not be read from the application bundle.
final class AssetLoadException extends AppException {
  const AssetLoadException(
    super.message, {
    required this.assetPath,
    super.cause,
    super.stackTrace,
  });

  /// Path of the asset that could not be read.
  final String assetPath;
}

/// A payload could not be decoded into the expected structure.
final class JsonDecodeException extends AppException {
  const JsonDecodeException(
    super.message, {
    this.source,
    super.cause,
    super.stackTrace,
  });

  /// Name of the payload that failed to decode.
  final String? source;
}

/// The local database failed to open or to complete an operation.
final class HiveOperationException extends AppException {
  const HiveOperationException(
    super.message, {
    required this.operation,
    super.cause,
    super.stackTrace,
  });

  /// Name of the storage operation that failed.
  final String operation;
}

/// A value did not satisfy the domain rules for its type.
final class InvalidDataException extends AppException {
  const InvalidDataException(super.message, {this.field});

  /// Field that carried the invalid value, when applicable.
  final String? field;
}
