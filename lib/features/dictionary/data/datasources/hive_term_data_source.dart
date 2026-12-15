import 'package:hive_ce/hive_ce.dart';
import 'package:netjargon/core/errors/app_exception.dart';
import 'package:netjargon/features/dictionary/data/models/term_model.dart';

/// Persists custom terms, bookmarks, and mastery in Hive boxes.
///
/// Three small boxes are used, all storing JSON-friendly primitives so no
/// generated adapters are required:
/// - `custom_terms`: one key, `items`, holding a list of term maps;
/// - `bookmarks`: term id → `true`;
/// - `mastery`: term id → mastery level (0–2).
///
/// Boxes are opened once through [open] and reused afterwards. Every failure
/// is wrapped in a [HiveOperationException].
class HiveTermDataSource {
  HiveTermDataSource({HiveInterface? hive}) : _hive = hive ?? Hive;

  /// Box name for user-created terms.
  static const String customTermsBoxName = 'custom_terms';

  /// Box name for bookmark flags.
  static const String bookmarksBoxName = 'bookmarks';

  /// Box name for mastery levels.
  static const String masteryBoxName = 'mastery';

  static const String _itemsKey = 'items';

  final HiveInterface _hive;

  Box<Object?>? _customTermsBox;
  Box<Object?>? _bookmarksBox;
  Box<Object?>? _masteryBox;

  /// Opens (or creates) the three boxes. Safe to call more than once.
  Future<void> open() async {
    try {
      _customTermsBox ??= await _hive.openBox<Object?>(customTermsBoxName);
      _bookmarksBox ??= await _hive.openBox<Object?>(bookmarksBoxName);
      _masteryBox ??= await _hive.openBox<Object?>(masteryBoxName);
    } on Object catch (error, stackTrace) {
      throw HiveOperationException(
        'The local dictionary boxes could not be opened.',
        operation: 'openBox',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Reads the stored custom terms.
  Future<List<TermModel>> readCustomTerms() async {
    final box = _requireBox(_customTermsBox, 'readCustomTerms');
    try {
      final stored = box.get(_itemsKey);
      return TermModel.listFromStoredJson(stored);
    } on HiveError catch (error, stackTrace) {
      throw HiveOperationException(
        'Custom terms could not be read from local storage.',
        operation: 'readCustomTerms',
        cause: error,
        stackTrace: stackTrace,
      );
    } on FormatException catch (error, stackTrace) {
      throw HiveOperationException(
        error.message,
        operation: 'readCustomTerms',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Appends [term] to the stored custom terms and returns the new list.
  Future<List<TermModel>> appendCustomTerm(TermModel term) async {
    final box = _requireBox(_customTermsBox, 'appendCustomTerm');
    final current = await readCustomTerms();
    final updated = <TermModel>[...current, term.asCustom()];
    try {
      await box.put(
        _itemsKey,
        <Object?>[for (final model in updated) model.toMap()],
      );
      await box.flush();
    } on HiveError catch (error, stackTrace) {
      throw HiveOperationException(
        'The custom word could not be written to local storage.',
        operation: 'appendCustomTerm',
        cause: error,
        stackTrace: stackTrace,
      );
    }
    return List<TermModel>.unmodifiable(updated);
  }

  /// Reads the set of bookmarked term ids.
  Future<Set<String>> readBookmarkedIds() async {
    final box = _requireBox(_bookmarksBox, 'readBookmarkedIds');
    try {
      final ids = <String>{};
      for (final Object? key in box.keys) {
        if (key is String && box.get(key) == true) {
          ids.add(key);
        }
      }
      return ids;
    } on HiveError catch (error, stackTrace) {
      throw HiveOperationException(
        'Bookmarks could not be read from local storage.',
        operation: 'readBookmarkedIds',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Writes or removes the bookmark flag for [termId].
  Future<void> writeBookmark({
    required String termId,
    required bool bookmarked,
  }) async {
    final box = _requireBox(_bookmarksBox, 'writeBookmark');
    try {
      if (bookmarked) {
        await box.put(termId, true);
      } else {
        await box.delete(termId);
      }
      await box.flush();
    } on HiveError catch (error, stackTrace) {
      throw HiveOperationException(
        'The bookmark could not be updated in local storage.',
        operation: 'writeBookmark',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Reads mastery levels keyed by term id. Unknown ids default to 0.
  Future<Map<String, int>> readMasteryLevels() async {
    final box = _requireBox(_masteryBox, 'readMasteryLevels');
    try {
      final levels = <String, int>{};
      for (final Object? key in box.keys) {
        final value = box.get(key);
        if (key is String && value is int && value > 0) {
          levels[key] = value;
        }
      }
      return levels;
    } on HiveError catch (error, stackTrace) {
      throw HiveOperationException(
        'Mastery levels could not be read from local storage.',
        operation: 'readMasteryLevels',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Writes the mastery [level] for [termId]. Level 0 removes the entry.
  Future<void> writeMastery({
    required String termId,
    required int level,
  }) async {
    final box = _requireBox(_masteryBox, 'writeMastery');
    try {
      if (level <= 0) {
        await box.delete(termId);
      } else {
        await box.put(termId, level);
      }
      await box.flush();
    } on HiveError catch (error, stackTrace) {
      throw HiveOperationException(
        'The mastery level could not be updated in local storage.',
        operation: 'writeMastery',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Flushes and closes every open box.
  Future<void> close() async {
    try {
      await _customTermsBox?.close();
      await _bookmarksBox?.close();
      await _masteryBox?.close();
    } on HiveError catch (error, stackTrace) {
      throw HiveOperationException(
        'Local storage could not be closed cleanly.',
        operation: 'close',
        cause: error,
        stackTrace: stackTrace,
      );
    } finally {
      _customTermsBox = null;
      _bookmarksBox = null;
      _masteryBox = null;
    }
  }

  Box<Object?> _requireBox(Box<Object?>? box, String operation) {
    if (box == null) {
      throw HiveOperationException(
        'Local storage was used before it finished opening.',
        operation: operation,
      );
    }
    return box;
  }
}
