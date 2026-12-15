import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_breakpoints.dart';
import 'package:netjargon/core/theme/palette.dart';
import 'package:netjargon/core/theme/theme_x.dart';

/// One destination shown in the persistent navigation shell.
@immutable
class AppDestination {
  const AppDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  /// Short label shown under or beside the icon.
  final String label;

  /// Icon shown when the destination is not selected.
  final IconData icon;

  /// Icon shown when the destination is selected.
  final IconData selectedIcon;
}

/// The responsive navigation shell shared by every top-level tab.
///
/// This widget is a pure layout: it does not create a [Scaffold], so each tab
/// screen owns its own Scaffold (and therefore its own SnackBars and FAB).
///
/// - Below [AppBreakpoints.expanded], destinations sit in a Material 3
///   [NavigationBar] pinned to the bottom edge.
/// - From [AppBreakpoints.expanded] upward, they move into a [NavigationRail]
///   on the leading edge.
///
/// The body is wrapped in a [SafeArea] and extreme text scaling is clamped so
/// layouts never overflow on 360 dp phones or on desktop web.
class ResponsiveScaffold extends StatelessWidget {
  const ResponsiveScaffold({
    required this.body,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  /// Content of the currently selected destination.
  final Widget body;

  /// Destinations in display order.
  final List<AppDestination> destinations;

  /// Index of the selected destination.
  final int selectedIndex;

  /// Called when the user taps a destination.
  final ValueChanged<int> onDestinationSelected;

  /// Maximum width of the bottom navigation bar on tablets and web.
  static const double maxBarWidth = 720;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final isExpanded = width >= AppBreakpoints.expanded;

    return MediaQuery.withClampedTextScaling(
      minScaleFactor: 1,
      maxScaleFactor: 1.4,
      child: Material(
        color: palette.canvas,
        child: isExpanded
            ? _ExpandedLayout(
                palette: palette,
                body: body,
                destinations: destinations,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
              )
            : _CompactLayout(
                palette: palette,
                body: body,
                destinations: destinations,
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
              ),
      ),
    );
  }
}

class _CompactLayout extends StatelessWidget {
  const _CompactLayout({
    required this.palette,
    required this.body,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final Palette palette;
  final Widget body;
  final List<AppDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Column(
      children: [
        Expanded(
          child: SafeArea(
            bottom: false,
            child: body,
          ),
        ),
        if (!keyboardVisible)
          DecoratedBox(
            decoration: BoxDecoration(
              color: palette.surface,
              border: Border(
                top: BorderSide(color: palette.border, width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: ResponsiveScaffold.maxBarWidth,
                  ),
                  child: NavigationBar(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onDestinationSelected,
                    destinations: [
                      for (final destination in destinations)
                        NavigationDestination(
                          icon: Icon(destination.icon),
                          selectedIcon: Icon(destination.selectedIcon),
                          label: destination.label,
                          tooltip: destination.label,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ExpandedLayout extends StatelessWidget {
  const _ExpandedLayout({
    required this.palette,
    required this.body,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final Palette palette;
  final Widget body;
  final List<AppDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border(
              right: BorderSide(color: palette.border, width: 1),
            ),
          ),
          child: SafeArea(
            right: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppBreakpoints.railWidth,
                ),
                child: NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onDestinationSelected,
                  labelType: NavigationRailLabelType.all,
                  groupAlignment: 0,
                  destinations: [
                    for (final destination in destinations)
                      NavigationRailDestination(
                        icon: Tooltip(
                          message: destination.label,
                          child: Icon(destination.icon),
                        ),
                        selectedIcon: Tooltip(
                          message: destination.label,
                          child: Icon(destination.selectedIcon),
                        ),
                        label: Text(destination.label),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: SafeArea(
            left: false,
            child: body,
          ),
        ),
      ],
    );
  }
}
