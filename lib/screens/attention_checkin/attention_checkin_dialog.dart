import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/meeting.dart';
import '../../providers/meeting_provider.dart';
import '../../widgets/gradient_button.dart';

/// Shows the attention check-in as a blurred-backdrop dialog.
/// Returns the [AttentionLevel] the user selected, or null if
/// dismissed without a selection.
Future<AttentionLevel?> showAttentionCheckIn(BuildContext context) {
  // Dismiss any pending check-in in provider
  final meetingProvider = context.read<MeetingProvider>();
  meetingProvider.dismissCheckIn();

  return showGeneralDialog<AttentionLevel>(
    context: context,
    barrierLabel: 'Attention check-in',
    barrierColor: Colors.black.withOpacity(0.0),
    pageBuilder: (context, _, __) => const AttentionCheckInDialog(),
    transitionBuilder: (context, animation, _, child) {
      return BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 8 * animation.value,
          sigmaY: 8 * animation.value,
        ),
        child: FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 220),
  );
}

/// Centered card asking "How focused are you right now?" with
/// three quick-select attention levels and an optional free-text
/// field for distractions.
class AttentionCheckInDialog extends StatefulWidget {
  const AttentionCheckInDialog({super.key});

  @override
  State<AttentionCheckInDialog> createState() =>
      _AttentionCheckInDialogState();
}

class _AttentionCheckInDialogState extends State<AttentionCheckInDialog> {
  AttentionLevel? _selected;
  final _distractionController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _distractionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_selected == null) return;
    Navigator.of(context).pop(_selected);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.show_chart_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(20),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.close_rounded,
                        color: AppColors.textSecondary, size: 22),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'How focused are you right now?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Quick check-in · takes 2 seconds',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _OptionTile(
              emoji: '🟢',
              label: 'Fully Focused',
              color: AppColors.focused,
              selected: _selected == AttentionLevel.focused,
              onTap: () => setState(() => _selected = AttentionLevel.focused),
            ),
            const SizedBox(height: AppSpacing.sm),
            _OptionTile(
              emoji: '🟡',
              label: 'Somewhat Distracted',
              color: AppColors.distracted,
              selected: _selected == AttentionLevel.distracted,
              onTap: () =>
                  setState(() => _selected = AttentionLevel.distracted),
            ),
            const SizedBox(height: AppSpacing.sm),
            _OptionTile(
              emoji: '🔴',
              label: 'Not Focused at all',
              color: AppColors.lost,
              selected: _selected == AttentionLevel.lost,
              onTap: () => setState(() => _selected = AttentionLevel.lost),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'OPTIONAL',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _distractionController,
              decoration: InputDecoration(
                hintText: 'What distracted you?',
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.background,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            GradientButton(
              label: _isSubmitting ? 'Submitting...' : 'Submit Check-in',
              onPressed: _selected == null || _isSubmitting ? () {} : _submit,
              gradient: _selected == null
                  ? const LinearGradient(
                      colors: [AppColors.divider, AppColors.divider],
                    )
                  : AppColors.primaryGradient,
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.emoji,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color.withOpacity(0.10) : AppColors.background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? color : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: color, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
