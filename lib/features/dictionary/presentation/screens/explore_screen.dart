import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_breakpoints.dart';
import 'package:netjargon/core/constants/app_radius.dart';
import 'package:netjargon/core/constants/app_spacing.dart';
import 'package:netjargon/core/constants/app_strings.dart';
import 'package:netjargon/core/theme/app_typography.dart';
import 'package:netjargon/core/theme/theme_x.dart';
import 'package:netjargon/core/widgets/empty_state_view.dart';
import 'package:netjargon/core/widgets/responsive_container.dart';
import 'package:netjargon/core/widgets/shimmer_skeleton.dart';
import 'package:netjargon/features/dictionary/domain/entities/term.dart';
import 'package:netjargon/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:netjargon/features/dictionary/presentation/widgets/add_term_bottom_sheet.dart';
import 'package:netjargon/features/dictionary/presentation/widgets/category_filter_pills.dart';
import 'package:netjargon/features/dictionary/presentation/widgets/term_detail_sheet.dart';
import 'package:netjargon/features/dictionary/presentation/widgets/term_list_tile.dart';
import 'package:netjargon/features/dictionary/presentation/widgets/word_of_the_day_card.dart';

/// The Explore tab: instant search, category filter pills, a Word of the Day
/// hero, and the full dictionary list.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  static const Duration _debounceDuration = Duration(milliseconds: 140);

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  Timer? _debounce;
  String _pendingQuery = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onQueryChanged(String raw) {
    _pendingQuery = raw;
    _debounce?.cancel();
    _debounce = Timer(_debounceDuration, _applyQuery);
    setState(() {});
  }

  void _applyQuery() {
    _debounce?.cancel();
    if (!mounted) {
      return;
    }
    ref.read(dictionaryControllerProvider.notifier).setQuery(_pendingQuery);
  }

  void _clearSearch() {
    _debounce?.cancel();
    _pendingQuery = '';
    _searchController.clear();
    ref.read(dictionaryControllerProvider.notifier).setQuery('');
    setState(() {});
  }

  void _showToast(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _openDetail(Term term) async {
    final controller = ref.read(dictionaryControllerProvider.notifier);
    await showTermDetailSheet(
      context: context,
      term: term,
      isBookmarked: (termId) =>
          ref.read(dictionaryControllerProvider).value?.bookmarkedIds
              .contains(termId) ??
          false,
      resolveTerm: (termId) {
        final terms =
            ref.read(dictionaryControllerProvider).value?.terms ?? const [];
        for (final candidate in terms) {
          if (candidate.id == termId) {
            return candidate;
          }
        }
        return null;
      },
      onToggleBookmark: (termId) async {
        final next = await controller.toggleBookmark(termId);
        if (mounted) {
          _showToast(
            next
                ? AppStrings.Dictionary.toastSaved
                : AppStrings.Dictionary.toastBookmarkRemoved,
          );
        }
        return next;
      },
    );
  }

  Future<void> _openAddTerm(List<String> categories) async {
    final controller = ref.read(dictionaryControllerProvider.notifier);
    final created = await showAddTermBottomSheet(
      context: context,
      suggestedCategories: categories,
      onSubmit: controller.addCustomTerm,
    );
    if (created != null && mounted) {
      _showToast(AppStrings.Dictionary.toastTermAdded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(dictionaryControllerProvider);
    final width = MediaQuery.sizeOf(context).width;
    final showFab = width < AppBreakpoints.expanded;

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      floatingActionButton: showFab
          ? _AddWordFab(
              onPressed: () {
                final view = asyncState.value;
                if (view != null) {
                  unawaited(_openAddTerm(view.categories));
                }
              },
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: asyncState.when(
          skipLoadingOnReload: true,
          loading: () => const _ExploreFrame(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: AppSpacing.md,
                bottom: AppSpacing.xxl,
              ),
              child: DictionaryLoadingView(
                label: AppStrings.A11y.loadingDictionary,
              ),
            ),
          ),
          error: (error, stackTrace) => _ExploreFrame(
            child: Center(
              child: InlineErrorView(
                title: AppStrings.App.storageErrorTitle,
                message: AppStrings.App.startupFailure,
                retryLabel: AppStrings.App.retry,
                onRetry: () {
                  ref.invalidate(dictionaryControllerProvider);
                },
              ),
            ),
          ),
          data: (view) => _ExploreContent(
            view: view,
            searchController: _searchController,
            searchFocus: _searchFocus,
            onQueryChanged: _onQueryChanged,
            onSubmitted: (_) => _applyQuery(),
            onClearSearch: _clearSearch,
            onCategorySelected: (category) {
              ref
                  .read(dictionaryControllerProvider.notifier)
                  .setCategory(category);
            },
            onClearFilters: () {
              _debounce?.cancel();
              _pendingQuery = '';
              _searchController.clear();
              ref.read(dictionaryControllerProvider.notifier).clearFilters();
              setState(() {});
            },
            onOpenTerm: (term) => unawaited(_openDetail(term)),
            onToggleBookmark: (term) {
              unawaited(
                ref
                    .read(dictionaryControllerProvider.notifier)
                    .toggleBookmark(term.id)
                    .then((next) {
                  if (mounted) {
                    _showToast(
                      next
                          ? AppStrings.Dictionary.toastSaved
                          : AppStrings.Dictionary.toastBookmarkRemoved,
                    );
                  }
                }),
              );
            },
            onAddCustomWord: () => unawaited(_openAddTerm(view.categories)),
          ),
        ),
      ),
    );
  }
}

