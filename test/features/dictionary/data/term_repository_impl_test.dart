import 'package:flutter_test/flutter_test.dart';
import 'package:netjargon/core/errors/app_failure.dart';
import 'package:netjargon/core/errors/either.dart';
import 'package:netjargon/features/dictionary/data/datasources/hive_term_data_source.dart';
import 'package:netjargon/features/dictionary/data/datasources/local_json_data_source.dart';
import 'package:netjargon/features/dictionary/data/models/term_model.dart';
import 'package:netjargon/features/dictionary/data/repositories/term_repository_impl.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';

import '../../../helpers/in_memory_term_repository.dart';

/// A subclass of [HiveTermDataSource] whose storage lives in memory, so the
/// merge behaviour of [TermRepositoryImpl] can be tested without disk I/O.
class _MemoryHiveTermDataSource extends HiveTermDataSource {
  final List<Term> customTerms = <Term>[];
  final Set<String> bookmarkedIds = <String>{};
  final Map<String, int> masteryLevels = <String, int>{};

  @override
  Future<void> open() async {}

  @override
  Future<List<TermModel>> readCustomTerms() async {
    return <TermModel>[
      for (final term in customTerms) TermModel.fromEntity(term).asCustom(),
    ];
  }

  @override
  Future<List<TermModel>> appendCustomTerm(TermModel term) async {
    customTerms.add(term.toEntity());
    return readCustomTerms();
  }

  @override
  Future<Set<String>> readBookmarkedIds() async {
    return Set<String>.from(bookmarkedIds);
  }

  @override
  Future<void> writeBookmark({
    required String termId,
    required bool bookmarked,
  }) async {
    if (bookmarked) {
      bookmarkedIds.add(termId);
    } else {
      bookmarkedIds.remove(termId);
    }
  }

  @override
  Future<Map<String, int>> readMasteryLevels() async {
    return Map<String, int>.from(masteryLevels);
  }

  @override
  Future<void> writeMastery({
    required String termId,
    required int level,
  }) async {
    masteryLevels[termId] = level;
  }
}

