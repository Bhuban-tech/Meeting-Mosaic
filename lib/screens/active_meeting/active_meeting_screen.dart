import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/pulse_circle.dart';
import '../../widgets/wave_background.dart';
import '../attention_checkin/attention_checkin_dialog.dart';
import '../results/results_screen.dart';
import '../../models/meeting.dart';
import '../../core/constants/mock_data.dart';

/// "Live session" screen shown while a meeting is being tracked.
/// Displays an elapsed timer, an animated "Listening..." indicator,
/// and periodically prompts the user with an attention check-in.
class ActiveMeetingScreen extends StatefulWidget {
  const ActiveMeetingScreen({super.key});

  @override
  State<ActiveMeetingScreen> createState() => _ActiveMeetingScreenState();
}

class _ActiveMeetingScreenState extends State<ActiveMeetingScreen> {
  late final Timer _ticker;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed += const Duration(seconds: 1));
    });

    // Demo: surface the attention check-in shortly after the
    // meeting starts. In production this would be triggered on a
    // recurring interval (e.g. every few minutes).
    Future.delayed(const Duration(seconds: 2), _showCheckIn);
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  String get _formattedTime {
    final m = _elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = _elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _showCheckIn() async {
    if (!mounted) return;
    await showAttentionCheckIn(context);
  }

  void _endMeeting() {
    final meeting = Meeting(
      id: 'live',
      title: 'Daily Standup',
      date: DateTime.now(),
      attentionScore: 76,
      samples: MockData.recentMeetings.first.samples,
      insights: MockData.recentMeetings.first.insights,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ResultsScreen(meeting: meeting)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Soft gradient background.
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
          ),
          // Subtle animated waves near the bottom.
          Positioned.fill(
            child: Opacity(
              opacity: 0.6,
              child: WaveBackground(),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    'LIVE SESSION',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Daily Standup',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '00:$_formattedTime',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const PulseCircle(),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    'Listening...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    "You'll be checked in every few minutes",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SolidButton(
                    label: 'End Meeting',
                    color: AppColors.lost,
                    onPressed: _endMeeting,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
