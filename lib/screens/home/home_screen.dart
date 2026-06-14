import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/meeting.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/model_converters.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/meeting_card.dart';
import '../../widgets/stat_card.dart';
import '../active_meeting/active_meeting_screen.dart';
import '../results/results_screen.dart';

/// Home / dashboard screen: greeting, "Start New Meeting" CTA,
/// quick stats, and a list of recent meetings.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final userProvider = context.read<UserProvider>();
    final meetingProvider = context.read<MeetingProvider>();
    
    if (userProvider.user != null) {
      await meetingProvider.loadMeetings(userProvider.user!.id);
    }
  }

  Future<void> _startMeeting() async {
    final userProvider = context.read<UserProvider>();
    final meetingProvider = context.read<MeetingProvider>();
    
    if (userProvider.user == null) return;

    final meeting = await meetingProvider.startMeeting(
      'New Meeting',
      userProvider.user!.id,
    );

    if (meeting != null && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ActiveMeetingScreen(
            meetingId: meeting.id,
            meetingTitle: meeting.title,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<UserProvider, MeetingProvider>(
      builder: (context, userProvider, meetingProvider, _) {
        final user = userProvider.user;
        final stats = userProvider.stats;
        final meetings = meetingProvider.meetings
            .map((m) => ModelConverters.toUiMeetingFromSummary(m))
            .toList();

        return SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                _Header(userName: user?.name ?? 'User'),
                const SizedBox(height: AppSpacing.lg),
                _StartMeetingCard(
                  onTap: _startMeeting,
                  isLoading: meetingProvider.isLoading,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'AVG FOCUS',
                        value: stats != null
                            ? '${stats.avgFocus.round()}%'
                            : '--',
                        valueColor: AppColors.focused,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: StatCard(
                        label: 'MEETINGS',
                        value: stats?.totalMeetings.toString() ?? '--',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: StatCard(
                        label: 'HOURS',
                        value: stats != null
                            ? stats.totalHours.toStringAsFixed(1)
                            : '--',
                        valueColor: AppColors.distracted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Meetings',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('See all'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (meetingProvider.isLoading && meetings.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (meetings.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        'No meetings yet.\nStart your first meeting!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else
                  ...meetings.take(5).map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: MeetingCard(
                        meeting: m,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ResultsScreen(meeting: m),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final String userName;

  const _Header({required this.userName});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _greeting,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              userName,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Hero card containing the "Start New Meeting" gradient CTA.
class _StartMeetingCard extends StatelessWidget {
  final VoidCallback onTap;
  final bool isLoading;

  const _StartMeetingCard({required this.onTap, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppRadii.card),
            boxShadow: [
              BoxShadow(
                color: AppColors.focused.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'READY WHEN YOU ARE',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isLoading ? 'Starting...' : 'Start New Meeting',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.videocam_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
