import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_strings.dart';
import 'package:netjargon/core/widgets/empty_state_view.dart';
import 'package:netjargon/core/widgets/responsive_container.dart';

/// Placeholder for the Learn tab.
///
/// Phase 3 will replace this screen with 3D-flip flashcards that swipe, filter
/// by category, and read from the same bookmarks the dictionary writes.
class LearnPlaceholderScreen extends StatelessWidget {
  const LearnPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ResponsiveContainer(
        child: Center(
          child: EmptyStateView(
            icon: Icons.school_outlined,
            title: AppStrings.Placeholder.learnTitle,
            message: AppStrings.Placeholder.learnBody,
          ),
        ),
      ),
    );
  }
}
