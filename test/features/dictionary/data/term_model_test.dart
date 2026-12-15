import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:netjargon/features/dictionary/data/models/term_model.dart';

void main() {
  const validMap = <String, Object?>{
    'id': 'term-dns',
    'term': 'DNS',
    'category': 'Web & Names',
    'simpleExplanation': 'The internet phone book.',
    'everydayExample': 'Typing a domain name into a browser.',
    'technicalDefinition': 'A distributed naming system.',
    'related': <String>['term-domain-name', 'term-ip-address'],
    'isCustom': false,
  };

  test('round-trips a valid map through toMap and fromMap', () {
    final model = TermModel.fromMap(validMap);
    expect(model.id, 'term-dns');
    expect(model.term, 'DNS');
    expect(model.related, <String>['term-domain-name', 'term-ip-address']);
    expect(model.isCustom, isFalse);

    final roundTripped = TermModel.fromMap(model.toMap());
    expect(roundTripped.toEntity(), model.toEntity());
  });

  test('defaults related to an empty list and isCustom to false', () {
    final model = TermModel.fromMap(<String, Object?>{
      'id': 'term-x',
      'term': 'X',
      'category': 'Misc',
      'simpleExplanation': 'a',
      'everydayExample': 'b',
      'technicalDefinition': 'c',
    });
    expect(model.related, isEmpty);
    expect(model.isCustom, isFalse);
  });

  test('throws a descriptive FormatException for a missing field', () {
    final broken = Map<String, Object?>.from(validMap)..remove('term');
    expect(
      () => TermModel.fromMap(broken),
      throwsA(
        isA<FormatException>().having(
          (FormatException error) => error.message,
          'message',
          contains('"term"'),
        ),
      ),
    );
  });

  test('rejects a non-list related field and non-string entries', () {
    final broken = Map<String, Object?>.from(validMap)..['related'] = 'nope';
    expect(() => TermModel.fromMap(broken), throwsFormatException);

    final mixed = Map<String, Object?>.from(validMap)
      ..['related'] = <Object?>['term-a', 7];
    expect(() => TermModel.fromMap(mixed), throwsFormatException);
  });

  test('decodes the bundled terms payload', () {
    final decoded = jsonDecode(
      '{"version":1,"terms":[${jsonEncode(validMap)}]}',
    );
    final models = TermModel.listFromBundledJson(decoded);
    expect(models, hasLength(1));
    expect(models.single.id, 'term-dns');
  });

  test('rejects a bundled payload without a terms list', () {
    expect(
      () => TermModel.listFromBundledJson(<String, Object?>{'version': 1}),
      throwsFormatException,
    );
    expect(() => TermModel.listFromBundledJson('nope'), throwsFormatException);
  });

  test('treats null storage as an empty custom list', () {
    expect(TermModel.listFromStoredJson(null), isEmpty);
    expect(() => TermModel.listFromStoredJson('nope'), throwsFormatException);
  });
}
