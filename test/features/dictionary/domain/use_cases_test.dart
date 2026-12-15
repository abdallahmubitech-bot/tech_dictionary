import 'package:flutter_test/flutter_test.dart';
import 'package:netjargon/core/errors/app_failure.dart';
import 'package:netjargon/core/errors/either.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';
import 'package:netjargon/features/dictionary/domain/entities/term_draft.dart';
import 'package:netjargon/features/dictionary/domain/usecases/add_custom_term.dart';
import 'package:netjargon/features/dictionary/domain/usecases/toggle_bookmark.dart';

import '../../../helpers/in_memory_term_repository.dart';

void main() {
  const dns = Term(
    id: 'term-dns',
    term: 'DNS',
    category: 'Web & Names',
    simpleExplanation: 'The internet phone book.',
    everydayExample: 'Typing a domain name into a browser.',
    technicalDefinition: 'A distributed naming system.',
  );

  group('ToggleBookmark', () {
    test('flips an unbookmarked term on and persists the change', () async {
      final repository = InMemoryTermRepository(bundled: const <Term>[dns]);
      final useCase = ToggleBookmark(repository);

      final first = await useCase('term-dns');
      expect(_bool(first), isTrue);
      final state = await repository.getUserState();
      expect(
        state.match((_) => false, (value) => value.isBookmarked('term-dns')),
        isTrue,
      );

      final second = await useCase('term-dns');
      expect(_bool(second), isFalse);
    });

    test('rejects an empty term id with a ValidationFailure', () async {
      final useCase = ToggleBookmark(InMemoryTermRepository());
      final result = await useCase('  ');
      _expectFailure<ValidationFailure>(result);
    });
  });

  group('AddCustomTerm', () {
    AddCustomTerm buildUseCase(InMemoryTermRepository repository) {
      var counter = 0;
      return AddCustomTerm(
        repository,
        generateId: () {
          counter += 1;
          return 'custom-$counter';
        },
      );
    }

    const validDraft = TermDraft(
      term: 'Load Balancer',
      category: 'Infrastructure',
      simpleExplanation: 'A traffic officer that spreads requests over several servers.',
      everydayExample: 'A supermarket opening more tills when the queue grows.',
      technicalDefinition: 'A component that distributes network traffic across servers.',
    );

    test('validates and stores a well-formed draft', () async {
      final repository = InMemoryTermRepository();
      final useCase = buildUseCase(repository);

      final result = await useCase(validDraft);
      final created = _term(result);

      expect(created.id, 'custom-1');
      expect(created.term, 'Load Balancer');
      expect(created.isCustom, isTrue);
      expect(repository.addCallCount, 1);
    });

    test('assigns the default category when none is supplied', () async {
      final repository = InMemoryTermRepository();
      final useCase = buildUseCase(repository);

      final result = await useCase(
        const TermDraft(
          term: 'Latency Spike',
          category: '   ',
          simpleExplanation: 'A sudden delay in a connection.',
          everydayExample: 'A video call freezing for a moment.',
          technicalDefinition: 'A temporary increase in round-trip time.',
        ),
      );
      final created = _term(result);
      expect(created.category, AddCustomTerm.defaultCategoryName);
    });

    test('rejects a duplicate word ignoring case and spacing', () async {
      final repository = InMemoryTermRepository(bundled: const <Term>[dns]);
      final useCase = buildUseCase(repository);

      final result = await useCase(
        const TermDraft(
          term: '  dns ',
          category: 'Web & Names',
          simpleExplanation: 'Short explanation.',
          everydayExample: 'Short example.',
          technicalDefinition: 'Short definition.',
        ),
      );
      _expectFailure<DuplicateTermFailure>(result);
      expect(repository.addCallCount, 0);
    });

    test('rejects a blank word and blank explanations', () async {
      final useCase = buildUseCase(InMemoryTermRepository());

      final blankWord = await useCase(
        const TermDraft(
          term: ' ',
          category: '',
          simpleExplanation: 'a',
          everydayExample: 'b',
          technicalDefinition: 'c',
        ),
      );
      _expectFailure<ValidationFailure>(blankWord);

      final blankExplanation = await useCase(
        const TermDraft(
          term: 'Gateway',
          category: '',
          simpleExplanation: ' ',
          everydayExample: 'b',
          technicalDefinition: 'c',
        ),
      );
      final validation = _failureOf<ValidationFailure>(blankExplanation);
      expect(validation.field, 'simpleExplanation');
    });

    test('propagates a repository failure from the write', () async {
      final repository = InMemoryTermRepository()
        ..failureOnWrite = const StorageFailure(
          'disk full',
          operation: 'appendCustomTerm',
        );
      final useCase = buildUseCase(repository);
      final result = await useCase(validDraft);
      _expectFailure<StorageFailure>(result);
    });
  });

  test('ToggleBookmark.set writes an explicit value', () async {
    final repository = InMemoryTermRepository(bundled: const <Term>[dns]);
    final useCase = ToggleBookmark(repository);
    final result = await useCase.set(termId: 'term-dns', bookmarked: true);
    expect(_bool(result), isTrue);
  });
}

bool _bool(Either<Failure, bool> result) {
  return result.match((_) => false, (value) => value);
}

Term _term(Either<Failure, Term> result) {
  return result.match((failure) => fail('Unexpected $failure'), (t) => t);
}

T _failureOf<T extends Failure>(Either<Failure, Object?> result) {
  return result.match(
    (failure) {
      expect(failure, isA<T>());
      return failure as T;
    },
    (_) => fail('Expected an error result, got a success result.'),
  );
}

void _expectFailure<T extends Failure>(Either<Failure, Object?> result) {
  _failureOf<T>(result);
}
