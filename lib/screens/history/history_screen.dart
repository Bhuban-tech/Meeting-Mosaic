import 'package:flutter/material.dart';
import '../../core/constants/mock_data.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/meeting_card.dart';
import '../results/results_screen.dart';

/// Full meeting history list.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final meetings = MockData.recentMeetings;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          const Text(
            'History',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...meetings.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: MeetingCard(
                meeting: m,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ResultsScreen(meeting: m)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
