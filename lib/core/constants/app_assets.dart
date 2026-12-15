/// Paths of assets that are shipped inside the application bundle.
abstract final class AppAssets {
  /// Bundled starter dictionary used on first launch and as a fallback.
  static const String bundledTerms = 'assets/data/terms.json';

  /// Font family used for headings.
  static const String headingFontFamily = 'PlusJakartaSans';

  /// Font family used for body text.
  static const String bodyFontFamily = 'Inter';

  /// Font family used for badges, tags, and code-like labels.
  static const String monoFontFamily = 'JetBrainsMono';

  /// Font catalogue used when fonts cannot be resolved dynamically.
  static const Map<String, List<String>> bundledFonts = <String, List<String>>{
    headingFontFamily: <String>[
      'assets/fonts/PlusJakartaSans-SemiBold.ttf',
      'assets/fonts/PlusJakartaSans-Bold.ttf',
      'assets/fonts/PlusJakartaSans-ExtraBold.ttf',
    ],
    bodyFontFamily: <String>[
      'assets/fonts/Inter-Regular.ttf',
      'assets/fonts/Inter-Medium.ttf',
      'assets/fonts/Inter-SemiBold.ttf',
    ],
    monoFontFamily: <String>[
      'assets/fonts/JetBrainsMono-Medium.ttf',
      'assets/fonts/JetBrainsMono-Bold.ttf',
    ],
  };
}
