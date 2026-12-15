import 'package:fpdart/fpdart.dart' show Either, Right;
import 'package:netjargon/core/errors/app_failure.dart';
import 'package:netjargon/features/dictionary/domain/entities/dictionary_view.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';

/// Filters and ranks dictionary terms for the Explore screen.
///
/// Matching is instant and local: it lowercases the query, splits it into
/// tokens, and requires every token to appear somewhere in the term, its
/// category, or its explanations. Results are ranked so that exact and prefix
/// matches on the term name come first.
///
/// The work is pure and cannot fail, so the returned `Either` is always a
/// `Right`; the signature stays uniform with the other use cases so callers
/// can compose it with repository results.
class SearchTerms {
  /// Creates the use case. It is stateless and safe to share.
  const SearchTerms();

  /// Runs the search over [terms] with an optional [query] and [category].
  Either<Failure, List<Term>> call({
    required List<Term> terms,
    String query = '',
    String? category,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final normalizedCategory = category == null
        ? null
        : TermCategory.normalize(category);

    final filtered = <Term>[];
    for (final term in terms) {
      final matchesCategory = normalizedCategory == null ||
          TermCategory.normalize(term.category) == normalizedCategory;
      if (matchesCategory && _matchesQuery(term, normalizedQuery)) {
        filtered.add(term);
      }
    }

    if (normalizedQuery.isEmpty) {
      return Right(filtered);
    }

    return Right(_rank(filtered, normalizedQuery));
  }

  bool _matchesQuery(Term term, String normalizedQuery) {
    if (normalizedQuery.isEmpty) {
      return true;
    }
    final tokens = normalizedQuery.split(RegExp(r'\s+'));
    final haystack = '${term.term} ${term.category} '
            '${term.simpleExplanation} ${term.technicalDefinition} '
            '${term.everydayExample}'
        .toLowerCase();
    for (final token in tokens) {
      if (!haystack.contains(token)) {
        return false;
      }
    }
    return true;
  }

  List<Term> _rank(List<Term> terms, String normalizedQuery) {
    final scored = <({Term term, int score, int order})>[];
    for (var i = 0; i < terms.length; i++) {
      final term = terms[i];
      final name = term.term.toLowerCase();
      final int score;
      if (name == normalizedQuery) {
        score = 0;
      } else if (name.startsWith(normalizedQuery)) {
        score = 1;
      } else if (name.contains(normalizedQuery)) {
        score = 2;
      } else if (term.category.toLowerCase().contains(normalizedQuery)) {
        score = 3;
      } else {
        score = 4;
      }
      scored.add((term: term, score: score, order: i));
    }
    scored.sort((a, b) {
      final byScore = a.score.compareTo(b.score);
      if (byScore != 0) {
        return byScore;
      }
      return a.order.compareTo(b.order);
    });
    return [for (final entry in scored) entry.term];
  }
}
