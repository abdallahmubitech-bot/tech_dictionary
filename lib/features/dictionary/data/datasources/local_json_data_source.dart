import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:netjargon/core/constants/app_assets.dart';
import 'package:netjargon/core/errors/app_exception.dart';
import 'package:netjargon/features/dictionary/data/models/term_model.dart';

/// Reads the bundled starter dictionary that ships inside the app.
///
/// The JSON file is loaded once and cached for the lifetime of the instance,
/// so subsequent calls are synchronous in practice. Every failure is raised
/// as an [AppException] subclass for the repository to translate.
class LocalJsonDataSource {
  LocalJsonDataSource({
    Future<String> Function(String key)? assetLoader,
    String assetPath = AppAssets.bundledTerms,
  })  : _assetLoader = assetLoader ?? rootBundle.loadString,
        _assetPath = assetPath;

  final Future<String> Function(String key) _assetLoader;
  final String _assetPath;

  List<TermModel>? _cache;

  /// Returns the decoded starter terms, loading and caching them on first use.
  Future<List<TermModel>> loadBundledTerms() async {
    final cached = _cache;
    if (cached != null) {
      return cached;
    }

    final String raw;
    try {
      raw = await _assetLoader(_assetPath);
    } on Object catch (error, stackTrace) {
      throw AssetLoadException(
        'The bundled dictionary could not be read.',
        assetPath: _assetPath,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (error, stackTrace) {
      throw JsonDecodeException(
        'The bundled dictionary is not valid JSON: ${error.message}',
        source: _assetPath,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    try {
      final models = TermModel.listFromBundledJson(decoded);
      _cache = models;
      return models;
    } on FormatException catch (error, stackTrace) {
      throw JsonDecodeException(
        error.message,
        source: _assetPath,
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }
}
