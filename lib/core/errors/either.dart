/// Single entry point for the `Either` types used across NetJargon.
///
/// Domain interfaces and data sources import this file instead of the
/// third-party package directly, so the dependency on `fpdart` is declared in
/// exactly one place. Use cases may also import `package:fpdart/fpdart.dart`
/// directly when they need its full API.
export 'package:fpdart/fpdart.dart' show Either, Left, Right, Unit, unit;
