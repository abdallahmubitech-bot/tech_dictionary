/// A single dictionary entry, expressed in pure business terms.
///
/// The domain layer has no Flutter or package imports (with the exception of
/// `fpdart` inside use cases), so this class carries its own structural
/// equality instead of relying on code generation.
class Term {
  /// Creates a term. Every text field is trimmed by the data layer before it
  /// reaches this constructor.
  const Term({
    required this.id,
    required this.term,
    required this.category,
    required this.simpleExplanation,
    required this.everydayExample,
    required this.technicalDefinition,
    this.related = const <String>[],
    this.isCustom = false,
  });

  /// Stable unique identifier, e.g. `term-dns`.
  final String id;

  /// The word or phrase being explained, e.g. `DNS`.
  final String term;

  /// Grouping label shown in category filters, e.g. `Web & Names`.
  final String category;

  /// One to two sentences in plain English, usually with an everyday analogy.
  /// This is the default view in the term detail sheet.
  final String simpleExplanation;

  /// A concrete scenario from daily life that makes the concept tangible.
  final String everydayExample;

  /// The formal definition as it would appear in documentation.
  final String technicalDefinition;

  /// Identifiers of terms that are conceptually close to this one.
  final List<String> related;

  /// Whether the term was added by the user and stored on this device.
  final bool isCustom;

  /// First letter of [term], uppercase, for the index rail on Explore.
  String get initial {
    final trimmed = term.trim();
    if (trimmed.isEmpty) {
      return '#';
    }
    return trimmed.substring(0, 1).toUpperCase();
  }

  /// Returns a copy with selected fields replaced.
  Term copyWith({
    String? id,
    String? term,
    String? category,
    String? simpleExplanation,
    String? everydayExample,
    String? technicalDefinition,
    List<String>? related,
    bool? isCustom,
  }) {
    return Term(
      id: id ?? this.id,
      term: term ?? this.term,
      category: category ?? this.category,
      simpleExplanation: simpleExplanation ?? this.simpleExplanation,
      everydayExample: everydayExample ?? this.everydayExample,
      technicalDefinition: technicalDefinition ?? this.technicalDefinition,
      related: related ?? this.related,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Term &&
        other.id == id &&
        other.term == term &&
        other.category == category &&
        other.simpleExplanation == simpleExplanation &&
        other.everydayExample == everydayExample &&
        other.technicalDefinition == technicalDefinition &&
        _sameList(other.related, related) &&
        other.isCustom == isCustom;
  }

  @override
  int get hashCode => Object.hash(
    id,
    term,
    category,
    simpleExplanation,
    everydayExample,
    technicalDefinition,
    Object.hashAll(related),
    isCustom,
  );

  @override
  String toString() => 'Term(id: $id, term: $term, category: $category)';

  static bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }
}
