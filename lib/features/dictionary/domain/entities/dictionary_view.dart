/// A normalized category name used for filter pills.
///
/// Extends `String`-style equality with a case-insensitive match so that
/// "Security" chosen from the pills and "security" typed into the custom
/// term form refer to the same category without extra bookkeeping.
class TermCategory {
  /// Wraps a display label.
  const TermCategory(this.label);

  /// Display label exactly as it should appear on a pill.
  final String label;

  /// Comparison key: lowercase, trimmed, single-spaced.
  String get key => normalize(label);

  /// Normalizes an arbitrary category string into its comparison key.
  static String normalize(String raw) {
    return raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  @override
  bool operator ==(Object other) {
    return other is TermCategory && other.key == key;
  }

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => label;
}

/// A snapshot of the user's personal dictionary state.
///
/// Bookmarks and mastery are stored separately from term content so reading
/// progress never rewrites the bundled definitions.
class DictionaryUserState {
  /// Creates a user-state snapshot.
  const DictionaryUserState({
    this.bookmarkedIds = const <String>{},
    this.masteryByTermId = const <String, int>{},
  });

  /// Identifiers of terms the user bookmarked.
  final Set<String> bookmarkedIds;

  /// Mastery level per term id (0 = new, 1 = learning, 2 = mastered).
  final Map<String, int> masteryByTermId;

  /// Returns a copy with selected fields replaced.
  DictionaryUserState copyWith({
    Set<String>? bookmarkedIds,
    Map<String, int>? masteryByTermId,
  }) {
    return DictionaryUserState(
      bookmarkedIds: bookmarkedIds ?? this.bookmarkedIds,
      masteryByTermId: masteryByTermId ?? this.masteryByTermId,
    );
  }

  /// Whether [termId] is bookmarked.
  bool isBookmarked(String termId) => bookmarkedIds.contains(termId);

  /// Mastery level for [termId], defaulting to 0.
  int masteryOf(String termId) => masteryByTermId[termId] ?? 0;
}
