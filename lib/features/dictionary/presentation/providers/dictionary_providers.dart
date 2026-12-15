import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart' show Either, Left, Right;
import 'package:netjargon/core/errors/app_failure.dart';
import 'package:netjargon/features/dictionary/domain/entities/dictionary_view.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';
import 'package:netjargon/features/dictionary/domain/entities/term_draft.dart';
import 'package:netjargon/features/dictionary/domain/repositories/term_repository.dart';
import 'package:netjargon/features/dictionary/domain/usecases/add_custom_term.dart';
import 'package:netjargon/features/dictionary/domain/usecases/search_terms.dart';
import 'package:netjargon/features/dictionary/domain/usecases/toggle_bookmark.dart';
import 'package:uuid/uuid.dart';

/// The active [TermRepository].
///
/// Overridden in `main.dart` with the Hive-backed implementation once local
/// storage is ready. Reading it without that override is a programming error.
final termRepositoryProvider = Provider<TermRepository>((ref) {
  throw StateError(
    'termRepositoryProvider must be overridden with a ready TermRepository.',
  );
});

/// Stateless search and ranking use case.
final searchTermsProvider = Provider<SearchTerms>((ref) {
  return const SearchTerms();
});

/// Bookmark toggle bound to the active repository.
final toggleBookmarkProvider = Provider<ToggleBookmark>((ref) {
  return ToggleBookmark(ref.watch(termRepositoryProvider));
});

/// Add-custom-term use case bound to the active repository.
final addCustomTermProvider = Provider<AddCustomTerm>((ref) {
  final repository = ref.watch(termRepositoryProvider);
  return AddCustomTerm(repository, generateId: const Uuid().v4);
});

/// The full dictionary snapshot shown by Explore.
class DictionaryViewState {
  const DictionaryViewState({
    required this.terms,
    required this.categories,
    required this.bookmarkedIds,
    required this.query,
    required this.selectedCategory,
    required this.results,
    required this.wordOfTheDay,
  });

  /// Every term: bundled starter terms followed by custom terms.
  final List<Term> terms;

  /// Distinct category labels in curated order.
  final List<String> categories;

  /// Ids of bookmarked terms.
  final Set<String> bookmarkedIds;

  /// The current normalized search query (empty when not searching).
  final String query;

  /// The active category filter, or `null` for "All".
  final String? selectedCategory;

  /// Terms matching [query] and [selectedCategory], ranked for relevance.
  final List<Term> results;

  /// The featured term for today.
  final Term? wordOfTheDay;

  bool get hasActiveFilters =>
      query.isNotEmpty || selectedCategory != null;

  bool get hasResults => results.isNotEmpty;

  bool get isSearching => query.isNotEmpty;

  /// Total number of terms in the library.
  int get totalCount => terms.length;

  DictionaryViewState copyWith({
    List<Term>? terms,
    List<String>? categories,
    Set<String>? bookmarkedIds,
    String? query,
    String? selectedCategory,
    bool clearCategory = false,
    List<Term>? results,
    Term? wordOfTheDay,
  }) {
    return DictionaryViewState(
      terms: terms ?? this.terms,
      categories: categories ?? this.categories,
      bookmarkedIds: bookmarkedIds ?? this.bookmarkedIds,
      query: query ?? this.query,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      results: results ?? this.results,
      wordOfTheDay: wordOfTheDay ?? this.wordOfTheDay,
    );
  }
}

/// Loads the dictionary and keeps search results, category filters, and
/// bookmark state in sync.
class DictionaryController extends AsyncNotifier<DictionaryViewState> {
  @override
  Future<DictionaryViewState> build() async {
    final repository = ref.watch(termRepositoryProvider);
    final termsResult = await repository.getAllTerms();
    final terms = switch (termsResult) {
      Left(:final value) => throw DictionaryLoadException(value),
      Right(:final value) => value,
    };

    final stateResult = await repository.getUserState();
    final userState = switch (stateResult) {
      Left(:final value) => throw DictionaryLoadException(value),
      Right(:final value) => value,
    };

    return _composeState(
      terms: terms,
      bookmarkedIds: userState.bookmarkedIds,
      query: '',
      selectedCategory: null,
    );
  }