class _AddWordFab extends StatelessWidget {
  const _AddWordFab({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return FloatingActionButton.extended(
      onPressed: onPressed,
      tooltip: AppStrings.Dictionary.addCustomWord,
      backgroundColor: palette.accentStrong,
      foregroundColor: palette.onAccentStrong,
      icon: const Icon(Icons.add_rounded, size: 20),
      label: const Text(AppStrings.Dictionary.addCustomWord),
    );
  }
}

class _ExploreFrame extends StatelessWidget {
  const _ExploreFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ResponsiveContainer(child: child);
  }
}

class _ExploreContent extends StatelessWidget {
  const _ExploreContent({
    required this.view,
    required this.searchController,
    required this.searchFocus,
    required this.onQueryChanged,
    required this.onSubmitted,
    required this.onClearSearch,
    required this.onCategorySelected,
    required this.onClearFilters,
    required this.onOpenTerm,
    required this.onToggleBookmark,
    required this.onAddCustomWord,
  });

  final DictionaryViewState view;
  final TextEditingController searchController;
  final FocusNode searchFocus;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClearSearch;
  final ValueChanged<String?> onCategorySelected;
  final VoidCallback onClearFilters;
  final ValueChanged<Term> onOpenTerm;
  final ValueChanged<Term> onToggleBookmark;
  final VoidCallback onAddCustomWord;

