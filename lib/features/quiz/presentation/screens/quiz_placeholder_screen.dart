import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_strings.dart';
import 'package:netjargon/core/widgets/empty_state_view.dart';
import 'package:netjargon/core/widgets/responsive_container.dart';

/// Placeholder for the Quiz tab.
///
/// Phase 4 will replace this screen with 10-question and 60-second quizzes,
/// green and red answer feedback with haptics, and a results view that links
/// weak terms back to their detail sheets.
class QuizPlaceholderScreen extends StatelessWidget {
  const QuizPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ResponsiveContainer(
        child: Center(
          child: EmptyStateView(
            icon: Icons.quiz_outlined,
            title: AppStrings.Placeholder.quizTitle,
            message: AppStrings.Placeholder.quizBody,
          ),
        ),
      ),
    );
  }
}
