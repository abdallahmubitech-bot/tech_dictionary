import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:hive_ce/hive_ce.dart';
import 'package:netjargon/core/errors/app_exception.dart';
import 'package:netjargon/features/dictionary/data/datasources/hive_term_data_source.dart';
import 'package:path_provider/path_provider.dart';

/// Prepares Hive and opens the dictionary boxes before the UI starts.
///
/// On mobile and desktop the database lives in the platform's application
/// support directory (a private, user-specific folder that is never shown to
/// the user). On the web the directory concept does not exist, so Hive is
/// initialized with a `null` path and uses its IndexedDB backend.
class DictionaryBootstrap {
  const DictionaryBootstrap();

  /// Initializes Hive, opens the dictionary boxes, and returns the ready
  /// data source.
  ///
  /// Throws [HiveOperationException] when the storage directory or the boxes
  /// cannot be opened, so the app shell can present a retry screen instead of
  /// crashing.
  Future<HiveTermDataSource> initialize({HiveInterface? hive}) async {
    final hiveInterface = hive ?? Hive;
    try {
      if (kIsWeb) {
        hiveInterface.init(null);
      } else {
        final directory = await getApplicationSupportDirectory();
        hiveInterface.init(directory.path);
      }
      final dataSource = HiveTermDataSource(hive: hiveInterface);
      await dataSource.open();
      return dataSource;
    } on HiveOperationException {
      rethrow;
    } on Object catch (error, stackTrace) {
      throw HiveOperationException(
        'Local storage could not be initialized.',
        operation: 'initialize',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }
}
