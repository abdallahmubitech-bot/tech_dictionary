import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_strings.dart';
import 'package:netjargon/core/widgets/empty_state_view.dart';
import 'package:netjargon/core/widgets/responsive_container.dart';

/// Placeholder for the Saved tab.
///
/// Bookmarks already persist through the dictionary repository, so a later
/// phase can list them here without any storage changes.
class SavedPlaceholderScreen extends StatelessWidget {
  const SavedPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ResponsiveContainer(
        child: Center(
          child: EmptyStateView(
            icon: Icons.bookmarks_outlined,
            title: AppStrings.Placeholder.savedTitle,
            message: AppStrings.Placeholder.savedBody,
          ),
        ),
      ),
    );
  }
}