  /// Updates the search query and recomputes results instantly.
  void setQuery(String rawQuery) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData(
      _composeState(
        terms: current.terms,
        bookmarkedIds: current.bookmarkedIds,
        query: rawQuery.trim(),
        selectedCategory: current.selectedCategory,
        wordOfTheDay: current.wordOfTheDay,
      ),
    );
  }

  /// Sets the category filter. Passing `null` clears it.
  void setCategory(String? category) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData(
      _composeState(
        terms: current.terms,
        bookmarkedIds: current.bookmarkedIds,
        query: current.query,
        selectedCategory: category,
        wordOfTheDay: current.wordOfTheDay,
      ),
    );
  }

  /// Clears both the query and the category filter.
  void clearFilters() {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData(
      _composeState(
        terms: current.terms,
        bookmarkedIds: current.bookmarkedIds,
        query: '',
        selectedCategory: null,
        wordOfTheDay: current.wordOfTheDay,
      ),
    );
  }

  /// Toggles the bookmark for [termId], optimistically updating the UI.
  Future<bool> toggleBookmark(String termId) async {
    final current = state.value;
    if (current == null) {
      return false;
    }
    final useCase = ref.read(toggleBookmarkProvider);
    final wasBookmarked = current.bookmarkedIds.contains(termId);
    final optimistic = Set<String>.from(current.bookmarkedIds);
    if (wasBookmarked) {
      optimistic.remove(termId);
    } else {
      optimistic.add(termId);
    }
    state = AsyncData(
      _composeState(
        terms: current.terms,
        bookmarkedIds: optimistic,
        query: current.query,
        selectedCategory: current.selectedCategory,
        wordOfTheDay: current.wordOfTheDay,
      ),
    );

    final result = await useCase.set(termId: termId, bookmarked: !wasBookmarked);
    return result.match((failure) {
      if (ref.mounted) {
        // Roll back the optimistic update.
        state = AsyncData(current);
      }
      return wasBookmarked;
    }, (bookmarked) => bookmarked);
  }

  /// Validates and stores a custom term, then updates the library in place.
  Future<Either<Failure, Term>> addCustomTerm(TermDraft draft) async {
    final useCase = ref.read(addCustomTermProvider);
    final result = await useCase(draft);
    final created = switch (result) {
      Right(:final value) => value,
      Left() => null,
    };
    if (created != null && ref.mounted) {
      final current = state.value;
      if (current != null) {
        state = AsyncData(
          _composeState(
            terms: List<Term>.unmodifiable([...current.terms, created]),
            bookmarkedIds: current.bookmarkedIds,
            query: current.query,
            selectedCategory: current.selectedCategory,
            wordOfTheDay: current.wordOfTheDay,
          ),
        );
      }
    }
    return result;
  }

  DictionaryViewState _composeState({
    required List<Term> terms,
    required Set<String> bookmarkedIds,
    required String query,
    required String? selectedCategory,
    Term? wordOfTheDay,
  }) {
    final search = ref.read(searchTermsProvider);
    final results = search(
      terms: terms,
      query: query,
      category: selectedCategory,
    ).getOrElse((failure) => const <Term>[]);

    final categories = <String>[];
    final seen = <String>{};
    for (final term in terms) {
      final key = TermCategory.normalize(term.category);
      if (seen.add(key)) {
        categories.add(term.category);
      }
    }

    return DictionaryViewState(
      terms: terms,
      categories: categories,
      bookmarkedIds: bookmarkedIds,
      query: query,
      selectedCategory: selectedCategory,
      results: results,
      wordOfTheDay: wordOfTheDay ?? _wordOfTheDayFor(terms),
    );
  }

  /// Picks a stable daily featured term from the bundled set.
  ///
  /// The same day always yields the same term for every user; the rotation
  /// changes at local midnight.
  Term? _wordOfTheDayFor(List<Term> terms) {
    final bundled = [
      for (final term in terms)
        if (!term.isCustom) term,
    ];
    final pool = bundled.isEmpty ? terms : bundled;
    if (pool.isEmpty) {
      return null;
    }
    final now = DateTime.now();
    final dayNumber = DateTime(now.year, now.month, now.day)
            .difference(DateTime(2024))
            .inDays;
    final index = dayNumber.abs() % pool.length;
    return pool[index];
  }
}

/// Thrown inside the provider when a repository call fails, carrying the
/// original [Failure] so the UI can show a precise message.
class DictionaryLoadException implements Exception {
  const DictionaryLoadException(this.failure);

  final Failure failure;

  @override
  String toString() => 'DictionaryLoadException(${failure.message})';
}

/// The dictionary state provider.
final dictionaryControllerProvider =
    AsyncNotifierProvider<DictionaryController, DictionaryViewState>(
  DictionaryController.new,
  retry: (retryCount, error) => null,
);
