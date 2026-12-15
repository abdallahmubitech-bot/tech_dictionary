/// Every user-facing string in NetJargon, grouped by feature.
abstract final class AppStrings {
  /// Product-level strings.
  abstract final class App {
    static const String name = 'NetJargon';
    static const String tagline = 'Networking and tech, in plain English.';
    static const String storageErrorTitle = 'Local storage is unavailable';
    static const String startupFailure =
        'NetJargon could not open its local storage. Please restart the app.';
    static const String retry = 'Try again';
  }

  /// Navigation destinations.
  abstract final class Nav {
    static const String explore = 'Explore';
    static const String learn = 'Learn';
    static const String quiz = 'Quiz';
    static const String saved = 'Saved';
  }

  /// Dictionary (Explore) feature.
  abstract final class Dictionary {
    static const String title = 'Explore';
    static const String greeting = 'Everyday tech, decoded.';
    static const String searchHint = 'Search terms, e.g. DNS or IP address';
    static const String clearSearchTooltip = 'Clear search';
    static const String categoryAll = 'All';
    static const String wordOfTheDay = 'Word of the Day';
    static const String readWord = 'Read more';
    static const String allTerms = 'All terms';
    static const String sectionCategory = '{category} ({count})';
    static const String sectionSearch = 'Results for "{query}" ({count})';
    static const String noResultsTitle = 'No matching terms yet';
    static const String noResultsAllBody =
        'Try a different spelling, or add the word yourself so it is ready next time.';
    static const String noCustomTermsTitle = 'Nothing here yet';
    static const String noCustomTermsBody =
        'Add a word you keep hearing at work or online and it will appear here, even offline.';
    static const String emptySearchTitle = 'Nothing to show';
    static const String emptySearchBody =
        'Search for a term, pick a category, or add your own word.';
    static const String addCustomWord = 'Add custom word';
    static const String clearFilters = 'Clear filters';
    static const String customBadge = 'Custom';
    static const String sheetCloseTooltip = 'Close';
    static const String toggleBookmarkTooltip = 'Save word';
    static const String toggleBookmarkOnTooltip = 'Remove from saved';
    static const String toastSaved = 'Saved to your list';
    static const String toastBookmarkRemoved = 'Removed from saved';
    static const String toastTermAdded = 'Word added to your dictionary';
  }

  /// Term detail sheet strings.
  abstract final class Detail {
    static const String plainEnglish = 'Plain English';
    static const String technical = 'Technical';
    static const String everydayExample = 'In everyday life';
    static const String technicalDefinition = 'Technical definition';
    static const String relatedHeading = 'Related terms';
    static const String relatedHint = 'Tap a term to open it';
  }

  /// Add custom term sheet strings.
  abstract final class AddTerm {
    static const String title = 'Add custom word';
    static const String subtitle =
        'Saved on this device and shown alongside the built-in library.';
    static const String termLabel = 'Word or phrase';
    static const String termHint = 'e.g. Load balancer';
    static const String categoryLabel = 'Category';
    static const String categoryHint = 'e.g. Infrastructure';
    static const String simpleLabel = 'Plain English';
    static const String simpleHelper =
        'Explain it the way you would to a friend, using an everyday analogy.';
    static const String exampleLabel = 'Everyday example';
    static const String exampleHelper =
        'Describe a real situation where someone would meet this idea.';
    static const String technicalLabel = 'Technical definition';
    static const String technicalHelper =
        'The precise definition you would find in documentation or a textbook.';
    static const String submit = 'Add word';
    static const String cancel = 'Cancel';
    static const String closeTooltip = 'Close';
    static const String termRequired = 'Enter the word you want to add.';
    static const String termTooShort = 'Use at least 2 characters.';
    static const String termTooLong = 'Keep the word under 64 characters.';
    static const String categorySuggestionHint = 'Pick an existing category or type a new one.';
    static const String categoryTooLong = 'Keep the category under 32 characters.';
    static const String simpleRequired = 'Add a short plain-English explanation.';
    static const String simpleTooLong = 'Keep it under 600 characters.';
    static const String exampleRequired = 'Add an everyday example.';
    static const String exampleTooLong = 'Keep it under 800 characters.';
    static const String technicalRequired = 'Add the technical definition.';
    static const String technicalTooLong = 'Keep it under 1200 characters.';
    static const String saveFailedBody =
        'Your local storage is not responding. Nothing was changed; please try again.';
  }

  /// Placeholder tabs that arrive in later phases.
  abstract final class Placeholder {
    static const String learnTitle = 'Learn';
    static const String learnBody =
        'Flashcard practice is being prepared for a later phase. Every term you save in Explore will be ready to review here.';
    static const String quizTitle = 'Quiz';
    static const String quizBody =
        'Quick quizzes that turn weak spots into review cards are being prepared for a later phase.';
    static const String savedTitle = 'Saved';
    static const String savedBody =
        'Your bookmarked and custom words will be collected here in a later phase. For now, use the bookmark icon on any term to add it to your list.';
  }

  /// Error screen strings.
  abstract final class Errors {
    static const String notFoundTitle = 'This page wandered off';
    static const String notFoundBody =
        'The screen you were looking for does not exist in NetJargon. Head back to Explore to keep browsing.';
    static const String goHome = 'Go to Explore';
  }

  /// Accessibility labels.
  abstract final class A11y {
    static const String openWordOfTheDay = 'Word of the Day. Open the full entry.';
    static const String loadingDictionary = 'Loading dictionary';
    static const String categoryFilters = 'Category filters';
  }
}
