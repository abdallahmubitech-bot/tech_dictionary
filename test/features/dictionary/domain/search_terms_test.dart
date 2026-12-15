import 'package:flutter_test/flutter_test.dart';
import 'package:netjargon/core/errors/app_failure.dart';
import 'package:netjargon/core/errors/either.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';
import 'package:netjargon/features/dictionary/domain/usecases/search_terms.dart';

void main() {
  const dns = Term(
    id: 'term-dns',
    term: 'DNS',
    category: 'Web & Names',
    simpleExplanation: 'The internet phone book.',
    everydayExample: 'Typing a domain name into a browser.',
    technicalDefinition: 'A distributed naming system.',
  );
  const router = Term(
    id: 'term-router',
    term: 'Router',
    category: 'Connectivity',
    simpleExplanation: 'The traffic controller of a network.',
    everydayExample: 'Streaming on several devices at home.',
    technicalDefinition: 'Forwards packets between networks.',
  );
  const ip = Term(
    id: 'term-ip',
    term: 'IP Address',
    category: 'Addressing',
    simpleExplanation: 'The postal address of a device.',
    everydayExample: 'A phone getting an address from Wi-Fi.',
    technicalDefinition: 'A numeric network identifier.',
  );

  const terms = <Term>[dns, router, ip];
  const search = SearchTerms();

  test('returns every term in order when query and category are empty', () {
    final result = _terms(search(terms: terms));
    expect(result, <Term>[dns, router, ip]);
  });

  test('ranks exact and prefix matches on the term name first', () {
    final result = _terms(search(terms: terms, query: 'ip'));
    expect(result.first, ip);
  });

  test('matches tokens across name and explanation', () {
    final result = _terms(search(terms: terms, query: 'traffic controller'));
    expect(result, <Term>[router]);
  });

  test('filters by category case-insensitively', () {
    final result = _terms(
      search(terms: terms, query: '', category: 'connectivity'),
    );
    expect(result, <Term>[router]);
  });

  test('returns an empty list for a query with no matches', () {
    final result = _terms(search(terms: terms, query: 'quantum'));
    expect(result, isEmpty);
  });
}

List<Term> _terms(Either<Failure, List<Term>> result) {
  return result.match(
    (failure) => fail('Unexpected failure: $failure'),
    (value) => value,
  );
}
