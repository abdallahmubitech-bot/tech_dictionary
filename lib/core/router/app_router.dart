import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_strings.dart';
import 'package:netjargon/core/widgets/empty_state_view.dart';
import 'package:netjargon/core/widgets/responsive_scaffold.dart';
import 'package:netjargon/features/dictionary/presentation/screens/explore_screen.dart';
import 'package:netjargon/features/dictionary/presentation/screens/saved_placeholder_screen.dart';
import 'package:netjargon/features/quiz/presentation/screens/quiz_placeholder_screen.dart';
import 'package:netjargon/features/random_learn/presentation/screens/learn_placeholder_screen.dart';

/// Route paths and names used across the app.
abstract final class AppRoutes {
  /// Explore tab with the dictionary.
  static const String explorePath = '/explore';
  static const String exploreName = 'explore';

  /// Learn tab (Phase 3 flashcards placeholder).
  static const String learnPath = '/learn';
  static const String learnName = 'learn';

  /// Quiz tab (Phase 4 quiz placeholder).
  static const String quizPath = '/quiz';
  static const String quizName = 'quiz';

  /// Saved tab (bookmarks and custom words placeholder).
  static const String savedPath = '/saved';
  static const String savedName = 'saved';
}

/// Builds the NetJargon [GoRouter].
///
/// A single [StatefulShellRoute.indexedStack] hosts the four tabs so each
/// keeps its own navigation stack and scroll state when the user switches
/// away and back. Unknown locations land on a friendly error screen with a
/// route back to Explore.
GoRouter createAppRouter() {
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.explorePath,
    debugLogDiagnostics: false,
    redirect: (BuildContext context, GoRouterState state) {
      if (state.uri.path == '/') {
        return AppRoutes.explorePath;
      }
      return null;
    },
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return _AppShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.explorePath,
                name: AppRoutes.exploreName,
                builder: (BuildContext context, GoRouterState state) {
                  return const ExploreScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.learnPath,
                name: AppRoutes.learnName,
                builder: (BuildContext context, GoRouterState state) {
                  return const LearnPlaceholderScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.quizPath,
                name: AppRoutes.quizName,
                builder: (BuildContext context, GoRouterState state) {
                  return const QuizPlaceholderScreen();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.savedPath,
                name: AppRoutes.savedName,
                builder: (BuildContext context, GoRouterState state) {
                  return const SavedPlaceholderScreen();
                },
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) {
      return const _RouteErrorScreen();
    },
  );
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<AppDestination> _destinations = <AppDestination>[
    AppDestination(
      label: AppStrings.Nav.explore,
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore_rounded,
    ),
    AppDestination(
      label: AppStrings.Nav.learn,
      icon: Icons.school_outlined,
      selectedIcon: Icons.school_rounded,
    ),
    AppDestination(
      label: AppStrings.Nav.quiz,
      icon: Icons.quiz_outlined,
      selectedIcon: Icons.quiz_rounded,
    ),
    AppDestination(
      label: AppStrings.Nav.saved,
      icon: Icons.bookmark_border_rounded,
      selectedIcon: Icons.bookmark_rounded,
    ),
  ];

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      destinations: _destinations,
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: _onDestinationSelected,
      body: navigationShell,
    );
  }
}

class _RouteErrorScreen extends StatelessWidget {
  const _RouteErrorScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: EmptyStateView(
            icon: Icons.explore_outlined,
            title: AppStrings.Errors.notFoundTitle,
            message: AppStrings.Errors.notFoundBody,
            primaryAction: FilledButton.icon(
              onPressed: () => context.go(AppRoutes.explorePath),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text(AppStrings.Errors.goHome),
            ),
          ),
        ),
      ),
    );
  }
}
