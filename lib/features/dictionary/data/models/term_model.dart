import 'package:netjargon/features/dictionary/domain/entities/term.dart';

/// Data-layer representation of a term and its mapping to and from JSON-like
/// maps.
///
/// Decoding is entirely defensive: every field is type-checked, missing or
/// malformed fields raise a descriptive [FormatException] that the data
/// sources convert into a `ParseFailure`, and no `dynamic` is ever leaked to
/// callers.
class TermModel {
  const TermModel({
    required this.id,
    required this.term,
    required this.category,
    required this.simpleExplanation,
    required this.everydayExample,
    required this.technicalDefinition,
    required this.related,
    required this.isCustom,
  });

  static const String _keyId = 'id';
  static const String _keyTerm = 'term';
  static const String _keyCategory = 'category';
  static const String _keySimple = 'simpleExplanation';
  static const String _keyExample = 'everydayExample';
  static const String _keyTechnical = 'technicalDefinition';
  static const String _keyRelated = 'related';
  static const String _keyIsCustom = 'isCustom';

  final String id;
  final String term;
  final String category;
  final String simpleExplanation;
  final String everydayExample;
  final String technicalDefinition;
  final List<String> related;
  final bool isCustom;

  /// Converts a domain [Term] into its storable model form.
  factory TermModel.fromEntity(Term entity) {
    return TermModel(
      id: entity.id,
      term: entity.term,
      category: entity.category,
      simpleExplanation: entity.simpleExplanation,
      everydayExample: entity.everydayExample,
      technicalDefinition: entity.technicalDefinition,
      related: List<String>.unmodifiable(entity.related),
      isCustom: entity.isCustom,
    );
  }

  /// Decodes a single term map, throwing [FormatException] with a precise
  /// message when any field is missing or of the wrong type.
  factory TermModel.fromMap(Object? raw) {
    if (raw is! Map<Object?, Object?>) {
      throw const FormatException('A term entry must be a JSON object.');
    }
    return TermModel(
      id: _requireString(raw, _keyId),
      term: _requireString(raw, _keyTerm),
      category: _requireString(raw, _keyCategory),
      simpleExplanation: _requireString(raw, _keySimple),
      everydayExample: _requireString(raw, _keyExample),
      technicalDefinition: _requireString(raw, _keyTechnical),
      related: _readStringList(raw, _keyRelated),
      isCustom: _readBool(raw, _keyIsCustom, fallback: false),
    );
  }

  /// Serializes this model to a JSON-compatible map.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      _keyId: id,
      _keyTerm: term,
      _keyCategory: category,
      _keySimple: simpleExplanation,
      _keyExample: everydayExample,
      _keyTechnical: technicalDefinition,
      _keyRelated: related,
      _keyIsCustom: isCustom,
    };
  }

  /// Converts this model into a domain [Term].
  Term toEntity() {
    return Term(
      id: id,
      term: term,
      category: category,
      simpleExplanation: simpleExplanation,
      everydayExample: everydayExample,
      technicalDefinition: technicalDefinition,
      related: List<String>.unmodifiable(related),
      isCustom: isCustom,
    );
  }

  /// Returns a copy marked as custom, used when persisting user words.
  TermModel asCustom() => _copyWithCustom(isCustom: true);

  /// Returns a copy marked as bundled, used for starter dictionary entries.
  TermModel asBundled() => _copyWithCustom(isCustom: false);

  TermModel _copyWithCustom({required bool isCustom}) {
    return TermModel(
      id: id,
      term: term,
      category: category,
      simpleExplanation: simpleExplanation,
      everydayExample: everydayExample,
      technicalDefinition: technicalDefinition,
      related: related,
      isCustom: isCustom,
    );
  }

  static String _requireString(Map<Object?, Object?> map, String key) {
    final value = map[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Field "$key" must be a non-empty string.');
    }
    return value.trim();
  }

  static List<String> _readStringList(Map<Object?, Object?> map, String key) {
    final value = map[key];
    if (value == null) {
      return const <String>[];
    }
    if (value is! List<Object?>) {
      throw FormatException('Field "$key" must be a list of strings.');
    }
    final result = <String>[];
    for (final item in value) {
      if (item is! String) {
        throw FormatException('Field "$key" must contain only strings.');
      }
      final trimmed = item.trim();
      if (trimmed.isNotEmpty) {
        result.add(trimmed);
      }
    }
    return List<String>.unmodifiable(result);
  }

  static bool _readBool(
    Map<Object?, Object?> map,
    String key, {
    required bool fallback,
  }) {
    final value = map[key];
    if (value == null) {
      return fallback;
    }
    if (value is! bool) {
      throw FormatException('Field "$key" must be a boolean.');
    }
    return value;
  }

  /// Decodes the payload of `assets/data/terms.json`.
  ///
  /// Throws [FormatException] when the root is not an object with a `terms`
  /// list, or when any entry is malformed.
  static List<TermModel> listFromBundledJson(Object? decoded) {
    if (decoded is! Map<Object?, Object?>) {
      throw const FormatException('The bundled dictionary must be a JSON object.');
    }
    final terms = decoded['terms'];
    if (terms is! List<Object?>) {
      throw const FormatException('The bundled dictionary must contain a "terms" list.');
    }
    final models = <TermModel>[];
    for (var i = 0; i < terms.length; i++) {
      try {
        models.add(TermModel.fromMap(terms[i]));
      } on FormatException catch (error) {
        throw FormatException('Term at index $i is invalid: ${error.message}');
      }
    }
    return List<TermModel>.unmodifiable(models);
  }

  /// Decodes the stored list inside the custom-terms Hive box.
  static List<TermModel> listFromStoredJson(Object? decoded) {
    if (decoded == null) {
      return const <TermModel>[];
    }
    if (decoded is! List<Object?>) {
      throw const FormatException('Custom terms storage must be a list.');
    }
    final models = <TermModel>[];
    for (var i = 0; i < decoded.length; i++) {
      try {
        models.add(TermModel.fromMap(decoded[i]).asCustom());
      } on FormatException catch (error) {
        throw FormatException(
          'Stored custom term at index $i is invalid: ${error.message}',
        );
      }
    }
    return List<TermModel>.unmodifiable(models);
  }
}
