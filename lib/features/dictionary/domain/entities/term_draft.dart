/// Raw, unvalidated input for a user-created term.
///
/// The form collects these strings and hands them to the `AddCustomTerm`
/// use case, which enforces every rule and produces a valid `Term`.
class TermDraft {
  /// Creates a draft from the text fields of the Add Custom Word form.
  const TermDraft({
    required this.term,
    required this.category,
    required this.simpleExplanation,
    required this.everydayExample,
    required this.technicalDefinition,
  });

  /// Word or phrase the user wants to define.
  final String term;

  /// Optional category; empty means "let the use case assign a default".
  final String category;

  /// Plain-English explanation.
  final String simpleExplanation;

  /// Everyday example.
  final String everydayExample;

  /// Technical definition.
  final String technicalDefinition;
}
