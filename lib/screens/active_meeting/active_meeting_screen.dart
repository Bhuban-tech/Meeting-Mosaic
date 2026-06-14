import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/meeting_model.dart';
import '../../providers/meeting_provider.dart';
import '../../utils/model_converters.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/pulse_circle.dart';
import '../../widgets/wave_background.dart';
import '../attention_checkin/attention_checkin_dialog.dart';
import '../results/results_screen.dart';
import '../../models/meeting.dart';

/// "Live session" screen shown while a meeting is being tracked.
/// Displays an elapsed timer, an animated "Listening..." indicator,
/// and periodically prompts the user with an attention check-in.
class ActiveMeetingScreen extends StatefulWidget {
  final int meetingId;
  final String meetingTitle;

  const ActiveMeetingScreen({
    super.key,
    required this.meetingId,
    required this.meetingTitle,
  });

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

    // Listen for check-in prompts from WebSocket
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _listenForCheckInPrompts();
    });
  }

  void _listenForCheckInPrompts() {
    final meetingProvider = context.read<MeetingProvider>();
    
    // Check for pending check-in prompts
    meetingProvider.addListener(_checkForPrompt);
  }

  void _checkForPrompt() {
    final meetingProvider = context.read<MeetingProvider>();
    if (meetingProvider.pendingCheckIn != null) {
      _showCheckIn();
    }
  }

  @override
  void dispose() {
    _ticker.cancel();
    final meetingProvider = context.read<MeetingProvider>();
    meetingProvider.removeListener(_checkForPrompt);
    super.dispose();
  }

  String get _formattedTime {
    final h = _elapsed.inHours.toString().padLeft(2, '0');
    final m = _elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = _elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  Future<void> _showCheckIn() async {
    if (!mounted) return;
    
    final result = await showAttentionCheckIn(context);
    
    if (result != null && mounted) {
      final meetingProvider = context.read<MeetingProvider>();
      final apiLevel = ModelConverters.toApiAttentionLevel(result);
      await meetingProvider.checkIn(apiLevel);
    }
  }

  Future<void> _endMeeting() async {
    final meetingProvider = context.read<MeetingProvider>();
    final endedMeeting = await meetingProvider.endMeeting();

    if (endedMeeting != null && mounted) {
      final uiMeeting = ModelConverters.toUiMeeting(endedMeeting);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ResultsScreen(meeting: uiMeeting)),
      );
    }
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
                  Text(
                    widget.meetingTitle,
                    style: const TextStyle(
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
                          _formattedTime,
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
                  // Manual check-in button
                  TextButton.icon(
                    onPressed: _showCheckIn,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Manual Check-in'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    "You'll be checked in every few minutes",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Consumer<MeetingProvider>(
                    builder: (context, provider, _) {
                      return SolidButton(
                        label: provider.isLoading ? 'Ending...' : 'End Meeting',
                        color: AppColors.lost,
                        onPressed: provider.isLoading ? () {} : _endMeeting,
                      );
                    },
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