void main() {
  const dns = Term(
    id: 'term-dns',
    term: 'DNS',
    category: 'Web & Names',
    simpleExplanation: 'The internet phone book.',
    everydayExample: 'Typing a domain name into a browser.',
    technicalDefinition: 'A distributed naming system.',
    related: <String>['term-domain-name'],
  );
  const router = Term(
    id: 'term-router',
    term: 'Router',
    category: 'Connectivity',
    simpleExplanation: 'The traffic controller.',
    everydayExample: 'Streaming at home.',
    technicalDefinition: 'Forwards packets.',
  );

  LocalJsonDataSource bundledSource() {
    return LocalJsonDataSource(
      assetLoader: (_) async => '{"version":1,"terms":['
          '{"id":"term-dns","term":"DNS","category":"Web & Names",'
          '"simpleExplanation":"The internet phone book.",'
          '"everydayExample":"Typing a domain name into a browser.",'
          '"technicalDefinition":"A distributed naming system.",'
          '"related":["term-domain-name"]},'
          '{"id":"term-router","term":"Router","category":"Connectivity",'
          '"simpleExplanation":"The traffic controller.",'
          '"everydayExample":"Streaming at home.",'
          '"technicalDefinition":"Forwards packets.",'
          '"related":[]}'
          ']}',
    );
  }

  test('merges bundled starter terms with stored custom terms', () async {
    final hive = _MemoryHiveTermDataSource();
    final repository = TermRepositoryImpl(
      bundledSource: bundledSource(),
      hiveSource: hive,
    );

    final initial = await repository.getAllTerms();
    final bundledTerms = initial.getOrElse(
      (failure) => fail('Unexpected $failure'),
    );
    expect(bundledTerms.map((term) => term.id), <String>[
      'term-dns',
      'term-router',
    ]);
    expect(bundledTerms.every((term) => term.isCustom), isFalse);

    const custom = Term(
      id: 'custom-1',
      term: 'Load Balancer',
      category: 'Infrastructure',
      simpleExplanation: 'Spreads requests over several servers.',
      everydayExample: 'More tills opening at a supermarket.',
      technicalDefinition: 'Distributes traffic across servers.',
      isCustom: true,
    );
    final added = await repository.addCustomTerm(custom);
    expect(
      added.getOrElse((failure) => fail('Unexpected $failure')).id,
      'custom-1',
    );

    final merged = await repository.getAllTerms();
    final mergedTerms = merged.getOrElse(
      (failure) => fail('Unexpected $failure'),
    );
    expect(mergedTerms.map((term) => term.id), <String>[
      'term-dns',
      'term-router',
      'custom-1',
    ]);
    expect(mergedTerms.last.isCustom, isTrue);
  });

  test('persists bookmarks and mastery through the data source', () async {
    final hive = _MemoryHiveTermDataSource();
    final repository = TermRepositoryImpl(
      bundledSource: bundledSource(),
      hiveSource: hive,
    );

    await repository.setBookmarked(termId: 'term-dns', bookmarked: true);
    await repository.setMastery(termId: 'term-dns', level: 2);

    final state = await repository.getUserState();
    final userState = state.getOrElse((failure) => fail('Unexpected $failure'));
    expect(userState.isBookmarked('term-dns'), isTrue);
    expect(userState.masteryOf('term-dns'), 2);
    expect(userState.masteryOf('term-router'), 0);
  });

  test('rejects an out-of-range mastery level', () async {
    final repository = TermRepositoryImpl(
      bundledSource: bundledSource(),
      hiveSource: _MemoryHiveTermDataSource(),
    );
    final result = await repository.setMastery(termId: 'term-dns', level: 5);
    _expectFailure<ValidationFailure>(result);
  });

  test('maps a broken bundled asset into an AssetFailure', () async {
    final repository = TermRepositoryImpl(
      bundledSource: LocalJsonDataSource(
        assetLoader: (_) async => throw StateError('missing asset'),
      ),
      hiveSource: _MemoryHiveTermDataSource(),
    );
    final result = await repository.getAllTerms();
    _expectFailure<AssetFailure>(result);
  });

  test('maps malformed bundled JSON into a ParseFailure', () async {
    final repository = TermRepositoryImpl(
      bundledSource: LocalJsonDataSource(assetLoader: (_) async => 'not json'),
      hiveSource: _MemoryHiveTermDataSource(),
    );
    final result = await repository.getAllTerms();
    _expectFailure<ParseFailure>(result);
  });

  test('InMemoryTermRepository exposes bundled terms and failures', () async {
    final repository = InMemoryTermRepository(bundled: const <Term>[dns]);
    final repositoryWithTwo = InMemoryTermRepository(
      bundled: const <Term>[dns, router],
    );
    final result = await repositoryWithTwo.getAllTerms();
    expect(result.match((_) => 0, (terms) => terms.length), 2);

    repository.failureOnRead = const StorageFailure('boom', operation: 'open');
    final failed = await repository.getAllTerms();
    _expectFailure<StorageFailure>(failed);
  });

  test('getCustomTerms only returns stored custom entries', () async {
    final hive = _MemoryHiveTermDataSource();
    final repository = TermRepositoryImpl(
      bundledSource: bundledSource(),
      hiveSource: hive,
    );
    await repository.addCustomTerm(
      const Term(
        id: 'custom-9',
        term: 'Latency',
        category: 'Connectivity',
        simpleExplanation: 'Delay before data arrives.',
        everydayExample: 'A laggy video call.',
        technicalDefinition: 'Time for a packet to travel.',
        isCustom: true,
      ),
    );
    final custom = await repository.getCustomTerms();
    final list = custom.getOrElse((failure) => fail('Unexpected $failure'));
    expect(list.map((term) => term.id), <String>['custom-9']);
  });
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