  @override
  Widget build(BuildContext context) {
    final showHero = !view.hasActiveFilters && view.wordOfTheDay != null;
    final wordOfTheDay = view.wordOfTheDay;
    final gutter = ResponsiveContainer.horizontalPadding(
      MediaQuery.sizeOf(context).width,
    );

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: ResponsiveContainer(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(onAddCustomWord: onAddCustomWord),
                const SizedBox(height: AppSpacing.md),
                _SearchField(
                  controller: searchController,
                  focusNode: searchFocus,
                  onChanged: onQueryChanged,
                  onSubmitted: onSubmitted,
                  onClear: onClearSearch,
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
        SliverToBoxAdapter(
          child: CategoryFilterPills(
            categories: view.categories,
            selectedCategory: view.selectedCategory,
            onSelected: onCategorySelected,
          ),
        ),
        if (showHero && wordOfTheDay != null) ...[
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
          SliverToBoxAdapter(
            child: ResponsiveContainer(
              child: HeroReveal(
                child: WordOfTheDayCard(
                  term: wordOfTheDay,
                  onTap: () => onOpenTerm(wordOfTheDay),
                ),
              ),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        SliverToBoxAdapter(
          child: ResponsiveContainer(
            child: _ResultsHeader(
              view: view,
              onClearFilters: onClearFilters,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
        if (view.results.isEmpty)
          SliverToBoxAdapter(
            child: ResponsiveContainer(
              child: _EmptyResults(
                view: view,
                onClearFilters: onClearFilters,
                onAddCustomWord: onAddCustomWord,
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            sliver: SliverList.separated(
              itemCount: view.results.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final term = view.results[index];
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppBreakpoints.contentMaxWidth,
                    ),
                    child: TermListTile(
                      key: ValueKey<String>(term.id),
                      term: term,
                      isBookmarked: view.bookmarkedIds.contains(term.id),
                      onTap: () => onOpenTerm(term),
                      onToggleBookmark: () => onToggleBookmark(term),
                    ),
                  ),
                );
              },
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onAddCustomWord});

  final VoidCallback onAddCustomWord;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.Dictionary.title,
                style: AppTypography.headline(color: palette.ink),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                AppStrings.Dictionary.greeting,
                style: AppTypography.body(color: palette.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton(
          tooltip: AppStrings.Dictionary.addCustomWord,
          onPressed: onAddCustomWord,
          style: IconButton.styleFrom(
            backgroundColor: palette.surface,
            side: BorderSide(color: palette.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          icon: Icon(Icons.add_rounded, color: palette.ink),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasText = controller.text.isNotEmpty;

    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      enableSuggestions: false,
      style: AppTypography.body(color: palette.ink),
      onTapOutside: (_) => focusNode.unfocus(),
      decoration: InputDecoration(
        hintText: AppStrings.Dictionary.searchHint,
        prefixIcon: Icon(Icons.search_rounded, color: palette.muted),
        suffixIcon: hasText
            ? IconButton(
                tooltip: AppStrings.Dictionary.clearSearchTooltip,
                onPressed: onClear,
                icon: Icon(Icons.close_rounded, color: palette.muted),
              )
            : null,
      ),
    );
  }
}

class _ResultsHeader extends StatelessWidget {
  const _ResultsHeader({required this.view, required this.onClearFilters});

  final DictionaryViewState view;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final count = view.results.length;

    final String heading;
    if (!view.hasActiveFilters) {
      heading = AppStrings.Dictionary.allTerms;
    } else if (view.query.isNotEmpty && view.selectedCategory != null) {
      heading = AppStrings.Dictionary.sectionCategory
          .replaceFirst('{category}', view.selectedCategory ?? '')
          .replaceFirst('{count}', '$count');
    } else if (view.query.isNotEmpty) {
      heading = AppStrings.Dictionary.sectionSearch
          .replaceFirst('{query}', view.query)
          .replaceFirst('{count}', '$count');
    } else {
      heading = AppStrings.Dictionary.sectionCategory
          .replaceFirst('{category}', view.selectedCategory ?? '')
          .replaceFirst('{count}', '$count');
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            heading,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.subtitle(color: palette.ink),
          ),
        ),
        if (view.hasActiveFilters) ...[
          const SizedBox(width: AppSpacing.xs),
          TextButton.icon(
            onPressed: onClearFilters,
            icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
            label: const Text(AppStrings.Dictionary.clearFilters),
          ),
        ],
      ],
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({
    required this.view,
    required this.onClearFilters,
    required this.onAddCustomWord,
  });

  final DictionaryViewState view;
  final VoidCallback onClearFilters;
  final VoidCallback onAddCustomWord;

  @override
  Widget build(BuildContext context) {
    if (view.totalCount == 0) {
      return EmptyStateView(
        icon: Icons.menu_book_outlined,
        title: AppStrings.Dictionary.noCustomTermsTitle,
        message: AppStrings.Dictionary.noCustomTermsBody,
        primaryAction: FilledButton.icon(
          onPressed: onAddCustomWord,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text(AppStrings.Dictionary.addCustomWord),
        ),
      );
    }

    if (view.hasActiveFilters) {
      return EmptyStateView(
        icon: Icons.search_off_rounded,
        title: AppStrings.Dictionary.noResultsTitle,
        message: AppStrings.Dictionary.noResultsAllBody,
        primaryAction: OutlinedButton.icon(
          onPressed: onClearFilters,
          icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
          label: const Text(AppStrings.Dictionary.clearFilters),
        ),
        secondaryAction: TextButton.icon(
          onPressed: onAddCustomWord,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text(AppStrings.Dictionary.addCustomWord),
        ),
      );
    }

    return EmptyStateView(
      icon: Icons.explore_outlined,
      title: AppStrings.Dictionary.emptySearchTitle,
      message: AppStrings.Dictionary.emptySearchBody,
    );
  }
}
