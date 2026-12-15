# NetJargon

An offline-first dictionary and micro-learning app that explains networking
and internet jargon in plain English.

Built with Flutter (Material 3 via `material_ui`), Riverpod 3, go_router,
fpdart and Hive CE. The app is fully usable without a network connection:
the starter dictionary ships as a bundled asset, and everything a user adds
(custom words, bookmarks, mastery levels) lives on the device.

## What works today

Phase 1 and Phase 2 are implemented around the **Explore** tab:

- **Starter dictionary** — 20 curated networking terms in
  `assets/data/terms.json` across five categories (Addressing, Connectivity,
  Infrastructure, Security, Web & Names). Each term has a plain-English
  explanation, an everyday example and a technical definition.
- **Search and ranking** — instant, token-based search over names,
  categories and explanations, with exact/prefix matches ranked first.
- **Category filters** — morphing pills with counts; combinable with search.
- **Word of the Day** — a stable daily featured term shown when no filters
  are active.
- **Term detail sheet** — a modal sheet with a Plain English / Technical
  segmented toggle, the everyday example and tappable related terms.
- **Saved words (bookmarks)** — optimistic toggle from the list or the detail
  sheet, persisted locally.
- **Add custom word** — validated bottom-sheet form that stores a new word on
  device; duplicates (case- and spacing-insensitive) are rejected.
- **Responsive shell** — bottom navigation on compact widths, a navigation
  rail on expanded widths, all inside a shared `ResponsiveScaffold`.
- **Loading, empty and error states** — shimmer skeletons while the
  dictionary loads, friendly empty states for no results / no custom words,
  and retryable inline errors.
- **Offline fonts** — Plus Jakarta Sans (display), Inter (body) and
  JetBrains Mono (labels), bundled in `assets/fonts` with their OFL
  licences registered at startup; runtime font fetching is disabled.

**Learn**, **Quiz** and **Saved** tabs are deliberate placeholders that
describe what is coming in later phases.

## Architecture

```
lib/
  main.dart                 bootstrap: Hive → repository → ProviderScope → router
  core/
    constants/              spacing, radius, motion, breakpoints, assets, strings
    errors/                 sealed Failure / AppException, ErrorMapper, Either re-export
    router/                 GoRouter config + StatefulShellRoute navigation shell
    theme/                  Palette ThemeExtension, ColorScheme, typography, theme wiring
    widgets/                shared: shimmer, segmented toggle, empty/error views,
                            responsive container/scaffold, destinations
  features/
    dictionary/
      domain/               entities, TermRepository interface, use cases
                            (SearchTerms, ToggleBookmark, AddCustomTerm)
      data/                 TermModel, LocalJsonDataSource, HiveTermDataSource,
                            TermRepositoryImpl, DictionaryBootstrap
      presentation/         providers, Explore screen and widgets
    random_learn/           Learn placeholder screen
    quiz/                   Quiz placeholder screen
```

The flow is strictly one-directional: **presentation → domain ← data**.
Repositories return `Either<Failure, T>`; data sources throw typed
exceptions from `AppException` which `ErrorMapper` turns into a `Failure`.
The domain layer has no Flutter imports and the only package it touches is
`fpdart`, imported through `lib/core/errors/either.dart`.

### State management

All dictionary state flows through `dictionaryControllerProvider`
(`AsyncNotifierProvider<DictionaryController, DictionaryViewState>`). It
loads terms and user state once, then recomputes ranked results and
category counts synchronously on every query or category change. Bookmark
toggles are applied optimistically and rolled back if the write fails.

## Getting started

Requires Flutter 3.50+ (Dart 3.13+).

```bash
flutter pub get
flutter run          # or: flutter run -d chrome
flutter test
flutter analyze
```

The repository is generated without a checked-in `pubspec.lock`; the first
`flutter pub get` resolves and locks the dependency versions.

## Local storage

| Data | Location |
| --- | --- |
| Custom terms | Hive CE box `custom_terms` (single `items` list) |
| Bookmarks | Hive CE box `bookmarks` (`termId → true`) |
| Mastery | Hive CE box `mastery` (`termId → 0..2`) |

On mobile and desktop the boxes live in the application support directory
(`path_provider`). On web Hive uses IndexedDB. If storage cannot be opened,
the app shows a retry screen instead of crashing.

## Tests

`test/` covers the pure pieces that do not need a running app:

- `domain/search_terms_test.dart` — ranking, token matching, category filters
- `domain/use_cases_test.dart` — validation, duplicate rejection, bookmark toggle
- `data/term_model_test.dart` — JSON parsing and round-tripping
- `data/term_repository_impl_test.dart` — bundled/custom merging and error mapping

## Assets and licences

Bundled fonts (Plus Jakarta Sans, Inter, JetBrains Mono) are licensed under
the SIL Open Font License 1.1; the licence texts are in `assets/fonts/` and
are registered with Flutter's `LicenseRegistry` at startup so they appear in
the standard licence page.
